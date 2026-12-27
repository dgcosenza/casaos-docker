# Changelog

All notable changes to `dgcosenza/casaos` are documented in this file.

Maintained by **Daniel G. Cosenza from FNX Labs**.

## [0.4.15] - 2026-12-27

### Automated Daily Build
- Verified components: CasaOS `0.4.15`, CasaOS Commit `ba285cb8bddb`, CasaOS-UI `0.4.25`, Go `1.27.5`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: refreshed base OS, dependencies, and supply-chain attestations.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (17 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR + GitLab): `dgcosenza/casaos@sha256:dc66311600a7488736ff58b14a675149732fc4610288a5dceb5dab24c4c08df3` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).

## [0.4.15] - 2026-12-27

### Initial Release
- Initial hardened, rootless, multi-arch (`linux/amd64`, `linux/arm64`) Debian 13 (`trixie-slim`) packaging of CasaOS `0.4.15` with all six official Go companion services compiled from source and bundled with `CasaOS-UI` `0.4.25`.
