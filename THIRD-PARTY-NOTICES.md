# Third-Party Notices

This repository's packaging, supervisor entrypoint, build scripts, and CI workflows are licensed under the **MIT License** by **Daniel G. Cosenza from FNX Labs** (see [`LICENSE`](LICENSE)).

The built OCI container image bundles and distributes the following open-source software under their respective licenses:

## Upstream Application Suite

- **CasaOS** (`IceWhaleTech/CasaOS`)
  - Repository: https://github.com/IceWhaleTech/CasaOS
  - License: `Apache-2.0` (https://github.com/IceWhaleTech/CasaOS/blob/main/LICENSE)
  - In-image copies: `/usr/share/doc/casaos-notices/LICENSE` and `/usr/share/doc/casaos-notices/THIRD-PARTY-NOTICES.md`
- **CasaOS-Gateway** (`IceWhaleTech/CasaOS-Gateway`) - `Apache-2.0`
- **CasaOS-MessageBus** (`IceWhaleTech/CasaOS-MessageBus`) - `Apache-2.0`
- **CasaOS-UserService** (`IceWhaleTech/CasaOS-UserService`) - `Apache-2.0`
- **CasaOS-LocalStorage** (`IceWhaleTech/CasaOS-LocalStorage`) - `Apache-2.0`
- **CasaOS-AppManagement** (`IceWhaleTech/CasaOS-AppManagement`) - `Apache-2.0`
- **CasaOS-UI** (`IceWhaleTech/CasaOS-UI`) - `Apache-2.0`

## Base Operating System & Runtime Dependencies

- **Debian 13 (`trixie-slim`)** base packages (`ca-certificates`, `tzdata`, and core system runtime) and statically linked Go modules (`github.com/labstack/echo/v4`, `github.com/gin-gonic/gin`, `github.com/glebarez/sqlite`, `modernc.org/sqlite`, `github.com/rclone/rclone`, `github.com/docker/compose/v5`, `github.com/moby/moby/client`, `go.uber.org/fx`, `go.uber.org/zap`, and transitive dependencies): Various open-source licenses (Apache-2.0, MIT, BSD-3-Clause, ISC, GPL, LGPL). Complete package inventory and license metadata are included in the published SPDX and CycloneDX SBOMs attached to every GitHub Release and OCI registry attestation.
