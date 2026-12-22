# Termux KSU Nexus

KernelSU boot hooks for the mb-bridge Android setup.

## Install

Copy `service.d/*.sh` to `/data/adb/ksu/service.d/` and set mode `0755`.
The scripts use `/data/adb/.mb` for root-owned runtime state and Termux's
`/data/data/com.termux/files/usr/bin` for package-managed tools.

- `96-responses-proxy.sh`: loopback-only Responses API forward proxy on `127.0.0.1:8317`.
- `97-sys-opt.sh`: conservative TCP keepalive, accept queue, and writeback tuning.
- `98-rclone-mount.sh`: mounts `gpool:` into `/mnt/runtime/write/emulated/0/CloudPool` when configured.
- `99-mb-bridge.sh`: launches the root bridge and Tailscale service.

The rclone mount intentionally defers when `gpool:` is absent.
