#!/system/bin/sh
# HyperHide v0.5.0 - read-only device and boot-state audit.
OUT="${1:-/data/adb/hyperhide/latest-report.txt}"
OUTDIR="$(dirname "$OUT")"
mkdir -p "$OUTDIR" || exit 1
TMP="${OUT}.tmp"

{
  echo "HyperHide 设备与启动状态审计（只读）"
  echo "生成时间：$(date '+%F %T')"
  echo "模块版本：v0.5.0"
  echo
  echo "[设备与系统版本]"
  for p in ro.product.model ro.product.device ro.build.version.release ro.build.version.sdk ro.build.version.incremental ro.build.fingerprint ro.miui.ui.version.name; do
    v="$(getprop "$p")"
    [ -n "$v" ] || v="<未设置>"
    printf '%s=%s\n' "$p" "$v"
  done
  echo
  echo "[启动与 Verified Boot 属性（系统观测值）]"
  for p in ro.boot.flash.locked ro.boot.vbmeta.device_state ro.boot.verifiedbootstate ro.boot.veritymode ro.boot.bootloader ro.bootmode ro.oem_unlock_supported; do
    v="$(getprop "$p")"
    [ -n "$v" ] || v="<未设置>"
    printf '%s=%s\n' "$p" "$v"
  done
  echo
  echo "[Root / 构建标识（系统观测值）]"
  for p in ro.boot.kernelsu ro.build.tags; do
    v="$(getprop "$p")"
    [ -n "$v" ] || v="<未设置>"
    printf '%s=%s\n' "$p" "$v"
  done
  echo
  echo "[说明]"
  echo "普通系统属性不是硬件背书的证明。"
  echo "本报告不判断 Play Integrity 或 Key Attestation 的实际结果。"
  echo "HyperHide 未修改任何系统属性。"
} > "$TMP" || exit 2

[ -s "$TMP" ] || { rm -f "$TMP"; exit 3; }
chmod 0600 "$TMP" 2>/dev/null
mv -f "$TMP" "$OUT" || exit 4
exit 0
