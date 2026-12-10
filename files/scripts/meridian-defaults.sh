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

echo "Meridian look defaults written:"
cat "$KDEGLOBALS" "$PLASMARC"
