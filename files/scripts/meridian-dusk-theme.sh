#!/usr/bin/env bash
# Meridian 2.0 "Dusk Glass" in the Lagoon palette: derive the frosted Kvantum theme and the
# KDE colour scheme from ones Fedora ships (KvArcDark from the kvantum package, Breeze Dark),
# recoloured to Lagoon: deep navy-teal surfaces with teal #14B8A6 / #2DD4BF and blue accents.
set -oue pipefail

# --- Kvantum: translucent, blurred windows and menus ----------------------------------
BASE=/usr/share/Kvantum/KvArcDark
DEST=/usr/share/Kvantum/MeridianLagoon
if [ ! -f "$BASE/KvArcDark.svg" ] || [ ! -f "$BASE/KvArcDark.kvconfig" ]; then
    echo "KvArcDark not found in /usr/share/Kvantum - is the kvantum package installed?" >&2
    ls /usr/share/Kvantum >&2 || true
    exit 1
fi
mkdir -p "$DEST"
sed -e 's/#5294e2/#14b8a6/Ig; s/#58acff/#2dd4bf/Ig; s/#4693e6/#0d9488/Ig; s/#b74aff/#0ea5e9/Ig' \
    -e 's/#383c4a/#0e151e/Ig; s/#404552/#121b26/Ig; s/#22252e/#080d13/Ig; s/#474d5d/#1c2938/Ig' \
    -e 's/#505666/#243344/Ig; s/#4d5367/#213042/Ig; s/#3c404e/#111a24/Ig; s/#343844/#0f1720/Ig' \
    -e 's/#444a58/#1a2634/Ig; s/#2d303b/#0b1118/Ig; s/#111217/#05080c/Ig; s/#363c48/#131d28/Ig' \
    -e 's/#2f343f/#0d141c/Ig; s/#262933/#0a0f15/Ig' \
    "$BASE/KvArcDark.svg" > "$DEST/MeridianLagoon.svg"
sed -e 's/^author=.*/author=Meridian OS (derived from KvArcDark by Tsu Jan)/' \
    -e 's/^comment=.*/comment=Meridian 2.0 Dusk Glass, Lagoon: frosted, translucent windows in deep navy-teal/' \
    -e 's/^translucent_windows=.*/translucent_windows=true/' \
    -e 's/^blurring=.*/blurring=true/' \
    -e 's/^popup_blurring=.*/popup_blurring=true/' \
    -e 's/^transparent_dolphin_view=.*/transparent_dolphin_view=true/' \
    -e 's/^window\.color=.*/window.color=#0e151e/' \
    -e 's/^base\.color=.*/base.color=#121b26/' \
    -e 's/^alt\.base\.color=.*/alt.base.color=#111a24/' \
    -e 's/^button\.color=.*/button.color=#162231/' \
    -e 's/^light\.color=.*/light.color=#25364a/' \
    -e 's/^highlight\.color=.*/highlight.color=#14b8a6/' \
    -e 's/^inactive\.highlight\.color=.*/inactive.highlight.color=#0f766e/' \
    -e 's/^link\.color=.*/link.color=#5eead4/' \
    -e 's/^link\.visited\.color=.*/link.visited.color=#7dd3fc/' \
    -e '/^\(reduce_window_opacity\|reduce_menu_opacity\|menu_blur_radius\|tooltip_blur_radius\|opaque\)=/d' \
    "$BASE/KvArcDark.kvconfig" > "$DEST/MeridianLagoon.kvconfig"
# How see-through windows and menus are; photo, document and video apps stay solid.
sed -i '/^\[%General\]/a reduce_window_opacity=22\nreduce_menu_opacity=12\nmenu_blur_radius=2\ntooltip_blur_radius=2\nopaque=kaffeine,kmplayer,subtitlecomposer,kdenlive,vlc,avidemux,avidemux2_qt4,avidemux3_qt4,avidemux3_qt5,kamoso,QtCreator,VirtualBox,VirtualBoxVM,trojita,dragon,digikam,lyx,okular,gwenview,haruna,krita,elisa' \
    "$DEST/MeridianLagoon.kvconfig"
mkdir -p /etc/xdg/Kvantum
printf '[General]\ntheme=MeridianLagoon\n' > /etc/xdg/Kvantum/kvantum.kvconfig

# --- KDE colour scheme: Breeze Dark recoloured to Lagoon ------------------------------
CS=/usr/share/color-schemes
sed -e 's/32,35,38/14,21,30/g; s/41,44,48/20,30,42/g; s/20,22,24/10,16,23/g; s/29,31,34/16,24,33/g' \
    -e 's/61,174,233/20,184,166/g; s/30,87,116/17,94,89/g; s/39,44,49/16,24,34/g; s/32,36,40/13,20,28/g' \
    -e 's/^ColorScheme=.*/ColorScheme=MeridianLagoon/' -e 's/^Name=.*/Name=Meridian Lagoon/' -e '/^Name\[/d' \
    "$CS/BreezeDark.colors" > "$CS/MeridianLagoon.colors"

# --- Show the results in the build log ----------------------------------------------
echo "Kvantum theme:"; sed -n '1,12p' "$DEST/MeridianLagoon.kvconfig"; grep -c -i '#14b8a6' "$DEST/MeridianLagoon.svg"
grep -n -E '^(translucent_windows|blurring|popup_blurring|reduce_window_opacity|highlight\.color|transparent_dolphin_view)=' "$DEST/MeridianLagoon.kvconfig"
cat /etc/xdg/Kvantum/kvantum.kvconfig
grep -n -E '^(Name|ColorScheme)=|^\[Colors:Window\]' -A2 "$CS/MeridianLagoon.colors" | head -12
