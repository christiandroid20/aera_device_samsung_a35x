# AERA Recovery — Samsung Galaxy A35 5G (SM-A356E)

> **Status: experimental device bring-up. The tree has not yet been compiled or boot-tested on the A35.**

Independent AERA Recovery 16.0 device port for the Samsung Galaxy A35 5G (a35x, SM-A356E, Exynos 1380).

This repository contains device configuration and firmware-derived inputs. A successful Android build is not evidence that recovery boots or that encrypted userdata can be decrypted.

## Current contents

- AERA product and device configuration: **twrp_a35x.mk**, **aera_a35x.mk**, **device.mk**, **BoardConfig.mk**.
- Recovery partition map: **recovery.fstab**.
- Firmware-derived kernel inputs: **prebuilt/Image**, **prebuilt/dtb.img**, **prebuilt/dtbo.img**.
- Device recovery init files and kernel modules under **recovery/root/**.
- Native build helper: **tools/build-aera.sh**.

The prebuilt kernel, DTB, DTBO and modules must all match the exact firmware release being targeted. Do not mix components from different firmware builds.

## Native build on Linux

The build runs on your own Linux PC. GitHub Actions and the online Recovery Builder are not required.

### 1. Prepare an AERA 16.0 source checkout

Use the official AERA manifest and branch:

~~~bash
mkdir -p ~/android/AERA_16.0
cd ~/android/AERA_16.0
repo init -u https://github.com/AERA-Recovery/android_manifest.git -b aera-16.0
repo sync -c --force-sync --no-clone-bundle --no-tags -j"$(nproc)"
~~~

The full Android/AERA source checkout is large and needs substantial free disk space. Use a Linux filesystem such as ext4 for the source and output trees; avoid building from a FAT/NTFS-mounted workspace.

### 2. Add this device tree

From the AERA source root:

~~~bash
git clone -b fix/aera-a35x-native-build \
  https://github.com/christiandroid20/aera_device_samsung_a35x.git \
  device/samsung/a35x
~~~

### 3. Start the local build

Still from the AERA source root:

~~~bash
bash device/samsung/a35x/tools/build-aera.sh
~~~

The helper:

1. Checks that the AERA source checkout and A35 device tree exist.
2. Sets **AERA_BUILD_DEVICE=a35x** before loading the Android build environment.
3. Selects **twrp_a35x-bp2a-eng**.
4. Runs the AERA-documented targets **mka adbd recoveryimage**.
5. Saves the complete console output under **out/logs/**.
6. Lists recovery-related output files if the build completes.

The expected product output directory is **out/target/product/a35x/**.

### Manual equivalent

~~~bash
export AERA_BUILD_DEVICE=a35x
source build/envsetup.sh
lunch twrp_a35x-bp2a-eng
mka adbd recoveryimage
~~~

## Build output versus device readiness

Keep these milestones separate:

1. **Product configuration loads:** lunch recognizes the product.
2. **Recovery compiles:** mka adbd recoveryimage exits successfully.
3. **Image is structurally valid:** inspect its boot header, ramdisk, kernel/DTB packaging and size.
4. **Image boots:** test recovery startup, display, touch, USB/ADB and partition discovery.
5. **Storage works:** validate read-only access first.
6. **Decryption works:** validate KeyMint, Gatekeeper, TEEGRIS and FBE independently.

Do not flash an image solely because compilation succeeded. Do not format, wipe or run write-mode filesystem repair on userdata during initial bring-up.

## Known items requiring verification

- The stock boot image examined during earlier work reported header v4. Confirm the exact firmware and target partition layout before treating that as universal.
- The recovery partition size is currently configured as 100,663,296 bytes. The generated image must fit the actual partition.
- The existing **mkbootimg.mk** is retained from earlier experiments and is not included by the current product files. Do not assume it participates in the AERA build.
- Encryption flags enable build-time components; they do not establish working A35 decryption.
- The 291 kernel modules and all proprietary firmware-derived files need a per-firmware compatibility and redistribution review.

## References

- [AERA Android 16 manifest and build instructions](https://github.com/AERA-Recovery/android_manifest/tree/aera-16.0)
- [AERA recovery core](https://github.com/AERA-Recovery/android_bootable_recovery/tree/aera-16.0)
- [AERA OnePlus 13 reference device tree](https://github.com/AERA-Recovery/android_device_oneplus_dodge-AERA/tree/aera-16.0)
- [AERA OnePlus 15 reference device tree](https://github.com/AERA-Recovery/android_device_oneplus_infiniti-AERA/tree/aera-16.0)
- [A35X SHRP device tree (separate project)](https://github.com/christiandroid20/shrp_device_samsung_a35x)
