# Meizu PRO 5 (`m86` / Exynos 7420) — Vendor Blobs & Open-Source Mesa Panfrost

本仓库提供 Meizu PRO 5（`m86`）运行 **LineageOS 24.0（Android 17）+ Linux 6.6.144 ACK 主线内核** 所需的最小固件、TEE 组件与开源 Mesa Panfrost 预编译库，与 [`meizu-pro5-dev/android_device_meizu_m86`](https://github.com/meizu-pro5-dev/android_device_meizu_m86)（`lineage-24.0` 分支）配套使用。

---

## 内容清单 / Contents

### 1. 硬件固件（`proprietary/vendor/firmware/`）
仅包含内核驱动与基带加载所需的最小固件：
- **Wi-Fi / Bluetooth (Broadcom BCM43455 / BCM4345C0)**：`brcmfmac43455-pcie.{bin,txt}`、`BCM4345C0.hcd`、`BCM4345C5.hcd`、`BCM4349B1.hcd`、`BCM.hcd`
- **视频硬件编解码 (Exynos 7420 MFC v9)**：`s5p-mfc-v9.fw`
- **音频 DSP (Audience ES705)**：`audience-es705-fw.bin`（来自官方 Flyme 5.1.5.0）
- **蜂窝基带 (Samsung Shannon 333 CP)**：`modem.bin`（来自官方 Flyme 8.0.5.0A，支持 VoLTE）

### 2. Trustonic MobiCore TEE 与指纹 TA（`proprietary/vendor/{app/mcRegistry,bin,lib64}/`）
来自官方 Flyme 8.0.5.0A，用于驱动 Exynos 7420 TrustZone (`t-base 302A`) 的安全驱动、Gatekeeper TA 与 FPC1150B/FPC1155 Class 3 STRONG 指纹 TA：
- 签名 Trustlet / 安全驱动：`020a...drbin`、`0401...tlbin`、`0402...tlbin`、`0702...tlbin`、`07061000.tlbin`
- 用户态守护进程与共享库：`mcDriverDaemon`、`libMcClient.so`、`libMcRegistry.so`、`lib_fpc_tac_shared.so`

### 3. Shannon 333 RIL 与 BCM47531 GPS 组件（`proprietary/vendor/{bin,lib64}/`）
来自官方 Flyme 8.0.5.0A（经最小 ELF64 依赖裁剪以适配 Android 17，配合设备树中的开源纯 AIDL V5 `IRadio`、VoLTE/IMS 与 AIDL V4 `IGnss` HAL 使用）：
- **Shannon 333 SIT RIL 库**：`libsitril.so`、`libsitril-client.so`、`libsitril-audio.so`、`libsitril-gps.so`
- **Broadcom BCM47531 GPS 守护进程与桥接库**：`gpsd`、`hw/gps.default.so`

### 4. 开源 Mesa Panfrost（`mesa/`）
- **驱动**：开源 **Mesa 26.1.0-devel Panfrost**（OpenGL ES 3.1 + EGL），支持 Mali-T760 MP8，包含 `arm64` 与 `arm` 双 ABI（`libEGL_mesa.so`、`libGLESv1_CM_mesa.so`、`libGLESv2_mesa.so`、`libgallium_dri.so`）。
- **可复现构建脚本**：仓库内附带 [`mesa/build-mesa.sh`](mesa/build-mesa.sh)，可直接基于 AOSP `external/mesa3d`、`external/libdrm` 与 Android NDK r27c 从源码重新编译上述全部 `.so` 文件。

---

## 集成方式 / Integration

通过设备树提供的 `local_manifests/m86-lineage-24.0.xml` 自动拉取至 `vendor/meizu/m86`：

```xml
<project path="vendor/meizu/m86" name="meizu-pro5-dev/android_vendor_meizu_m86" remote="github" revision="lineage-24.0"/>
```

---

## 版权与许可说明 / Licensing & Provenance

- `mesa/` 下的编译产物及构建脚本源自开源 [Mesa 3D](https://mesa3d.org/)（MIT License），Makefile/Android.bp 构建描述文件遵循 Apache License 2.0。
- `proprietary/` 目录下的固件与 TEE 二进制文件版权归 Meizu、Samsung、Broadcom、Knowles/Audience、Trustonic 与 Fingerprint Cards AB 等原版权方所有，仅作为 Meizu PRO 5 硬件用户运行开源系统的必需固件提供。
