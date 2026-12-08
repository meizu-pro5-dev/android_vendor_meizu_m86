# PRO 5 Production Hardware Firmware Blobs

Staged hardware firmware blobs installed into `/vendor/firmware/` by `vendor/meizu/m86/m86-vendor.mk` (`PRODUCT_COPY_FILES`). All files below are verified bit-for-bit against the connected Meizu PRO 5 stock `custom` partition (`/dev/block/sda42`) and the mainline 6.6 reference manifest.

| Relative Path (`/vendor/firmware/...`) | Bytes | SHA256 | Origin / Kernel Consumer |
| --- | ---: | --- | --- |
| `brcm/brcmfmac43455-pcie.bin` | 672,444 | `5623e7fbe3f817f026da2e568ca873860d1fb2520cfc30b47e4c4bd282be9dd9` | Stock `sda42/firmware/fw_bcmdhd_apsta.bin` (`7.45.71.0` / `7.45.71.r8` / `FWID 01-2bf6656` production APSTA, NOT `.debug1`); `brcmfmac` (`pcie.c`) |
| `brcm/brcmfmac43455-pcie.txt` | 1,603 | `eddafa96dcd656cf1af8c71fe2996aae692208621af104a03895e32c07dadeb1` | Stock `sda42/etc/wifi/bcmdhd.cal` NVRAM board profile; `brcmfmac` |
| `brcm/BCM4345C0.hcd` | 60,734 | `f451ba37fccfe5a4b1177c6b73b9817f5e1c08deadd434daab2db3b577ea4fbf` | Stock `sda42/firmware/bcm43455.hcd`; `btbcm` (`0x6119`) |
| `brcm/BCM4345C5.hcd` | 60,734 | `f451ba37fccfe5a4b1177c6b73b9817f5e1c08deadd434daab2db3b577ea4fbf` | Stock `sda42/firmware/bcm43455.hcd`; `btbcm` (`0x6606`) |
| `brcm/BCM.hcd` | 60,734 | `f451ba37fccfe5a4b1177c6b73b9817f5e1c08deadd434daab2db3b577ea4fbf` | Stock `sda42/firmware/bcm43455.hcd`; `btbcm` generic fallback |
| `brcm/BCM4349B1.hcd` | 71,717 | `251bca632d88281617a6d576136c669e4dab3fe93b7730c9eb39caf852758604` | Stock `sda42/firmware/bcm4349.hcd`; `btbcm` alternate PRO 5 BT rev |
| `s5p-mfc-v9.fw` | 535,676 | `b1586d938a6999b86992f8960ad5e892c00361ef18026acf154bb7ed6e36772e` | Stock `sda42/firmware/mfc_fw.bin`; `s5p-mfc` v9 (`s5p_mfc.c`) |
| `audience-es705-fw.bin` | 254,172 | `bbfc2f25f274df9b54fa5c5228a24d8e96406bd4eeca652f806427ec1a457ca9` | Stock `sda42/etc/firmware/audience/es705/audience-es705-fw.bin`; `snd-soc-es705` (`es705.c`) |

## Deferred (Phase 2)

- **Modem (`Shannon 333`)**: `modem.bin` (35,350,208 B in `sda42/firmware/modem.bin`, deferred to Phase 2 RIL bring-up).
