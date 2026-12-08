# PRO 5 Required Hardware Firmware Files (Populate Locally)

Only place hardware firmware blobs that cannot be built from open-source code here:

1. **Wi-Fi (`BCM43455` PCIe)**: `brcm/fw_bcmdhd_apsta.bin` (`7.45.71.r8` / `FWID 01-2bf6656`) + NVRAM txt
2. **Bluetooth (`BCM4345C0`)**: BT `.hcd` patchram firmware
3. **Video Codec (`s5p-mfc` v9)**: `s5p-mfc-v9.fw` (extracted from `/dev/sda42` / `pro5-mainline-workspace`)
4. **Audio DSP (`ES705`)**: Audience ES705 firmware (if voice/DHWPT DSP path is enabled)
5. **Modem (`Shannon 333`)**: `modem.bin` (Phase 2 / RIL bring-up)
