#
# Copyright (C) 2026 Christy Vela
# SPDX-License-Identifier: Apache-2.0
#

PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/twrp_a35x.mk

# AERA 16.0 uses the bp2a release configuration in its documented build flow.
COMMON_LUNCH_CHOICES := \
    twrp_a35x-bp2a-eng
