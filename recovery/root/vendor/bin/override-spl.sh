#!/system/bin/sh
#
# OPlus / realme SM8750 (RMX6699) dynamic-partition SPL & release override.
#
# Real-hardware finding on RMX6699_17.0.2.301(CN01):
#   /vendor/build.prop       carries stale ro.vendor.build.security_patch=2026-11-01
#   /my_manifest/build.prop  carries real  ro.vendor.build.security_patch=2026-12-01
#   /my_manifest/build.prop  also lives at partition root (not etc/build.prop).
#
# Reading order mirrors Skyward's verified skyward-info logic:
#   system -> vendor -> odm -> my_product -> my_manifest (ALWAYS LAST).
#
# Optional offline test hooks (never set by Android init):
#   SPL_TEST_ROOT=<dir>   read <dir>/<part>/... instead of mounting block devices
#   SPL_DRY_RUN=1         print resolved overrides instead of calling resetprop
#

SCRIPTNAME="override-spl.sh"

log() {
    echo "I:$SCRIPTNAME: $1" >> /dev/kmsg 2>/dev/null
    echo "I:$SCRIPTNAME: $1" >> /tmp/recovery.log 2>/dev/null
    if [ "${SPL_DRY_RUN:-0}" = "1" ]; then
        echo "I:$SCRIPTNAME: $1"
    fi
}

apply_prop() {
    local key="$1"
    local val="$2"
    [ -z "$val" ] && return 0

    if [ "${SPL_DRY_RUN:-0}" = "1" ]; then
        echo "$key=$val"
        log "DRY_RUN override $key=$val"
        return 0
    fi

    if command -v resetprop >/dev/null 2>&1; then
        resetprop "$key" "$val"
        log "Override $key to $val"
    else
        log "resetprop not found; cannot set $key=$val"
    fi
}

finish() {
    if [ "${SPL_DRY_RUN:-0}" = "1" ]; then
        log "DRY_RUN crypto.ready=1"
    else
        setprop crypto.ready 1 2>/dev/null
        log "crypto.ready 1"
    fi
    exit 0
}

read_key_from_file() {
    local file="$1"
    local key="$2"
    [ -f "$file" ] || return 1
    tr -d '\r' < "$file" 2>/dev/null | grep -m1 "^${key}=" | sed 's/^[^=]*=//'
}

read_part_props() {
    local part="$1"
    local root="$2"
    local val=""

    if [ "$part" = "system" ]; then
        for rel in "system/build.prop" "build.prop"; do
            if [ -f "$root/$rel" ]; then
                val=$(read_key_from_file "$root/$rel" "ro.build.version.security_patch")
                [ -n "$val" ] && OS_SPL="$val"
                val=$(read_key_from_file "$root/$rel" "ro.build.version.release")
                [ -n "$val" ] && OS_REL="$val"
                val=$(read_key_from_file "$root/$rel" "ro.build.display.id")
                [ -n "$val" ] && DISPLAY_ID="$val"
                log "Read $part/$rel"
                return 0
            fi
        done
        return 1
    fi

    # OPlus my_* and odm partitions place build.prop at the partition root.
    for rel in "build.prop" "etc/build.prop"; do
        if [ -f "$root/$rel" ]; then
            val=$(read_key_from_file "$root/$rel" "ro.vendor.build.security_patch")
            [ -n "$val" ] && VENDOR_SPL="$val"
            val=$(read_key_from_file "$root/$rel" "ro.build.version.security_patch")
            [ -n "$val" ] && OS_SPL="$val"
            val=$(read_key_from_file "$root/$rel" "ro.build.version.release")
            [ -n "$val" ] && OS_REL="$val"
            val=$(read_key_from_file "$root/$rel" "ro.build.display.id")
            [ -n "$val" ] && DISPLAY_ID="$val"
            val=$(read_key_from_file "$root/$rel" "ro.build.version.ota")
            [ -n "$val" ] && OTA_ID="$val"
            log "Read $part/$rel"
            return 0
        fi
    done
    return 1
}

mount_ro_auto() {
    local dev="$1"
    local mnt="$2"
    mount -o ro "$dev" "$mnt" 2>/dev/null && return 0
    mount -t erofs -o ro "$dev" "$mnt" 2>/dev/null && return 0
    mount -t ext4 -o ro "$dev" "$mnt" 2>/dev/null && return 0
    return 1
}

process_partition() {
    local part="$1"
    local slot="$2"

    # Offline test mode: read directly from SPL_TEST_ROOT/<part>
    if [ -n "${SPL_TEST_ROOT:-}" ]; then
        if [ -d "${SPL_TEST_ROOT}/${part}" ]; then
            read_part_props "$part" "${SPL_TEST_ROOT}/${part}" || log "No build.prop in test dir for $part"
        else
            log "Test dir missing for optional partition $part"
        fi
        return 0
    fi

    # Reuse already-mounted read-only trees when available.
    if [ "$part" = "system" ]; then
        for existing in "/system_root" "/mnt/system" "/system"; do
            if [ -f "$existing/system/build.prop" ] || [ -f "$existing/build.prop" ]; then
                read_part_props "$part" "$existing" && return 0
            fi
        done
    else
        for existing in "/$part" "/mnt/$part"; do
            if [ -f "$existing/build.prop" ] || [ -f "$existing/etc/build.prop" ]; then
                read_part_props "$part" "$existing" && return 0
            fi
        done
    fi

    local dev="/dev/block/mapper/${part}${slot}"
    if [ ! -e "$dev" ]; then
        log "Device $dev not present; skipping $part"
        return 0
    fi

    local mnt="/tmp/spl_${part}"
    mkdir -p "$mnt" || {
        log "Unable to create $mnt"
        return 0
    }

    if mount_ro_auto "$dev" "$mnt"; then
        log "Mounted $dev at $mnt (ro)"
        read_part_props "$part" "$mnt" || log "No build.prop found in $part"
        umount -f -l "$mnt" 2>/dev/null
        log "Unmounted $mnt"
    else
        log "Failed to mount $dev (ro)"
    fi
    rmdir "$mnt" 2>/dev/null || rm -rf "$mnt"
}

if [ "${SPL_DRY_RUN:-0}" != "1" ]; then
    FASTBOOTD_PROP=$(getprop ro.twrp.fastbootd 2>/dev/null)
    if [ "$FASTBOOTD_PROP" = "1" ]; then
        log "Detected fastbootd (ro.twrp.fastbootd=1), exit script."
        exit 0
    fi
fi

if [ -n "${SPL_TEST_ROOT:-}" ]; then
    SLOT="_a"
else
    SLOT=$(getprop ro.boot.slot_suffix 2>/dev/null)
    if [ "$SLOT" != "_a" ] && [ "$SLOT" != "_b" ]; then
        log "No valid slot suffix ('$SLOT'); proceeding with already-mounted paths only."
        SLOT=""
    else
        log "Slot detected: $SLOT"
    fi
fi

OS_SPL=""
VENDOR_SPL=""
OS_REL=""
DISPLAY_ID=""
OTA_ID=""

# Exact override priority: my_manifest MUST be read last.
for part in system vendor odm my_product my_manifest; do
    process_partition "$part" "$SLOT"
done

[ -n "$DISPLAY_ID" ] && log "Resolved display id: $DISPLAY_ID"
[ -n "$OTA_ID" ] && log "Resolved OTA version: $OTA_ID"

apply_prop "ro.vendor.build.security_patch" "$VENDOR_SPL"
apply_prop "ro.build.version.security_patch" "$OS_SPL"
apply_prop "ro.build.version.release" "$OS_REL"

finish
