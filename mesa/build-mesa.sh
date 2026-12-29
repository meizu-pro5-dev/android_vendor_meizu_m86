#!/usr/bin/env bash
#
# Copyright (C) 2026 Meizu PRO 5 Mainline Project
# SPDX-License-Identifier: Apache-2.0
#
# Reproducible out-of-tree dual-ABI (arm64 + arm) Meson cross-build of
# Mesa3D 26.1.0-devel Panfrost OpenGL ES 3.1 + panvk-v5 Vulkan 1.3 (Midgard)
# against Android NDK r27c (API 35) and AOSP external/libdrm (2.4.124).
#
# Never modifies $AOSP_DIR: copies external/mesa3d (or clones MESA_GIT_URL)
# and external/libdrm into $WORK_DIR first, then applies open-source patches
# from ./patches/ (M1-M6a + panvk-v5 0007..0024) via `git am --3way`.
#
# Optional local-only patches (e.g. M6b under gitignored local-patches/mesa)
# can be layered without touching the open-source stack via:
#   EXTRA_PATCH_DIR=/path/to/local-patches/mesa ./build-mesa.sh
#
# Usage:
#   AOSP_DIR=~/aosp WORK_DIR=~/mesa-build NDK_DIR=~/mesa-build/android-ndk-r27c \
#     ./build-mesa.sh
#
#   # Or directly from the standalone open-source Mesa fork:
#   MESA_GIT_URL=https://github.com/meizu-pro5-dev/mesa.git MESA_GIT_REF=panvk-v5 \
#     ./build-mesa.sh
#
# Host prerequisites (Ubuntu 24.04):
#   sudo apt-get install -y ninja-build python3-venv python3-mako python3-yaml \
#     glslang-tools patchelf unzip curl pkg-config bison flex ccache \
#     llvm-18-dev libclang-18-dev libclang-cpp18-dev libclc-18-dev \
#     libllvmspirvlib-18-dev llvm-spirv-18 libelf-dev zlib1g-dev \
#     libexpat1-dev spirv-headers binutils
#   python3 -m venv --system-site-packages "$WORK_DIR/venv"
#   "$WORK_DIR/venv/bin/pip" install 'meson>=1.5.0'
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AOSP_DIR="${AOSP_DIR:-$HOME/aosp}"
WORK_DIR="${WORK_DIR:-$HOME/mesa-build}"
NDK_DIR="${NDK_DIR:-$WORK_DIR/android-ndk-r27c}"
ANDROID_API="${ANDROID_API:-35}"
NDK_BIN="$NDK_DIR/toolchains/llvm/prebuilt/linux-x86_64/bin"
JOBS="${JOBS:-$(nproc)}"
PATCH_DIR="${PATCH_DIR:-$SCRIPT_DIR/patches}"
EXTRA_PATCH_DIR="${EXTRA_PATCH_DIR:-}"
MESA_GIT_URL="${MESA_GIT_URL:-}"
MESA_GIT_REF="${MESA_GIT_REF:-panvk-v5}"
BUILD_ABIS="${BUILD_ABIS:-arm64 arm}"

if [ -z "$MESA_GIT_URL" ] && [ ! -d "$AOSP_DIR/external/mesa3d" ]; then
  echo "ERROR: AOSP_DIR ($AOSP_DIR) must contain external/mesa3d (or set MESA_GIT_URL)" >&2
  exit 1
fi
if [ ! -d "$AOSP_DIR/external/libdrm" ]; then
  echo "ERROR: AOSP_DIR ($AOSP_DIR) must contain external/libdrm" >&2
  exit 1
fi
if [ ! -x "$NDK_BIN/aarch64-linux-android${ANDROID_API}-clang" ] || \
   [ ! -x "$NDK_BIN/armv7a-linux-androideabi${ANDROID_API}-clang" ]; then
  echo "ERROR: Android NDK with API ${ANDROID_API} not found at $NDK_DIR" >&2
  exit 1
fi

mkdir -p "$WORK_DIR"
export PATH="$WORK_DIR/venv/bin:$WORK_DIR/host-compiler/bin:/usr/lib/llvm-18/bin:$PATH"

