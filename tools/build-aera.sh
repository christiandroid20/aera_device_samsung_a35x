#!/usr/bin/env bash
#
# Native AERA 16.0 build helper for Samsung Galaxy A35 (a35x).
# Run from the Android source checkout:
#   bash device/samsung/a35x/tools/build-aera.sh
#
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEVICE_DIR="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
DEFAULT_TOP="$(cd -- "${DEVICE_DIR}/../../.." && pwd)"
ANDROID_TOP="${1:-${ANDROID_BUILD_TOP:-${DEFAULT_TOP}}}"

if [[ ! -f "${ANDROID_TOP}/build/envsetup.sh" ]]; then
    echo "ERROR: ${ANDROID_TOP} is not an Android/AERA source root." >&2
    echo "Expected: build/envsetup.sh" >&2
    echo "Sync AERA 16.0 first, then run this script from that checkout." >&2
    exit 2
fi

if [[ ! -f "${ANDROID_TOP}/device/samsung/a35x/AndroidProducts.mk" ]]; then
    echo "ERROR: device/samsung/a35x is not present in ${ANDROID_TOP}." >&2
    echo "Clone this device tree into device/samsung/a35x first." >&2
    exit 2
fi

cd "${ANDROID_TOP}"
mkdir -p out/logs
STAMP="$(date +%Y%m%d-%H%M%S)"
LOG="out/logs/aera-a35x-${STAMP}.log"

export AERA_BUILD_DEVICE=a35x
export LC_ALL=C

echo "AERA 16.0 — Samsung Galaxy A35 (a35x)"
echo "Source: ${ANDROID_TOP}"
echo "Log:    ${ANDROID_TOP}/${LOG}"
echo
echo "This script builds locally. It does not flash the phone."

# shellcheck disable=SC1091
source build/envsetup.sh

lunch twrp_a35x-bp2a-eng

# Match the AERA manifest's documented build targets.
set +e
mka adbd recoveryimage 2>&1 | tee "${LOG}"
STATUS=${PIPESTATUS[0]}
set -e

if [[ ${STATUS} -ne 0 ]]; then
    echo
    echo "BUILD FAILED (exit ${STATUS}). Full log: ${ANDROID_TOP}/${LOG}" >&2
    exit "${STATUS}"
fi

PRODUCT_OUT="${ANDROID_TOP}/out/target/product/a35x"
echo
echo "Build command completed. Inspecting expected output directory:"
echo "  ${PRODUCT_OUT}"

if [[ -d "${PRODUCT_OUT}" ]]; then
    find "${PRODUCT_OUT}" -maxdepth 1 -type f \\
        \( -name '*recovery*' -o -name 'boot.img' -o -name 'vendor_boot.img' \) \\
        -printf '%f  %s bytes\\n' | sort
else
    echo "WARNING: expected product output directory was not found." >&2
    exit 3
fi

echo
echo "Build log: ${ANDROID_TOP}/${LOG}"
