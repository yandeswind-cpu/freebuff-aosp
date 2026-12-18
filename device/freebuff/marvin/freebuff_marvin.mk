# freebuff_marvin.mk — Product makefile for minimal AOSP device
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base.mk)

PRODUCT_NAME := freebuff_marvin
PRODUCT_DEVICE := marvin
PRODUCT_BRAND := Freebuff
PRODUCT_MODEL := Freebuff Marvin
PRODUCT_MANUFACTURER := Freebuff

# Minimal — no telephony, no biometrics, no camera
PRODUCT_PROPERTY_OVERRIDES += \
    ro.config.low_ram=true \
    dalvik.vm.heapgrowthlimit=128m \
    dalvik.vm.heapsize=256m

# Include vendor overlay
$(call inherit-product, vendor/freebuff/marvin/marvin-vendor.mk)