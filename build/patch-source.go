package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
)

const jwtCompatSrc = `package route

import (
	"github.com/labstack/echo/v4"
	echo_middleware "github.com/labstack/echo/v4/middleware"
)

type jwtCompatConfig struct {
	Skipper          echo_middleware.Skipper
	ParseTokenFunc   func(token string, c echo.Context) (interface{}, error)
	TokenLookupFuncs []echo_middleware.ValuesExtractor
}

func jwtCompatWithConfig(cfg jwtCompatConfig) echo.MiddlewareFunc {
	return func(next echo.HandlerFunc) echo.HandlerFunc {
		return func(c echo.Context) error {
			if cfg.Skipper != nil && cfg.Skipper(c) {
				return next(c)
			}
			var token string
			for _, extractor := range cfg.TokenLookupFuncs {
				vals, err := extractor(c)
				if err == nil && len(vals) > 0 && vals[0] != "" {
					token = vals[0]
					break
				}
			}
			if token == "" {
				return echo.ErrUnauthorized
			}
			user, err := cfg.ParseTokenFunc(token, c)
			if err != nil {
				return err
			}
			c.Set("user", user)
			return next(c)
		}
	}
}
`

const newLoadComposeFn = `func LoadComposeAppFromConfigFile(appID string, configFile string) (*ComposeApp, error) {
	env := []string{fmt.Sprintf("%s=%s", "AppID", appID)}
	for k, v := range baseInterpolationMap() {
		env = append(env, fmt.Sprintf("%s=%s", k, v))
	}

	options, err := cli.NewProjectOptions(
		[]string{configFile},
		cli.WithWorkingDirectory(filepath.Dir(configFile)),
		cli.WithOsEnv,
		cli.WithDotEnv,
		cli.WithEnv(env),
		cli.WithConfigFileEnv,
		cli.WithDefaultConfigPath,
		cli.WithName(appID),
	)
	if err != nil {
		return nil, err
	}

	project, err := options.LoadProject(context.Background())

	return (*ComposeApp)(project), err
}`

