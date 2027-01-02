#!/usr/bin/env bash
# Make the Meridian look the system-wide default for new users.
# Merges into Fedora's existing KDE defaults instead of replacing the files,
# so anything else Fedora or Universal Blue sets there is kept.
# A user's own settings in ~/.config always win over these.
set -oue pipefail

KDEGLOBALS=/etc/xdg/kdeglobals
PLASMARC=/etc/xdg/plasmarc

write() { kwriteconfig6 --file "$1" --group "$2" --key "$3" "$4"; }

write "$KDEGLOBALS" General AccentColor "20,184,166"
write "$KDEGLOBALS" General ColorScheme MeridianLagoon
# Meridian 2.0 Dusk Glass: frosted windows through Kvantum (theme built by meridian-dusk-theme.sh)
write "$KDEGLOBALS" KDE widgetStyle kvantum
write "$KDEGLOBALS" Icons Theme Meridian
write "$KDEGLOBALS" KDE LookAndFeelPackage org.meridian.desktop
write "$PLASMARC" Theme name Meridian

# NumLock on at startup, for both the login screen and the desktop (KWin reads this;
# 0 = on, 1 = off, 2 = leave as is)
write /etc/xdg/kcminputrc Keyboard NumLock 0

# Welcome animation while Plasma loads after sign-in (splash/Splash.qml in the Meridian Global Theme)
write /etc/xdg/ksplashrc KSplash Engine KSplashQML
write /etc/xdg/ksplashrc KSplash Theme org.meridian.desktop

# Sound: the per-user Easy Effects setup must be executable
chmod 755 /usr/libexec/meridian-audio-setup
chmod 755 /usr/libexec/meridian-bt-reconnect

# Power: Performance on the charger, Balanced on battery, Power Saver when the battery is low
for p in AC:performance Battery:balanced LowBattery:power-saver; do
    kwriteconfig6 --file /etc/xdg/powerdevilrc --group "${p%%:*}" --group Performance --key PowerProfile "${p#*:}"
done

# Quicker animations: 0.75 x KDE's default durations
write "$KDEGLOBALS" KDE AnimationDurationFactor 0.75

# Night Light: warm the screen to 4500 K from sunset to sunrise, on Brisbane's times.
# KWin turns it on; the schedule lives in knighttimerc (Plasma 6.5+, KNightTime).
write /etc/xdg/kwinrc NightColor Active true
write /etc/xdg/kwinrc NightColor NightTemperature 4500
cat > /etc/xdg/knighttimerc <<'KNT'
[General]
Source=Location

[Location]
Automatic=false
Latitude=-27.47
Longitude=153.03
KNT

# Lock screen (Meta+L): Meridian wallpaper by default
kwriteconfig6 --file /etc/xdg/kscreenlockerrc --group Greeter --group Wallpaper \
    --group org.kde.image --group General --key Image "file:///usr/share/wallpapers/MeridianBlur/"

echo "Meridian look defaults written:"
cat "$KDEGLOBALS" "$PLASMARC" /etc/xdg/kscreenlockerrc /etc/xdg/kcminputrc /etc/xdg/ksplashrc /etc/xdg/kwinrc /etc/xdg/knighttimerc /etc/xdg/powerdevilrc

# Login screen (Plasma Login Manager, Fedora's login screen since SDDM was replaced).
# Files in /usr/lib/plasmalogin/plasmalogin.conf.d are read after Fedora's defaults, so zz- wins;
# a change made later in System Settings (/etc/plasmalogin.conf) still overrides it.
PLM_DIR=/usr/lib/plasmalogin/plasmalogin.conf.d
mkdir -p "$PLM_DIR"
kwriteconfig6 --file "$PLM_DIR/zz-meridian.conf" --group Greeter --key WallpaperPluginId org.kde.image
for key in Image PreviewImage; do  # Fedora's defaults.conf sets both to its own wallpaper
    kwriteconfig6 --file "$PLM_DIR/zz-meridian.conf" --group Greeter --group Wallpaper \
        --group org.kde.image --group General --key "$key" "file:///usr/share/wallpapers/MeridianBlur/"
done
echo "Login screen settings now in place:"
grep -rHs "" /etc/plasmalogin.conf /etc/plasmalogin.conf.d /usr/lib/plasmalogin || true
