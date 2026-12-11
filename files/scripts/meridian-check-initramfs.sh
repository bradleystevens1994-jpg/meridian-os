#!/usr/bin/env bash
# Safety check after the initramfs is rebuilt: the image must still be able to unlock
# the encrypted disk at boot, and should carry the Meridian boot screen.
# Fails the build (so nothing is published) if disk unlocking went missing.
set -oue pipefail

found=0
for img in /usr/lib/modules/*/initramfs.img; do
    [ -e "$img" ] || continue
    found=1
    echo "Checking $img"
    contents="$(lsinitrd "$img")"
    if ! grep -q 'systemd-cryptsetup' <<<"$contents"; then
        echo "ERROR: $img has no disk-unlock (systemd-cryptsetup) support"
        exit 1
    fi
    echo "  disk unlock support: present"
    if grep -q 'plymouth/themes/meridian' <<<"$contents"; then
        echo "  Meridian boot screen: present"
    else
        echo "  WARNING: Meridian boot screen not found in $img"
    fi
done
[ "$found" = 1 ] || { echo "ERROR: no initramfs found"; exit 1; }
