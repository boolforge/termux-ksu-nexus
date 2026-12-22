#!/system/bin/sh
PATH=/data/adb/.mb/bin:/data/data/com.termux/files/usr/bin:/system/bin:/system/xbin
export PATH
PID=/data/adb/.mb/run/responses-proxy.pid
LOG=/data/adb/.mb/run/responses-proxy.log
NODE=/data/adb/.mb/bin/node
APP=/data/adb/.mb/bin/mb-responses-proxy.mjs
if [ ! -x "$NODE" ] || [ ! -f "$APP" ]; then exit 0; fi
if [ -f "$PID" ] && kill -0 "$(cat "$PID")" 2>/dev/null; then
  if curl -fsS --max-time 2 http://127.0.0.1:8317/health >/dev/null 2>&1; then exit 0; fi
  kill "$(cat "$PID")" 2>/dev/null || true
fi
nohup "$NODE" "$APP" </dev/null >>"$LOG" 2>&1 &
echo $! >"$PID"
