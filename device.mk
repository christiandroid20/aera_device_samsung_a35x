#
# Copyright (C) 2026 Christy Vela
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/samsung/a35x

# Galaxy A35 5G shipped with Android 14 (API 34).
BOARD_SHIPPING_API_LEVEL := 34
PRODUCT_SHIPPING_API_LEVEL := 34
PRODUCT_TARGET_VNDK_VERSION := 34

# Dynamic partitions and fastbootd.
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_PACKAGES += fastbootd

# Make device-local Soong modules visible to the product.
PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

# AERA device-specific UI and behavior settings.
$(call inherit-product, $(LOCAL_PATH)/aera_a35x.mk)
