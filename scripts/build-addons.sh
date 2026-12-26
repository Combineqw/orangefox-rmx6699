#!/usr/bin/env bash
#
# Build one-tap flashable OrangeFox addon ZIPs for realme GT8 (RMX6699).
# Each ZIP runs the corresponding /system/bin/rmx6699-* command and streams
# progress directly to the OrangeFox GUI console via OUTFD ui_print.
#
# Usage: scripts/build-addons.sh <output_dir>
#

set -euo pipefail

OUT_DIR="${1:-}"
if [ -z "$OUT_DIR" ]; then
    echo "Usage: $0 <output_dir>" >&2
    exit 2
fi
mkdir -p "$OUT_DIR"

python3 - "$OUT_DIR" <<'PY'
import os
import sys
import zipfile

out_dir = sys.argv[1]

TEMPLATE = """#!/sbin/sh
OUTFD="$2"
ui_print() {
    if [ -n "$OUTFD" ] && [ -e "/proc/self/fd/$OUTFD" ]; then
        printf 'ui_print %s\\nui_print\\n' "$1" > "/proc/self/fd/$OUTFD"
    else
        echo "$1"
    fi
}

ui_print "========================================"
ui_print "  __TITLE__"
ui_print "========================================"

if [ ! -x "__BIN__" ]; then
    ui_print "ERROR: __BIN__ not found in recovery ramdisk."
    ui_print "Please flash the latest RMX6699 OrangeFox image."
    exit 1
fi

TMP_LOG="/tmp/rmx6699_addon_$$.log"
__CMD__ > "$TMP_LOG" 2>&1
RC=$?
while IFS= read -r line || [ -n "$line" ]; do
    ui_print "$line"
done < "$TMP_LOG"
rm -f "$TMP_LOG"

if [ "$RC" -eq 0 ]; then
    ui_print "----------------------------------------"
    ui_print "DONE (exit 0)"
else
    ui_print "----------------------------------------"
    ui_print "FAILED (exit $RC)"
fi
exit "$RC"
"""

ADDONS = [
    (
        "RMX6699-AVB20-Disable.zip",
        "RMX6699 AVB 2.0 Disable (Active Slot)",
        "/system/bin/rmx6699-avb",
        "/system/bin/rmx6699-avb disable active",
    ),
    (
        "RMX6699-AVB20-Restore.zip",
        "RMX6699 AVB 2.0 Restore (From Backup)",
        "/system/bin/rmx6699-avb",
        "/system/bin/rmx6699-avb restore active",
    ),
    (
        "RMX6699-Modules-SafeMode.zip",
        "RMX6699 Modules Safe Mode (Bootloop Fix)",
        "/system/bin/rmx6699-root",
        "/system/bin/rmx6699-root safe-mode --clean-update",
    ),
    (
        "RMX6699-EFS-Persist-Backup.zip",
        "RMX6699 Critical Partition Backup",
        "/system/bin/rmx6699-backup",
        "/system/bin/rmx6699-backup create",
    ),
    (
        "RMX6699-Decrypt-Diag.zip",
        "RMX6699 Decrypt & Partition Diagnostics",
        "/system/bin/rmx6699-diag",
        "/system/bin/rmx6699-diag --save",
    ),
]

UPDATER_SCRIPT = "# Dummy updater-script; logic lives in update-binary.\n"

for filename, title, binary, cmd in ADDONS:
    path = os.path.join(out_dir, filename)
    script = (
        TEMPLATE
        .replace("__TITLE__", title)
        .replace("__BIN__", binary)
        .replace("__CMD__", cmd)
    )
    with zipfile.ZipFile(path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        zi = zipfile.ZipInfo("META-INF/com/google/android/update-binary", date_time=(2026, 1, 1, 0, 0, 0))
        zi.external_attr = 0o100755 << 16
        zf.writestr(zi, script.encode("utf-8"))

        zs = zipfile.ZipInfo("META-INF/com/google/android/updater-script", date_time=(2026, 1, 1, 0, 0, 0))
        zs.external_attr = 0o100644 << 16
        zf.writestr(zs, UPDATER_SCRIPT.encode("utf-8"))
    print(f"Built {path}")
PY
