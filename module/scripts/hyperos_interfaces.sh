#!/system/bin/sh
# HyperHide v0.3.0 - read-only HyperOS / Android interface audit.
OUT="${1:-/data/adb/hyperhide/hyperos-interface-report.txt}"
OUTDIR="$(dirname "$OUT")"
mkdir -p "$OUTDIR" || exit 1
TMP="${OUT}.tmp"
PROBE="${TMP}.probe"
trap 'rm -f "$PROBE"' EXIT

service_inventory() {
  if command -v service >/dev/null 2>&1; then
    service list 2>/dev/null
  fi
}

probe_dump() {
  NAME="$1"
  INVENTORY="$2"
  echo "-- $NAME --"
  if ! command -v dumpsys >/dev/null 2>&1; then
    echo "结果：dumpsys 命令不可用"
    return
  fi
  if ! printf '%s\n' "$INVENTORY" | grep -F "$NAME" >/dev/null 2>&1; then
    echo "结果：服务名未在 service list 中匹配到；跳过 dumpsys"
    return
  fi
  if ! command -v timeout >/dev/null 2>&1; then
    echo "结果：系统没有 timeout 命令；为避免阻塞，跳过实际 dump"
    return
  fi
  timeout 8 dumpsys "$NAME" > "$PROBE" 2>&1
  RC=$?
  case "$RC" in
    0) echo "结果：只读 dumpsys 调用成功（仅表示可读取，不代表可控制状态）" ;;
    124) echo "结果：读取超时（8 秒），已停止本次检查" ;;
    *) echo "结果：dumpsys 返回非零退出码 $RC" ;;
  esac
  if [ -s "$PROBE" ]; then
    echo "输出摘要（最多 40 行）："
    sed -n '1,40p' "$PROBE"
  else
    echo "输出摘要：无内容"
  fi
  rm -f "$PROBE"
}

{
  echo "HyperHide HyperOS 接口审计（只读）"
  echo "生成时间：$(date '+%F %T')"
  echo "模块版本：v0.3.0"
  echo

  echo "[设备与系统版本]"
  for p in ro.product.model ro.product.device ro.product.vendor.device ro.build.version.incremental ro.build.version.release ro.build.version.sdk ro.miui.ui.version.name ro.miui.ui.version.code; do
    v="$(getprop "$p")"
    [ -n "$v" ] || v="<未设置>"
    printf '%s=%s\n' "$p" "$v"
  done

  echo
  echo "[开发者选项与 OEM 解锁相关设置项]"
  echo "说明：oem_unlock_allowed 表示是否允许解锁，不代表当前 Bootloader 锁定状态。"
  for ns in global secure system; do
    echo "-- Settings $ns --"
    if command -v settings >/dev/null 2>&1; then
      settings list "$ns" 2>/dev/null | grep -Ei 'oem.?unlock|boot.?loader|verified.?boot|vbmeta|verity|device.?locked|unlock.?state|development_settings_enabled|adb_enabled' || echo "未发现匹配条目（不代表系统不存在相关内部状态）"
    else
      echo "settings 命令不可用"
    fi
  done

  echo
  echo "[重点 Settings 项当前值]"
  for item in \
    "global oem_unlock_allowed" \
    "global development_settings_enabled" \
    "global adb_enabled" \
    "global device_provisioned" \
    "secure development_settings_enabled"; do
    ns="${item%% *}"
    key="${item#* }"
    val="$(settings get "$ns" "$key" 2>/dev/null)"
    [ -n "$val" ] || val="<未设置或不可读取>"
    printf 'settings.%s.%s=%s\n' "$ns" "$key" "$val"
  done

  echo
  echo "[启动链 / AVB / OEM 属性]"
  getprop 2>/dev/null | grep -Ei 'ro\.(boot|oem|vendor\.boot)' | grep -Ei 'lock|unlock|verified|vbmeta|verity|avb|device_state|flash' || echo "未发现匹配属性"

  echo
  echo "[相关 Android Binder 服务注册情况]"
  INVENTORY="$(service_inventory)"
  if [ -n "$INVENTORY" ]; then
    printf '%s\n' "$INVENTORY" | grep -Ei 'oem|lock|boot|verified|trust|device.?policy|persistent.?data|keystore|attest' || echo "未发现匹配服务"
  else
    echo "service list 不可用或没有返回内容"
  fi

  echo
  echo "[候选系统服务只读检查]"
  probe_dump "oem_lock" "$INVENTORY"
  probe_dump "persistent_data_block" "$INVENTORY"
  probe_dump "device_policy" "$INVENTORY"
  probe_dump "bootstat" "$INVENTORY"

  echo
  echo "[Boot Control HAL 服务注册信息]"
  if command -v lshal >/dev/null 2>&1; then
    lshal 2>/dev/null | grep -Ei 'IBootControl|bootcontrol' | head -n 40 || echo "lshal 可用，但没有匹配到 Boot Control HAL"
  else
    echo "lshal 不可用；未执行 HAL 枚举"
  fi

  echo
  echo "[审计结论与限制]"
  echo "服务已注册、dumpsys 可读取、服务可执行状态修改，是三种不同能力。"
  echo "本报告只检查服务注册和有限的只读输出，不调用任何写入接口。"
  echo "普通属性、Settings 值和服务输出不能替代硬件背书的 Key Attestation / Verified Boot 证明。"
  echo "HyperHide 未修改系统属性、Settings、启动链或系统服务状态。"
} > "$TMP" || exit 2

[ -s "$TMP" ] || { rm -f "$TMP" "$PROBE"; exit 3; }
chmod 0600 "$TMP" 2>/dev/null
mv -f "$TMP" "$OUT" || { rm -f "$TMP" "$PROBE"; exit 4; }
rm -f "$PROBE"
trap - EXIT
exit 0
