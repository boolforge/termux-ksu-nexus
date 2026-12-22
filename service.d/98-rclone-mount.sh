#!/system/bin/sh
PATH=/data/adb/.mb/bin:/data/data/com.termux/files/usr/bin:/system/bin:/system/xbin
export PATH HOME=/data/adb/.mb/run PREFIX=/data/adb/.mb
CONF=/data/adb/.mb/state/rclone.conf
MOUNT=/mnt/runtime/write/emulated/0/CloudPool
PID=/data/adb/.mb/run/rclone-mount.pid
LOG=/data/adb/.mb/run/rclone-mount.log
[ -x /data/adb/.mb/bin/rclone ] || exit 0
[ -s "$CONF" ] || exit 0
/data/adb/.mb/bin/rclone listremotes --config "$CONF" 2>/dev/null | grep -q '^gpool:$' || { echo "$(date): gpool remote not configured; mount deferred" >>"$LOG"; exit 0; }
mkdir -p "$MOUNT" /sdcard/CloudPool /data/adb/.mb/run/rclone-cache
if grep -q " $MOUNT " /proc/mounts; then exit 0; fi
LD_LIBRARY_PATH=/data/data/com.termux/files/usr/lib:/system/lib64:/system/lib
export LD_LIBRARY_PATH
su -mm -c "PATH=/data/adb/.mb/bin:/system/bin:/system/xbin LD_LIBRARY_PATH=$LD_LIBRARY_PATH /data/adb/.mb/bin/rclone mount gpool: $MOUNT --config $CONF --allow-other --vfs-cache-mode full --cache-dir /data/adb/.mb/run/rclone-cache --dir-cache-time 30m --poll-interval 1m --log-file $LOG --log-level INFO --daemon --daemon-timeout 30s"
if grep -q " $MOUNT " /proc/mounts; then echo "$(date): gpool mounted at $MOUNT" >>"$LOG"; fi