# Compute source + patch fingerprint so mesa3d-src and host-compiler rebuild
# cleanly whenever the open-source patch series or EXTRA_PATCH_DIR changes.
collect_patches() {
  local dir="$1"
  if [ -n "$dir" ] && [ -d "$dir" ]; then
    find "$dir" -maxdepth 1 -name '*.patch' -print | LC_ALL=C sort
  fi
}

PUB_PATCHES=()
if [ -z "$MESA_GIT_URL" ]; then
  while IFS= read -r p; do
    [ -n "$p" ] && PUB_PATCHES+=("$p")
  done < <(collect_patches "$PATCH_DIR")
fi

EXTRA_PATCHES=()
while IFS= read -r p; do
  [ -n "$p" ] && EXTRA_PATCHES+=("$p")
done < <(collect_patches "$EXTRA_PATCH_DIR")

BASE_DESC="aosp-mesa3d"
if [ -n "$MESA_GIT_URL" ]; then
  BASE_DESC="git:${MESA_GIT_URL}@${MESA_GIT_REF}"
elif [ -d "$AOSP_DIR/external/mesa3d/.git" ] || [ -f "$AOSP_DIR/external/mesa3d/.git" ]; then
  BASE_DESC="aosp-mesa3d:$(git -C "$AOSP_DIR/external/mesa3d" rev-parse HEAD 2>/dev/null || echo unknown)"
fi

STACK_HASH="$(
  {
    printf '%s\n' "$BASE_DESC"
    for p in "${PUB_PATCHES[@]}" "${EXTRA_PATCHES[@]}"; do
      sha256sum "$p"
    done
  } | sha256sum | awk '{print $1}'
)"

# Prepare clean out-of-tree mesa3d-src + apply patches (never modifies $AOSP_DIR)
SRC_STAMP="$WORK_DIR/mesa3d-src/.m86_stack_sha256"
if [ ! -f "$SRC_STAMP" ] || [ "$(cat "$SRC_STAMP" 2>/dev/null)" != "$STACK_HASH" ]; then
  echo "========== Step 0: Preparing patched Mesa source tree (hash ${STACK_HASH:0:12}) =========="
  rm -rf "$WORK_DIR/mesa3d-src"
  if [ -n "$MESA_GIT_URL" ]; then
    git clone --depth=1 --branch "$MESA_GIT_REF" "$MESA_GIT_URL" "$WORK_DIR/mesa3d-src"
  else
    rsync -a --exclude='.git' "$AOSP_DIR/external/mesa3d/" "$WORK_DIR/mesa3d-src/"
    git -C "$WORK_DIR/mesa3d-src" init -q
    git -C "$WORK_DIR/mesa3d-src" config user.name "m86-mesa-build"
    git -C "$WORK_DIR/mesa3d-src" config user.email "m86@meizu-pro5-dev.local"
    git -C "$WORK_DIR/mesa3d-src" add -A
    git -C "$WORK_DIR/mesa3d-src" commit -qm "base: AOSP external/mesa3d ($BASE_DESC)"
  fi

  git -C "$WORK_DIR/mesa3d-src" config user.name "m86-mesa-build"
  git -C "$WORK_DIR/mesa3d-src" config user.email "m86@meizu-pro5-dev.local"

  for p in "${PUB_PATCHES[@]}"; do
    echo "  [open-source] git am $(basename "$p")"
    git -C "$WORK_DIR/mesa3d-src" am --3way -q "$p"
  done
  for p in "${EXTRA_PATCHES[@]}"; do
    echo "  [local-extra] git am $(basename "$p")"
    git -C "$WORK_DIR/mesa3d-src" am --3way -q "$p"
  done
  printf '%s\n' "$STACK_HASH" > "$SRC_STAMP"
else
  echo "========== Step 0: Reusing patched Mesa source tree (hash ${STACK_HASH:0:12}) =========="
fi

if [ ! -d "$WORK_DIR/libdrm-src" ]; then
  rsync -a --exclude='.git' "$AOSP_DIR/external/libdrm/" "$WORK_DIR/libdrm-src/"
