# Troubleshooting

Maintained by **Daniel G. Cosenza from FNX Labs**. Back to the [README](https://github.com/dgcosenza/casaos-docker#readme).

- **Permission denied on mounted `/etc/casaos`, `/var/lib/casaos`, or `/DATA`:** The container runs strictly rootless as UID/GID `10001:10001` (`casaos`). Ensure bind-mounted host directories are owned by `10001:10001`, or use Docker named volumes and tmpfs mounts with `uid=10001,gid=10001`.
- **Empty `/var/lib/casaos/www` after mounting a fresh volume on `/var/lib/casaos`:** Immutable `CasaOS-UI` assets live in `/usr/share/casaos/www`. On startup, `casaos-entrypoint` passes `-w /usr/share/casaos/www` to `casaos-gateway` and recreates the `/var/lib/casaos/www` symlink automatically.
- **Changing the HTTP port:** Set `CASAOS_PORT` (for example `CASAOS_PORT=9080`) before first initialization, or edit `port=` inside `/etc/casaos/gateway.ini` and restart the container. Always choose a non-privileged port (`>= 1024`) when running rootless with `cap_drop: [ALL]`.
- **App management / Docker Engine access:** `casaos-app-management` starts cleanly without a Docker socket so the dashboard and API remain healthy in isolated environments. Managing host containers from CasaOS requires explicitly connecting to a Docker Engine API endpoint (for example via `DOCKER_HOST` pointing to a filtered socket proxy rather than mounting `/var/run/docker.sock` directly).
- **Local storage disk warnings inside containers:** `casaos-local-storage` gracefully logs missing host block devices, udev sockets, or `/DATA` mounts when running with `--read-only` and `--cap-drop ALL`. Mount a writable volume on `/DATA` to enable persistent media and document folders.
- **Healthcheck stays `starting` briefly on cold boot:** All six microservices start sequentially in dependency order (`gateway`, `message-bus`, `user-service`, `local-storage`, `app-management`, `casaos`). Allow up to 20 seconds for cold startup and SQLite initialization.
