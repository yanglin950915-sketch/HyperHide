#!/system/bin/sh
# HyperHide v0.5.0 - read-only root/app compatibility diagnostics.
# This script reports observable indicators only. It does not hide or alter them.
OUT="${1:-/data/adb/hyperhide/compatibility-report.txt}"
OUTDIR="$(dirname "$OUT")"
mkdir -p "$OUTDIR" || exit 1
TMP="${OUT}.tmp"
count_packages() {
  if command -v pm >/dev/null 2>&1; then
    pm list packages 2>/dev/null | wc -l | tr -d ' '
  else
    echo "unavailable"
  fi
}
check_path() {
  if [ -e "$1" ]; then echo "PRESENT"; else echo "not found"; fi
}
{
  echo "HyperHide 全局 Root / 应用兼容性审计（只读）"
  echo "生成时间：$(date '+%F %T')"
  echo "模块版本：v0.5.0"
  echo
  echo "[设备基线]"
  for p in ro.product.model ro.product.device ro.build.version.release ro.build.version.sdk ro.build.version.incremental ro.build.tags ro.debuggable ro.secure ro.boot.flash.locked ro.boot.vbmeta.device_state ro.boot.verifiedbootstate; do
    v="$(getprop "$p")"; [ -n "$v" ] || v="<未设置>"
    printf '%s=%s\n' "$p" "$v"
  done
  echo
  echo "[Root 管理与常见组件可见性]"
  for p in /system/bin/su /system/xbin/su /sbin/su /debug_ramdisk/su /data/adb/ksu /data/adb/magisk /data/adb/modules /data/adb/lspd /data/adb/zygisk; do
    printf '%s=%s\n' "$p" "$(check_path "$p")"
  done
  echo
  echo "[命令可见性]"
  for c in su ksud magisk resetprop; do
    if command -v "$c" >/dev/null 2>&1; then
      printf '%s=可从 PATH 调用（路径：%s）\n' "$c" "$(command -v "$c" 2>/dev/null)"
    else
      printf '%s=PATH 中未发现\n' "$c"
    fi
  done
  echo
  echo "[SELinux 与调试状态]"
  if command -v getenforce >/dev/null 2>&1; then echo "SELinux=$(getenforce 2>/dev/null)"; else echo "SELinux=getenforce 不可用"; fi
  echo "ro.debuggable=$(getprop ro.debuggable)"
  echo "ro.secure=$(getprop ro.secure)"
  echo "ro.build.tags=$(getprop ro.build.tags)"
  echo
  echo "[进程可见性（仅匹配常见名称）]"
  if command -v ps >/dev/null 2>&1; then
    ps -A 2>/dev/null | grep -Ei '(^|[ /])(ksud|kernelsu|magiskd|zygisk|lsposed)([ /]|$)' | head -n 30 || echo "未匹配到常见进程名（不代表组件不存在）"
  else
    echo "ps 命令不可用"
  fi
  echo
  echo "[挂载信息（只读摘要）]"
  if command -v mount >/dev/null 2>&1; then
    mount 2>/dev/null | grep -Ei 'overlay|magisk|kernelsu|/data/adb|zygisk' | head -n 40 || echo "未匹配到常见挂载标记（不代表没有 Root）"
  else
    echo "mount 命令不可用"
  fi
  echo
  echo "[应用环境规模]"
  echo "当前用户可见安装包数量=$(count_packages)"
  echo "注：这里只统计包数量，不读取应用数据、账号、隐私内容，也不逐个探测应用。"
  echo
  echo "[结论与限制]"
  echo "本报告是设备级只读可见性审计，不是所有应用的检测结果。"
  echo "应用可使用不同的 Java、Native、内核、远程完整性和硬件证明检测；单次本地扫描无法保证所有应用兼容。"
  echo "未发现某个路径、命令或进程，不代表 Root 不存在或不可被检测。"
  echo "本模块不隐藏进程、文件、挂载、属性或 Binder 服务，不伪造锁定状态，不绕过 Play Integrity / Key Attestation。"
} > "$TMP" || exit 2
[ -s "$TMP" ] || { rm -f "$TMP"; exit 3; }
chmod 0600 "$TMP" 2>/dev/null
mv -f "$TMP" "$OUT" || { rm -f "$TMP"; exit 4; }
exit 0
