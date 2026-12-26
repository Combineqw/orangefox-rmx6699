#
# Copyright (C) 2025-2026 The Android Open Source Project
# Copyright (C) 2025-2026 kmiit (twrp_device_oplus_sm87xx)
# Copyright (C) 2026 The OrangeFox Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
# SPDX-License-Identifier: GPL-3.0-or-later
#

DEVICE_PATH := device/realme/rmx6699

# Building with OrangeFox / minimal manifest
ALLOW_MISSING_DEPENDENCIES                      := true
BUILD_BROKEN_DUP_RULES                          := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES    := true

BUILD_BROKEN_NINJA_USES_ENV_VARS    += RTIC_MPGEN
BUILD_BROKEN_PLUGIN_VALIDATION      := soong-libaosprecovery_defaults soong-libguitwrp_defaults soong-libminuitwrp_defaults soong-vold_defaults

# Architecture (Snapdragon 8 Elite / SM8750 / sun)
TARGET_ARCH                 := arm64
TARGET_ARCH_VARIANT         := armv8-a
TARGET_CPU_ABI              := arm64-v8a
TARGET_CPU_VARIANT          := oryon

# A/B & Virtual A/B partitions
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS := \
    boot \
    init_boot \
    vendor_boot \
    dtbo \
    odm \
    product \
    system \
    system_ext \
    system_dlkm \
    vbmeta \
    vbmeta_system \
    vbmeta_vendor \
    vendor \
    vendor_dlkm

# OPlus / realme dynamic partitions
AB_OTA_PARTITIONS += \
    my_bigball \
    my_carrier \
    my_company \
    my_engineering \
    my_heytap \
    my_manifest \
    my_preload \
    my_product \
    my_region \
    my_stock

# Bootloader / Platform
PRODUCT_PLATFORM                := sun
TARGET_BOOTLOADER_BOARD_NAME    := sun
TARGET_NO_BOOTLOADER            := true
TARGET_BOARD_PLATFORM           := sm87xx
QCOM_BOARD_PLATFORMS            += sm87xx

# Crypto (KeyMint + NXP StrongBox eSE / OMAPI / Weaver)
BOARD_USES_METADATA_PARTITION   := true
TW_INCLUDE_CRYPTO               := true
TW_INCLUDE_CRYPTO_FBE           := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
TW_USE_FSCRYPT_POLICY           := 2
TW_INCLUDE_OMAPI                := true

# Debug
TARGET_USES_LOGD                := true
TWRP_INCLUDE_LOGCAT             := true
TARGET_RECOVERY_DEVICE_MODULES  += debuggerd strace
RECOVERY_BINARY_SOURCE_FILES    += $(TARGET_OUT_EXECUTABLES)/debuggerd
RECOVERY_BINARY_SOURCE_FILES    += $(TARGET_OUT_EXECUTABLES)/strace

# File systems
TARGET_USERIMAGES_USE_F2FS      := true
TARGET_USES_MKE2FS              := true
TW_USE_DMCTL                    := true

# Init (realme GT8 CN / prjname 25600 / RE6400L1 / RMX6699)
TARGET_INIT_VENDOR_LIB          := //$(DEVICE_PATH):libinit_realme_rmx6699
TARGET_RECOVERY_DEVICE_MODULES  += libinit_realme_rmx6699

# Kernel & boot header (verified on live rmx6699 recovery_a: header v4, 4096, 100 MiB)
BOARD_KERNEL_IMAGE_NAME         := Image
BOARD_BOOT_HEADER_VERSION       := 4
BOARD_KERNEL_PAGESIZE           := 4096
BOARD_MKBOOTIMG_ARGS            += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS            += --pagesize $(BOARD_KERNEL_PAGESIZE)
BOARD_RAMDISK_USE_LZ4           := true
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true

# Partitions (verified from SM87xx reference & live RMX6699_17.0.2.301)
BOARD_PROPERTY_OVERRIDES_SPLIT_ENABLED      := true
BOARD_RECOVERYIMAGE_PARTITION_SIZE          := 0x6400000

BOARD_SUPER_PARTITION_SIZE                  := 15569256448
BOARD_SUPER_PARTITION_GROUPS                := qti_dynamic_partitions
BOARD_QTI_DYNAMIC_PARTITIONS_SIZE           := 15565062144
BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST := system system_ext product vendor vendor_dlkm odm
BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST += my_bigball my_carrier my_company my_engineering my_heytap my_manifest my_preload my_product my_region my_stock

BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_ODM             := odm
TARGET_COPY_OUT_VENDOR          := vendor

# Recovery & Tools
TARGET_RECOVERY_PIXEL_FORMAT    := RGBX_8888
TARGET_OTA_ASSERT_DEVICE        := RMX6699,RE6400L1,OP64E1L1,rmx6699
TW_INCLUDE_FASTBOOTD            := true
TW_ENABLE_ALL_PARTITION_TOOLS   := true
TW_INCLUDE_7ZA                  := true
TW_INCLUDE_REPACKTOOLS          := true
TW_INCLUDE_RESETPROP            := true
TW_INCLUDE_LIBRESETPROP         := true
TW_INCLUDE_LPDUMP               := true
TW_INCLUDE_LPTOOLS              := true
TW_USE_TOOLBOX                  := true
TW_INCLUDE_ZSTD                 := true

# Display (physical panel 1264 x 2780 @ 480 dpi)
TW_BRIGHTNESS_PATH              := /sys/class/backlight/panel0-backlight/brightness
TW_DEFAULT_BRIGHTNESS           := 1000
TW_MAX_BRIGHTNESS               := 2047
TW_FRAMERATE                    := 120
TW_SCREEN_BLANK_ON_BOOT         := true
TW_NO_SCREEN_BLANK              := true
TW_THEME                        := portrait_hdpi

