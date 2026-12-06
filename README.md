# HyperHide（中文说明）

KernelSU 模块，面向 Xiaomi 17 Pro（pandora）及兼容的 HyperOS / Android 设备的**只读诊断工具**。

## 当前版本：v0.4.1

本模块只读取系统信息，并将诊断结果写入自己的报告目录：

- 采集设备型号、系统版本、Build 指纹及启动状态属性。
- 检查 OEM 解锁、开发者选项和 ADB 相关 Settings 项。
- 枚举 OEM Lock、Persistent Data Block / FRP、Device Policy、Boot Control AIDL HAL、Keystore2、Attestation Verification、Key Attestation App ID Provider 和 Trust Manager 等服务。
- 分别记录 Binder 服务注册状态、有限的 dumpsys 读取结果，以及 dump 是否有实际输出。
- 对支持的候选服务执行最长 8 秒的只读 dumpsys 检查；无 timeout 命令时主动跳过，避免无限等待。
- 同时检查 Boot Control 的 Binder 注册和传统 lshal 输出；两者分开报告，避免把 lshal 无匹配误判为 HAL 不存在。
- 对 Key Attestation 只检查相关服务是否注册，不创建密钥、不请求证明证书、不读取密钥材料，也不宣称硬件证明通过。
- 记录每个审计阶段的开始、结束、耗时、退出码和报告文件状态。
- 支持开机后自动审计，以及 KernelSU 管理器中的手动 Action 审计。
- GitHub Actions 自动执行 Shell 语法、ZIP 根目录和 CRC 完整性检查；手动触发构建时会将真正的模块 ZIP 发布到 GitHub Releases，避免误装 Actions artifact 外层压缩包。

## 安全边界

HyperHide 不修改系统属性、Settings、启动链、FRP 或系统服务状态；不伪造 Bootloader 锁定状态，不绕过 Play Integrity、Key Attestation 或其他硬件证明机制。

**能力区分：**
1. 服务已注册：系统服务清单中能找到服务名称。
2. 只读调用成功：dumpsys 返回退出码 0。
3. 输出非空：dumpsys 实际返回了内容。

这三项互不等价。只读 dump 成功不代表服务允许修改状态；Binder 服务注册也不能证明 TEE / StrongBox 的硬件证明能力。

## 报告位置

报告统一保存在 `/data/adb/hyperhide/`：

- `latest-report.txt`：设备与启动状态基础报告。
- `hyperos-interface-report.txt`：HyperOS / Android 接口审计报告。
- `hyperhide.log`：启动记录、各阶段结果、耗时和错误信息。

## 安装与使用

1. 从 GitHub Releases 下载 `HyperHide-KernelSU-v0.4.1.zip`（Release 资产是可直接安装包；不要安装 Actions 页面下载的外层 artifact ZIP）。
2. 在 KernelSU 管理器中选择 ZIP 安装。
3. 重启设备，等待系统启动完成后自动生成报告。
4. 也可以在 KernelSU 模块页面使用 Action 手动重新审计。
5. 使用具备相应权限的文件管理器或 root shell 查看报告。

## 当前测试基线

初始测试设备：Xiaomi 17 Pro，设备代号 `pandora`，HyperOS 4 / Android 17，构建版本 `OS4.0.8.0.XBLCNXM`。

注意：`oem_unlock_allowed` 表示是否允许执行解锁操作，不等于当前 Bootloader 锁定状态。普通系统属性、服务名称和 dumpsys 输出都不是硬件背书的证明结果。v0.4.1 的 Shell 语法和 ZIP 构建会由 GitHub Actions 检查；不同 HyperOS 构建上的接口可用性仍需以设备实际报告为准。
