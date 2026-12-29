# Mesa 26.1.0-devel Midgard (`v5` / Mali-T760) Open-Source Patch Stack

All patches in this directory are **100% lossless** (no forced `highp` precision downgrades) and **MIT-licensed** generic hardware/Android improvements for ARM Mali Midgard (`PAN_ARCH == 5`, Mali-T760/T860/T880).

## Patch Sequence (24 commits, `git am --3way` ready)

### Stage 1: Panfrost GLES 3.1 + Midgard Compiler Foundation (`0001`–`0006`)
1. `0001-panfrost-enable-AMD_gpu_shader_half_float-on-GLES31.patch` — Expose `GL_AMD_gpu_shader_half_float` on ES 3.1 + safe FP16 `ddx`/`ddy` lowering.
2. `0002-disk_cache-android-per-app-fallback-when-blob-cache-inactive.patch` — Android per-app 64 MiB disk shader cache fallback when EGL `FileBlobCache` is inactive.
3. `0003-panfrost-midgard-tier3-compiler-opts.patch` — Lossless Midgard NIR loop/LICM/CSE passes, native `TEX.f16` folding, uniform loop unswitching + `FRCP`/`FRSQ` hoisting, Gallium uniform-keyed FS specialization.
4. `0004-panfrost-lazy-bo-allocation-and-on-chip-msaa-resolve.patch` — Lazy MSAA/ZS BO allocation, 64 MiB BO cache ceiling, on-chip hardware `MALI_MSAA_AVERAGE` resolve, early ancillary invalidation.
5. `0005-panfrost-midgard-r22p0-ra-and-subreg-packing.patch` — `r22p0`-inspired 24/48-perm sub-register packing, mixed FP16/FP32 packing, `R0` writeout liveness leak fix, 8x8 squeeze-matrix RA, zero-TLS `LD_UBO` rematerialization, LDST scoreboard & read-bank conflict avoidance (`MIDGARD_RA_LEGACY=1` escape hatch).
6. `0006-glsl-accept-version-320-es-as-310-es-on-es31-drivers.patch` — Accept `#version 320 es` shaders as GLSL ES 3.10 on ES 3.1-only drivers while honestly reporting GLES 3.1.

### Stage 2: `panvk-v5` Vulkan 1.3 Driver & Lossless Performance Waves (`0007`–`0024`)
Preserves all original development commits verbatim on top of Stage 1:
- `0007`–`0015`: Midgard `PAN_ARCH == 5` Vulkan core bring-up, compiler fixes, tilebuffer input attachments, 2 GPU queues, Android AHB/DMA-BUF WSI.
- `0016`: Vulkan 1.3 promotion with spec-compliant `subgroupSize=1` lowering.
- `0017`–`0021`: Wave 1–5 lossless CPU/GPU performance optimizations (per-batch BO tracking, UBO `u0..u15` + 16B `vec4` vectorization, 4-slot tiler heap ring, AFBC + CRC transaction elimination, float-only `RelaxedPrecision` FP16, `VkPipelineCache` incremental serialization, tilebuffer hazard fix, dry-run-gated zero-loop cold spill to unlock 128 threads/core, read-only stencil scissor tightening).
- `0022`: JM queue submit fix preserving wait semaphores on zero-batch / empty-cmdbuf submits (fixes Android HWUI `dequeue_fence` / `fenceWait` drop and scroll tearing).
- `0023`: Align `panvk_vX_shader.c::lower_load_push_consts()` `nir_opt_peephole_select` with Midgard's fragment guard (`limit=6, expensive_alu_ok=false` for `PAN_ARCH <= 5 && MESA_SHADER_FRAGMENT`), preventing premature branch flattening before `midgard_compile_shader_nir()` (eliminates 21/22 1-thread fragment shaders in HyperOS 4 Impeller and ~2× faster GPU fragment passes).

- `0024`: Enforce source operand bitsize alignment (`min_alignment` + `found_class` + bound promotion to 16) in `midgard_ra.c::build_ra_state()` and trim `mir_spill_register()` `v_mov` mask to `write_mask`, preventing `r22p0` sub-register packing from placing spilled 16-bit FP16 values at odd 2-byte offsets (`offset_swizzle` truncation in release builds — fixes HyperOS 4 Control Center pure-white slider backgrounds).

## Upstream Acknowledgements

`panvk-v5` Midgard architecture bring-up and compiler fixes build upon prior open-source community work:
- **LucasParnell/Ame** (`panvk` Midgard `v5` bring-up architecture & descriptor plumbing)
- **Knifethrower/malisx2-midgard** (Midgard Vulkan compiler & CTS fixes)

## Rebuilding

Run `vendor/meizu/m86/mesa/build-mesa.sh`. Optional local-only patches (never committed to open-source repositories) can be layered via `EXTRA_PATCH_DIR=<dir>`.