func main() {
	if len(os.Args) != 2 {
		fmt.Fprintf(os.Stderr, "usage: patch-source <src-root>\n")
		os.Exit(2)
	}
	root := os.Args[1]

	repos := []string{
		"CasaOS-Gateway",
		"CasaOS-MessageBus",
		"CasaOS-UserService",
		"CasaOS-LocalStorage",
		"CasaOS-AppManagement",
		"CasaOS",
	}

	for _, repo := range repos {
		routeDir := filepath.Join(root, repo, "route")
		if err := os.WriteFile(filepath.Join(routeDir, "jwt_compat.go"), []byte(jwtCompatSrc), 0o644); err != nil {
			fatal(err)
		}
		entries, err := os.ReadDir(routeDir)
		if err != nil {
			fatal(err)
		}
		for _, entry := range entries {
			if entry.IsDir() || !strings.HasSuffix(entry.Name(), ".go") || entry.Name() == "jwt_compat.go" {
				continue
			}
			p := filepath.Join(routeDir, entry.Name())
			raw, err := os.ReadFile(p)
			if err != nil {
				fatal(err)
			}
			txt := string(raw)
			updated := strings.ReplaceAll(txt, "echo_middleware.JWTWithConfig(echo_middleware.JWTConfig{", "jwtCompatWithConfig(jwtCompatConfig{")
			if updated != txt {
				if err := os.WriteFile(p, []byte(updated), 0o644); err != nil {
					fatal(err)
				}
			}
		}
	}

	// Patch CasaOS-AppManagement route/v2/internal_web.go for compose-go/v2 + compose/v5
	iwPath := filepath.Join(root, "CasaOS-AppManagement", "route", "v2", "internal_web.go")
	iwRaw, err := os.ReadFile(iwPath)
	if err != nil {
		fatal(err)
	}
	iwTxt := string(iwRaw)
	iwTxt = strings.ReplaceAll(iwTxt, "\t\"github.com/compose-spec/compose-go/types\"\n", "")
	iwTxt = strings.ReplaceAll(iwTxt, "\"github.com/docker/compose/v2/pkg/api\"", "\"github.com/docker/compose/v5/pkg/api\"")
	startMarker := "\t\tvar mainApp *types.ServiceConfig\n"
	endMarker := "\t\t\tbreak\n\t\t}\n"
	sIdx := strings.Index(iwTxt, startMarker)
	if sIdx < 0 {
		fatal(fmt.Errorf("marker not found in %s", iwPath))
	}
	eIdx := strings.Index(iwTxt[sIdx:], endMarker)
	if eIdx < 0 {
		fatal(fmt.Errorf("end marker not found in %s", iwPath))
	}
	replacement := "\t\tfor _, svc := range composeApp.Services {\n" +
		"\t\t\tif svc.Name == *composeAppStoreInfo.Main {\n" +
		"\t\t\t\timg := svc.Image\n" +
		"\t\t\t\titem.Image = &img\n" +
		"\t\t\t}\n" +
		"\t\t\tbreak\n" +
		"\t\t}\n"
	iwTxt = iwTxt[:sIdx] + replacement + iwTxt[sIdx+eIdx+len(endMarker):]
	if err := os.WriteFile(iwPath, []byte(iwTxt), 0o644); err != nil {
		fatal(err)
	}

	// Patch CasaOS-AppManagement service/compose_app.go LoadComposeAppFromConfigFile
	caPath := filepath.Join(root, "CasaOS-AppManagement", "service", "compose_app.go")
	caRaw, err := os.ReadFile(caPath)
	if err != nil {
		fatal(err)
	}
	caTxt := string(caRaw)
	fnMarker := "func LoadComposeAppFromConfigFile("
	fStart := strings.Index(caTxt, fnMarker)
	if fStart < 0 {
		fatal(fmt.Errorf("LoadComposeAppFromConfigFile not found in %s", caPath))
	}
	fEndRel := strings.Index(caTxt[fStart:], "\n}\n")
	if fEndRel < 0 {
		fatal(fmt.Errorf("LoadComposeAppFromConfigFile end not found in %s", caPath))
	}
	caTxt = caTxt[:fStart] + newLoadComposeFn + "\n" + caTxt[fStart+fEndRel+3:]
	if err := os.WriteFile(caPath, []byte(caTxt), 0o644); err != nil {
		fatal(err)
	}

	// Update remaining compose-go v1 references in CasaOS-AppManagement so go mod tidy never pulls v1
	composeV2Updates := []struct {
		rel string
		old string
		new string
	}{
		{
			rel: filepath.Join("CasaOS-AppManagement", "api", "app_management", "openapi_v1.yaml"),
			old: "github.com/compose-spec/compose-go/types",
			new: "github.com/compose-spec/compose-go/v2/types",
		},
		{
			rel: filepath.Join("CasaOS-AppManagement", "cmd", "validator", "pkg", "validate.go"),
			old: "\"github.com/compose-spec/compose-go/loader\"",
			new: "\"github.com/compose-spec/compose-go/v2/loader\"",
		},
		{
			rel: filepath.Join("CasaOS-AppManagement", "route", "v2", "appstore_test.go"),
			old: "\"github.com/compose-spec/compose-go/types\"",
			new: "\"github.com/compose-spec/compose-go/v2/types\"",
		},
	}
	for _, u := range composeV2Updates {
		p := filepath.Join(root, u.rel)
		raw, err := os.ReadFile(p)
		if err != nil {
			fatal(err)
		}
		updated := strings.ReplaceAll(string(raw), u.old, u.new)
		if err := os.WriteFile(p, []byte(updated), 0o644); err != nil {
			fatal(err)
		}
	}
}

func fatal(err error) {
	fmt.Fprintf(os.Stderr, "patch-source error: %v\n", err)
	os.Exit(1)
}
