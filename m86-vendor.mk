#
# Copyright (C) 2026 Meizu PRO 5 Mainline Project
# SPDX-License-Identifier: Apache-2.0
#
# Minimal firmware & proprietary file installer for Meizu PRO 5 (m86)
#

VENDOR_PATH := vendor/meizu/m86/proprietary

# Hardware firmware blobs (Wi-Fi brcmfmac, Bluetooth btbcm, MFC v9, ES705 DSP)
PRODUCT_COPY_FILES += \
    $(VENDOR_PATH)/vendor/firmware/brcm/brcmfmac43455-pcie.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/brcmfmac43455-pcie.bin \
    $(VENDOR_PATH)/vendor/firmware/brcm/brcmfmac43455-pcie.txt:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/brcmfmac43455-pcie.txt \
    $(VENDOR_PATH)/vendor/firmware/brcm/BCM4345C0.hcd:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/BCM4345C0.hcd \
    $(VENDOR_PATH)/vendor/firmware/brcm/BCM4345C0.hcd:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/BCM4345C0.meizu,m86.hcd \
    $(VENDOR_PATH)/vendor/firmware/brcm/BCM4345C5.hcd:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/BCM4345C5.hcd \
    $(VENDOR_PATH)/vendor/firmware/brcm/BCM.hcd:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/BCM.hcd \
    $(VENDOR_PATH)/vendor/firmware/brcm/BCM4349B1.hcd:$(TARGET_COPY_OUT_VENDOR)/firmware/brcm/BCM4349B1.hcd \
    $(VENDOR_PATH)/vendor/firmware/s5p-mfc-v9.fw:$(TARGET_COPY_OUT_VENDOR)/firmware/s5p-mfc-v9.fw \
    $(VENDOR_PATH)/vendor/firmware/audience-es705-fw.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/audience-es705-fw.bin
