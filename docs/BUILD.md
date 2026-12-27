# Building from source

Maintained by **Daniel G. Cosenza from FNX Labs**. Back to the [README](https://github.com/dgcosenza/casaos-docker#readme).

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

| Build Arg | Default | Purpose |
| --- | --- | --- |
| `GO_BASE` | `golang:1.27.5-trixie@sha256:<digest>` (pinned in `Dockerfile`) | Official Go builder base on Debian 13. |
| `DEBIAN_BASE` | `debian:trixie-slim@sha256:<digest>` (pinned in `Dockerfile`) | Official Debian 13 slim runtime base. |
| `CASAOS_VERSION` | `0.4.15` | Upstream `IceWhaleTech/CasaOS` release version (tag `v${CASAOS_VERSION}`). |
| `CASAOS_COMMIT` | `ba285cb8bddb85fbd93060b3a8b944f35dd7a7ad` | Pinned upstream commit SHA verified after shallow tag clone. |
| `GATEWAY_VERSION` | `0.4.9-alpha4` | Upstream `IceWhaleTech/CasaOS-Gateway` release version. |
| `MESSAGE_BUS_VERSION` | `0.4.4-3-alpha2` | Upstream `IceWhaleTech/CasaOS-MessageBus` release version. |
| `USER_SERVICE_VERSION` | `0.4.8` | Upstream `IceWhaleTech/CasaOS-UserService` release version. |
| `LOCAL_STORAGE_VERSION` | `0.4.4` | Upstream `IceWhaleTech/CasaOS-LocalStorage` release version. |
| `APP_MANAGEMENT_VERSION` | `0.4.10-alpha2` | Upstream `IceWhaleTech/CasaOS-AppManagement` release version. |
| `UI_VERSION` | `0.4.25` | Upstream `IceWhaleTech/CasaOS-UI` static frontend release version. |
| `UI_SHA256` | Verified SHA-256 digest in `Dockerfile` | SHA-256 integrity checksum for the `CasaOS-UI` release archive. |
| `IMAGE_CREATED` | `""` | RFC 3339 UTC build timestamp. |
| `IMAGE_REVISION` | `""` | Packaging repository Git SHA. |
| `IMAGE_SOURCE` | `https://github.com/dgcosenza/casaos-docker` | Source URL for OCI labels. |

**Multi-stage build:** (1) `builder` clones all six official `IceWhaleTech` Go repositories at their pinned tags and commits, applies minimal compatibility updates for modern Echo v4.16+, rclone v1.76+, Moby v29, and Docker Compose v5, generates OpenAPI bindings, upgrades all vulnerable Go modules, compiles all six CasaOS services and `casaos-entrypoint` statically (`CGO_ENABLED=0`, `-trimpath`, `-ldflags="-s -w"`), and fetches plus SHA-256-verifies `CasaOS-UI` (stripping source maps); (2) `os-base` upgrades Debian 13 (`apt-get upgrade`), installs `ca-certificates` and `tzdata`, strips apt lists and man/info pages, creates rootless user `casaos` (`10001:10001`), installs binaries, UI assets, default configs, shell helpers, and Apache-2.0 license notices, and runs version checks on all binaries; (3) final `FROM scratch` stage flattens the rootfs for 100% Dive efficiency (`0 B` waste) and runs as `USER 10001:10001`.
