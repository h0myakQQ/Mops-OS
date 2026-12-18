#!/bin/sh
set -eu

# Run on a Debian 13 amd64 Linux host, from a native Linux filesystem.
if [ "$(id -u)" -ne 0 ]; then
    echo "Run as root: sudo ./build.sh" >&2
    exit 1
fi
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
work=${MOPS_BUILD_DIR:-/var/tmp/mopsos-build}
case "$work" in /*) ;; *) echo "MOPS_BUILD_DIR must be absolute" >&2; exit 1 ;; esac
if [ -e "$work" ]; then
    echo "Build directory already exists: $work. Choose a fresh MOPS_BUILD_DIR." >&2
    exit 1
fi
mkdir -p "$work"
cp -R "$src/config" "$work/config"
cd "$work"
find config -type f -name '*.hook.*' -exec chmod +x {} +
chmod +x config/includes.chroot/usr/local/bin/mopsos-install config/includes.chroot/usr/local/bin/mopsos-wallpaper
lb config --mode debian --distribution trixie --architecture amd64 \
    --binary-image iso-hybrid --bootloaders "grub-pc grub-efi" \
    --debian-installer none --archive-areas "main contrib non-free non-free-firmware" \
    --linux-flavours amd64 --bootappend-live "boot=live components username=mops hostname=mopsos quiet splash" \
    --iso-application "MopsOS" --iso-publisher "MopsOS" --iso-volume "MopsOS NVIDIA" \
    --memtest none
lb build
echo "ISO files are in $work"
