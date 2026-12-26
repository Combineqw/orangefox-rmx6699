#!/usr/bin/env bash
#
# OrangeFox FOX_LOCAL_CALLBACK_SCRIPT hook for realme GT8 (RMX6699).
# Called by vendor/recovery/OrangeFox_vendor.sh with:
#   $1 = $FOX_TMP_WORKING_DIR
#   $2 = "--last-call" (just before creating OrangeFox-*.zip)
#
# Packages the 5 one-tap RMX6699 addon ZIPs into /sdcard/Fox/FoxFiles/RMX6699/
# inside the flashable OrangeFox zip so they show up directly in the GUI.
#

set -euo pipefail

TMP_WORK="${1:-}"
STAGE="${2:-}"
[ "$STAGE" = "--last-call" ] || exit 0
[ -n "$TMP_WORK" ] && [ -d "$TMP_WORK" ] || exit 0

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$TMP_WORK/sdcard/Fox/FoxFiles/RMX6699"
bash "$SCRIPT_DIR/build-addons.sh" "$TARGET_DIR"
