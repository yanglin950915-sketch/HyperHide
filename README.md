# HyperHide（中文说明）

KernelSU 模块，面向 Xiaomi 17 Pro（pandora）及 HyperOS / Android 设备的**只读诊断工具**。

## 当前版本：v0.3.0

本模块只读取系统信息，并将诊断结果写入自己的报告目录。主要功能：

- 采集设备型号、系统版本、Build 指纹及启动状态属性。
- 检查 OEM 解锁、开发者选项和 ADB 相关 Settings 项。
- 枚举相关 Android 系统服务，并区分“服务已注册”和“只读 dump 是否可用”。
- 在设备支持时，检查 Boot Control HAL 的只读服务注册信息。
- 对 OEM Lock、Persistent Data Block、Device Policy 等候选服务执行有超时限制的只读 dumpsys 检查。
- 记录每个审计阶段的开始、结束、耗时、退出码和报告文件状态。
- 支持开机后自动审计，以及 KernelSU 管理器中的手动 Action 审计。
- GitHub Actions 自动进行 Shell 语法检查并打包 KernelSU ZIP。

**安全边界：** HyperHide 不修改系统属性、Settings、启动链或 Verified Boot 状态；不伪造 Bootloader 锁定状态，不绕过 Play Integrity、Key Attestation 或其他硬件证明机制。服务名称存在不代表服务能够改变设备状态；只读 dump 成功也不代表具备写入权限。

## 报告位置

报告统一保存在 `/data/adb/hyperhide/`：

- `latest-report.txt`：设备与启动状态基础报告。
- `hyperos-interface-report.txt`：HyperOS / Android 接口审计报告。
- `hyperhide.log`：启动记录、各阶段结果、耗时和错误信息。

## 安装与使用

1. 在 GitHub Actions 的成功构建记录中下载 `HyperHide-KernelSU` artifact。
2. 在 KernelSU 管理器中选择 ZIP 安装。
3. 重启设备，等待系统启动完成后自动生成报告。
4. 也可以在 KernelSU 模块页面使用 Action 手动重新审计。
5. 使用具备相应权限的文件管理器或 root shell 查看上述报告。

## 当前测试基线

初始测试设备：Xiaomi 17 Pro，设备代号 `pandora`，HyperOS 4 / Android 17，构建版本 `OS4.0.8.0.XBLCNXM`。

注意：`oem_unlock_allowed` 表示是否允许执行解锁操作，不等于当前 Bootloader 锁定状态。普通系统属性、服务名称和 dumpsys 输出都不是硬件背书的证明结果。
