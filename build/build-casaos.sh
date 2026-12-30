#!/usr/bin/env bash
# Compiles all 6 CasaOS Go services + casaos-entrypoint cleanly from pinned
# official IceWhaleTech GitHub source with up-to-date zero-CVE Go modules.
# Maintained by Daniel G. Cosenza from FNX Labs.
set -euo pipefail

SRC_ROOT="${SRC_ROOT:-/src}"
OUT_DIR="${OUT_DIR:-/out}"
BUILD_DIR="${BUILD_DIR:-/build}"
ENTRYPOINT_DIR="${ENTRYPOINT_DIR:-/entrypoint}"
TARGETOS="${TARGETOS:-linux}"
TARGETARCH="${TARGETARCH:-amd64}"
BUILD_DATE="${IMAGE_CREATED:-$(date -u +%Y-%m-%dT%H:%M:%SZ)}"

mkdir -p "${SRC_ROOT}" "${OUT_DIR}/bin" "${OUT_DIR}/notices" "${OUT_DIR}/shell" "${OUT_DIR}/www"

clone_and_verify() {
  local repo="$1"
  local tag="$2"
  local expected_commit="$3"
  local dst="${SRC_ROOT}/${repo}"

  git clone --depth 1 --branch "${tag}" "https://github.com/IceWhaleTech/${repo}.git" "${dst}"
  if [ -n "${expected_commit}" ]; then
    local actual_commit
    actual_commit="$(git -C "${dst}" rev-parse HEAD)"
    if [ "${actual_commit}" != "${expected_commit}" ]; then
      echo "ERROR: ${repo} ${tag} commit mismatch: expected ${expected_commit}, got ${actual_commit}" >&2
      exit 1
    fi
  fi
}

echo "==> Cloning official IceWhaleTech repositories"
clone_and_verify CasaOS-Gateway "v${GATEWAY_VERSION#v}" "${GATEWAY_COMMIT:-}"
clone_and_verify CasaOS-MessageBus "v${MESSAGE_BUS_VERSION#v}" "${MESSAGE_BUS_COMMIT:-}"
clone_and_verify CasaOS-UserService "v${USER_SERVICE_VERSION#v}" "${USER_SERVICE_COMMIT:-}"
clone_and_verify CasaOS-LocalStorage "v${LOCAL_STORAGE_VERSION#v}" "${LOCAL_STORAGE_COMMIT:-}"
clone_and_verify CasaOS-AppManagement "v${APP_MANAGEMENT_VERSION#v}" "${APP_MANAGEMENT_COMMIT:-}"
clone_and_verify CasaOS "v${CASAOS_VERSION#v}" "${CASAOS_COMMIT:-}"

echo "==> Installing oapi-codegen v1.12.4 for OpenAPI bindings"
mkdir -p /tmp/tools
GOTOOLCHAIN=local GOBIN=/tmp/tools go install github.com/deepmap/oapi-codegen/cmd/oapi-codegen@v1.12.4
OAPI="/tmp/tools/oapi-codegen"

echo "==> Applying compatibility patches for Echo v4.16+, rclone v1.76+, and Moby v29 / Compose v5"
git -C "${SRC_ROOT}/CasaOS-LocalStorage" apply "${BUILD_DIR}/patches/local-storage-rclone.patch"
git -C "${SRC_ROOT}/CasaOS-AppManagement" apply "${BUILD_DIR}/patches/app-management-moby29.patch"
GOTOOLCHAIN=local go run "${BUILD_DIR}/patch-source.go" "${SRC_ROOT}"

