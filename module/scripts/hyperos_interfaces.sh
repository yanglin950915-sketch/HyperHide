#!/system/bin/sh
# Read-only inspection of Android Settings and service surfaces.
OUT="${1:-/data/adb/hyperhide/hyperos-interface-report.txt}"
OUTDIR="$(dirname "$OUT")"
mkdir -p "$OUTDIR" || exit 1
TMP="${OUT}.tmp"

{
  echo "HyperHide HyperOS interface audit (READ ONLY)"
  echo "Generated: $(date '+%F %T')"
  echo
  echo "[Device / build identity]"
  for p in ro.product.model ro.product.device ro.product.vendor.device ro.build.version.incremental ro.miui.ui.version.name ro.miui.ui.version.code; do
    v="$(getprop "$p")"
    [ -n "$v" ] || v="<unset>"
    printf '%s=%s\n' "$p" "$v"
  done

  echo
  echo "[Developer options and OEM-unlock related Settings keys]"
  echo "Note: oem_unlock_allowed controls permission to unlock; it is not current lock-state proof."
  for ns in global secure system; do
    echo "-- settings $ns --"
    if command -v settings >/dev/null 2>&1; then
      settings list "$ns" 2>/dev/null | grep -Ei 'oem.?unlock|boot.?loader|verified.?boot|vbmeta|verity|device.?locked|unlock.?state|development_settings_enabled|adb_enabled' || true
    else
      echo "settings command unavailable"
    fi
  done

  echo
  echo "[Selected Settings values]"
  for item in \
    "global oem_unlock_allowed" \
    "global development_settings_enabled" \
    "global adb_enabled" \
    "global device_provisioned" \
    "secure development_settings_enabled"; do
    ns="${item%% *}"
    key="${item#* }"
    val="$(settings get "$ns" "$key" 2>/dev/null)"
    [ -n "$val" ] || val="<unset-or-unavailable>"
    printf 'settings.%s.%s=%s\n' "$ns" "$key" "$val"
  done

  echo
  echo "[Boot / AVB / OEM properties]"
  getprop 2>/dev/null | grep -Ei 'ro\.(boot|oem|vendor\.boot)' | grep -Ei 'lock|unlock|verified|vbmeta|verity|avb|device_state|flash' || true

  echo
  echo "[Potentially relevant Android services]"
  if command -v service >/dev/null 2>&1; then
    service list 2>/dev/null | grep -Ei 'oem|lock|boot|verified|trust|device.?policy|persistent.?data|keystore|attest' || true
  else
    echo "service command unavailable"
  fi

  echo
  echo "[Bootstat dump - filtered]"
  if command -v dumpsys >/dev/null 2>&1; then
    dumpsys bootstat 2>/dev/null | grep -Ei 'boot|lock|unlock|verified|vbmeta|verity|avb|state' | head -n 100 || true
  else
    echo "dumpsys command unavailable"
  fi

  echo
  echo "[Interpretation]"
  echo "A developer-options OEM unlocking switch is not the same as current bootloader lock state."
  echo "A service name or Settings key does not prove that it controls the displayed lock status."
  echo "Hardware-backed Key Attestation / Verified Boot trust cannot be inferred from these values."
  echo "HyperHide did not write Settings values, properties, or service state."
} > "$TMP" || exit 2

[ -s "$TMP" ] || { rm -f "$TMP"; exit 3; }
chmod 0600 "$TMP" 2>/dev/null
mv -f "$TMP" "$OUT" || exit 4
exit 0
