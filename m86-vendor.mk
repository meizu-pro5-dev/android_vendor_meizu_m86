#
# Copyright (C) 2026 Meizu PRO 5 Mainline Project
# SPDX-License-Identifier: Apache-2.0
#
# Minimal firmware & proprietary file installer for Meizu PRO 5 (m86)
#

VENDOR_PATH := vendor/meizu/m86/proprietary

# Hardware firmware blobs (Wi-Fi brcmfmac, Bluetooth btbcm, MFC v9, ES705 DSP, Shannon 333 CP)
PRODUCT_COPY_FILES += \
    $(VENDOR_PATH)/vendor/firmware/brcm/brcmfmac43455-pcie.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/brcmfmac43455-pcie.bin \
    $(VENDOR_PATH)/vendor/firmware/brcm/brcmfmac43455-pcie.txt:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/brcmfmac43455-pcie.txt \
    $(VENDOR_PATH)/vendor/firmware/brcm/BCM4345C0.hcd:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/BCM4345C0.hcd \
    $(VENDOR_PATH)/vendor/firmware/brcm/BCM4345C0.hcd:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/BCM4345C0.meizu,m86.hcd \
    $(VENDOR_PATH)/vendor/firmware/brcm/BCM4345C5.hcd:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/BCM4345C5.hcd \
    $(VENDOR_PATH)/vendor/firmware/brcm/BCM.hcd:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/BCM.hcd \
    $(VENDOR_PATH)/vendor/firmware/brcm/BCM4349B1.hcd:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/BCM4349B1.hcd \
    $(VENDOR_PATH)/vendor/firmware/s5p-mfc-v9.fw:$(TARGET_COPY_OUT_VENDOR)/firmware/s5p-mfc-v9.fw \
    $(VENDOR_PATH)/vendor/firmware/audience-es705-fw.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/audience-es705-fw.bin \
    $(VENDOR_PATH)/vendor/firmware/modem.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/modem.bin \
    $(VENDOR_PATH)/vendor/firmware/tfa9890/coldboot.patch:$(TARGET_COPY_OUT_VENDOR)/firmware/tfa9890/coldboot.patch \
    $(VENDOR_PATH)/vendor/firmware/tfa9890/TFA9890_N1C3_2_1_1.patch:$(TARGET_COPY_OUT_VENDOR)/firmware/tfa9890/TFA9890_N1C3_2_1_1.patch \
    $(VENDOR_PATH)/vendor/firmware/tfa9890/TFA9890_N1B12_N1C3_v3.config:$(TARGET_COPY_OUT_VENDOR)/firmware/tfa9890/TFA9890_N1B12_N1C3_v3.config \
    $(VENDOR_PATH)/vendor/firmware/tfa9890/MZ_M86_speaker.speaker:$(TARGET_COPY_OUT_VENDOR)/firmware/tfa9890/MZ_M86_speaker.speaker \
    $(VENDOR_PATH)/vendor/firmware/tfa9890/music_preset_0.preset:$(TARGET_COPY_OUT_VENDOR)/firmware/tfa9890/music_preset_0.preset \
    $(VENDOR_PATH)/vendor/firmware/tfa9890/music_eq_0.eq.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/tfa9890/music_eq_0.eq.bin \
    $(VENDOR_PATH)/vendor/firmware/tfa9890/speech_preset_0.preset:$(TARGET_COPY_OUT_VENDOR)/firmware/tfa9890/speech_preset_0.preset \
    $(VENDOR_PATH)/vendor/firmware/tfa9890/speech_eq_0.eq.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/tfa9890/speech_eq_0.eq.bin

# Trustonic MobiCore (t-base 302A) Flyme 8.0.5.0A signed Trustlets & Secure Drivers (MCLF, non-ELF)
#   020a...drbin : Exynos SecDrv (TZASC / SSS / HDCP / secmem)
#   0401...tlbin : FPC1150B Fingerprint TA (fpc_android_sw23.0.0, HAT-capable)
#   0402...tlbin : DrTemplate driver
#   0702...tlbin : Exynos Secure SPI4 + PDMA1 driver
#   07061000.tlbin: tlTeeGatekeeper (Gatekeeper 1.0 + TrustZone keymaster1 HMAC)
PRODUCT_COPY_FILES += \
    $(VENDOR_PATH)/vendor/app/mcRegistry/020a0000000000000000000000000000.drbin:$(TARGET_COPY_OUT_VENDOR)/app/mcRegistry/020a0000000000000000000000000000.drbin \
    $(VENDOR_PATH)/vendor/app/mcRegistry/04010000000000000000000000000000.tlbin:$(TARGET_COPY_OUT_VENDOR)/app/mcRegistry/04010000000000000000000000000000.tlbin \
    $(VENDOR_PATH)/vendor/app/mcRegistry/04020000000000000000000000000000.tlbin:$(TARGET_COPY_OUT_VENDOR)/app/mcRegistry/04020000000000000000000000000000.tlbin \
    $(VENDOR_PATH)/vendor/app/mcRegistry/07020000000000000000000000000000.tlbin:$(TARGET_COPY_OUT_VENDOR)/app/mcRegistry/07020000000000000000000000000000.tlbin \
    $(VENDOR_PATH)/vendor/app/mcRegistry/07061000000000000000000000000000.tlbin:$(TARGET_COPY_OUT_VENDOR)/app/mcRegistry/07061000000000000000000000000000.tlbin

# Trustonic MobiCore 64-bit userspace TEE daemon and libraries (vendor/meizu/m86/proprietary/Android.bp)
PRODUCT_PACKAGES += \
    mcDriverDaemon \
    libMcClient \
    libMcRegistry \
    lib_fpc_tac_shared

# Shannon 333 (SIT) 64-bit RIL & voice audio client libraries (vendor/meizu/m86/proprietary/Android.bp)
PRODUCT_PACKAGES += \
    libsitril \
    libsitril-client \
    libsitril-audio

# Broadcom BCM47531 64-bit GPS daemon, legacy HAL, and RIL GPS helper (vendor/meizu/m86/proprietary/Android.bp)
PRODUCT_PACKAGES += \
    gpsd \
    gps.default \
    libsitril-gps