echo "==> Generating OpenAPI codegen packages"
MB_YAML="${SRC_ROOT}/CasaOS-MessageBus/api/message_bus/openapi.yaml"
(
  cd "${SRC_ROOT}/CasaOS-MessageBus"
  mkdir -p codegen
  "${OAPI}" -generate types,server,spec -package codegen api/message_bus/openapi.yaml > codegen/message_bus_api.go
)
(
  cd "${SRC_ROOT}/CasaOS-UserService"
  mkdir -p codegen/user_service codegen/message_bus
  "${OAPI}" -generate types,server,spec -package codegen api/user-service/openapi.yaml > codegen/user_service/user_service_api.go
  "${OAPI}" -package message_bus "${MB_YAML}" > codegen/message_bus/api.go
)
(
  cd "${SRC_ROOT}/CasaOS-LocalStorage"
  mkdir -p codegen/message_bus
  "${OAPI}" -generate types,server,spec -package codegen api/local_storage/openapi.yaml > codegen/local_storage_api.go
  "${OAPI}" -generate types,client -package message_bus "${MB_YAML}" > codegen/message_bus/api.go
)
(
  cd "${SRC_ROOT}/CasaOS-AppManagement"
  mkdir -p codegen/message_bus
  "${OAPI}" -generate types,server,spec -package codegen api/app_management/openapi.yaml > codegen/app_management_api.go
  "${OAPI}" -generate types,client -package message_bus "${MB_YAML}" > codegen/message_bus/api.go
)
(
  cd "${SRC_ROOT}/CasaOS"
  mkdir -p codegen/message_bus
  "${OAPI}" -generate types,server,spec -package codegen api/casaos/openapi.yaml > codegen/casaos_api.go
  "${OAPI}" -generate types,client -package message_bus "${MB_YAML}" > codegen/message_bus/api.go
)

build_service() {
  local repo="$1"
  local bin="$2"
  shift 2
  local dir="${SRC_ROOT}/${repo}"
  local commit_sha
  commit_sha="$(git -C "${dir}" rev-parse --short=12 HEAD)"

  echo "==> Upgrading vulnerable Go modules and compiling ${bin} (${TARGETOS}/${TARGETARCH})"
  (
    cd "${dir}"
    GOTOOLCHAIN=local go get "$@"
    GOTOOLCHAIN=local go mod tidy
    GOTOOLCHAIN=local CGO_ENABLED=0 GOOS="${TARGETOS}" GOARCH="${TARGETARCH}" \
      go build -trimpath \
        -ldflags="-s -w -X main.commit=${commit_sha} -X main.date=${BUILD_DATE}" \
        -o "${OUT_DIR}/bin/${bin}" .
  )
}

build_service CasaOS-Gateway casaos-gateway \
  github.com/golang-jwt/jwt/v4@latest \
  github.com/labstack/echo/v4@latest \
  golang.org/x/crypto@latest \
  golang.org/x/net@latest \
  golang.org/x/sys@latest \
  golang.org/x/text@latest \
  google.golang.org/protobuf@latest

build_service CasaOS-MessageBus casaos-message-bus \
  github.com/getkin/kin-openapi@latest \
  github.com/gin-gonic/gin@latest \
  github.com/golang-jwt/jwt/v4@latest \
  github.com/gorilla/websocket@latest \
  github.com/gobwas/ws@latest \
  github.com/andybalholm/brotli@latest \
  github.com/klauspost/compress@latest \
  github.com/labstack/echo/v4@latest \
  github.com/ulikunitz/xz@latest \
  golang.org/x/crypto@latest \
  golang.org/x/net@latest \
  golang.org/x/sys@latest \
  golang.org/x/text@latest \
  google.golang.org/protobuf@latest

build_service CasaOS-UserService casaos-user-service \
  github.com/getkin/kin-openapi@latest \
  github.com/golang-jwt/jwt/v4@latest \
  github.com/labstack/echo/v4@latest \
  golang.org/x/crypto@latest \
  golang.org/x/net@latest \
  golang.org/x/sys@latest \
  golang.org/x/text@latest \
  google.golang.org/protobuf@latest

