#!/usr/bin/env bash
# Make the Meridian look the system-wide default for new users.
# Merges into Fedora's existing KDE defaults instead of replacing the files,
# so anything else Fedora or Universal Blue sets there is kept.
# A user's own settings in ~/.config always win over these.
set -oue pipefail

KDEGLOBALS=/etc/xdg/kdeglobals
PLASMARC=/etc/xdg/plasmarc

write() { kwriteconfig6 --file "$1" --group "$2" --key "$3" "$4"; }

write "$KDEGLOBALS" General AccentColor "249,115,22"
write "$KDEGLOBALS" General ColorScheme BreezeDark
write "$KDEGLOBALS" Icons Theme Meridian
write "$KDEGLOBALS" KDE LookAndFeelPackage org.meridian.desktop
write "$PLASMARC" Theme name Meridian

# Lock screen (Meta+L): Meridian wallpaper by default
kwriteconfig6 --file /etc/xdg/kscreenlockerrc --group Greeter --group Wallpaper \
    --group org.kde.image --group General --key Image "file:///usr/share/wallpapers/Meridian/"

echo "Meridian look defaults written:"
cat "$KDEGLOBALS" "$PLASMARC" /etc/xdg/kscreenlockerrc

# Login screen (SDDM): Meridian wallpaper behind whichever Breeze login theme is active.
# theme.conf.user overrides the theme's own background without editing the theme.
LOGIN_BG=/usr/share/wallpapers/Meridian/contents/images/1920x1080.png
for theme in /usr/share/sddm/themes/01-breeze-fedora /usr/share/sddm/themes/breeze; do
    if [ -d "$theme" ]; then
        printf '[General]\ntype=image\nbackground=%s\n' "$LOGIN_BG" > "$theme/theme.conf.user"
        echo "Login background set for $theme"
    fi
done
echo "Active login theme setting(s):"
grep -rhs "^Current" /etc/sddm.conf /etc/sddm.conf.d /usr/lib/sddm/sddm.conf.d || echo "(none set, SDDM default)"
