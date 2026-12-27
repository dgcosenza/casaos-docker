package main

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/url"
	"os"
	"os/exec"
	"os/signal"
	"path/filepath"
	"strings"
	"sync"
	"syscall"
	"time"
)

var version = "0.4.15"

const (
	defaultsDir = "/usr/share/casaos/defaults"
	wwwDir      = "/usr/share/casaos/www"
	uiEventsSrc = "/usr/share/casaos/ui-message-bus.json"
	configDir   = "/etc/casaos"
	dataDir     = "/var/lib/casaos"
	runtimeDir  = "/var/run/casaos"
	logDir      = "/var/log/casaos"
)

type managedProc struct {
	name     string
	cmd      *exec.Cmd
	critical bool
}

func main() {
	if len(os.Args) > 1 {
		switch os.Args[1] {
		case "version", "-v", "--version":
			fmt.Printf("CasaOS v%s\n", strings.TrimPrefix(version, "v"))
			return
		case "healthcheck", "--healthcheck":
			if err := runHealthcheck(); err != nil {
				fmt.Fprintf(os.Stderr, "healthcheck failed: %v\n", err)
				os.Exit(1)
			}
			return
		case "help", "-h", "--help":
			fmt.Println("casaos-entrypoint: CasaOS container supervisor (maintained by Daniel G. Cosenza from FNX Labs)")
			fmt.Println("Usage: casaos-entrypoint [version | healthcheck | help]")
			return
		}
	}

	if err := runSupervisor(); err != nil {
		fmt.Fprintf(os.Stderr, "casaos-entrypoint: %v\n", err)
		os.Exit(1)
	}
}

func gatewayPort() string {
	p := strings.TrimSpace(os.Getenv("CASAOS_PORT"))
	if p == "" {
		return "8080"
	}
	return p
}

func runHealthcheck() error {
	port := gatewayPort()
	client := &http.Client{Timeout: 4 * time.Second}
	endpoints := []string{
		fmt.Sprintf("http://127.0.0.1:%s/", port),
		fmt.Sprintf("http://127.0.0.1:%s/v1/users/status", port),
	}
	for _, ep := range endpoints {
		resp, err := client.Get(ep)
		if err != nil {
			return fmt.Errorf("GET %s: %w", ep, err)
		}
		_, _ = io.Copy(io.Discard, resp.Body)
		_ = resp.Body.Close()
		if resp.StatusCode != http.StatusOK {
			return fmt.Errorf("GET %s returned HTTP %d", ep, resp.StatusCode)
		}
	}
	return nil
}

