# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0

# Selected by the integrated default product and lineage_m86_fingerprint_experiment.
PRODUCT_COPY_FILES += \
    vendor/meizu/m86/proprietary/app/020a0000000000000000000000000000.drbin:$(TARGET_COPY_OUT_SYSTEM)/app/020a0000000000000000000000000000.drbin \
    vendor/meizu/m86/proprietary/app/mcRegistry/04010000000000000000000000000000.tlbin:$(TARGET_COPY_OUT_SYSTEM)/app/mcRegistry/04010000000000000000000000000000.tlbin \
    vendor/meizu/m86/proprietary/app/mcRegistry/04020000000000000000000000000000.tlbin:$(TARGET_COPY_OUT_SYSTEM)/app/mcRegistry/04020000000000000000000000000000.tlbin \
    vendor/meizu/m86/proprietary/app/mcRegistry/07020000000000000000000000000000.tlbin:$(TARGET_COPY_OUT_SYSTEM)/app/mcRegistry/07020000000000000000000000000000.tlbin \
    vendor/meizu/m86/proprietary/app/mcRegistry/07060000000000000000000000000000.tlbin:$(TARGET_COPY_OUT_SYSTEM)/app/mcRegistry/07060000000000000000000000000000.tlbin \
    vendor/meizu/m86/proprietary/app/mcRegistry/07061000000000000000000000000000.tlbin:$(TARGET_COPY_OUT_SYSTEM)/app/mcRegistry/07061000000000000000000000000000.tlbin \
    vendor/meizu/m86/proprietary/bin/mcDriverDaemon:$(TARGET_COPY_OUT_SYSTEM)/bin/mcDriverDaemon \
    vendor/meizu/m86/proprietary/lib/hw/gatekeeper.exynos7420.so:$(TARGET_COPY_OUT_SYSTEM)/lib/hw/gatekeeper.m86.so \
    vendor/meizu/m86/proprietary/lib64/hw/gatekeeper.exynos7420.so:$(TARGET_COPY_OUT_SYSTEM)/lib64/hw/gatekeeper.m86.so \
    vendor/meizu/m86/proprietary/lib64/hw/fingerprint.m86.so:$(TARGET_COPY_OUT_SYSTEM)/lib64/hw/fingerprint.m86.flyme.so \
    vendor/meizu/m86/proprietary/lib64/lib_fpc_tac_shared.so:$(TARGET_COPY_OUT_SYSTEM)/lib64/lib_fpc_tac_shared.so \
    vendor/meizu/m86/proprietary/vendor/lib/libMcClient.so:$(TARGET_COPY_OUT_VENDOR)/lib/libMcClient.so \
    vendor/meizu/m86/proprietary/vendor/lib/libMcRegistry.so:$(TARGET_COPY_OUT_VENDOR)/lib/libMcRegistry.so \
    vendor/meizu/m86/proprietary/vendor/lib64/libMcClient.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libMcClient.so \
    vendor/meizu/m86/proprietary/vendor/lib64/libMcRegistry.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libMcRegistry.so
