#!/system/bin/sh
OUT="${1:-/data/adb/hyperhide/latest-report.txt}"
OUTDIR="$(dirname "$OUT")"
mkdir -p "$OUTDIR" || exit 1
TMP="${OUT}.tmp"

{
  echo "HyperHide device-state audit"
  echo "Generated: $(date '+%F %T')"
  echo
  echo "[Build]"
  for p in ro.product.model ro.product.device ro.build.version.release ro.build.version.sdk ro.build.version.incremental ro.build.fingerprint ro.miui.ui.version.name; do
    printf '%s=%s\n' "$p" "$(getprop "$p")"
  done
  echo
  echo "[Boot and verified-boot properties - observed values only]"
  for p in ro.boot.flash.locked ro.boot.vbmeta.device_state ro.boot.verifiedbootstate ro.boot.veritymode ro.boot.bootloader ro.bootmode ro.oem_unlock_supported; do
    v="$(getprop "$p")"
    [ -n "$v" ] || v="<unset>"
    printf '%s=%s\n' "$p" "$v"
  done
  echo
  echo "[Root indicators - observed values only]"
  for p in ro.boot.kernelsu ro.build.tags; do
    v="$(getprop "$p")"
    [ -n "$v" ] || v="<unset>"
    printf '%s=%s\n' "$p" "$v"
  done
  echo
  echo "[Notes]"
  echo "Ordinary properties are not hardware-backed proof."
  echo "This report does not determine Play Integrity or Key Attestation results."
  echo "No properties have been changed by HyperHide."
} > "$TMP" || exit 2

[ -s "$TMP" ] || { rm -f "$TMP"; exit 3; }
chmod 0600 "$TMP" 2>/dev/null
mv -f "$TMP" "$OUT" || exit 4
exit 0
