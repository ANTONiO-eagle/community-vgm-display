#!/bin/sh
# Build and compare; never flashes a device.
set -eu
if [ "$#" -lt 1 ] || [ "$#" -gt 2 ] || { [ "$#" -eq 2 ] && [ "$2" != '--updater' ]; }; then
    printf 'Usage: %s NEW_BUILD_DIRECTORY [--updater]\n' "$0" >&2
    exit 2
fi
updater=${2:-}
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
mkdir -- "$1"
work=$(CDPATH= cd -- "$1" && pwd)
commit=9c6327764c18fc8376b5941aa8bde79fe681fe8f
export LC_ALL=C TZ=UTC FBT_TOOLCHAIN_VERSION=39 FBT_TOOLCHAIN_PATH="$work"
export FBT_GIT_SUBMODULE_SHALLOW=1
unset FBT_NOENV FBT_NO_SYNC FBT_TOOLS_CUSTOM_LINK DIST_SUFFIX FORCE_NO_DIRTY WORKFLOW_BRANCH_OR_TAG SOURCE_DATE_EPOCH
# Same target, flags and toolchain for both firmware images.
git init -q "$work/host"
cd "$work/host"
git remote add origin https://github.com/DarkFlippers/unleashed-firmware.git
git fetch --depth 1 origin "$commit"
git checkout --detach FETCH_HEAD
test "$(git rev-parse HEAD)" = "$commit"
./fbt -j"${JOBS:-2}" TARGET_HW=7 COMPACT=1 DEBUG=0 firmware_all
fwdir=build/f7-firmware-C
cp "$fwdir/firmware.bin" "$work/baseline.bin"
git submodule status --recursive > "$work/submodules.txt"
if grep '^[+-U]' "$work/submodules.txt" >/dev/null; then
    printf 'Submodule revision mismatch; aborting.\n' >&2
    exit 1
fi
awk '{print $1, $2}' "$work/submodules.txt" > "$work/submodule-pins.txt"
cmp "$here/submodules.txt" "$work/submodule-pins.txt"
git apply --check "$here/host.patch"
git apply "$here/host.patch"
./fbt -j"${JOBS:-2}" TARGET_HW=7 COMPACT=1 DEBUG=0 firmware_all fap_community_vgm_settings
cp "$fwdir/firmware.bin" "$work/candidate.bin"
cp "$fwdir/.extapps/community_vgm_settings.fap" "$work/community_vgm_settings.fap"
python3 "$here/flash-metrics.py" "$work/baseline.bin" "$work/candidate.bin" "$work/community_vgm_settings.fap" > "$work/flash-metrics.json"
cat "$work/flash-metrics.json"
if [ "$updater" = '--updater' ]; then
    ./fbt -j"${JOBS:-2}" TARGET_HW=7 COMPACT=1 DEBUG=0 updater_minpackage
    printf 'Experimental minimal update artifacts: %s/host/dist/ (no radio firmware or SD resources).\n' "$work"
fi
