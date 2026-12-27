# syntax=docker/dockerfile:1.7

ARG GO_BASE=golang:1.27.5-trixie@sha256:9e90ede802d84ae4c908cea5ebd9751386bd5c925d94e51c45b38844341e4e50
ARG DEBIAN_BASE=debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979

ARG CASAOS_VERSION=0.4.15
ARG CASAOS_COMMIT=ba285cb8bddb85fbd93060b3a8b944f35dd7a7ad
ARG GATEWAY_VERSION=0.4.9-alpha4
ARG GATEWAY_COMMIT=eeb28d78941cf2746e611c02b148e347c47501da
ARG MESSAGE_BUS_VERSION=0.4.4-3-alpha2
ARG MESSAGE_BUS_COMMIT=4422fd4b7fd18edba252f74315bc84d3b73b7b71
ARG USER_SERVICE_VERSION=0.4.8
ARG USER_SERVICE_COMMIT=5cf4ed5424be4c62b97d67b51f6338c47285f47b
ARG LOCAL_STORAGE_VERSION=0.4.4
ARG LOCAL_STORAGE_COMMIT=c78fcce41c1cbb1ec37fa14d71d39521ba3db3ca
ARG APP_MANAGEMENT_VERSION=0.4.10-alpha2
ARG APP_MANAGEMENT_COMMIT=cc80b3313113d946f7216ff4b95c3c4b83381149
ARG UI_VERSION=0.4.25
ARG UI_SHA256=390d399ba89aeba9ce2747ea58348acb0c86740fb55a6e617eb42a1d3f715bf5

ARG IMAGE_CREATED=""
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/casaos-docker"

# ---- Stage 1: compile all 6 CasaOS Go services + supervisor + UI assets ----
FROM ${GO_BASE} AS builder

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG CASAOS_VERSION
ARG CASAOS_COMMIT=""
ARG GATEWAY_VERSION
ARG GATEWAY_COMMIT=""
ARG MESSAGE_BUS_VERSION
ARG MESSAGE_BUS_COMMIT=""
ARG USER_SERVICE_VERSION
ARG USER_SERVICE_COMMIT=""
ARG LOCAL_STORAGE_VERSION
ARG LOCAL_STORAGE_COMMIT=""
ARG APP_MANAGEMENT_VERSION
ARG APP_MANAGEMENT_COMMIT=""
ARG UI_VERSION
ARG UI_SHA256=""
ARG IMAGE_CREATED=""
ARG TARGETOS=linux
ARG TARGETARCH

COPY build/ /build/
COPY entrypoint/ /entrypoint/

RUN chmod +x /build/build-casaos.sh && /build/build-casaos.sh

# ---- Stage 2: hardened, rootless Debian 13 runtime -------------------------
FROM ${DEBIAN_BASE} AS os-base

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get -y --no-install-recommends upgrade; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        tzdata; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /usr/share/man/* /usr/share/info/*; \
    groupadd --gid 10001 casaos; \
    useradd --uid 10001 --gid 10001 --home-dir /var/lib/casaos --no-create-home --shell /usr/sbin/nologin casaos; \
    install -d -o 10001 -g 10001 -m 0755 \
        /etc/casaos \
        /etc/casaos/start.d \
        /var/lib/casaos \
        /var/lib/casaos/db \
        /var/lib/casaos/conf \
        /var/lib/casaos/apps \
        /var/lib/casaos/appstore \
        /var/run/casaos \
        /var/log/casaos \
        /DATA; \
    install -d -m 0755 \
        /usr/share/casaos/defaults \
        /usr/share/casaos/shell \
        /usr/share/casaos/www \
        /usr/share/doc/casaos-notices

COPY --from=builder /out/bin/ /usr/local/bin/
COPY --from=builder /out/www/ /usr/share/casaos/www/
COPY --from=builder /out/ui-message-bus.json /usr/share/casaos/ui-message-bus.json
COPY --from=builder /out/shell/ /usr/share/casaos/shell/
COPY --from=builder /out/notices/LICENSE /usr/share/doc/casaos-notices/LICENSE
COPY THIRD-PARTY-NOTICES.md /usr/share/doc/casaos-notices/THIRD-PARTY-NOTICES.md
COPY config/ /usr/share/casaos/defaults/

RUN set -eux; \
    chmod 0755 /usr/local/bin/casaos* /usr/share/casaos/shell/*.sh 2>/dev/null || chmod 0755 /usr/local/bin/casaos*; \
    cp -a /usr/share/casaos/defaults/. /etc/casaos/; \
    chown -R 10001:10001 /etc/casaos /var/lib/casaos /var/run/casaos /var/log/casaos /DATA; \
    ln -sfn /usr/share/casaos/www /var/lib/casaos/www; \
    ln -sfn /usr/share/casaos/ui-message-bus.json /var/lib/casaos/ui-message-bus.json; \
    /usr/local/bin/casaos-entrypoint version; \
    /usr/local/bin/casaos -v; \
    /usr/local/bin/casaos-gateway -v; \
    /usr/local/bin/casaos-message-bus -v; \
    /usr/local/bin/casaos-user-service -v; \
    /usr/local/bin/casaos-local-storage -v; \
    /usr/local/bin/casaos-app-management -v

# ---- Stage 3: flattened runtime image (zero Dive waste) --------------------
FROM scratch

ARG CASAOS_VERSION
ARG CASAOS_COMMIT=""
ARG UI_VERSION
ARG IMAGE_CREATED
ARG IMAGE_REVISION
ARG IMAGE_SOURCE

# hadolint ignore=DL3067
COPY --from=os-base / /

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    TZ=Etc/UTC \
    CASAOS_PORT=8080 \
    CASAOS_CONFIG_PATH=/etc/casaos

WORKDIR /var/lib/casaos
EXPOSE 8080/tcp

USER 10001:10001

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD ["/usr/local/bin/casaos-entrypoint", "healthcheck"]

ENTRYPOINT ["/usr/local/bin/casaos-entrypoint"]

LABEL org.opencontainers.image.title="CasaOS (Debian 13)" \
      org.opencontainers.image.description="Hardened, rootless multi-arch CasaOS personal cloud suite compiled from official IceWhaleTech Go source on Debian 13 (trixie-slim), maintained by Daniel G. Cosenza from FNX Labs." \
      org.opencontainers.image.url="https://hub.docker.com/r/dgcosenza/casaos" \
      org.opencontainers.image.source="${IMAGE_SOURCE}" \
      org.opencontainers.image.documentation="${IMAGE_SOURCE}#readme" \
      org.opencontainers.image.version="${CASAOS_VERSION}" \
      org.opencontainers.image.revision="${IMAGE_REVISION}" \
      org.opencontainers.image.created="${IMAGE_CREATED}" \
      org.opencontainers.image.licenses="MIT AND Apache-2.0" \
      org.opencontainers.image.vendor="Daniel G. Cosenza from FNX Labs" \
      org.opencontainers.image.authors="Daniel G. Cosenza from FNX Labs" \
      org.opencontainers.image.base.name="debian:trixie-slim" \
      io.github.dgcosenza.casaos.upstream_version="${CASAOS_VERSION}" \
      io.github.dgcosenza.casaos.upstream_commit="${CASAOS_COMMIT}" \
      io.github.dgcosenza.casaos.ui_version="${UI_VERSION}"
