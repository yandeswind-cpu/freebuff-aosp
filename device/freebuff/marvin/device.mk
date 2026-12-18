# device.mk for freebuff_marvin
PRODUCT_PACKAGES += \
    Launcher3 \
    Settings \
    SystemUI

# Minimal — remove unnecessary apps
PRODUCT_PACKAGES -= \
    Browser2 \
    Calendar \
    Camera2 \
    Contacts \
    Dialer \
    Email \
    Gallery2 \
    Music

# Enable low-RAM mode
PRODUCT_PROPERTY_OVERRIDES += \
    ro.config.low_ram=true \
    config.disable_consumerir=true