fi

# Step 1: Build host offline compilers required by Mesa 26.1 Panfrost libpan
# Rebuild automatically whenever the Mesa patch stack hash changes so precompiled
# built-in shaders always pick up our Midgard compiler improvements.
HOST_STAMP="$WORK_DIR/host-compiler/.m86_stack_sha256"
if [ ! -x "$WORK_DIR/host-compiler/bin/panfrost_compile" ] || \
   [ ! -x "$WORK_DIR/host-compiler/bin/mesa_clc" ] || \
   [ ! -x "$WORK_DIR/host-compiler/bin/vtn_bindgen2" ] || \
   [ ! -f "$HOST_STAMP" ] || \
   [ "$(cat "$HOST_STAMP" 2>/dev/null)" != "$STACK_HASH" ]; then
  echo "========== Step 1: Building host mesa_clc + panfrost_compile =========="
  rm -rf "$WORK_DIR/build-host-compiler" "$WORK_DIR/host-compiler"
  meson setup "$WORK_DIR/build-host-compiler" "$WORK_DIR/mesa3d-src" \
    -Dprefix="$WORK_DIR/host-compiler" \
    -Dbuildtype=release \
    -Dstrip=true \
    -Dplatforms= \
    -Dgallium-drivers= \
    -Dvulkan-drivers= \
    -Dglx=disabled \
    -Degl=disabled \
    -Dgbm=disabled \
    -Dopengl=false \
    -Dgles1=disabled \
    -Dgles2=disabled \
    -Dtools=panfrost \
    -Dmesa-clc=enabled \
    -Dinstall-mesa-clc=true \
    -Dinstall-precomp-compiler=true \
    -Dxmlconfig=disabled \
    -Dexpat=disabled \
    -Dzstd=disabled
  ninja -C "$WORK_DIR/build-host-compiler" -j"$JOBS"
  meson install -C "$WORK_DIR/build-host-compiler"
  printf '%s\n' "$STACK_HASH" > "$HOST_STAMP"
fi

# Step 2: Generate Meson cross-compilation files (arm64 includes Exynos 7420 Cortex-A53 errata)
cat << CROSS_EOF > "$WORK_DIR/cross-arm64.ini"
[constants]
ndk_bin = '$NDK_BIN'

[binaries]
c = ['ccache', ndk_bin / 'aarch64-linux-android${ANDROID_API}-clang', '-mfix-cortex-a53-835769']
cpp = ['ccache', ndk_bin / 'aarch64-linux-android${ANDROID_API}-clang++', '-mfix-cortex-a53-835769', '-fno-exceptions', '-fno-unwind-tables', '-fno-asynchronous-unwind-tables', '--start-no-unused-arguments', '-static-libstdc++', '--end-no-unused-arguments']
ar = ndk_bin / 'llvm-ar'
strip = ndk_bin / 'llvm-strip'
c_ld = 'lld'
cpp_ld = 'lld'
pkg-config = 'pkg-config'

[built-in options]
c_link_args = ['-Wl,--fix-cortex-a53-843419']
cpp_link_args = ['-Wl,--fix-cortex-a53-843419']

[properties]
pkg_config_libdir = '$WORK_DIR/sysroot-arm64/lib/pkgconfig'
needs_exe_wrapper = true

[host_machine]
system = 'android'
cpu_family = 'aarch64'
cpu = 'armv8'
endian = 'little'
CROSS_EOF

cat << CROSS_EOF > "$WORK_DIR/cross-arm.ini"
[constants]
ndk_bin = '$NDK_BIN'

[binaries]
c = ['ccache', ndk_bin / 'armv7a-linux-androideabi${ANDROID_API}-clang']
cpp = ['ccache', ndk_bin / 'armv7a-linux-androideabi${ANDROID_API}-clang++', '-fno-exceptions', '-fno-unwind-tables', '-fno-asynchronous-unwind-tables', '--start-no-unused-arguments', '-static-libstdc++', '--end-no-unused-arguments']
ar = ndk_bin / 'llvm-ar'
strip = ndk_bin / 'llvm-strip'
c_ld = 'lld'
cpp_ld = 'lld'
pkg-config = 'pkg-config'

