# Changelog

All notable changes to `dgcosenza/casaos` are documented in this file.

Maintained by **Daniel G. Cosenza from FNX Labs**.

## [0.4.15] - 2027-01-01

### Automated Daily Build
- Verified components: CasaOS `0.4.15`, CasaOS Commit `ba285cb8bddb`, CasaOS-UI `0.4.25`, Go `1.27.5`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: refreshed base OS, dependencies, and supply-chain attestations.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (18 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR + GitLab): `dgcosenza/casaos@sha256:70a837dd2fd0fa19ba3d4e41677462dd2041705185436f5e852bfdd34b1d17db` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).

## [0.4.15] - 2026-12-31

### Automated Daily Build
- Verified components: CasaOS `0.4.15`, CasaOS Commit `ba285cb8bddb`, CasaOS-UI `0.4.25`, Go `1.27.5`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: refreshed base OS, dependencies, and supply-chain attestations.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (18 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR + GitLab): `dgcosenza/casaos@sha256:a6cd24e42ab8db7fd96934aab29466d7fccc6a30a15b8ed685b689e5d57faae2` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).

## [0.4.15] - 2026-12-30

### Automated Daily Build
- Verified components: CasaOS `0.4.15`, CasaOS Commit `ba285cb8bddb`, CasaOS-UI `0.4.25`, Go `1.27.5`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: refreshed base OS, dependencies, and supply-chain attestations.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (18 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR + GitLab): `dgcosenza/casaos@sha256:db624c56d01e161ad267775ac9396e6fe09e84880f324a113d502c9cda656975` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).

## [0.4.15] - 2026-12-30

### Security
- Rebuild `casaos-app-management` with OpenTelemetry-Go OTLP metric exporters `1.48.0` (and `otlplog` `0.24.0`) so the image no longer ships fixable MEDIUM findings `CVE-2026-162186`, `CVE-2026-162188`, and `CVE-2026-162195`.

## [0.4.15] - 2026-12-29

### Automated Daily Build
- Verified components: CasaOS `0.4.15`, CasaOS Commit `ba285cb8bddb`, CasaOS-UI `0.4.25`, Go `1.27.5`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: refreshed base OS, dependencies, and supply-chain attestations.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (17 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR + GitLab): `dgcosenza/casaos@sha256:1af6260ece001fb2f401ff720fbfd1dd222512a9e0b09ab06663eaf46590a78d` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).

## [0.4.15] - 2026-12-28

### Automated Daily Build
- Verified components: CasaOS `0.4.15`, CasaOS Commit `ba285cb8bddb`, CasaOS-UI `0.4.25`, Go `1.27.5`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: refreshed base OS, dependencies, and supply-chain attestations.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (17 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR + GitLab): `dgcosenza/casaos@sha256:3019edb3b70e819ea4cd32b7646f77875004c0e410a21a8c07bddbbca40fe5a8` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).

## [0.4.15] - 2026-12-27

### Automated Daily Build
- Verified components: CasaOS `0.4.15`, CasaOS Commit `ba285cb8bddb`, CasaOS-UI `0.4.25`, Go `1.27.5`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: refreshed base OS, dependencies, and supply-chain attestations.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (17 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR + GitLab): `dgcosenza/casaos@sha256:3ac350c6fe3ffc35fea6d2c8ee7b9fe1542cf4cd96cf3ac51c0450557ff9528c` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).
## [0.4.15] - 2026-12-27

### Initial Release
- Initial hardened, rootless, multi-arch (`linux/amd64`, `linux/arm64`) Debian 13 (`trixie-slim`) packaging of CasaOS `0.4.15` with all six official Go companion services compiled from source and bundled with `CasaOS-UI` `0.4.25`.
