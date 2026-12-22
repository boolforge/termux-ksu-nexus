#!/system/bin/sh
# Conservative boot-time networking and writeback tuning; unsupported keys are skipped.
for spec in \
  net.core.somaxconn=1024 \
  net.ipv4.tcp_keepalive_time=600 \
  net.ipv4.tcp_keepalive_intvl=60 \
  net.ipv4.tcp_keepalive_probes=5 \
  vm.dirty_background_ratio=5 \
  vm.dirty_ratio=20 \
  vm.vfs_cache_pressure=50; do
  key=${spec%%=*}; value=${spec#*=}
  sysctl -w "$key=$value" >/dev/null 2>&1 || true
done
