#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Toshiba WT20 on a TV: Android TV with Google TV's home screen and services (apply22a).
# Read before the inherited makefiles below (virt-common and options.mk test them).
PRODUCT_IS_ATV := true
WT20_ATV := true
include device/pc/wt20/options.mk

# Inherit from those products. Most specific first.
ifeq ($(WT20_32BIT),true)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
else
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
endif
$(call inherit-product, device/google/atv/products/atv_base.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_tv.mk)

# Inherit from device
$(call inherit-product, device/pc/pc_x86_64_tv/device.mk)

# Toshiba WT20 additions (hardware, remote access, zram, TV display handling)
$(call inherit-product, device/pc/wt20/wt20.mk)

PRODUCT_NAME := lineage_pc_x86_64_tv
PRODUCT_DEVICE := pc_x86_64_tv
PRODUCT_BRAND := PC
PRODUCT_MANUFACTURER := PC
PRODUCT_MODEL := PC x86_64 TV

PRODUCT_VENDOR_PROPERTIES += \
    ro.soc.manufacturer=$(PRODUCT_MANUFACTURER) \
    ro.soc.model=$(PRODUCT_DEVICE)

# Two architectures (WT20_32BIT, apply26a): init would build the runtime ABI list as
# <64-bit ABIs>,<32-bit ABIs> = x86_64,arm64-v8a,x86 and the package manager would then
# install an app that has x86 and arm64 libraries as arm64 (translated). Set explicitly,
# native x86 comes before the translated ABI (apply27a).
# In the product partition: its build.prop is read with init's own rights, the vendor
# one with vendor_init's.
ifeq ($(WT20_32BIT),true)
ifeq ($(WT20_ARM_TRANSLATION),true)
PRODUCT_PRODUCT_PROPERTIES += \
    ro.product.cpu.abilist=x86_64,x86,arm64-v8a \
    ro.product.cpu.abilist32=x86 \
    ro.product.cpu.abilist64=x86_64,arm64-v8a
endif
endif

# Google TV apps and services (from Google's Android 16 Google TV emulator image)
$(call inherit-product, vendor/gapps_tv/gapps.mk)
