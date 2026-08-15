# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0

# Selected by the integrated default product and lineage_m86_nfc_experiment.
# The Flyme firmware blob is an ELF64 container exporting the classic
# gphDnldNfc_DlSeq/DlSeqSz download symbols.  The NXP HAL dlopens it from
# /vendor/lib/libpn547_fw.so; the 64-bit linker resolves that under
# /vendor/lib64, so ship the container at both names plus the original
# /vendor/firmware location that stays audited by the output checks.
PRODUCT_COPY_FILES += \
    vendor/meizu/m86/proprietary/vendor/firmware/libpn547_fw.so:$(TARGET_COPY_OUT_VENDOR)/firmware/libpn547_fw.so \
    vendor/meizu/m86/proprietary/vendor/firmware/libpn547_fw.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libpn547_fw.so
