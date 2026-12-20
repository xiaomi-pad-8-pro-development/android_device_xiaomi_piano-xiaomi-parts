#!/usr/bin/env bash
# Host-only pinned Piano connector MCU inspection and packet-preview checks.
set -euo pipefail
parts_dir=$(cd "$(dirname "$0")/.." && pwd)
image="${1:-${PIANO_MCU_STOCK_IMAGE:-}}"
if [[ -z "$image" ]]; then
    for vendor in "$parts_dir/../../../vendor/xiaomi/piano" "$parts_dir/../android_vendor_xiaomi_piano"; do
        image="$vendor/proprietary/odm/firmware/MCU_Upgrade.bin"
        [[ -f "$image" ]] && break
    done
fi
[[ -f "$image" ]] || { echo "Pass the path to MCU_Upgrade.bin" >&2; exit 1; }
build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT
javac -d "$build_dir" \
    "$parts_dir/XiaomiKeyboard/src/org/lineageos/xiaomikeyboard/KeyboardProtocol.java" \
    "$parts_dir/XiaomiKeyboard/src/org/lineageos/xiaomikeyboard/KeyboardMcuFirmware.java" \
    "$parts_dir/tests/KeyboardMcuFirmwareTest.java"
java -cp "$build_dir" org.lineageos.xiaomikeyboard.KeyboardMcuFirmwareTest "$image"
