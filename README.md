# HyperHide（中文说明）

KernelSU 模块，面向 Xiaomi 17 Pro（pandora）及兼容的 HyperOS / Android 设备的**只读系统审计与应用兼容性诊断工具**。

## 当前版本：v0.5.0

本模块提供三个自动执行的审计阶段：

### 1. 基础设备与启动链审计
- 采集设备型号、系统版本、Build 指纹及启动状态属性。
- 展示 Root / 构建标识相关的系统观测值。
- 明确区分普通属性与硬件背书证明。

### 2. HyperOS / Android 接口审计
- 枚举 OEM Lock、Persistent Data Block / FRP、Device Policy、Boot Control AIDL HAL、Keystore2、Attestation Verification、Key Attestation App ID Provider 和 Trust Manager 等服务。
- 分别记录 Binder 服务注册状态、有限的 dumpsys 读取结果，以及 dump 是否有实际输出。
- 对支持的候选服务执行最长 8 秒的只读 dumpsys 检查；无 timeout 命令时主动跳过，避免无限等待。
- 同时检查 Boot Control 的 Binder 注册和传统 lshal 输出。
- 对 Key Attestation 只检查相关服务是否注册，不创建密钥、不请求证明证书、不读取密钥材料。

### 3. Root / 应用兼容性可见性审计
- 检查常见 Root 管理组件路径和命令是否可见。
- 记录 SELinux、调试属性、常见相关进程和挂载标记。
- 统计当前用户可见的安装包数量，不读取应用数据、账号或隐私内容。
- 生成设备级风险观察报告，帮助定位可能影响应用兼容性的可见因素。

## 重要能力边界

**HyperHide 不承诺让所有应用检测不到 Root。** 应用可能采用 Java / Native / 内核层检查、服务端风控、Play Integrity 或硬件 Key Attestation；设备级静态审计无法替代每个应用的实际检测，也无法保证所有应用兼容。

本模块不会隐藏进程、文件、挂载、属性或 Binder 服务；不会伪造 Bootloader 锁定状态；不会绕过或伪造 Play Integrity、Key Attestation 或其他硬件证明结果。所有报告均为只读观察，不修改系统安全状态。

## 报告位置

报告统一保存在 `/data/adb/hyperhide/`：

- `latest-report.txt`：设备与启动状态基础报告。
- `hyperos-interface-report.txt`：HyperOS / Android 接口审计报告。
- `compatibility-report.txt`：Root / 应用兼容性可见性报告。
- `hyperhide.log`：启动记录、各阶段结果、耗时和错误信息。

支持开机后自动审计，以及 KernelSU 管理器中的手动 Action 审计。

## 安装

1. 从 GitHub Releases 下载 `HyperHide-KernelSU-v0.5.0.zip`。
2. 在 KernelSU 管理器中选择 ZIP 安装。
3. 重启设备，等待系统启动完成后查看报告。
4. 也可以在 KernelSU 模块页面使用 Action 手动重新审计。

请下载 Release 中的模块 ZIP 资产，不要安装 GitHub Actions 下载的外层 artifact 压缩包。

## 当前测试基线

初始测试设备：Xiaomi 17 Pro，设备代号 `pandora`，HyperOS 4 / Android 17，构建版本 `OS4.0.8.0.XBLCNXM`。

不同 HyperOS 构建、Root 方案和应用的实际检测行为可能不同；以设备报告和应用自身反馈为准。普通系统属性、服务名称和 dumpsys 输出都不是硬件背书的证明结果。
