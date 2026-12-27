# Security policy

Maintainer: Daniel G. Cosenza from FNX Labs.

## Supported versions

Only the `latest` and newest `<version>` tags are supported. The image is rebuilt daily from `debian:trixie-slim` with a full `apt-get upgrade`, the latest stable Go toolchain on Debian 13, and the latest stable release of `IceWhaleTech/CasaOS` with up-to-date Go modules.

## Reporting a vulnerability

Open a private security advisory at
<https://github.com/dgcosenza/casaos-docker/security/advisories/new>. Please do not open a public issue for an undisclosed vulnerability.

## What this repository covers

This repository owns the packaging layer: the Dockerfile, supervisor entrypoint, compatibility patches, healthcheck, smoke tests, CI workflow, and published tags. Vulnerabilities in CasaOS itself should be reported upstream via <https://github.com/IceWhaleTech/CasaOS/security/advisories/new>.

## Scanning and gates

* **Trivy:** the build fails on any fixable vulnerability of **any severity** across OS packages, static UI assets, and Go binaries. Full reports are attached as 90-day artifacts and SARIF results are uploaded to GitHub code scanning.
* **Grype:** runs as a blocking gate (`--only-fixed --fail-on negligible`, all severities) against the Syft SPDX SBOM, with reports archived for 90 days.
* **SBOM & Provenance:** SPDX and CycloneDX SBOMs are generated with Syft, attested with keyless Cosign OIDC, and backed by SLSA Build Level 3 provenance.
* **Least-privilege runtime:** runs as `casaos` (`10001:10001`) on non-privileged port `8080/tcp`, verified with `--read-only`, `--cap-drop ALL`, and `--security-opt no-new-privileges:true`, with the Go compiler and source trees excluded from the final image.

## Hardening recommendations

* Pin CI/CD and production references by `@sha256:<digest>`.
* Run with `--read-only`, `--cap-drop ALL`, and `--security-opt no-new-privileges:true`, mounting writable volumes or tmpfs only for `/etc/casaos`, `/var/lib/casaos`, `/var/run/casaos`, `/var/log/casaos`, `/tmp`, and `/DATA`.
* Bind port `8080` to `127.0.0.1` behind a TLS-terminating reverse proxy rather than exposing plain HTTP directly on public interfaces.
* Complete initial user account registration promptly after first startup.
