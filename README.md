# CasaOS for Debian 13 (trixie-slim)

[![Daily CI](https://github.com/dgcosenza/casaos-docker/actions/workflows/daily.yml/badge.svg)](https://github.com/dgcosenza/casaos-docker/actions/workflows/daily.yml)
[![OpenSSF Scorecard Workflow](https://github.com/dgcosenza/casaos-docker/actions/workflows/scorecard.yml/badge.svg)](https://github.com/dgcosenza/casaos-docker/actions/workflows/scorecard.yml)
[![Gitleaks Secret Scan](https://github.com/dgcosenza/casaos-docker/actions/workflows/gitleaks.yml/badge.svg)](https://github.com/dgcosenza/casaos-docker/actions/workflows/gitleaks.yml)
[![Public Content Check](https://github.com/dgcosenza/casaos-docker/actions/workflows/public-check.yml/badge.svg)](https://github.com/dgcosenza/casaos-docker/actions/workflows/public-check.yml)
[![Static Security](https://github.com/dgcosenza/casaos-docker/actions/workflows/static-security.yml/badge.svg)](https://github.com/dgcosenza/casaos-docker/actions/workflows/static-security.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/dgcosenza/casaos-docker/badge)](https://scorecard.dev/viewer/?uri=github.com/dgcosenza/casaos-docker)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/18828/badge)](https://www.bestpractices.dev/projects/18828)

[![Trivy + Grype CVEs](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fcasaos%2Fcves.json&logo=trivy&logoColor=white)](https://github.com/dgcosenza/casaos-docker/security/code-scanning)
[![Supply Chain: Cosign + SLSA L3 + SBOM](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fcasaos%2Fsupply-chain.json)](https://github.com/dgcosenza/casaos-docker/attestations)
[![Rootless Runtime](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fcasaos%2Frootless.json&logo=linux&logoColor=white)](https://github.com/dgcosenza/casaos-docker/blob/main/Dockerfile)
[![SBOM: SPDX + CycloneDX](https://img.shields.io/badge/SBOM-SPDX%20%2B%20CycloneDX-0A7BBB?logo=spdx&logoColor=white)](https://github.com/dgcosenza/casaos-docker/releases/latest)
[![Base OS](https://img.shields.io/badge/base-Debian%2013%20(trixie--slim)-A81D33?logo=debian&logoColor=white)](https://github.com/dgcosenza/casaos-docker/blob/main/Dockerfile)
[![Architectures](https://img.shields.io/badge/arch-amd64%20%7C%20arm64-007ec6?logo=linux&logoColor=white)](https://github.com/dgcosenza/casaos-docker#supported-architectures)
[![Healthcheck: CI Verified](https://img.shields.io/badge/healthcheck-CI%20verified-brightgreen?logo=docker&logoColor=white)](https://github.com/dgcosenza/casaos-docker#healthcheck)
[![Renovate Enabled](https://img.shields.io/badge/renovate-enabled-1A1F6C?logo=renovate&logoColor=white)](https://github.com/dgcosenza/casaos-docker/blob/main/renovate.json)
[![Dependabot Enabled](https://img.shields.io/badge/dependabot-enabled-025E8C?logo=dependabot&logoColor=white)](https://github.com/dgcosenza/casaos-docker/blob/main/.github/dependabot.yml)
[![Daily Rebuilds](https://img.shields.io/badge/rebuilds-daily-2088FF?logo=githubactions&logoColor=white)](https://github.com/dgcosenza/casaos-docker/actions/workflows/daily.yml)

[![Latest Release](https://img.shields.io/github/v/release/dgcosenza/casaos-docker?label=version&logo=github)](https://github.com/dgcosenza/casaos-docker/releases/latest)
[![Release Date](https://img.shields.io/github/release-date/dgcosenza/casaos-docker?label=released&logo=github)](https://github.com/dgcosenza/casaos-docker/releases/latest)
[![Last Commit](https://img.shields.io/github/last-commit/dgcosenza/casaos-docker?logo=github)](https://github.com/dgcosenza/casaos-docker/commits/main)
[![Docker Pulls](https://img.shields.io/docker/pulls/dgcosenza/casaos?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/casaos)
[![Docker Image Size](https://img.shields.io/docker/image-size/dgcosenza/casaos/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/casaos)
[![Registries: Docker Hub + GHCR + GitLab](https://img.shields.io/badge/registries-Docker%20Hub%20%2B%20GHCR%20%2B%20GitLab-2496ED?logo=docker&logoColor=white)](https://github.com/dgcosenza/casaos-docker/pkgs/container/casaos)
[![Packaging License: MIT](https://img.shields.io/badge/packaging-MIT-blue?logo=opensourceinitiative&logoColor=white)](https://github.com/dgcosenza/casaos-docker/blob/main/LICENSE)
[![Upstream License: Apache-2.0](https://img.shields.io/badge/upstream-Apache--2.0-green?logo=apache&logoColor=white)](https://github.com/IceWhaleTech/CasaOS/blob/main/LICENSE)
[![GitHub Issues](https://img.shields.io/github/issues/dgcosenza/casaos-docker?logo=github)](https://github.com/dgcosenza/casaos-docker/issues)
[![FNX Labs Catalog](https://img.shields.io/badge/catalog-FNX%20Labs-0b1020?logo=githubpages&logoColor=white)](https://dgcosenza.github.io/)
[![Retention Policy](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fcatalog%2Fretention.json)](https://dgcosenza.github.io/#retention-policy)

> **What it is for (Cloud, Docs & Files):** Personal cloud server dashboard that provides a clean browser UI for managing self-hosted apps, local files, storage, and basic system metrics.

A hardened, source-built, multi-arch, rootless **Debian 13 (`trixie-slim`)** container image of [CasaOS](https://github.com/IceWhaleTech/CasaOS), the open-source personal cloud dashboard and app management platform. All six official CasaOS Go services (`casaos-gateway`, `casaos-message-bus`, `casaos-user-service`, `casaos-local-storage`, `casaos-app-management`, and `casaos`) are compiled natively from pinned IceWhaleTech GitHub source on current Go with patched, vulnerability-free modules and paired with the official `CasaOS-UI` frontend and a systemd-free Go supervisor. Maintained by **Daniel G. Cosenza from FNX Labs**.

- **Docker Hub:** [`dgcosenza/casaos`](https://hub.docker.com/r/dgcosenza/casaos)
- **GitHub Container Registry (GHCR):** [`ghcr.io/dgcosenza/casaos`](https://github.com/dgcosenza/casaos-docker/pkgs/container/casaos) (identical signed multi-arch digest)
- **GitLab Container Registry:** [`registry.gitlab.com/dgcosenza/containers/casaos`](https://gitlab.com/dgcosenza/containers/container_registry) (identical signed digest)
- **Packaging Repository:** [`dgcosenza/casaos-docker`](https://github.com/dgcosenza/casaos-docker)
- **Upstream Application:** [`IceWhaleTech/CasaOS`](https://github.com/IceWhaleTech/CasaOS) (`Apache-2.0`)

---

## Overview

`dgcosenza/casaos` compiles the complete CasaOS microservice suite natively from official IceWhaleTech source repositories on `linux/amd64` and `linux/arm64`:

- **Complete 6-daemon suite without systemd:** A lightweight static Go supervisor (`/usr/local/bin/casaos-entrypoint`) initializes state directories, seeds default configurations, starts `casaos-gateway`, `casaos-message-bus`, `casaos-user-service`, `casaos-local-storage`, `casaos-app-management`, and `casaos` in exact dependency order, registers `CasaOS-UI` message-bus events, and forwards `SIGTERM`/`SIGINT` cleanly for zero-orphan shutdown.
- **Zero-CVE Go rebuilds:** Instead of bundling aging upstream prebuilt binaries, every service is compiled from source (`CGO_ENABLED=0`) on the latest Debian 13 Go toolchain with updated Go modules (including Echo v4.16+, rclone v1.76+, Moby v29, and Docker Compose v5).
- **Rootless & read-only rootfs ready:** Runs strictly as `USER 10001:10001` (`casaos`) bound to non-privileged port `8080`, verified with `--read-only`, `--cap-drop ALL`, `--security-opt no-new-privileges:true`, and writable mounts for `/etc/casaos`, `/var/lib/casaos`, `/var/run/casaos`, `/var/log/casaos`, and `/tmp`.
- **Flattened minimal runtime:** The Go toolchain and build sources are excluded from the final image; the runtime keeps only updated Debian 13 `ca-certificates`, `tzdata`, immutable `CasaOS-UI` assets under `/usr/share/casaos/www`, Apache-2.0 license notices, and the static binaries (`100%` Dive efficiency).
- **Hardened supply chain:** Zero fixable CVEs (Trivy + Grype on SPDX SBOM), Dive `>= 95%`, Cosign OIDC signatures, SPDX + CycloneDX SBOMs, and SLSA Build L3 provenance.

---

## Current Versions

<!-- versions:start -->
| Component | Resolved Version |
| --- | --- |
| CasaOS | `0.4.15` |
| CasaOS Commit | `ba285cb8bddb` |
| CasaOS-UI | `0.4.25` |
| Go | `1.27.5` |
| Base OS | `Debian 13.8 (trixie-slim)` |
| Architectures | `linux/amd64, linux/arm64` |
| Compressed size (per arch) | `amd64: 138.4 MB, arm64: 129.9 MB` |
| Last verified build (UTC) | `2027-01-01` |
| Published multi-arch digest | `dgcosenza/casaos@sha256:70a837dd2fd0fa19ba3d4e41677462dd2041705185436f5e852bfdd34b1d17db` |
| GHCR mirror | `ghcr.io/dgcosenza/casaos@sha256:70a837dd2fd0fa19ba3d4e41677462dd2041705185436f5e852bfdd34b1d17db` |
| GitLab mirror | `registry.gitlab.com/dgcosenza/containers/casaos@sha256:70a837dd2fd0fa19ba3d4e41677462dd2041705185436f5e852bfdd34b1d17db` |
| Supply chain | Cosign OIDC signed + SPDX & CycloneDX SBOM attestations + SLSA Build L3 provenance |
| Security gate (Trivy + Grype on SBOM) | **0 fixable findings of any severity** (18 upstream-unfixed) |

Currently tracked upstream-unfixed findings (no fix released): `CVE-2025-3445`, `CVE-2025-69720`, `CVE-2026-119373`, `CVE-2026-119374`, `CVE-2026-119379`, `CVE-2026-119586`, `CVE-2026-146838`, `CVE-2026-154739`, `CVE-2026-154740`, `CVE-2026-159452` (+8 more in CI artifacts).
<!-- versions:end -->

---

## Supported Tags & Tag Policy

Identical OCI digests are published to **Docker Hub** (`dgcosenza/casaos`), **GHCR** (`ghcr.io/dgcosenza/casaos`), and **GitLab Container Registry** (`registry.gitlab.com/dgcosenza/containers/casaos`), accompanied by an automated signed [GitHub Release](https://github.com/dgcosenza/casaos-docker/releases):

| Tag | Policy | Description |
| --- | --- | --- |
| `<version>-<YYYYMMDD>` (e.g. `0.4.15-20261227`) | **Immutable** | Date-stamped daily rebuild. |
| `sha-<short>` | **Immutable** | Packaging Git commit tag. |
| `<version>` (e.g. `0.4.15`) | Moving | Latest Debian 13 rebuild of that CasaOS release. |
| `latest` | Moving | Latest verified CasaOS build. |

**Retention policy:** Floating tags (`latest`) and GitHub Releases are kept indefinitely; current + 2 prior upstream versions are protected; daily `*-YYYYMMDD` snapshots are retained for **30 days** (min 14) and `sha-*` tags for **14 days** (min 7), pruned weekly on Sundays. See [`RETENTION.md`](https://github.com/dgcosenza/casaos-docker/blob/main/RETENTION.md) and the [FNX Labs Retention & Cleanup Policy](https://dgcosenza.github.io/#retention-policy).

**Production pinning:** Pin by immutable digest:

```yaml
image: dgcosenza/casaos:0.4.15@sha256:<digest>
# or via GitHub Container Registry (identical digest):
image: ghcr.io/dgcosenza/casaos:0.4.15@sha256:<digest>
# or via GitLab Container Registry (identical digest):
image: registry.gitlab.com/dgcosenza/containers/casaos:0.4.15@sha256:<digest>
```

---

## Supported Architectures

| Architecture | Status | Verification |
| --- | --- | --- |
| `linux/amd64` | **Published & natively tested** | Smoke-tested (UID/GID `10001`, full 6-daemon startup under `--read-only --cap-drop ALL`, `GET /` HTTP 200 CasaOS UI, `GET /v1/users/status` HTTP 200 JSON, `HEALTHCHECK`, and clean `SIGTERM` shutdown), Dive-gated, and scanned on x86_64 runners. |
| `linux/arm64` | **Published & natively tested** | Smoke-tested (UID/GID `10001`, full 6-daemon startup under `--read-only --cap-drop ALL`, `GET /` HTTP 200 CasaOS UI, `GET /v1/users/status` HTTP 200 JSON, `HEALTHCHECK`, and clean `SIGTERM` shutdown), Dive-gated, and scanned on ARM64 runners. |

---

## Quick Start

### Hardened Rootless Run (Read-Only Rootfs)

```bash
docker run -d \
  --name casaos \
  --read-only \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  -p 127.0.0.1:8080:8080 \
  -v casaos-etc:/etc/casaos \
  -v casaos-data:/var/lib/casaos \
  -v casaos-media:/DATA \
  --tmpfs /var/run/casaos:rw,noexec,nosuid,size=16m,uid=10001,gid=10001 \
  --tmpfs /var/log/casaos:rw,noexec,nosuid,size=32m,uid=10001,gid=10001 \
  --tmpfs /tmp:rw,noexec,nosuid,size=64m,uid=10001,gid=10001 \
  dgcosenza/casaos:latest
```

Then open `http://127.0.0.1:8080/` in your browser.

### Hardened Docker Compose

See [`docker-compose.yml`](https://github.com/dgcosenza/casaos-docker/blob/main/docker-compose.yml) for a full hardened setup:

```bash
docker compose up -d
```

---

## Configuration

### Paths, Ports & Environment

| Resource | Default | Purpose |
| --- | --- | --- |
| `8080/tcp` | Exposed HTTP port | CasaOS Gateway web UI and REST/WebSocket API |
| `/etc/casaos` | Owner `casaos:casaos` (`10001:10001`) | Service configuration files (auto-seeded from `/usr/share/casaos/defaults` on first boot) |
| `/var/lib/casaos` | `WORKDIR`, owner `10001:10001` | Persistent SQLite databases, user profiles, and app metadata |
| `/var/run/casaos` | Runtime tmpfs, owner `10001:10001` | Ephemeral service discovery URL files and message-bus database |
| `/var/log/casaos` | Log tmpfs/volume, owner `10001:10001` | Service logs |
| `/DATA` | Optional data volume, owner `10001:10001` | CasaOS default data and media storage directory |
| `CASAOS_PORT` | `8080` | Gateway listen port written to `gateway.ini` on first initialization |
| `TZ` | `Etc/UTC` | Container timezone |

---

## Healthcheck

```dockerfile
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD ["/usr/local/bin/casaos-entrypoint", "healthcheck"]
```

The built-in Go healthcheck probes both `GET http://127.0.0.1:${CASAOS_PORT}/` (CasaOS UI) and `GET http://127.0.0.1:${CASAOS_PORT}/v1/users/status` (UserService API via Gateway) and exits `0` only when both return HTTP `200`.

---

## Supply-Chain Verification

Every published digest across Docker Hub, GHCR, and GitLab Container Registry is keyless-signed with **Sigstore Cosign** (GitHub OIDC), attested with **SPDX** and **CycloneDX** SBOMs, and backed by **SLSA Build L3** provenance (`actions/attest-build-provenance`).

```bash
cosign verify \
  --certificate-identity-regexp="^https://github\.com/dgcosenza/casaos-docker/\.github/workflows/daily\.yml@refs/heads/main$" \
  --certificate-oidc-issuer="https://token.actions.githubusercontent.com" \
  ghcr.io/dgcosenza/casaos:latest

gh attestation verify oci://ghcr.io/dgcosenza/casaos:latest --owner dgcosenza
```

---

## Security

- **Preflight gates:** Every push and PR runs **Hadolint** (warning+), **ShellCheck**, **Zizmor**, **Gitleaks**, and **public-content/attribution/license** checks.
- **Zero fixable CVEs:** Every architecture must pass **Trivy** (`--ignore-unfixed`, all severities) and **Grype** on the Syft SPDX SBOM (`--only-fixed --fail-on negligible`) with **0 fixable findings**, plus a strict **Dive** efficiency gate (`>= 95%`, `<= 5%` wasted).
- **Cryptographic parity:** Pushed GHCR manifest `rootfs.diff_ids` are verified against the exact locally scanned image before signing and tag promotion.
- See [`SECURITY.md`](https://github.com/dgcosenza/casaos-docker/blob/main/SECURITY.md) for vulnerability reporting and [`docs/TROUBLESHOOTING.md`](https://github.com/dgcosenza/casaos-docker/blob/main/docs/TROUBLESHOOTING.md) for operational guidance.

---

## Build Locally

See [`docs/BUILD.md`](https://github.com/dgcosenza/casaos-docker/blob/main/docs/BUILD.md) for all build arguments and multi-stage details:

```bash
git clone https://github.com/dgcosenza/casaos-docker.git
cd casaos-docker

docker buildx build \
  --platform linux/amd64 \
  --load \
  --build-arg IMAGE_CREATED="$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  --build-arg IMAGE_REVISION="$(git rev-parse HEAD)" \
  -t dgcosenza/casaos:local \
  .

./tests/smoke.sh dgcosenza/casaos:local
```

---

## Support

See [`SUPPORT.md`](https://github.com/dgcosenza/casaos-docker/blob/main/SUPPORT.md) for community support channels and voluntary maintenance donations.

---

## License

- **Packaging, Dockerfile, supervisor entrypoint, scripts, and CI workflows:** [MIT License](https://github.com/dgcosenza/casaos-docker/blob/main/LICENSE) - copyright **Daniel G. Cosenza from FNX Labs**.
- **Upstream application:** CasaOS and official companion services (`Apache-2.0`) - see [`THIRD-PARTY-NOTICES.md`](https://github.com/dgcosenza/casaos-docker/blob/main/THIRD-PARTY-NOTICES.md) and [CasaOS upstream license](https://github.com/IceWhaleTech/CasaOS/blob/main/LICENSE).
