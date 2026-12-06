#!/system/bin/sh
# HyperHide v0.4.0 - read-only HyperOS / Android interface audit.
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

has_service() {
  printf '%s\n' "$INVENTORY" | grep -F "$1" >/dev/null 2>&1
}

show_registration() {
  NAME="$1"
  LABEL="$2"
  echo "-- $LABEL ($NAME) --"
  if has_service "$NAME"; then
    printf '%s\n' "$INVENTORY" | grep -F "$NAME" | head -n 3
    echo "注册状态：已在 Binder service list 中发现"
  else
    echo "注册状态：未在 Binder service list 中发现"
  fi
}

probe_dump() {
  NAME="$1"
  LABEL="$2"
  echo "-- $LABEL ($NAME) --"
  if ! command -v dumpsys >/dev/null 2>&1; then
    echo "读取状态：dumpsys 命令不可用"
    return
  fi
  if ! has_service "$NAME"; then
    echo "读取状态：服务未在 Binder service list 中匹配；跳过 dumpsys"
    return
  fi
  if ! command -v timeout >/dev/null 2>&1; then
    echo "读取状态：系统没有 timeout 命令；为避免阻塞，跳过实际 dump"
    return
  fi
  : > "$PROBE"
  timeout 8 dumpsys "$NAME" > "$PROBE" 2>&1
  RC=$?
  case "$RC" in
    0)
      if [ -s "$PROBE" ]; then
        echo "读取状态：dumpsys 返回成功且有输出"
      else
        echo "读取状态：dumpsys 返回成功，但输出为空"
      fi
      ;;
    124) echo "读取状态：超时（8 秒）" ;;
    *) echo "读取状态：dumpsys 退出码 $RC" ;;
  esac
  if [ -s "$PROBE" ]; then
    echo "输出摘要（最多 40 行）："
    sed -n '1,40p' "$PROBE"
  fi
  rm -f "$PROBE"
}

{
  echo "HyperHide HyperOS 接口审计（只读）"
  echo "生成时间：$(date '+%F %T')"
  echo "模块版本：v0.4.0"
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
  for item in "global oem_unlock_allowed" "global development_settings_enabled" "global adb_enabled" "global device_provisioned" "secure development_settings_enabled"; do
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
  echo "[Binder 服务注册清单]"
  INVENTORY="$(service_inventory)"
  if [ -n "$INVENTORY" ]; then
    printf '%s\n' "$INVENTORY" | grep -Ei 'oem|lock|boot|verified|trust|device.?policy|persistent.?data|keystore|attest' || echo "未发现匹配服务"
  else
    echo "service list 不可用或没有返回内容"
  fi

  echo
  echo "[关键安全相关服务注册检查]"
  show_registration "oem_lock" "OEM Lock"
  show_registration "persistent_data_block" "Persistent Data Block / FRP"
  show_registration "device_policy" "Device Policy"
  show_registration "android.hardware.boot.IBootControl/default" "Boot Control AIDL HAL"
  show_registration "android.system.keystore2.IKeystoreService/default" "Keystore2"
  show_registration "attestation_verification" "Attestation Verification"
  show_registration "sec_key_att_app_id_provider" "Key Attestation App ID Provider"
  show_registration "trust" "Trust Manager"

  echo
  echo "[候选系统服务只读 dump]"
  probe_dump "oem_lock" "OEM Lock"
  probe_dump "persistent_data_block" "Persistent Data Block / FRP"
  probe_dump "device_policy" "Device Policy"
  probe_dump "trust" "Trust Manager"

  echo
  echo "[Boot Control HAL 检查]"
  if has_service "android.hardware.boot.IBootControl/default"; then
    echo "AIDL Binder 注册：已发现 IBootControl/default"
  else
    echo "AIDL Binder 注册：未在 service list 中发现"
  fi
  if command -v lshal >/dev/null 2>&1; then
    HAL_OUT="$(lshal 2>/dev/null | grep -Ei 'IBootControl|bootcontrol' | head -n 40)"
    if [ -n "$HAL_OUT" ]; then
      echo "lshal：发现匹配项"
      printf '%s\n' "$HAL_OUT"
    else
      echo "lshal：命令可用，但没有发现匹配项（不代表 AIDL HAL 不存在）"
    fi
  else
    echo "lshal：命令不可用；以 Binder 服务清单作为独立观察项"
  fi

  echo
  echo "[Key Attestation / Keystore 能力边界]"
  echo "Keystore2 服务注册：$(has_service "android.system.keystore2.IKeystoreService/default" && echo 已发现 || echo 未发现)"
  echo "Attestation Verification 服务注册：$(has_service "attestation_verification" && echo 已发现 || echo 未发现)"
  echo "Key Attestation App ID Provider：$(has_service "sec_key_att_app_id_provider" && echo 已发现 || echo 未发现)"
  echo "本版本不生成密钥、不请求证明证书、不读取密钥材料，也不宣称硬件证明可用或通过。"
  echo "服务注册仅代表系统公布了对应 Binder 服务，不能证明 TEE / StrongBox 实际能力。"

  echo
  echo "[审计结论与限制]"
  echo "本报告区分服务注册、dumpsys 可读取、输出非空三种观察结果。"
  echo "dumpsys 成功不代表具备状态修改权限；本模块不调用任何写入接口。"
  echo "普通属性、Settings 值和服务输出不能替代硬件背书的 Key Attestation / Verified Boot 证明。"
  echo "HyperHide 未修改系统属性、Settings、启动链、FRP 或系统服务状态。"
} > "$TMP" || exit 2

[ -s "$TMP" ] || { rm -f "$TMP" "$PROBE"; exit 3; }
chmod 0600 "$TMP" 2>/dev/null
mv -f "$TMP" "$OUT" || { rm -f "$TMP" "$PROBE"; exit 4; }
rm -f "$PROBE"
trap - EXIT
exit 0