[properties]
pkg_config_libdir = '$WORK_DIR/sysroot-arm/lib/pkgconfig'
needs_exe_wrapper = true

[host_machine]
system = 'android'
cpu_family = 'arm'
cpu = 'armv7a'
endian = 'little'
CROSS_EOF

build_arch() {
  local ARCH="$1"
  local CROSS="$WORK_DIR/cross-${ARCH}.ini"
  local SYSROOT="$WORK_DIR/sysroot-${ARCH}"
  local LIBDRM_BUILD="$WORK_DIR/build-libdrm-${ARCH}"
  local MESA_BUILD="$WORK_DIR/build-mesa-${ARCH}"
  local MESA_INST="$WORK_DIR/install-mesa-${ARCH}"
  local OUT_DIR="$WORK_DIR/out-${ARCH}"

  echo "========== Building ${ARCH}: libdrm (from AOSP external/libdrm) =========="
  rm -rf "$SYSROOT" "$LIBDRM_BUILD"
  mkdir -p "$SYSROOT/lib/pkgconfig"

  cat << ZLIB_PC > "$SYSROOT/lib/pkgconfig/zlib.pc"
prefix=/usr
exec_prefix=\${prefix}
libdir=\${exec_prefix}/lib
includedir=\${prefix}/include

Name: zlib
Description: Android NDK LLNDK zlib
Version: 1.3.1
Libs: -lz
ZLIB_PC

  meson setup "$LIBDRM_BUILD" "$WORK_DIR/libdrm-src" \
    --cross-file "$CROSS" \
    --prefix="$SYSROOT" \
    --libdir=lib \
    -Dbuildtype=release \
    -Dintel=disabled \
    -Dradeon=disabled \
    -Damdgpu=disabled \
    -Dnouveau=disabled \
    -Dvmwgfx=disabled \
    -Domap=disabled \
    -Dexynos=disabled \
    -Dfreedreno=disabled \
    -Dtegra=disabled \
    -Dvc4=disabled \
    -Detnaviv=disabled \
    -Dcairo-tests=disabled \
    -Dman-pages=disabled \
    -Dvalgrind=disabled \
    -Dtests=false \
    -Dinstall-test-programs=false \
    -Dudev=false
  ninja -C "$LIBDRM_BUILD" -j"$JOBS"
  meson install -C "$LIBDRM_BUILD"

  local REAL_LIBDRM
  REAL_LIBDRM=$(readlink -f "$SYSROOT/lib/libdrm.so")
  patchelf --set-soname libdrm.so "$REAL_LIBDRM"
  if [ "$REAL_LIBDRM" != "$SYSROOT/lib/libdrm.so" ]; then
    rm -f "$SYSROOT/lib/libdrm.so" "$SYSROOT/lib/libdrm.so.2"
    mv "$REAL_LIBDRM" "$SYSROOT/lib/libdrm.so"
  fi

  echo "========== Building ${ARCH}: Mesa3D Panfrost GLES 3.1 + panvk-v5 Vulkan 1.3 =========="
  rm -rf "$MESA_BUILD" "$MESA_INST" "$OUT_DIR"
  meson setup "$MESA_BUILD" "$WORK_DIR/mesa3d-src" \
    --cross-file "$CROSS" \
    --prefix=/vendor \
    --libdir=lib \
    -Dbuildtype=release \
    -Dstrip=true \
    -Dplatforms=android \
    -Dplatform-sdk-version="${ANDROID_API}" \
    -Dandroid-stub=true \
    -Dandroid-libbacktrace=disabled \
    -Dandroid-libperfetto=disabled \
    -Dgallium-drivers=panfrost \
    -Dvulkan-drivers=panfrost \
    -Dopengl=false \
    -Dgles1=enabled \
    -Dgles2=enabled \
    -Degl=enabled \
    -Dglx=disabled \
    -Dglvnd=disabled \
    -Dgbm=disabled \
    -Dllvm=disabled \
    -Dshared-llvm=disabled \
    -Dexpat=disabled \
    -Dxmlconfig=disabled \
    -Dzstd=disabled \
    -Dzlib=enabled \
    -Dlibunwind=disabled \
    -Dlmsensors=disabled \
    -Dvalgrind=disabled \
    -Dgallium-va=disabled \
    -Dgallium-mediafoundation=disabled \
    -Degl-lib-suffix=_mesa \
    -Dgles-lib-suffix=_mesa \
    -Dunversion-libgallium=true \
    -Dshader-cache=enabled \
    -Dmesa-clc=system \
    -Dprecomp-compiler=system
  ninja -C "$MESA_BUILD" -j"$JOBS"
  DESTDIR="$MESA_INST" meson install -C "$MESA_BUILD"

  mkdir -p "$OUT_DIR"
  local pair src_lib dst_lib SRC
  for pair in \
    "libEGL_mesa.so:libEGL_mesa.so" \
    "libGLESv1_CM_mesa.so:libGLESv1_CM_mesa.so" \
    "libGLESv2_mesa.so:libGLESv2_mesa.so" \
    "libgallium_dri.so:libgallium_dri.so" \
    "libvulkan_panfrost.so:vulkan.exynos7420.so"; do
    src_lib="${pair%%:*}"
    dst_lib="${pair##*:}"
    SRC=$(readlink -f "$MESA_INST/vendor/lib/$src_lib")
    cp -L "$SRC" "$OUT_DIR/$dst_lib"
    # Strip BEFORE in-place ELF metadata cleanup, and NEVER let patchelf
    # append a relocated PT_LOAD segment (which llvm-strip / Bionic can misalign).
    "$NDK_BIN/llvm-strip" --strip-unneeded "$OUT_DIR/$dst_lib"
    python3 - "$OUT_DIR/$dst_lib" "$dst_lib" <<'PY'
import pathlib, struct, sys

elf_path = pathlib.Path(sys.argv[1])
new_soname = sys.argv[2]
data = bytearray(elf_path.read_bytes())
assert data[:4] == b"\x7fELF", f"Not ELF: {elf_path}"
is64 = (data[4] == 2)
e_phoff = struct.unpack_from("<Q" if is64 else "<I", data, 32 if is64 else 28)[0]
e_phentsize, e_phnum = struct.unpack_from("<HH", data, 54 if is64 else 42)

loads = []
dyn_off = dyn_sz = 0
for i in range(e_phnum):
    off = e_phoff + i * e_phentsize
    if is64:
        pt, pf, po, pv, pp, pfs, pms, pa = struct.unpack_from("<IIQQQQQQ", data, off)
    else:
        pt, po, pv, pp, pfs, pms, pf, pa = struct.unpack_from("<IIIIIIII", data, off)
    if pt == 1:
        assert (pv % 4096) == (po % 4096), f"{elf_path}: PT_LOAD#{i} 4K misaligned (vaddr=0x{pv:x}, off=0x{po:x})"
        if pa > 0:
            assert (pv % pa) == (po % pa), f"{elf_path}: PT_LOAD#{i} align=0x{pa:x} misaligned (vaddr=0x{pv:x}, off=0x{po:x})"
        loads.append((pv, po, pfs))
    elif pt == 2:
        dyn_off, dyn_sz = po, pfs

def v2o(va: int) -> int:
    for pv, po, pf in loads:
        if pv <= va < pv + pf:
            return po + (va - pv)
    raise ValueError(f"{elf_path}: unmapped VA 0x{va:x}")

entsz = 16 if is64 else 8
fmt = "<QQ" if is64 else "<II"
entries = []
dt = {}
for p in range(0, dyn_sz, entsz):
    tag, val = struct.unpack_from(fmt, data, dyn_off + p)
    entries.append((tag, val))
    if tag == 0:
        break
    dt[tag] = val

strtab_off = v2o(dt[5])  # DT_STRTAB

# 1) Patch DT_SONAME strictly in-place inside .dynstr (zero PT_LOAD changes)
if 14 in dt:
    soname_off = strtab_off + dt[14]
    end = data.find(b"\x00", soname_off)
    old_soname = bytes(data[soname_off:end]).decode("ascii")
    if old_soname != new_soname:
        new_bytes = new_soname.encode("ascii")
        assert len(new_bytes) <= len(old_soname), (
            f"{elf_path}: cannot patch SONAME in-place ('{new_soname}' > '{old_soname}')"
        )
        data[soname_off : soname_off + len(new_bytes)] = new_bytes
        for z in range(soname_off + len(new_bytes), end):
            data[z] = 0

# 2) Strip DT_RPATH (15) and DT_RUNPATH (29) strictly in-place from PT_DYNAMIC
kept = [(t, v) for (t, v) in entries if t not in (0, 15, 29)]
total_slots = dyn_sz // entsz
for idx in range(total_slots):
    t, v = kept[idx] if idx < len(kept) else (0, 0)
    struct.pack_into(fmt, data, dyn_off + idx * entsz, t, v)

# 3) Verify Bionic PT_LOAD view: exact SONAME, zero RPATH/RUNPATH, valid DT_VERNEED
needed = []
soname_chk = None
for idx in range(total_slots):
    t, v = struct.unpack_from(fmt, data, dyn_off + idx * entsz)
    if t == 0:
        break
    assert t not in (15, 29), f"{elf_path}: RPATH/RUNPATH remained!"
    if t == 1:
        e = data.find(b"\x00", strtab_off + v)
        needed.append(bytes(data[strtab_off + v : e]).decode("ascii"))
    elif t == 14:
        e = data.find(b"\x00", strtab_off + v)
        soname_chk = bytes(data[strtab_off + v : e]).decode("ascii")

assert soname_chk == new_soname, f"{elf_path}: SONAME mismatch ({soname_chk} != {new_soname})"
if 0x6ffffffe in dt and 0x6fffffff in dt:
    pos = v2o(dt[0x6ffffffe])
    for _ in range(dt[0x6fffffff]):
        vn_ver, vn_cnt, vn_file, vn_aux, vn_next = struct.unpack_from("<HHIII", data, pos)
        e = data.find(b"\x00", strtab_off + vn_file)
        vf = bytes(data[strtab_off + vn_file : e]).decode("ascii")
        assert vf in needed, f"{elf_path}: VERNEED '{vf}' not in DT_NEEDED {needed}"
        if vn_next == 0:
            break
        pos += vn_next

elf_path.write_bytes(data)
PY
  done
}

