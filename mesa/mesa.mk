#
# Copyright (C) 2026 Meizu PRO 5 Mainline Project
# SPDX-License-Identifier: Apache-2.0
#
# Dual-ABI (arm64 + arm) Mesa3D Panfrost OpenGL ES 3.1 stack for
# Meizu PRO 5 (m86 / Exynos 7420 / Mali-T760 MP8 Midgard).
#

# Mesa EGL/GLESv1/GLESv2 + Panfrost Gallium DRI + AOSP vendor libdrm
PRODUCT_PACKAGES += \
    libEGL_mesa \
    libGLESv1_CM_mesa \
    libGLESv2_mesa \
    libgallium_dri \
    libdrm

# Mesa Panfrost EGL / OpenGL ES 3.1 vendor properties
# (ro.opengles.version=196609 == 0x30001 == OpenGL ES 3.1)
PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware.egl=mesa \
    ro.opengles.version=196609 \
    debug.hwui.renderer=skiagl \
    ro.gfx.angle.supported=false
