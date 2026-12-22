#!/system/bin/sh
export PATH=/data/data/com.termux/files/usr/bin:/data/adb/.mb/bin:/system/bin:/system/xbin:$PATH
export HOME=/data/adb/.mb/run
export PREFIX=/data/adb/.mb

mkdir -p /data/adb/.mb/run /data/adb/.mb/state
pkill -9 tailscaled 2>/dev/null || true
pkill -9 mb-bridged 2>/dev/null || pkill -9 agy-bridged 2>/dev/null || true

if [ -c /dev/net/tun ] && ! ip link show tailscale0 >/dev/null 2>&1; then
    nohup /data/adb/.mb/bin/tailscaled --state=/data/adb/.mb/state/tailscaled.state --socket=/data/adb/.mb/run/tailscaled.sock </dev/null >/data/adb/.mb/run/ts.log 2>&1 &
else
    nohup /data/adb/.mb/bin/tailscaled --tun=userspace-networking --state=/data/adb/.mb/state/tailscaled.state --socket=/data/adb/.mb/run/tailscaled.sock </dev/null >/data/adb/.mb/run/ts.log 2>&1 &
fi

TS_PID=$!
echo $TS_PID > /sys/fs/cgroup/cgroup.procs 2>/dev/null || true
echo -1000 > /proc/$TS_PID/oom_score_adj 2>/dev/null || true

sleep 3
nohup /data/adb/.mb/bin/mb-bridge restart </dev/null >/data/adb/.mb/run/bridge.log 2>&1 &
sleep 5

if [ -f /data/media/0/Download/00_MBCONNPROMPT.md ]; then
    chown media_rw:media_rw /data/media/0/Download/00_MBCONNPROMPT.md 2>/dev/null || true
    chmod 666 /data/media/0/Download/00_MBCONNPROMPT.md 2>/dev/null || true
    chcon u:object_r:media_rw_data_file:s0 /data/media/0/Download/00_MBCONNPROMPT.md 2>/dev/null || true
fi
