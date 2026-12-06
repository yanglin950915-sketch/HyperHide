#!/system/bin/sh
MODDIR=${0%/*}
LOGDIR=/data/adb/hyperhide
mkdir -p "$LOGDIR" || exit 1
LOG="$LOGDIR/hyperhide.log"
echo "正在执行 HyperHide v0.6.0 只读审计……"
echo "[$(date '+%F %T')] action: manual audit started" >> "$LOG"
run_stage() {
  NAME="$1"; SCRIPT="$2"; OUTPUT="$3"; START="$(date +%s)"
  echo "[$(date '+%F %T')] action: $NAME started" >> "$LOG"
  /system/bin/sh "$SCRIPT" "$OUTPUT" >> "$LOG" 2>&1
  RC=$?; END="$(date +%s)"; ELAPSED=$((END - START))
  if [ "$RC" -eq 0 ] && [ -s "$OUTPUT" ]; then
    echo "[$(date '+%F %T')] action: $NAME success; duration=${ELAPSED}s" >> "$LOG"
  else
    echo "[$(date '+%F %T')] action: $NAME failed; exit=$RC; duration=${ELAPSED}s" >> "$LOG"
  fi
  return "$RC"
}
run_stage "基础设备审计" "$MODDIR/scripts/audit.sh" "$LOGDIR/latest-report.txt" || exit $?
run_stage "启动链 / Bootloader / AVB 审计" "$MODDIR/scripts/boot_chain_audit.sh" "$LOGDIR/boot-chain-report.txt" || exit $?
run_stage "HyperOS 接口审计" "$MODDIR/scripts/hyperos_interfaces.sh" "$LOGDIR/hyperos-interface-report.txt" || exit $?
run_stage "Root / 应用兼容性审计" "$MODDIR/scripts/compatibility_audit.sh" "$LOGDIR/compatibility-report.txt" || exit $?
echo "审计完成，报告位置："
echo "  $LOGDIR/latest-report.txt"
echo "  $LOGDIR/boot-chain-report.txt"
echo "  $LOGDIR/hyperos-interface-report.txt"
echo "  $LOGDIR/compatibility-report.txt"
echo "运行日志：$LOG"
echo "[$(date '+%F %T')] action: manual audit completed successfully" >> "$LOG"
