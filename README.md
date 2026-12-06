# HyperHide（中文说明）

KernelSU 模块，面向 Xiaomi 17 Pro（pandora）及兼容的 HyperOS / Android 设备的**只读系统状态与应用兼容性诊断工具**。

## 当前版本：v0.6.0

参考 Magisk 的工程分层方式，HyperHide 将启动后任务拆分为独立审计阶段，由统一生命周期入口调度。当前适配 KernelSU 模块机制，不替换 Android init、不修改 boot/vendor_boot 镜像。

### 1. 基础设备审计
- 采集设备型号、系统版本、Build 指纹及基础启动属性。
- 输出设备环境基线。

### 2. 启动链 / Bootloader / AVB 审计（新增）
- 交叉读取 Bootloader 锁定属性、vbmeta 设备状态、Verified Boot 状态和 verity 属性。
- 只读查询 Boot Control 的 HAL 信息、槽位数量、当前槽位和快照合并状态（设备支持时）。
- 只读查询 avbctl 的 verity / verification 状态（工具存在时）。
- 对 /proc/cmdline 和 /proc/bootconfig 仅筛选启动链相关字段。
- 将属性状态、dm-verity 状态和硬件证明能力分开解释，避免把 veritymode=enforcing 误判为 Bootloader 已锁定。

### 3. HyperOS / Android 接口审计
- 枚举 OEM Lock、Persistent Data Block / FRP、Device Policy、Boot Control AIDL HAL、Keystore2、Attestation Verification、Key Attestation App ID Provider 和 Trust Manager 等服务。
- 分别记录 Binder 服务注册状态、有限的 dumpsys 读取结果，以及 dump 是否有实际输出。
- 对支持的候选服务执行最长 8 秒的只读 dumpsys 检查；无 timeout 命令时主动跳过。
- 对 Key Attestation 只检查相关服务是否注册，不创建密钥、不请求证明证书、不读取密钥材料。

### 4. Root / 应用兼容性审计
- 检查常见 Root 管理组件路径和命令是否可见。
- 记录 SELinux、调试属性、常见相关进程和挂载标记。
- 统计当前用户可见的安装包数量，不读取应用数据、账号或隐私内容。

## Magisk 架构借鉴与能力边界

HyperHide 借鉴 Magisk 的模块化脚本组织、启动阶段调度、诊断工具分层和可重复构建方式。当前版本是运行于 KernelSU 的只读诊断模块，不是 Magisk 替代品，也不移植 Magisk 的 init 注入、Zygisk 或属性伪装功能。

**HyperHide 不承诺让所有应用检测不到 Root 或 Bootloader 解锁。** 普通属性、服务枚举、Java / Native / 内核检测、服务端风控和硬件 Key Attestation 属于不同检测层次。软件层观察值不能替代可信执行环境或硬件背书。

本模块不会隐藏进程、文件、挂载、属性或 Binder 服务；不会伪造 Bootloader 锁定状态；不会绕过或伪造 Play Integrity、Key Attestation 或其他硬件证明结果。所有审计均为只读，不修改系统安全状态。

## 报告位置

报告统一保存在 /data/adb/hyperhide/：

- latest-report.txt：设备基础报告。
- boot-chain-report.txt：Bootloader / AVB / Boot Control 状态审计。
- hyperos-interface-report.txt：HyperOS / Android 接口审计。
- compatibility-report.txt：Root / 应用兼容性可见性报告。
- hyperhide.log：启动记录、阶段结果、耗时和错误信息。

支持开机后自动审计，以及 KernelSU 管理器中的手动 Action 审计。

## 安装

1. 从 GitHub Releases 下载 HyperHide-KernelSU-v0.6.0.zip。
2. 在 KernelSU 管理器中选择 ZIP 安装。
3. 重启设备，等待系统启动完成后查看报告。
4. 也可以在 KernelSU 模块页面使用 Action 手动重新审计。

请下载 Release 中的模块 ZIP 资产，不要安装 GitHub Actions 下载的外层 artifact 压缩包。

## 当前测试基线

初始测试设备：Xiaomi 17 Pro，设备代号 pandora，HyperOS 4 / Android 17，构建版本 OS4.0.8.0.XBLCNXM。

不同 HyperOS 构建、Root 方案和应用的实际检测行为可能不同；以设备报告和应用自身反馈为准。
