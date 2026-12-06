#!/system/bin/sh
MODDIR=${0%/*}
LOGDIR=/data/adb/hyperhide
mkdir -p "$LOGDIR"
chmod 0700 "$LOGDIR" 2>/dev/null
LOG="$LOGDIR/hyperhide.log"
echo "[$(date '+%F %T')] service: started v0.2.0" >> "$LOG"

until [ "$(getprop sys.boot_completed)" = "1" ]; do
  sleep 2
done

if /system/bin/sh "$MODDIR/scripts/audit.sh" "$LOGDIR/latest-report.txt" >> "$LOG" 2>&1; then
  echo "[$(date '+%F %T')] service: base audit complete" >> "$LOG"
else
  rc=$?
  echo "[$(date '+%F %T')] service: base audit failed (exit=$rc)" >> "$LOG"
fi

if /system/bin/sh "$MODDIR/scripts/hyperos_interfaces.sh" "$LOGDIR/hyperos-interface-report.txt" >> "$LOG" 2>&1; then
  echo "[$(date '+%F %T')] service: HyperOS interface audit complete" >> "$LOG"
else
  rc=$?
  echo "[$(date '+%F %T')] service: HyperOS interface audit failed (exit=$rc)" >> "$LOG"
fi
