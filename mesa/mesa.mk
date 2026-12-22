#
# Copyright (C) 2026 Meizu PRO 5 Mainline Project
# SPDX-License-Identifier: Apache-2.0
#
# Dual-ABI (arm64 + arm) Mesa3D Panfrost OpenGL ES 3.1 + panvk-v5 Vulkan 1.3
# graphics stack for Meizu PRO 5 (m86 / Exynos 7420 / Mali-T760 MP8 Midgard).
#

# Mesa EGL/GLESv1/GLESv2 + Panfrost Gallium DRI + panvk-v5 Vulkan 1.3 + AOSP vendor libdrm
PRODUCT_PACKAGES += \
    libEGL_mesa \
    libGLESv1_CM_mesa \
    libGLESv2_mesa \
    libgallium_dri \
    vulkan.exynos7420 \
    libdrm

# Single build-time renderer toggle (default: full-stack Vulkan 1.3; set false for GLES 3.1 fallback)
M86_USE_VULKAN_RENDERER ?= true

# Mesa Panfrost EGL / OpenGL ES 3.1 + panvk-v5 Vulkan 1.3 vendor properties
# (ro.opengles.version=196609 == 0x30001 == OpenGL ES 3.1)
PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware.egl=mesa \
    ro.hardware.vulkan=exynos7420 \
    ro.opengles.version=196609 \
    ro.gfx.angle.supported=false

ifeq ($(M86_USE_VULKAN_RENDERER),true)
PRODUCT_VENDOR_PROPERTIES += \
    debug.hwui.renderer=skiavk \
    debug.renderengine.backend=skiavkthreaded
else
PRODUCT_VENDOR_PROPERTIES += \
    debug.hwui.renderer=skiagl \
    debug.renderengine.backend=skiaglthreaded
endif
