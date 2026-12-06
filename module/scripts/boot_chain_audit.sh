#!/system/bin/sh
# HyperHide v0.6.0 - read-only boot-chain state audit.
# Never changes boot slots, AVB, verified boot, properties, or device lock state.
OUT="${1:-/data/adb/hyperhide/boot-chain-report.txt}"
OUTDIR="$(dirname "$OUT")"
mkdir -p "$OUTDIR" || exit 1
TMP="${OUT}.tmp"

read_prop() {
  value="$(getprop "$1" 2>/dev/null)"
  [ -n "$value" ] || value="<未设置>"
  printf '%s=%s\n' "$1" "$value"
}
run_readonly() {
  label="$1"
  shift
  echo "$label"
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "  <命令不可用>"
    return
  fi
  if command -v timeout >/dev/null 2>&1; then
    timeout 5 "$@" 2>&1 | head -n 20
  else
    "$@" 2>&1 | head -n 20
  fi
}

{
  echo "HyperHide 启动链状态审计（只读）"
  echo "生成时间：$(date '+%F %T')"
  echo "模块版本：v0.6.0"
  echo
  echo "[Bootloader / AVB 属性观测]"
  for p in \
    ro.boot.flash.locked \
    ro.boot.vbmeta.device_state \
    ro.boot.verifiedbootstate \
    ro.boot.veritymode \
    ro.boot.avb_version \
    ro.boot.vbmeta.avb_version \
    ro.boot.vbmeta.digest \
    ro.boot.slot_suffix \
    ro.boot.bootdevice \
    ro.oem_unlock_supported \
    ro.build.tags; do
    read_prop "$p"
  done
  echo
  echo "[初步解释（基于属性值，不代表硬件证明）]"
  locked="$(getprop ro.boot.flash.locked)"
  vbstate="$(getprop ro.boot.verifiedbootstate)"
  verity="$(getprop ro.boot.veritymode)"
  case "$locked" in
    1) echo "Bootloader 属性：报告为 locked（ro.boot.flash.locked=1）" ;;
    0) echo "Bootloader 属性：报告为 unlocked（ro.boot.flash.locked=0）" ;;
    *) echo "Bootloader 属性：无法从该属性确定" ;;
  esac
  case "$vbstate" in
    green) echo "Verified Boot 属性：green（系统报告为受信任启动状态）" ;;
    yellow) echo "Verified Boot 属性：yellow（系统报告为自定义信任根状态）" ;;
    orange) echo "Verified Boot 属性：orange（系统报告为 Bootloader 解锁状态）" ;;
    red) echo "Verified Boot 属性：red（系统报告启动验证错误）" ;;
    *) echo "Verified Boot 属性：未提供可识别状态" ;;
  esac
  case "$verity" in
    enforcing) echo "dm-verity：属性报告 enforcing；这不等于 Bootloader locked" ;;
    logging) echo "dm-verity：属性报告 logging；这不等于 Bootloader locked" ;;
    *) echo "dm-verity：属性未提供或为其他值" ;;
  esac
  echo
  echo "[Boot Control 只读查询]"
  run_readonly "bootctl hal-info:" bootctl hal-info
  run_readonly "bootctl get-number-slots:" bootctl get-number-slots
  run_readonly "bootctl get-current-slot:" bootctl get-current-slot
  run_readonly "bootctl get-snapshot-merge-status:" bootctl get-snapshot-merge-status
  echo
  echo "[AVB 工具只读查询]"
  run_readonly "avbctl get-verity:" avbctl get-verity
  run_readonly "avbctl get-verification:" avbctl get-verification
  echo
  echo "[内核启动参数中的相关键（筛选输出）]"
  if [ -r /proc/cmdline ]; then
    tr ' ' '\n' < /proc/cmdline | grep -E '^(androidboot\.(verifiedbootstate|flash\.locked|vbmeta\.device_state|veritymode|avb_version|slot_suffix)|root=)' | head -n 20
  else
    echo "/proc/cmdline 不可读"
  fi
  if [ -r /proc/bootconfig ]; then
    grep -E '^[[:space:]]*androidboot\.(verifiedbootstate|flash\.locked|vbmeta\.device_state|veritymode|avb_version|slot_suffix)' /proc/bootconfig | head -n 20
  else
    echo "/proc/bootconfig 不可读"
  fi
  echo
  echo "[边界说明]"
  echo "本报告只读取属性、Boot Control 查询接口、AVB 查询工具和内核启动参数。"
  echo "不同来源可能缺失或不一致；属性可被软件层修改，不能单独证明硬件真实状态。"
  echo "本模块不写入属性、不切换启动槽、不修改 AVB/verity、不锁定或解锁 Bootloader。"
  echo "本模块不请求或伪造 Key Attestation / Play Integrity 证明。"
} > "$TMP" || exit 2

[ -s "$TMP" ] || { rm -f "$TMP"; exit 3; }
chmod 0600 "$TMP" 2>/dev/null
mv -f "$TMP" "$OUT" || { rm -f "$TMP"; exit 4; }
exit 0
