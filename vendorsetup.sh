#
# This file is part of the OrangeFox Recovery Project
# Copyright (C) 2020-2026 The OrangeFox Recovery Project
#
# OrangeFox is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# any later version.
#
# OrangeFox is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with OrangeFox.  If not, see <http://www.gnu.org/licenses/>.
#

FDEVICE="rmx6699"

fox_get_target_device() {
    local chkdev
    chkdev=$(echo "${BASH_SOURCE[0]}" | grep -w "$FDEVICE")
    if [ -n "$chkdev" ]; then
        FOX_BUILD_DEVICE="$FDEVICE"
    else
        chkdev=$(set | grep BASH_ARGV | grep -w "$FDEVICE")
        [ -n "$chkdev" ] && FOX_BUILD_DEVICE="$FDEVICE"
    fi
}

if [ -z "$1" ] && [ -z "$FOX_BUILD_DEVICE" ]; then
    fox_get_target_device
fi

if [ "$1" = "$FDEVICE" ] || [ "$FOX_BUILD_DEVICE" = "$FDEVICE" ]; then
    export LC_ALL="C"

    # A/B & Virtual A/B layout (RMX6699 has dedicated recovery_a/recovery_b partitions)
    export FOX_AB_DEVICE=1
    export FOX_VIRTUAL_AB_DEVICE=1

    # Target device assertions (realme GT8 CN / project 25600 / RE6400L1 / OP64E1L1)
    export TARGET_DEVICE_ALT="rmx6699,RE6400L1,OP64E1L1"
    export FOX_TARGET_DEVICES="RMX6699,RE6400L1,OP64E1L1,rmx6699"

    # Shell & CLI tools (verified against OrangeFox/vendor/recovery main)
    export FOX_USE_BASH_SHELL=1
    export FOX_USE_TAR_BINARY=1
    export FOX_USE_SED_BINARY=1
    export FOX_USE_GREP_BINARY=1
    export FOX_USE_LZ4_BINARY=1
    export FOX_USE_ZSTD_BINARY=1
    export FOX_USE_DATE_BINARY=1
    export FOX_USE_XZ_UTILS=1
    export FOX_USE_BUSYBOX_BINARY=1
    export FOX_USE_FSCK_EROFS_BINARY=1
    export FOX_USE_PATCHELF_BINARY=1
    export FOX_ENABLE_APP_MANAGER=1
    export FOX_DELETE_AROMAFM=1
    export FOX_VANILLA_BUILD=1

    # Chinese UI font support (MiSans-Regular/Medium bundled in vendor/recovery/Files)
    export FOX_USE_MISANS_FONTS=1

    # Settings storage & Magisk / KernelSU extras
    export FOX_SETTINGS_ROOT_DIRECTORY=/data/recovery
    export FOX_MISCELLANEOUS_ROOT_DIRECTORY=/sdcard
    export FOX_ALLOW_EARLY_SETTINGS_LOAD=1
    export FOX_USE_UPDATED_MAGISKBOOT=1
    export FOX_MOVE_MAGISK_INSTALLER_TO_RAMDISK=1
    export FOX_ENABLE_KERNELSU_SUPPORT=1
    export FOX_ENABLE_KERNELSU_NEXT_SUPPORT=1
    export FOX_ENABLE_SUKISU_SUPPORT=1

    # Guarded internally in OrangeFox_vendor.sh to FOX_MANIFEST_VER=14.1 only
    export FOX_ADD_API_V36_PREBUILTS=2

    # Package one-tap RMX6699 Skyward-ported addon ZIPs into /sdcard/Fox/FoxFiles/RMX6699/
    if [ -f "$PWD/device/realme/rmx6699/scripts/fox-callback.sh" ]; then
        export FOX_LOCAL_CALLBACK_SCRIPT="$PWD/device/realme/rmx6699/scripts/fox-callback.sh"
    fi
else
    if [ -z "$FOX_BUILD_DEVICE" ] && [ -z "${BASH_SOURCE[0]}" ]; then
        echo "I: This script requires bash. Not processing the $FDEVICE $(basename "$0")"
    fi
fi
