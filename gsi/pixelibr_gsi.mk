# PixelibrOS GSI (LineageOS 24 / Android 17) con el escritorio de
# LineageOS para PCs: `aosp_arm64` es el producto GSI de AOSP y
# `gsi_release.mk` lo configura como tal (BUILDING_GSI, VNDK 31-34,
# gsi_skip_mount.cfg). Encima van vendor/lineage, los overlays y flags de
# vendor/pc/ui y las apps propias.

$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_arm64.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/gsi_release.mk)
$(call inherit-product, vendor/lineage/config/common.mk)
$(call inherit-product-if-exists, $(SRC_TARGET_DIR)/product/large_screen_common.mk)
$(call inherit-product, vendor/pc/ui/pc_ui.mk)

PRODUCT_NAME := pixelibr_gsi
PRODUCT_DEVICE := generic_arm64
PRODUCT_BRAND := Pixelibr
PRODUCT_MODEL := PixelibrOS GSI
PRODUCT_MANUFACTURER := Pixelibr
PRODUCT_CHARACTERISTICS := desktop

# Apps propias.
PRODUCT_PACKAGES += \
    PixelibrCore

# La rama `pc` trata el dispositivo como PC (DesktopState.isPcDevice) cuando
# existe la feature android.hardware.type.pc (FEATURE_PC).
PRODUCT_COPY_FILES += \
    vendor/pixelibr/gsi/permissions/pc_core_hardware.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/pc_core_hardware.xml

# HSUM / pantalla de login (variante aparte): heredar vendor/pc/ui/pc_login.mk
# como primera línea y añadir PcLogin. Requiere wipe; no va en la v1 por defecto.