func runSupervisor() error {
	port := gatewayPort()
	if err := initFilesystem(port); err != nil {
		return err
	}

	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	sigCh := make(chan os.Signal, 2)
	signal.Notify(sigCh, syscall.SIGTERM, syscall.SIGINT)

	type exitEvent struct {
		name     string
		critical bool
		err      error
	}
	exitCh := make(chan exitEvent, 8)

	var mu sync.Mutex
	var procs []*managedProc

	startService := func(name string, bin string, args []string, critical bool) (*managedProc, error) {
		fullArgs := make([]string, 0, len(args)+1)
		fullArgs = append(fullArgs, bin)
		for _, a := range args {
			fullArgs = append(fullArgs, a)
		}
		cmd := &exec.Cmd{
			Path:   bin,
			Args:   fullArgs,
			Stdout: os.Stdout,
			Stderr: os.Stderr,
		}
		if err := cmd.Start(); err != nil {
			return nil, fmt.Errorf("start %s: %w", name, err)
		}
		mp := &managedProc{name: name, cmd: cmd, critical: critical}
		mu.Lock()
		procs = append(procs, mp)
		mu.Unlock()
		fmt.Printf("[casaos-entrypoint] started %s (pid=%d)\n", name, cmd.Process.Pid)
		go func(p *managedProc) {
			err := p.cmd.Wait()
			exitCh <- exitEvent{name: p.name, critical: p.critical, err: err}
		}(mp)
		return mp, nil
	}

	stopAll := func() {
		mu.Lock()
		snapshot := make([]*managedProc, len(procs))
		copy(snapshot, procs)
		mu.Unlock()

		for i := len(snapshot) - 1; i >= 0; i-- {
			p := snapshot[i]
			if p.cmd != nil && p.cmd.Process != nil {
				_ = p.cmd.Process.Signal(syscall.SIGTERM)
			}
		}

		deadline := time.After(8 * time.Second)
		remaining := len(snapshot)
		for remaining > 0 {
			select {
			case <-exitCh:
				remaining--
			case <-deadline:
				for i := len(snapshot) - 1; i >= 0; i-- {
					p := snapshot[i]
					if p.cmd != nil && p.cmd.Process != nil {
						_ = p.cmd.Process.Kill()
					}
				}
				return
			}
		}
	}

	// 1. CasaOS-Gateway
	if _, err := startService("casaos-gateway", "/usr/local/bin/casaos-gateway", []string{"-w", wwwDir}, true); err != nil {
		stopAll()
		return err
	}
	if _, err := waitForURLFile(ctx, filepath.Join(runtimeDir, "management.url"), 20*time.Second); err != nil {
		stopAll()
		return fmt.Errorf("casaos-gateway management.url readiness: %w", err)
	}
	if _, err := waitForURLFile(ctx, filepath.Join(runtimeDir, "static.url"), 20*time.Second); err != nil {
		stopAll()
		return fmt.Errorf("casaos-gateway static.url readiness: %w", err)
	}
	if err := waitForHTTP200(ctx, fmt.Sprintf("http://127.0.0.1:%s/ping", port), 20*time.Second); err != nil {
		stopAll()
		return fmt.Errorf("casaos-gateway HTTP readiness: %w", err)
	}
	fmt.Printf("[casaos-entrypoint] casaos-gateway ready on port %s\n", port)

	// 2. CasaOS-MessageBus
	if _, err := startService("casaos-message-bus", "/usr/local/bin/casaos-message-bus", []string{"-c", filepath.Join(configDir, "message-bus.conf")}, true); err != nil {
		stopAll()
		return err
	}
	mbURL, err := waitForURLFile(ctx, filepath.Join(runtimeDir, "message-bus.url"), 20*time.Second)
	if err != nil {
		stopAll()
		return fmt.Errorf("casaos-message-bus readiness: %w", err)
	}
	if err := waitForURLDial(ctx, mbURL, 15*time.Second); err != nil {
		stopAll()
		return fmt.Errorf("casaos-message-bus listen readiness: %w", err)
	}
	registerUIEvents(mbURL)
	fmt.Printf("[casaos-entrypoint] casaos-message-bus ready (%s)\n", mbURL)

	// 3. CasaOS-UserService
	if _, err := startService("casaos-user-service", "/usr/local/bin/casaos-user-service", []string{"-c", filepath.Join(configDir, "user-service.conf")}, true); err != nil {
		stopAll()
		return err
	}
	if _, err := waitForURLFile(ctx, filepath.Join(runtimeDir, "user-service.url"), 20*time.Second); err != nil {
		stopAll()
		return fmt.Errorf("casaos-user-service readiness: %w", err)
	}
	if err := waitForHTTP200(ctx, fmt.Sprintf("http://127.0.0.1:%s/v1/users/status", port), 15*time.Second); err != nil {
		stopAll()
		return fmt.Errorf("casaos-user-service route readiness: %w", err)
	}
	fmt.Println("[casaos-entrypoint] casaos-user-service ready")

	// 4. CasaOS-LocalStorage
	if _, err := startService("casaos-local-storage", "/usr/local/bin/casaos-local-storage", []string{"-c", filepath.Join(configDir, "local-storage.conf")}, false); err != nil {
		stopAll()
		return err
	}
	time.Sleep(500 * time.Millisecond)

	// 5. CasaOS-AppManagement
	if _, err := startService("casaos-app-management", "/usr/local/bin/casaos-app-management", []string{"-c", filepath.Join(configDir, "app-management.conf")}, false); err != nil {
		stopAll()
		return err
	}
	if _, err := waitForURLFile(ctx, filepath.Join(runtimeDir, "app-management.url"), 20*time.Second); err != nil {
		fmt.Fprintf(os.Stderr, "[casaos-entrypoint] warning: casaos-app-management readiness: %v\n", err)
	} else {
		fmt.Println("[casaos-entrypoint] casaos-app-management ready")
	}

	// 6. CasaOS Main Service
	if _, err := startService("casaos", "/usr/local/bin/casaos", []string{"-c", filepath.Join(configDir, "casaos.conf")}, true); err != nil {
		stopAll()
		return err
	}
	if _, err := waitForURLFile(ctx, filepath.Join(runtimeDir, "casaos.url"), 20*time.Second); err != nil {
		stopAll()
		return fmt.Errorf("casaos readiness: %w", err)
	}
	fmt.Printf("[casaos-entrypoint] all CasaOS services ready on http://0.0.0.0:%s\n", port)

	for {
		select {
		case sig := <-sigCh:
			fmt.Printf("[casaos-entrypoint] received signal %v, shutting down cleanly\n", sig)
			stopAll()
			return nil
		case ev := <-exitCh:
			if ev.critical {
				fmt.Fprintf(os.Stderr, "[casaos-entrypoint] critical service %s exited: %v\n", ev.name, ev.err)
				stopAll()
				return fmt.Errorf("service %s exited unexpectedly: %w", ev.name, ev.err)
			}
			fmt.Fprintf(os.Stderr, "[casaos-entrypoint] optional service %s exited: %v\n", ev.name, ev.err)
		}
	}
}

