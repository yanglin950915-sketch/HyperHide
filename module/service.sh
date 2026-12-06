#!/system/bin/sh
MODDIR=${0%/*}
LOGDIR=/data/adb/hyperhide
mkdir -p "$LOGDIR" || exit 1
chmod 0700 "$LOGDIR" 2>/dev/null
LOG="$LOGDIR/hyperhide.log"
if [ -f "$LOG" ]; then
  SIZE="$(wc -c < "$LOG" 2>/dev/null)"
  if [ -n "$SIZE" ] && [ "$SIZE" -gt 524288 ]; then mv -f "$LOG" "$LOG.previous" 2>/dev/null; fi
fi
log() { echo "[$(date '+%F %T')] $*" >> "$LOG"; }
log "service: started v0.6.0"
until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
log "service: Android boot completed; audit begins"
run_stage() {
  NAME="$1"; SCRIPT="$2"; OUTPUT="$3"; START="$(date +%s)"
  log "stage: $NAME started"
  /system/bin/sh "$SCRIPT" "$OUTPUT" >> "$LOG" 2>&1
  RC=$?; END="$(date +%s)"; ELAPSED=$((END - START))
  if [ "$RC" -eq 0 ] && [ -s "$OUTPUT" ]; then
    log "stage: $NAME success; exit=0; duration=${ELAPSED}s; report=$OUTPUT"
  else
    log "stage: $NAME failed; exit=$RC; duration=${ELAPSED}s"
  fi
  return "$RC"
}
run_stage "基础设备审计" "$MODDIR/scripts/audit.sh" "$LOGDIR/latest-report.txt"; BASE_RC=$?
run_stage "启动链 / Bootloader / AVB 审计" "$MODDIR/scripts/boot_chain_audit.sh" "$LOGDIR/boot-chain-report.txt"; BOOT_RC=$?
run_stage "HyperOS 接口审计" "$MODDIR/scripts/hyperos_interfaces.sh" "$LOGDIR/hyperos-interface-report.txt"; INTERFACE_RC=$?
run_stage "Root / 应用兼容性审计" "$MODDIR/scripts/compatibility_audit.sh" "$LOGDIR/compatibility-report.txt"; COMPAT_RC=$?
if [ "$BASE_RC" -eq 0 ] && [ "$BOOT_RC" -eq 0 ] && [ "$INTERFACE_RC" -eq 0 ] && [ "$COMPAT_RC" -eq 0 ]; then
  log "service: all audit stages completed successfully"
else
  log "service: completed with errors; base=$BASE_RC; boot=$BOOT_RC; interface=$INTERFACE_RC; compatibility=$COMPAT_RC"
fi
