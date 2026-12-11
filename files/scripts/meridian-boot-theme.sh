#!/usr/bin/env bash
# Meridian boot screen: Fedora's own boot theme (spinner, disk-password box, HP logo handling)
# with the Meridian logo in place of the Fedora one and a Meridian-dark background.
# The initramfs module later in the recipe bakes it into early boot, where the disk password is asked.
set -oue pipefail

THEMES=/usr/share/plymouth/themes
DST="$THEMES/meridian"   # watermark.png is already here from files/system

BASE="$(plymouth-set-default-theme)"
SRC_FILE="$THEMES/$BASE/$BASE.plymouth"
echo "Fedora's boot theme: $BASE ($SRC_FILE)"

# The images Fedora's theme draws from (often the shared "spinner" folder)
IMGDIR="$(sed -n 's/^ImageDir=//p' "$SRC_FILE" | head -n1)"
IMGDIR="${IMGDIR:-$THEMES/$BASE}"
echo "Copying theme images from $IMGDIR"
cp -an "$IMGDIR"/. "$DST"/          # -n keeps our Meridian watermark.png
find "$DST" -maxdepth 1 -name '*.plymouth' -delete

sed -e "s|^Name=.*|Name=Meridian|" \
    -e "s|^Description=.*|Description=Meridian OS boot screen|" \
    -e "s|^ImageDir=.*|ImageDir=$DST|" \
    -e "s|^BackgroundStartColor=.*|BackgroundStartColor=0x141416|" \
    -e "s|^BackgroundEndColor=.*|BackgroundEndColor=0x0a0a0b|" \
    "$SRC_FILE" > "$DST/meridian.plymouth"
grep -q '^ImageDir=' "$DST/meridian.plymouth" || echo "ImageDir=$DST" >> "$DST/meridian.plymouth"
grep -q '^BackgroundStartColor=' "$DST/meridian.plymouth" || printf 'BackgroundStartColor=0x141416\nBackgroundEndColor=0x0a0a0b\n' >> "$DST/meridian.plymouth"

plymouth-set-default-theme meridian
echo "Default boot theme is now: $(plymouth-set-default-theme)"
cat "$DST/meridian.plymouth"
ls -la "$DST"
