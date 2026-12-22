# Left behind by vendorsetup.sh when a ROM change did not apply.
ifneq ($(wildcard device/xiaomi/piano-xiaomi-parts/.incomplete),)
$(error piano-xiaomi-parts: ROM changes are incomplete. Source build/envsetup.sh again and fix its errors)
endif

# The Xiaomi apps: display features, pen, keyboard cover and bypass charging.
PRODUCT_SOONG_NAMESPACES += device/xiaomi/piano-xiaomi-parts
PRODUCT_PACKAGES += \
    XiaomiBypass \
    XiaomiDisplay \
    XiaomiKeyboard \
    XiaomiStylus
# The capture bridge handles Android 16 and 17 platform API revisions.
ifneq ($(filter 36 37,$(PLATFORM_SDK_VERSION)),)
PRODUCT_PACKAGES += PianoPencilEngine
endif
