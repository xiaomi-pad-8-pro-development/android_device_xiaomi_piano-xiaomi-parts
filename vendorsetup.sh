#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Apply the ROM changes Xiaomi Parts needs whenever build/envsetup.sh is sourced.
# envsetup.sh ignores failures here, so .incomplete makes pianoparts.mk stop the build.
(cd "$(gettop)" && touch device/xiaomi/piano-xiaomi-parts/.incomplete &&
    bash device/xiaomi/piano-xiaomi-parts/rom-patches/apply-patches.sh \
        piano-xiaomi-parts device/xiaomi/piano-xiaomi-parts/rom-patches &&
    rm -f device/xiaomi/piano-xiaomi-parts/.incomplete) ||
    echo "piano-xiaomi-parts: applying ROM changes failed, see the errors above" >&2