func initFilesystem(port string) error {
	dirs := []string{
		configDir,
		filepath.Join(configDir, "start.d"),
		dataDir,
		filepath.Join(dataDir, "db"),
		filepath.Join(dataDir, "conf"),
		filepath.Join(dataDir, "apps"),
		filepath.Join(dataDir, "appstore"),
		runtimeDir,
		logDir,
	}
	for _, d := range dirs {
		if err := os.MkdirAll(d, 0o755); err != nil {
			return fmt.Errorf("create dir %s: %w", d, err)
		}
	}

	defaultFiles := []string{
		"gateway.ini",
		"message-bus.conf",
		"user-service.conf",
		"local-storage.conf",
		"app-management.conf",
		"casaos.conf",
	}
	for _, name := range defaultFiles {
		dst := filepath.Join(configDir, name)
		if _, err := os.Stat(dst); errors.Is(err, os.ErrNotExist) {
			raw, err := os.ReadFile(filepath.Join(defaultsDir, name))
			if err != nil {
				return fmt.Errorf("read default config %s: %w", name, err)
			}
			content := string(raw)
			if name == "gateway.ini" {
				content = strings.ReplaceAll(content, "port=8080", "port="+port)
			}
			if err := os.WriteFile(dst, []byte(content), 0o644); err != nil {
				return fmt.Errorf("seed config %s: %w", dst, err)
			}
		}
	}

	wwwLink := filepath.Join(dataDir, "www")
	if _, err := os.Lstat(wwwLink); errors.Is(err, os.ErrNotExist) {
		if err := os.Symlink(wwwDir, wwwLink); err != nil {
			return fmt.Errorf("symlink %s: %w", wwwLink, err)
		}
	}

	uiJSONLink := filepath.Join(dataDir, "ui-message-bus.json")
	if _, err := os.Lstat(uiJSONLink); errors.Is(err, os.ErrNotExist) {
		if _, statErr := os.Stat(uiEventsSrc); statErr == nil {
			if err := os.Symlink(uiEventsSrc, uiJSONLink); err != nil {
				return fmt.Errorf("symlink %s: %w", uiJSONLink, err)
			}
		}
	}

	entries, err := os.ReadDir(runtimeDir)
	if err == nil {
		for _, entry := range entries {
			name := entry.Name()
			if strings.HasSuffix(name, ".url") || strings.HasSuffix(name, ".pid") {
				_ = os.Remove(filepath.Join(runtimeDir, name))
			}
		}
	}

	return nil
}

func waitForURLFile(ctx context.Context, path string, timeout time.Duration) (string, error) {
	deadline := time.Now().Add(timeout)
	for time.Now().Before(deadline) {
		select {
		case <-ctx.Done():
			return "", ctx.Err()
		default:
		}
		raw, err := os.ReadFile(path)
		if err == nil {
			val := strings.TrimSpace(string(raw))
			if val != "" {
				return val, nil
			}
		}
		time.Sleep(150 * time.Millisecond)
	}
	return "", fmt.Errorf("timed out waiting for %s", path)
}

func waitForURLDial(ctx context.Context, rawURL string, timeout time.Duration) error {
	parsed, err := url.Parse(rawURL)
	if err != nil {
		return err
	}
	deadline := time.Now().Add(timeout)
	for time.Now().Before(deadline) {
		select {
		case <-ctx.Done():
			return ctx.Err()
		default:
		}
		conn, err := net.DialTimeout("tcp", parsed.Host, time.Second)
		if err == nil {
			_ = conn.Close()
			return nil
		}
		time.Sleep(150 * time.Millisecond)
	}
	return fmt.Errorf("timed out dialing %s", parsed.Host)
}

func waitForHTTP200(ctx context.Context, target string, timeout time.Duration) error {
	client := &http.Client{Timeout: 2 * time.Second}
	deadline := time.Now().Add(timeout)
	for time.Now().Before(deadline) {
		select {
		case <-ctx.Done():
			return ctx.Err()
		default:
		}
		resp, err := client.Get(target)
		if err == nil {
			_, _ = io.Copy(io.Discard, resp.Body)
			_ = resp.Body.Close()
			if resp.StatusCode == http.StatusOK {
				return nil
			}
		}
		time.Sleep(200 * time.Millisecond)
	}
	return fmt.Errorf("timed out waiting for HTTP 200 from %s", target)
}

func registerUIEvents(mbURL string) {
	raw, err := os.ReadFile(uiEventsSrc)
	if err != nil {
		return
	}
	client := &http.Client{Timeout: 5 * time.Second}
	endpoint := strings.TrimRight(mbURL, "/") + "/v2/message_bus/event_type"
	resp, err := client.Post(endpoint, "application/json", bytes.NewReader(raw))
	if err != nil {
		fmt.Fprintf(os.Stderr, "[casaos-entrypoint] warning: register UI events failed: %v\n", err)
		return
	}
	_, _ = io.Copy(io.Discard, resp.Body)
	_ = resp.Body.Close()
}