# File system extras
RECOVERY_SDCARD_ON_DATA         := true
TW_ENABLE_FS_COMPRESSION        := true
TW_INCLUDE_FUSE_EXFAT           := true
TW_INCLUDE_FUSE_NTFS            := true
TW_INCLUDE_NTFS_3G              := true
TW_NO_EXFAT_FUSE                := true

# Anti-rollback placeholder versions; overridden at boot by override-spl.sh
# (which reads /my_manifest/build.prop LAST so RMX6699_17.0.2.301+ reports
# ro.vendor.build.security_patch=2026-12-01 instead of stale vendor 2026-11-01).
PLATFORM_VERSION                := 99.87.36
PLATFORM_VERSION_LAST_STABLE    := $(PLATFORM_VERSION)
PLATFORM_SECURITY_PATCH         := 2099-12-31
VENDOR_SECURITY_PATCH           := $(PLATFORM_SECURITY_PATCH)
TW_DEVICE_VERSION               := RMX6699

# Verified Boot (verified on stock RMX6699 17.0.1.200 recovery.img: rollback_index=1, loc=0, flags=0)
# The GitHub Actions workflow also runs avbtool info_image / add_hash_footer safety check
# to guarantee the output recovery.img carries rollback_index=1.
BOARD_AVB_ENABLE                                := true
BOARD_AVB_RECOVERY_ROLLBACK_INDEX               := 1
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION      := 0

# Vibrator (qcom-hv-haptics / OPlus AIDL vibrator HAL)
TW_SUPPORT_INPUT_AIDL_HAPTICS   := true

# Other TWRP configurations
TARGET_RECOVERY_QCOM_RTC_FIX            := true
TW_CUSTOM_CPU_TEMP_PATH                 := "/sys/class/thermal/thermal_zone45/temp"
TW_EXCLUDE_APEX                         := true
TW_EXCLUDE_DEFAULT_USB_INIT             := true
TW_DEFAULT_LANGUAGE                     := zh_CN
TW_EXTRA_LANGUAGES                      := true
TW_LOAD_VENDOR_MODULES                  := "adsp_loader_dlkm.ko oplus_chg_v2.ko stm_st54se_gpio.ko nxp-nci.ko"
TW_LOAD_VENDOR_MODULES_EXCLUDE_GKI      := true
TW_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID  := true
TW_NO_NETWORK                           := true

# OrangeFox Recovery variables (placed in BoardConfig.mk per official fox_16.0 reference
# so both Make and orangefox_soong_config.mk see them reliably).
#
# Screen height scaled to portrait_hdpi's 1080px reference width:
# 2780 * 1080 / 1264 = 2375.3 -> 2376
OF_SCREEN_H                             := 2376
OF_STATUS_H                             := 112
OF_STATUS_INDENT_LEFT                   := 64
OF_STATUS_INDENT_RIGHT                  := 64
OF_HIDE_NOTCH                           := 1
OF_CLOCK_POS                            := 1

OF_AB_DEVICE_WITH_RECOVERY_PARTITION    := 1
OF_USE_DMCTL                            := 1
OF_USE_AIDL_BOOT_CONTROL                := 1
OF_ENABLE_HAPTICS                       := 1
OF_ENABLE_ALL_PARTITION_TOOLS           := 1
OF_FORCE_DATA_FORMAT_F2FS               := 1
OF_WIPE_METADATA_AFTER_DATAFORMAT       := 1
OF_DYNAMIC_FULL_SIZE                    := 15569256448
OF_DISPLAY_FORMAT_FILESYSTEMS_DEBUG_INFO := 1
OF_NO_RELOAD_AFTER_DECRYPTION           := 1
OF_NO_TREBLE_COMPATIBILITY_CHECK        := 1
OF_USE_LZ4_COMPRESSION                  := 1
OF_ALLOW_EARLY_SETTINGS_LOAD            := 1
OF_SETTINGS_ROOT_DIRECTORY              := /data/recovery
OF_MISCELLANEOUS_ROOT_DIRECTORY         := /sdcard
OF_QUICK_BACKUP_LIST                    := /boot;/init_boot;/vendor_boot;/dtbo;/data;

# Ensure executable bits on recovery shell scripts & bundle one-tap RMX6699 addon ZIPs
# into /FFiles/RMX6699/ inside the recovery ramdisk (available even before /data decrypts).
BOARD_RECOVERY_IMAGE_PREPARE += \
    if [ -f $(TARGET_RECOVERY_ROOT_OUT)/vendor/bin/override-spl.sh ]; then chmod 0755 $(TARGET_RECOVERY_ROOT_OUT)/vendor/bin/override-spl.sh; fi; \
    if [ -f $(TARGET_RECOVERY_ROOT_OUT)/vendor/odm/bin/hw/touch-service-launcher.sh ]; then chmod 0755 $(TARGET_RECOVERY_ROOT_OUT)/vendor/odm/bin/hw/touch-service-launcher.sh; fi; \
    for f in rmx6699-avb rmx6699-root rmx6699-backup rmx6699-diag rmx6699-toolbox; do \
        if [ -f $(TARGET_RECOVERY_ROOT_OUT)/system/bin/$$f ]; then chmod 0755 $(TARGET_RECOVERY_ROOT_OUT)/system/bin/$$f; fi; \
    done; \
    if [ -f $(DEVICE_PATH)/scripts/build-addons.sh ]; then \
        bash $(DEVICE_PATH)/scripts/build-addons.sh $(TARGET_RECOVERY_ROOT_OUT)/FFiles/RMX6699; \
    fi;
