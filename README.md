# HyperHide

KernelSU module project for Xiaomi 17 Pro / HyperOS 4.

## Current release target: v0.2.0

This repository currently implements **read-only diagnostics**:
- Device/build identity and boot-state property snapshot.
- HyperOS/Android Settings key inventory related to OEM unlocking and developer options.
- Candidate Android service-name inventory and filtered bootstat output.
- Boot-time report generation and a manual module action.
- GitHub Actions ZIP packaging.

It does **not** modify system properties, spoof bootloader/Verified Boot state, alter the boot chain, or bypass hardware-backed attestation or device-integrity checks.

## Reports

Written under `/data/adb/hyperhide/`:
- `latest-report.txt`
- `hyperos-interface-report.txt`
- `hyperhide.log`

## Install

1. Download the `HyperHide-KernelSU` artifact from the successful GitHub Actions run.
2. Install the ZIP in KernelSU Manager.
3. Reboot, or use the module action to regenerate the reports.
4. Read the reports from `/data/adb/hyperhide/` using a root-capable file manager or root shell.

## Device baseline

Initial target: Xiaomi 17 Pro, HyperOS 4 / Android 17, build `OS4.0.8.0.XBLCNXM`.

The Settings value `oem_unlock_allowed` is an allow/disallow control; it is not a reliable indicator of the current bootloader lock state. Ordinary Android properties are not hardware-backed proof.
