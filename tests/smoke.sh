#!/usr/bin/env bash
# Smoke test for dgcosenza/casaos.
# Verifies rootless + read-only + cap_drop ALL execution (uid/gid 10001):
#   1. Non-root UID/GID 10001, WORKDIR /var/lib/casaos, binary version flags,
#      and bundled Apache-2.0 license + third-party notices under
#      /usr/share/doc/casaos-notices/.
#   2. Full 6-daemon CasaOS startup under --read-only --cap-drop ALL
#      --security-opt no-new-privileges:true with writable tmpfs mounts for
#      /etc/casaos, /var/lib/casaos, /var/run/casaos, /var/log/casaos, /tmp.
#   3. Live HTTP 200 verification of CasaOS UI (GET /) and UserService API
#      (GET /v1/users/status returning JSON), plus runtime URL files for
#      gateway, message-bus, user-service, app-management, and casaos.
#   4. Built-in Docker HEALTHCHECK reaching healthy state and clean SIGTERM
#      shutdown.
set -euo pipefail

IMAGE="${1:-${IMAGE:-dgcosenza/casaos:latest}}"
EXPECTED_VERSION="${EXPECTED_VERSION:-}"
NAME="${NAME:-casaos-smoke}"
HOST_PORT="${HOST_PORT:-18080}"

cleanup() {
  docker rm -f "$NAME" >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "== 1. Verify rootless UID/GID 10001, WORKDIR, versions, and bundled notices"
docker run --rm \
  --network none \
  --read-only \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  -e EXPECTED_VERSION="$EXPECTED_VERSION" \
  --entrypoint bash \
  "$IMAGE" -euxc '
    test "$(id -u)" = "10001"
    test "$(id -g)" = "10001"
    test "$(pwd)" = "/var/lib/casaos"

    ENTRY_VER="$(casaos-entrypoint version)"
    echo "$ENTRY_VER"
    CASA_VER="$(casaos -v)"
    echo "$CASA_VER"
    if [ -n "${EXPECTED_VERSION}" ]; then
      printf "%s\n" "$ENTRY_VER" | grep -qF "v${EXPECTED_VERSION#v}"
      printf "%s\n" "$CASA_VER" | grep -qF "v${EXPECTED_VERSION#v}"
    else
      printf "%s\n" "$CASA_VER" | grep -qE "v[0-9]+\.[0-9]+\.[0-9]+"
    fi

    casaos-gateway -v
    casaos-message-bus -v
    casaos-user-service -v
    casaos-local-storage -v
    casaos-app-management -v

    test -r /usr/share/casaos/www/index.html
    test -r /usr/share/doc/casaos-notices/LICENSE
    grep -qF "Apache License" /usr/share/doc/casaos-notices/LICENSE
    test -r /usr/share/doc/casaos-notices/THIRD-PARTY-NOTICES.md
    grep -qF "Daniel G. Cosenza from FNX Labs" /usr/share/doc/casaos-notices/THIRD-PARTY-NOTICES.md
  '

echo "== 2. Verify configured image HEALTHCHECK"
HC_TEST="$(docker image inspect --format='{{json .Config.Healthcheck.Test}}' "$IMAGE")"
echo "Configured HEALTHCHECK: ${HC_TEST}"
grep -qF '"/usr/local/bin/casaos-entrypoint","healthcheck"' <<< "$HC_TEST"

echo "== 3. Start CasaOS container under --read-only --cap-drop ALL --security-opt no-new-privileges:true"
docker run -d --name "$NAME" \
  --read-only \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  --tmpfs /etc/casaos:rw,noexec,nosuid,size=16m,uid=10001,gid=10001 \
  --tmpfs /var/lib/casaos:rw,noexec,nosuid,size=64m,uid=10001,gid=10001 \
  --tmpfs /var/run/casaos:rw,noexec,nosuid,size=16m,uid=10001,gid=10001 \
  --tmpfs /var/log/casaos:rw,noexec,nosuid,size=32m,uid=10001,gid=10001 \
  --tmpfs /tmp:rw,noexec,nosuid,size=64m,uid=10001,gid=10001 \
  -p "127.0.0.1:${HOST_PORT}:8080" \
  --health-interval=3s \
  --health-start-period=5s \
  --health-timeout=5s \
  --health-retries=10 \
  "$IMAGE" >/dev/null

echo "== 4. Wait for built-in HEALTHCHECK to reach healthy"
for _ in $(seq 1 30); do
  running="$(docker inspect -f '{{.State.Running}}' "$NAME")"
  if [ "$running" != "true" ]; then
    echo "ERROR: Container exited prematurely. Logs:" >&2
    docker logs "$NAME" >&2 || true
    exit 1
  fi
  status="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$NAME")"
  [ "$status" = "healthy" ] && break
  [ "$status" = "unhealthy" ] && { docker inspect -f '{{json .State.Health}}' "$NAME" >&2 || true; docker logs "$NAME" >&2 || true; exit 1; }
  sleep 2
done
if [ "$(docker inspect -f '{{.State.Health.Status}}' "$NAME")" != "healthy" ]; then
  echo "ERROR: Container did not become healthy in time. Logs:" >&2
  docker logs "$NAME" >&2 || true
  exit 1
fi

echo "== 5. Verify live CasaOS UI (GET /) and UserService API (GET /v1/users/status)"
UI_CODE="$(curl -sS -o /tmp/casaos-ui-index.html -w '%{http_code}' "http://127.0.0.1:${HOST_PORT}/")"
echo "GET / -> HTTP ${UI_CODE}"
test "$UI_CODE" = "200"
grep -qiE "casaos|<html|<!doctype html" /tmp/casaos-ui-index.html

USERS_CODE="$(curl -sS -o /tmp/casaos-users-status.json -w '%{http_code}' "http://127.0.0.1:${HOST_PORT}/v1/users/status")"
echo "GET /v1/users/status -> HTTP ${USERS_CODE}"
cat /tmp/casaos-users-status.json
echo ""
test "$USERS_CODE" = "200"
grep -qF '"success":200' /tmp/casaos-users-status.json

rm -f /tmp/casaos-ui-index.html /tmp/casaos-users-status.json

echo "== 6. Verify UID/GID 10001 and runtime URL files inside running container"
docker exec "$NAME" bash -euxc '
  test "$(id -u)" = "10001"
  test "$(id -g)" = "10001"
  test -s /var/run/casaos/management.url
  test -s /var/run/casaos/static.url
  test -s /var/run/casaos/message-bus.url
  test -s /var/run/casaos/user-service.url
  test -s /var/run/casaos/casaos.url
'

echo "== 7. Verify clean SIGTERM shutdown"
docker stop -t 10 "$NAME" >/dev/null
EXIT_CODE="$(docker inspect -f '{{.State.ExitCode}}' "$NAME")"
echo "Container exit code after SIGTERM: ${EXIT_CODE}"
test "$EXIT_CODE" = "0"

echo "Smoke test passed."