build_service CasaOS-LocalStorage casaos-local-storage \
  github.com/Azure/azure-sdk-for-go/sdk/azidentity@latest \
  github.com/Azure/go-ntlmssp@latest \
  github.com/getkin/kin-openapi@latest \
  github.com/gin-gonic/gin@latest \
  github.com/go-chi/chi/v5@latest \
  github.com/golang-jwt/jwt/v4@latest \
  github.com/andybalholm/brotli@latest \
  github.com/klauspost/compress@latest \
  github.com/labstack/echo/v4@latest \
  github.com/pkg/sftp@latest \
  github.com/rclone/rclone@latest \
  github.com/sirupsen/logrus@latest \
  github.com/ulikunitz/xz@latest \
  golang.org/x/crypto@latest \
  golang.org/x/net@latest \
  golang.org/x/oauth2@latest \
  golang.org/x/sys@latest \
  golang.org/x/text@latest \
  google.golang.org/grpc@latest \
  google.golang.org/protobuf@latest

echo "==> Upgrading vulnerable Go modules and compiling casaos-app-management (${TARGETOS}/${TARGETARCH})"
(
  cd "${SRC_ROOT}/CasaOS-AppManagement"
  APP_COMMIT="$(git rev-parse --short=12 HEAD)"
  cat > go.mod <<'GOMOD'
module github.com/IceWhaleTech/CasaOS-AppManagement

go 1.27
GOMOD
  rm -f go.sum
  GOTOOLCHAIN=local go get \
    github.com/IceWhaleTech/CasaOS-Common@v0.4.8-alpha19 \
    github.com/containerd/containerd/api@v1.12.0 \
    github.com/docker/compose/v5@v5.8.1 \
    github.com/compose-spec/compose-go/v2@v2.17.0 \
    github.com/moby/moby/api@v1.57.1 \
    github.com/moby/moby/client@v0.6.4 \
    github.com/distribution/reference@v0.6.0 \
    github.com/docker/cli@v29.10.2+incompatible \
    github.com/getkin/kin-openapi@latest \
    github.com/go-jose/go-jose/v4@latest \
    github.com/golang-jwt/jwt/v4@latest \
    github.com/gomarkdown/markdown@latest \
    github.com/gorilla/websocket@latest \
    github.com/andybalholm/brotli@latest \
    github.com/klauspost/compress@latest \
    github.com/labstack/echo/v4@latest \
    github.com/ulikunitz/xz@latest \
    github.com/hashicorp/go-getter@latest \
    go.opentelemetry.io/otel@latest \
    go.opentelemetry.io/otel/log@latest \
    go.opentelemetry.io/otel/metric@latest \
    go.opentelemetry.io/otel/sdk@latest \
    go.opentelemetry.io/otel/sdk/log@latest \
    go.opentelemetry.io/otel/sdk/metric@latest \
    go.opentelemetry.io/otel/trace@latest \
    go.opentelemetry.io/otel/exporters/otlp/otlplog/otlploggrpc@latest \
    go.opentelemetry.io/otel/exporters/otlp/otlplog/otlploghttp@latest \
    go.opentelemetry.io/otel/exporters/otlp/otlpmetric/otlpmetricgrpc@latest \
    go.opentelemetry.io/otel/exporters/otlp/otlpmetric/otlpmetrichttp@latest \
    go.opentelemetry.io/otel/exporters/otlp/otlptrace@latest \
    go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracegrpc@latest \
    go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracehttp@latest \
    go.opentelemetry.io/otel/exporters/stdout/stdoutlog@latest \
    go.opentelemetry.io/otel/exporters/stdout/stdoutmetric@latest \
    go.opentelemetry.io/otel/exporters/stdout/stdouttrace@latest \
    golang.org/x/crypto@latest \
    golang.org/x/mod@latest \
    golang.org/x/net@latest \
    golang.org/x/oauth2@latest \
    golang.org/x/sys@latest \
    golang.org/x/text@latest \
    google.golang.org/grpc@latest \
    google.golang.org/protobuf@latest
  GOTOOLCHAIN=local go mod tidy
  GOTOOLCHAIN=local CGO_ENABLED=0 GOOS="${TARGETOS}" GOARCH="${TARGETARCH}" \
    go build -trimpath \
      -ldflags="-s -w -X main.commit=${APP_COMMIT} -X main.date=${BUILD_DATE}" \
      -o "${OUT_DIR}/bin/casaos-app-management" .
)

