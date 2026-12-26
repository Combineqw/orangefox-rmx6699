#
# Copyright (C) 2025-2026 The Android Open Source Project
# Copyright (C) 2026 The OrangeFox Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/realme/rmx6699

# Inherit from device.mk configuration
$(call inherit-product, $(DEVICE_PATH)/device.mk)

# Device identifier (realme GT8 CN / RMX6699 / RE6400L1)
PRODUCT_DEVICE          := rmx6699
PRODUCT_NAME            := twrp_rmx6699
PRODUCT_BRAND           := realme
PRODUCT_MANUFACTURER    := realme
PRODUCT_MODEL           := realme GT8
PRODUCT_GMS_CLIENTID_BASE := android-oplus

# Status bar / cutout geometry (1264x2780 panel)
TW_STATUS_ICONS_ALIGN   := center
TW_Y_OFFSET             := 111
TW_H_OFFSET             := -111
