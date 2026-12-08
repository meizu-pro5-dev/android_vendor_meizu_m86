#!/usr/bin/env bash
#
# Copyright (C) 2026 Meizu PRO 5 Mainline Project
# SPDX-License-Identifier: Apache-2.0
#
# Reproducible out-of-tree dual-ABI (arm64 + arm) Meson cross-build of
# AOSP external/mesa3d (Mesa 26.1.0-devel) Panfrost OpenGL ES 3.1 + EGL
# against Android NDK r27c (API 35) and AOSP external/libdrm (2.4.124).
#
# Never modifies $AOSP_DIR: copies external/mesa3d and external/libdrm
# into $WORK_DIR first.
#
# Usage:
#   AOSP_DIR=~/aosp WORK_DIR=~/mesa-build NDK_DIR=~/mesa-build/android-ndk-r27c \
#     ./build-mesa.sh
#
# Host prerequisites (Ubuntu 24.04):
#   sudo apt-get install -y ninja-build python3-venv python3-mako python3-yaml \
#     glslang-tools patchelf unzip curl pkg-config bison flex ccache \
#     llvm-18-dev libclang-18-dev libclang-cpp18-dev libclc-18-dev \
#     libllvmspirvlib-18-dev llvm-spirv-18 libelf-dev zlib1g-dev \
#     libexpat1-dev spirv-headers
#   python3 -m venv --system-site-packages "$WORK_DIR/venv"
#   "$WORK_DIR/venv/bin/pip" install 'meson>=1.5.0'
#

set -euo pipefail

AOSP_DIR="${AOSP_DIR:-$HOME/aosp}"
WORK_DIR="${WORK_DIR:-$HOME/mesa-build}"
NDK_DIR="${NDK_DIR:-$WORK_DIR/android-ndk-r27c}"
ANDROID_API="${ANDROID_API:-35}"
NDK_BIN="$NDK_DIR/toolchains/llvm/prebuilt/linux-x86_64/bin"
JOBS="${JOBS:-$(nproc)}"

if [ ! -d "$AOSP_DIR/external/mesa3d" ] || [ ! -d "$AOSP_DIR/external/libdrm" ]; then
  echo "ERROR: AOSP_DIR ($AOSP_DIR) must contain external/mesa3d and external/libdrm" >&2
  exit 1
fi
if [ ! -x "$NDK_BIN/aarch64-linux-android${ANDROID_API}-clang" ] || \
   [ ! -x "$NDK_BIN/armv7a-linux-androideabi${ANDROID_API}-clang" ]; then
  echo "ERROR: Android NDK with API ${ANDROID_API} not found at $NDK_DIR" >&2
  exit 1
fi

mkdir -p "$WORK_DIR"
export PATH="$WORK_DIR/venv/bin:$WORK_DIR/host-compiler/bin:/usr/lib/llvm-18/bin:$PATH"

# Copy sources out-of-tree so $AOSP_DIR stays completely untouched
if [ ! -d "$WORK_DIR/mesa3d-src" ]; then
  rsync -a --exclude='.git' "$AOSP_DIR/external/mesa3d/" "$WORK_DIR/mesa3d-src/"
fi
if [ ! -d "$WORK_DIR/libdrm-src" ]; then
  rsync -a --exclude='.git' "$AOSP_DIR/external/libdrm/" "$WORK_DIR/libdrm-src/"
fi

# Step 1: Build host offline compilers required by Mesa 26.1 Panfrost libpan
if [ ! -x "$WORK_DIR/host-compiler/bin/panfrost_compile" ] || \
   [ ! -x "$WORK_DIR/host-compiler/bin/mesa_clc" ] || \
   [ ! -x "$WORK_DIR/host-compiler/bin/vtn_bindgen2" ]; then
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

  echo "========== Building ${ARCH}: Mesa3D Panfrost GLES 3.1 =========="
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
    -Dvulkan-drivers= \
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
  for lib in libEGL_mesa.so libGLESv1_CM_mesa.so libGLESv2_mesa.so libgallium_dri.so; do
    local SRC
    SRC=$(readlink -f "$MESA_INST/vendor/lib/$lib")
    cp -L "$SRC" "$OUT_DIR/$lib"
    patchelf --set-soname "$lib" "$OUT_DIR/$lib"
    patchelf --remove-rpath "$OUT_DIR/$lib"
    "$NDK_BIN/llvm-strip" --strip-unneeded "$OUT_DIR/$lib"
  done
}

build_arch arm64
build_arch arm

echo "========== Dual-ABI Mesa3D Panfrost build complete =========="
echo "Outputs:"
echo "  $WORK_DIR/out-arm64/"
echo "  $WORK_DIR/out-arm/"
