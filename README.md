<div align="center">

![ASRock DeskMini A300 Hackintosh Banner](assets/banner.svg)

# Hackintosh · ASRock DeskMini A300

**华擎 DeskMini A300（AMD Ryzen 5 PRO 4650G + Vega 7 核显）OpenCore 黑苹果 EFI**

[![macOS](https://img.shields.io/badge/macOS-Tahoe%2026.7.4%20(25G429)-0071E3?style=flat-square&logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Sequoia](https://img.shields.io/badge/Also%20Supports-Sequoia%2015.8.3-38BDF8?style=flat-square&logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![OpenCore](https://img.shields.io/badge/OpenCore-1.0.9-2D3748?style=flat-square&logo=opencore&logoColor=white)](https://github.com/acidanthera/OpenCorePkg)
[![CPU](https://img.shields.io/badge/CPU-Ryzen%205%20PRO%204650G-ED1C24?style=flat-square&logo=amd&logoColor=white)](https://www.amd.com/)
[![iGPU](https://img.shields.io/badge/iGPU-NootedRed%200.9.0%20%7C%20Metal%203-E63946?style=flat-square)](https://github.com/ChefKissInc/NootedRed)
[![SMBIOS](https://img.shields.io/badge/SMBIOS-MacPro7%2C1-555555?style=flat-square)](https://dortania.github.io/OpenCore-Install-Guide/)

</div>

---

## 📖 项目简介

本仓库分享了一套已在 **ASRock DeskMini A300** 准系统上长期稳定日常使用的 **OpenCore 1.0.9** 黑苹果引导配置（EFI），基于 **AMD Ryzen 5 PRO 4650G (Renoir)** 处理器与 **NootedRed** 核显驱动，实测完美运行 **macOS Tahoe 26.7.4 (25G429)**，同时向下兼容 **macOS Sequoia 15.8.3 (24H241)**，支持 2K 显示输出、Metal 3 图形加速、HDMI 音频、千兆有线、Intel 原生 Wi-Fi（按内核版本双驱自动隔离）、蓝牙及单盘 Windows + macOS 双系统引导。

> [!IMPORTANT]
> 本仓库为公开仓库，[`EFI/OC/config.plist`](EFI/OC/config.plist) 中的三码（`MLB`、`SystemSerialNumber`、`SystemUUID`、`ROM`）均已做**脱敏占位处理**。下载使用前请务必参考下方「[使用前必看：获取 EFI 与生成三码](#️-使用前必看获取-efi-与生成三码)」重新生成属于你自己的三码！

---

## 🖥️ 硬件配置清单

![Hardware & Driver Overview](assets/hardware-overview.svg)

| 组件 | 型号 / 规格 | 驱动 / 备注 |
| :--- | :--- | :--- |
| **准系统 / 主板** | ASRock DeskMini A300 (`A300M-STX`) | Subsystem Vendor `0x1849` |
| **处理器 (CPU)** | AMD Ryzen 5 PRO 4650G (6 核 12 线程, 3.7 GHz, Zen 2 Renoir) | AMD Vanilla + 自定义 4650G TSC 补丁（6 核）+ `ForgedInvariant.kext v1.5.0` |
| **集成显卡 (iGPU)** | AMD Radeon RX Renoir Graphics (Vega 7, `1002:1636`, 4 GB VRAM) | `NootedRed.kext v0.9.0` · 支持 **Metal 3** |
| **内存 (RAM)** | 24 GB (8 GB + 16 GB) DDR4 3200 MHz SO-DIMM | 双通道非对称 |
| **固态硬盘 (NVMe)** | KINGBANK KP230 Pro 512 GB (`1e4b:1202`) | `NVMeFix.kext v1.1.4` · 单盘 Win + macOS 双系统 |
| **有线网卡 (LAN)** | Realtek RTL8111H 千兆以太网 (`10ec:8168`) | `RealtekRTL8111.kext v3.0.4` · `en0` 内建 |
| **无线网卡 (Wi-Fi)** | Intel Dual Band Wireless-AC 3168 / 3165 (`8086:3165`) | `AirportItlwm.kext v2.4.0` (Sequoia) + `AirportItlwm-Tahoe.kext v2.4.0` (Tahoe)，按内核自动隔离 |
| **蓝牙 (Bluetooth)** | Intel Wireless Bluetooth (USB 通道) | `IntelBluetoothFirmware 2.5.4` + `IntelBTPatcher 2.5.4` + `BlueToolFixup 2.7.6` + `-ibtcompatbeta` |
| **声卡 (Audio)** | Realtek ALC233 + AMD HDMI 音频 (`1002:1637`) | `AppleALC.kext v1.9.9` · `layout-id = 3`（Tahoe 移除 `AppleHDA`，HDMI/USB/蓝牙音频正常） |
| **实测显示器** | Q2490W1 (2560 × 1440 @ 60 Hz, 30-Bit ARGB2101010) | HDMI 输出 + HDMI 音频正常 |

---

## ✅ 功能支持状态

| 功能项 | 状态 | 说明 |
| :--- | :---: | :--- |
| **CPU 电源管理与多核/TSC 同步** | ✅ 正常 | 已打齐 AMD Vanilla 10.13 ~ 26.x 内核补丁（6 核）+ 掩码化 4650G TSC 补丁 + `ForgedInvariant 1.5.0`，实测 `3.70 GHz` / `100 MHz` 零误差 |
| **核显硬件加速 (Metal 3)** | ✅ 正常 | `NootedRed 0.9.0`，已添加 `-NRedDPDelay -NRedDisplayFix` 启动参数，识别 4 GB 显存 |
| **HDMI 2K 视频与音频输出** | ✅ 正常 | 2560×1440 @ 60Hz 30-bit 色彩，HDMI 音频输出正常 |
| **板载 3.5mm 音频 / 麦克风** | ⚠️ 视系统 | Sequoia 15.x 下 `AppleALC`（`layout-id = 3`）完全正常；macOS 26 Tahoe 因系统移除了 `AppleHDA.kext`，板载 3.5mm 需另行注入或改用 HDMI / USB / 蓝牙音频 |
| **千兆有线网卡** | ✅ 正常 | `RealtekRTL8111 3.0.4` + `SSDT-EN0`，`en0` 标记为 `built-in` |
| **Wi-Fi 无线网络** | ✅ 正常 | 原生菜单栏 Wi-Fi，按内核版本自动切换：`AirportItlwm.kext`（Darwin 24.x / Sequoia）与 `AirportItlwm-Tahoe.kext`（Darwin 25.x / Tahoe），无需 HeliPort；目录下保留 `itlwm.kext` 备用 |
| **蓝牙 (Bluetooth)** | ✅ 正常 | `IntelBluetoothFirmware 2.5.4` + `IntelBTPatcher 2.5.4` + `BlueToolFixup 2.7.6` + `-ibtcompatbeta`，耳机、音箱、键鼠连接正常 |
| **USB 端口定制** | ✅ 正常 | 使用 `USBToolBox` + 定制 `UTBMap.kext` + `SSDT-USB-Reset` / `SSDT-USBX` |
| **NVMe 电源管理** | ✅ 正常 | `NVMeFix 1.1.4` |
| **双系统引导 (Windows + macOS)** | ✅ 正常 | OpenCanopy 图形引导界面（`Acidanthera/GoldenGate` 主题） |
| **隔空投送 (AirDrop) / 随航** | ⚠️ 受限 | Intel 无线网卡原生限制，如需完整苹果生态接力功能需更换免驱博通网卡 |
| **AMD 平台特有应用限制** | ⚠️ 已知 | 部分强依赖 Intel 指令集 / Apple Hypervisor 的软件（如原生 macOS 虚拟机、部分老版 Adobe 插件）属于 AMD 黑苹果通病 |

---

## 🧩 引导与驱动架构

```mermaid
flowchart LR
    BIOS["ASRock DeskMini A300 BIOS"] --> OC["OpenCore 1.0.9<br/>(OpenCanopy GoldenGate)"]
    OC --> ACPI["ACPI SSDTs<br/>EC / PLUG / USBX / USB-Reset<br/>EN0 / WIFI-EN0"]
    OC --> PATCH["AMD Vanilla + TSC Kernel Patches<br/>(6-Core Renoir · Darwin 24 & 25)"]
    OC --> KEXT["Core & Device Kexts<br/>Lilu · VirtualSMC · ForgedInvariant · NootedRed<br/>AppleALC · RTL8111 3.0.4 · AirportItlwm (15/26)<br/>IntelBT 2.5.4 · BlueToolFixup 2.7.6 · USBToolBox"]
    OC --> DP["DeviceProperties<br/>Audio layout-id=3<br/>LAN & Wi-Fi built-in"]
    ACPI --> OS["macOS Tahoe 26.7.4 / Sequoia 15.8.3<br/>(SMBIOS: MacPro7,1)"]
    PATCH --> OS
    KEXT --> OS
    DP --> OS
```

---

## 📂 EFI 结构与组件明细

### 1. ACPI (`EFI/OC/ACPI`)

| 文件 | 作用 |
| :--- | :--- |
| `SSDT-EC.aml` | 伪造嵌入式控制器（EC），满足 macOS 启动要求 |
| `SSDT-PLUG.aml` | CPU 电源管理占位补丁 |
| `SSDT-USB-Reset.aml` | 重置主板 USB 控制器端口状态 |
| `SSDT-USBX.aml` | 注入 USB 供电属性，修正高功耗 USB 设备供电 |
| `SSDT-EN0.aml` | 注入有线网卡内建属性，确保 App Store / iCloud 正常识别 `en0` |
| `SSDT-WIFI-EN0.aml` | 为 Intel Wi-Fi (`GPP4.D00C`) 注入 `built-in` 属性 |

### 2. 核心驱动 (`EFI/OC/Kexts`)

| Kext | 版本 | 状态 | 说明 |
| :--- | :--- | :---: | :--- |
| `Lilu.kext` | `1.7.3` | ✅ 启用 | 各类驱动补丁的基础框架 |
| `ForgedInvariant.kext` | `1.5.0` | ✅ 启用 | AMD 平台 TSC 时钟同步驱动（ChefKiss） |
| `VirtualSMC.kext` | `1.3.9` | ✅ 启用 | 苹果 SMC 芯片模拟 |
| `NootedRed.kext` | `0.9.0` | ✅ 启用 | AMD Renoir / Vega 核显加速驱动（Metal 3，适配至 macOS 26） |
| `AppleALC.kext` | `1.9.9` | ✅ 启用 | 板载 ALC233（15.x）与 HDMI 声卡驱动（`layout-id = 3`） |
| `AppleMCEReporterDisabler.kext` | `1.2` | ✅ 启用 | 禁用 macOS 12.3+ 在 AMD 平台触发崩溃的 MCE 报告模块 |
| `RestrictEvents.kext` | `1.1.7` | ✅ 启用 | 屏蔽 `MacPro7,1` 内存槽位警告、修正 CPU 名称显示等 |
| `RealtekRTL8111.kext` | `3.0.4` | ✅ 启用 | Realtek RTL8111H 千兆有线网卡驱动 |
| `AirportItlwm.kext` | `2.4.0` | ✅ 启用 | Intel 原生 Wi-Fi 驱动（Sequoia 专版，`MinKernel 24.0.0` / `MaxKernel 24.99.99`） |
| `AirportItlwm-Tahoe.kext` | `2.4.0` | ✅ 启用 | Intel 原生 Wi-Fi 驱动（laobamac Tahoe 专版，`MinKernel 25.0.0`） |
| `itlwm.kext` | `2.3.0` | ⏸️ 备用 | 未在 `config.plist` 中启用，可作为备用方案搭配 HeliPort 使用 |
| `IntelBluetoothFirmware.kext` | `2.5.4` | ✅ 启用 | Intel 蓝牙固件注入（适配 macOS 26） |
| `IntelBTPatcher.kext` | `2.5.4` | ✅ 启用 | Intel 蓝牙驱动补丁（适配 macOS 26） |
| `BlueToolFixup.kext` | `2.7.6` | ✅ 启用 | macOS 12+ / 26 蓝牙协议栈修复 |
| `USBToolBox.kext` + `UTBMap.kext` | `1.2.0` / `1.1` | ✅ 启用 | 针对 DeskMini A300 定制的 USB 端口映射 |
| `NVMeFix.kext` | `1.1.4` | ✅ 启用 | 改善第三方 NVMe 固态硬盘电源管理与兼容性 |
| `CtlnaAHCIPort.kext` | `341.0.2` | ✅ 启用 | 改善 SATA AHCI 控制器兼容性 |

### 3. UEFI 驱动 (`EFI/OC/Drivers`)

- `HfsPlus.efi` — HFS+ 文件系统支持
- `OpenRuntime.efi` — OpenCore 运行时服务
- `OpenCanopy.efi` — 图形化启动菜单（配合 `Resources` 中的 `Acidanthera/GoldenGate` 主题）
- `ResetNvramEntry.efi` — 引导菜单中提供「重置 NVRAM」入口

### 4. 关键 NVRAM 与安全配置

- **`boot-args`**: `debug=0x100 keepsyms=1 -NRedDPDelay -NRedDisplayFix -ibtcompatbeta`
  - `-NRedDPDelay -NRedDisplayFix`：解决 NootedRed 在部分显示器上的 DP/HDMI 唤醒与黑屏问题。
  - `-ibtcompatbeta`：macOS 26 Tahoe 下 Intel 蓝牙兼容必需参数。
- **`Misc -> Debug -> Target`**: `65`（`0x41`，仅写文件日志，关闭开机屏幕调试文字闪烁，兼顾安静启动与故障排查）。
- **`csr-active-config`**: `430A0000`（`0x0A43`）。
- **`SecureBootModel`**: `Disabled`（Sequoia / Tahoe 第三方驱动兼容所需）。
- **`ScanPolicy`**: `0`（自动扫描所有分区，方便双系统引导）。

---

## ⚙️ BIOS 设置建议（ASRock DeskMini A300）

为保证顺利引导并充分发挥核显性能，建议在主板 BIOS 中按以下选项配置：

| 类别 | BIOS 选项 | 推荐值 |
| :--- | :--- | :--- |
| **Advanced → AMD PBS / NBIO** | `IOMMU` | `Disabled` |
| **Advanced → AMD CBS → NBIO** | `GFX Configuration → Integrated Graphics Controller` | `Forces` |
| **Advanced → AMD CBS → NBIO** | `UMA Mode` | `UMA_SPECIFIED` |
| **Advanced → AMD CBS → NBIO** | `UMA Frame Buffer Size` | `2G` 或 `4G`（推荐 `4G`） |
| **Advanced → PCI Configuration** | `Above 4G Decoding` | `Enabled` |
| **Advanced → PCI Configuration** | `Re-Size BAR Support` | `Disabled` |
| **Advanced → CPU Configuration** | `SVM Mode` | `Enabled`（如不需要虚拟机可关闭） |
| **Boot** | `Fast Boot` | `Disabled` |
| **Boot → CSM** | `Launch CSM` | `Disabled` |
| **Security** | `Secure Boot` | `Disabled` |
| **Security** | `AMD fTPM Switch` | `Disabled`（或按 Win11 需求开启，macOS 不依赖） |

---

## 🛠️ 使用前必看：获取 EFI 与生成三码

推荐直接从本仓库的 [Releases](../../releases) 页面下载最新打包好的 `ASRock-DeskMini-A300-OC1.0.9-EFI-*.zip`（解压后即完整的 `EFI/` 目录，可直接复制到 ESP 分区根目录）；如需本地手动打包，运行 `./scripts/package-efi.sh [版本号]` 即可在 `dist/` 生成压缩包与 SHA-256 校验文件。

为了保护隐私并避免 iCloud / App Store 账号风险，本仓库已清除原始三码。请按以下步骤填入你自己的三码后再使用：

1. 下载并运行 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS)。
2. 选择 **Generate SMBIOS**，输入机型 **`MacPro7,1`**，生成一组新的三码。
3. 使用 [ProperTree](https://github.com/corpnewt/ProperTree) 或 [OpenCore Auxiliary Tools (OCAT)](https://github.com/ic005k/OCAuxiliaryTools) 打开 `EFI/OC/config.plist`。
4. 定位到 `PlatformInfo -> Generic`，替换以下四个字段：
   - `MLB`：替换为生成的 Board Serial
   - `SystemSerialNumber`：替换为生成的 Serial
   - `SystemUUID`：替换为生成的 SmUUID
   - `ROM`：替换为本机有线网卡的 MAC 地址（6 字节十六进制，去掉冒号）
5. 将整个 `EFI` 文件夹复制到你的 ESP 分区根目录，重启并在 OpenCore 引导界面先执行一次 **Reset NVRAM**，再进入 macOS。

---

## ⚠️ 不同配置适配提示

- **如果你使用的是 4 核或 8 核 Ryzen APU（如 4350G / 4750G / 5600G / 5700G）**：
  - 请在 `config.plist -> Kernel -> Patch` 中修改前 4 条 `algrey | Force cpuid_cores_per_package` 补丁的 `Replace` 字段中的核心数字节（当前为 `06`，对应 6 核；4 核改为 `04`，8 核改为 `08`）。
- **如果你没有安装 Intel 无线网卡或希望使用 HeliPort**：
  - 可以在 `config.plist -> Kernel -> Add` 中关闭 `AirportItlwm.kext`，改为启用 `itlwm.kext` 并配合 [HeliPort](https://github.com/OpenIntelWireless/HeliPort) 客户端连接 Wi-Fi。
- **关于调试日志**：
  - 当前使用的是 OpenCore `1.0.9 DEBUG` 版本（`Misc -> Debug -> Target = 65`，静默写盘记录 `opencore-*.txt` 方便排查启动问题且屏幕不闪文字）。如完全不需要日志，可将 `Target` 改为 `0` 并替换为 Release 版 `OpenCore.efi` / `BOOTx64.efi`。
- **关于自定义 TSC 补丁**：
  - 华擎 DeskMini A300 在 UEFI 阶段 `OCCPU` 读取到的总线/CPU 频率为 `0 Hz`，因此关闭了 `ProvideCurrentCpuInfo` 并通过 8 条 TSC 内核补丁（含 `Base = _tsc_init` 掩码匹配）+ `ForgedInvariant.kext` 锁定 `3.7 GHz`（4650G）与 `100 MHz` 总线频率；若更换其他主频的 Ryzen APU（如 4750G / 5600G），需相应调整 `#27`/`#28` 补丁中的倍频字节（当前 `0x25` = 37）。

---

## 🙏 致谢

- [Acidanthera](https://github.com/acidanthera) — OpenCorePkg、Lilu、VirtualSMC、AppleALC、RestrictEvents、NVMeFix、BlueToolFixup
- [ChefKissInc](https://github.com/ChefKissInc) — NootedRed AMD APU 核显驱动、ForgedInvariant TSC 同步驱动
- [AMD-OSX](https://github.com/AMD-OSX/AMD_Vanilla) — AMD Vanilla 内核补丁
- [OpenIntelWireless](https://github.com/OpenIntelWireless) & [laobamac/itlwm](https://github.com/laobamac/itlwm) — AirportItlwm（Sequoia / Tahoe 原生版）、itlwm、IntelBluetoothFirmware、IntelBTPatcher
- [USBToolBox](https://github.com/USBToolBox) — USB 端口定制工具与驱动
- [Mieze](https://github.com/Mieze/RTL8111_driver_for_OS_X) — RealtekRTL8111 有线网卡驱动