for arch in $BUILD_ABIS; do
  build_arch "$arch"
done

# Emit reproducible BUILD_MANIFEST.txt
MANIFEST="$WORK_DIR/BUILD_MANIFEST.txt"
{
  echo "# Meizu PRO 5 (m86) Mesa3D Panfrost GLES 3.1 + panvk-v5 Vulkan 1.3 Build Manifest"
  echo "base_source: $BASE_DESC"
  echo "stack_sha256: $STACK_HASH"
  echo "ndk: $(basename "$NDK_DIR") (android_api=${ANDROID_API})"
  echo "open_source_patches: ${#PUB_PATCHES[@]}"
  echo "local_extra_patches: ${#EXTRA_PATCHES[@]}"
  if [ "${#EXTRA_PATCHES[@]}" -gt 0 ]; then
    echo "WARNING: local_extra_patches applied — DO NOT commit these binaries to public repositories!"
  fi
  echo ""
  echo "## Output Binaries (SHA256)"
  for arch in $BUILD_ABIS; do
    for lib in libEGL_mesa.so libGLESv1_CM_mesa.so libGLESv2_mesa.so libgallium_dri.so vulkan.exynos7420.so; do
      f="$WORK_DIR/out-${arch}/${lib}"
      [ -f "$f" ] || continue
      sz=$(stat -c%s "$f" 2>/dev/null || stat -f%z "$f")
      sha=$(sha256sum "$f" | awk '{print $1}')
      printf '%s  %10s  %s/%s\n' "$sha" "$sz" "$arch" "$lib"
    done
  done
} > "$MANIFEST"

echo "========== Dual-ABI Mesa3D Panfrost + panvk-v5 build complete =========="
cat "$MANIFEST"