build_service CasaOS casaos \
  github.com/getkin/kin-openapi@latest \
  github.com/golang-jwt/jwt/v4@latest \
  github.com/golang-jwt/jwt/v5@latest \
  github.com/gorilla/websocket@latest \
  github.com/andybalholm/brotli@latest \
  github.com/klauspost/compress@latest \
  github.com/labstack/echo/v4@latest \
  github.com/ulikunitz/xz@latest \
  golang.org/x/crypto@latest \
  golang.org/x/image@latest \
  golang.org/x/net@latest \
  golang.org/x/oauth2@latest \
  golang.org/x/sys@latest \
  golang.org/x/text@latest \
  google.golang.org/protobuf@latest

echo "==> Compiling casaos-entrypoint (${TARGETOS}/${TARGETARCH})"
(
  cd "${ENTRYPOINT_DIR}"
  GOTOOLCHAIN=local CGO_ENABLED=0 GOOS="${TARGETOS}" GOARCH="${TARGETARCH}" \
    go build -trimpath \
      -ldflags="-s -w -X main.version=${CASAOS_VERSION#v}" \
      -o "${OUT_DIR}/bin/casaos-entrypoint" .
)

echo "==> Fetching and verifying CasaOS-UI v${UI_VERSION#v}"
curl --retry 4 --retry-delay 5 --retry-all-errors --connect-timeout 15 --max-time 120 -fsSLo /tmp/casaos-ui.tar.gz \
  "https://github.com/IceWhaleTech/CasaOS-UI/releases/download/v${UI_VERSION#v}/linux-all-casaos-v${UI_VERSION#v}.tar.gz"
if [ -n "${UI_SHA256:-}" ]; then
  echo "${UI_SHA256}  /tmp/casaos-ui.tar.gz" | sha256sum -c -
fi
mkdir -p /tmp/casaos-ui
tar -xzf /tmp/casaos-ui.tar.gz -C /tmp/casaos-ui
cp -a /tmp/casaos-ui/build/sysroot/var/lib/casaos/www/. "${OUT_DIR}/www/"
if [ -f /tmp/casaos-ui/build/sysroot/var/lib/casaos/ui-message-bus.json ]; then
  install -m 0644 /tmp/casaos-ui/build/sysroot/var/lib/casaos/ui-message-bus.json "${OUT_DIR}/ui-message-bus.json"
fi
find "${OUT_DIR}/www" -type f \( -name '*.map' -o -name 'package.json' -o -name 'package-lock.json' \) -delete

echo "==> Staging shell helpers and Apache-2.0 license notices"
if [ -d "${SRC_ROOT}/CasaOS/build/sysroot/usr/share/casaos/shell" ]; then
  cp -a "${SRC_ROOT}/CasaOS/build/sysroot/usr/share/casaos/shell/." "${OUT_DIR}/shell/"
fi
if [ -d "${SRC_ROOT}/CasaOS-LocalStorage/build/sysroot/usr/share/casaos/shell" ]; then
  cp -a "${SRC_ROOT}/CasaOS-LocalStorage/build/sysroot/usr/share/casaos/shell/." "${OUT_DIR}/shell/"
fi
install -m 0644 "${SRC_ROOT}/CasaOS/LICENSE" "${OUT_DIR}/notices/LICENSE"
rm -rf /tmp/casaos-ui /tmp/casaos-ui.tar.gz /tmp/tools
