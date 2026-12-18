# marvin-vendor.mk — Vendor overlay for freebuff_marvin
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/overlay/frameworks/base/core/res/res/values/config.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/config.xml

PRODUCT_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay