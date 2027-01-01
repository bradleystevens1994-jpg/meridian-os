#!/usr/bin/env bash
# Meridian 2.0 "Dusk Glass": derive the frosted Kvantum theme and the KDE colour scheme
# from ones Fedora ships (KvArcDark from the kvantum package, Breeze Dark), recoloured
# to Meridian's Dusk palette: near-black violet greys, orange #F97316, amber, rose.
set -oue pipefail

# --- Kvantum: translucent, blurred windows and menus ----------------------------------
BASE=/usr/share/Kvantum/KvArcDark
DEST=/usr/share/Kvantum/MeridianDusk
if [ ! -f "$BASE/KvArcDark.svg" ] || [ ! -f "$BASE/KvArcDark.kvconfig" ]; then
    echo "KvArcDark not found in /usr/share/Kvantum - is the kvantum package installed?" >&2
    ls /usr/share/Kvantum >&2 || true
    exit 1
fi
mkdir -p "$DEST"
sed -e 's/#5294e2/#f97316/Ig; s/#58acff/#fb923c/Ig; s/#4693e6/#ea580c/Ig; s/#b74aff/#e11d48/Ig' \
    -e 's/#383c4a/#16141c/Ig; s/#404552/#1c1a23/Ig; s/#22252e/#0e0d12/Ig; s/#474d5d/#2a2732/Ig' \
    -e 's/#505666/#34303d/Ig; s/#4d5367/#312d3a/Ig; s/#3c404e/#1f1c26/Ig; s/#343844/#1a1820/Ig' \
    -e 's/#444a58/#2b2833/Ig; s/#2d303b/#141219/Ig; s/#111217/#09080c/Ig; s/#363c48/#211e28/Ig' \
    -e 's/#2f343f/#18161e/Ig; s/#262933/#100f15/Ig' \
    "$BASE/KvArcDark.svg" > "$DEST/MeridianDusk.svg"
sed -e 's/^author=.*/author=Meridian OS (derived from KvArcDark by Tsu Jan)/' \
    -e 's/^comment=.*/comment=Meridian 2.0 Dusk Glass: frosted, translucent windows in the Meridian sunset colours/' \
    -e 's/^translucent_windows=.*/translucent_windows=true/' \
    -e 's/^blurring=.*/blurring=true/' \
    -e 's/^popup_blurring=.*/popup_blurring=true/' \
    -e 's/^transparent_dolphin_view=.*/transparent_dolphin_view=true/' \
    -e 's/^window\.color=.*/window.color=#16141c/' \
    -e 's/^base\.color=.*/base.color=#1c1a23/' \
    -e 's/^alt\.base\.color=.*/alt.base.color=#1f1c26/' \
    -e 's/^button\.color=.*/button.color=#24212c/' \
    -e 's/^light\.color=.*/light.color=#3a3644/' \
    -e 's/^highlight\.color=.*/highlight.color=#f97316/' \
    -e 's/^inactive\.highlight\.color=.*/inactive.highlight.color=#c2410c/' \
    -e 's/^link\.color=.*/link.color=#fb923c/' \
    -e 's/^link\.visited\.color=.*/link.visited.color=#fbbf24/' \
    -e '/^\(reduce_window_opacity\|reduce_menu_opacity\|menu_blur_radius\|tooltip_blur_radius\|opaque\)=/d' \
    "$BASE/KvArcDark.kvconfig" > "$DEST/MeridianDusk.kvconfig"
# How see-through windows and menus are; photo, document and video apps stay solid.
sed -i '/^\[%General\]/a reduce_window_opacity=22\nreduce_menu_opacity=12\nmenu_blur_radius=2\ntooltip_blur_radius=2\nopaque=kaffeine,kmplayer,subtitlecomposer,kdenlive,vlc,avidemux,avidemux2_qt4,avidemux3_qt4,avidemux3_qt5,kamoso,QtCreator,VirtualBox,VirtualBoxVM,trojita,dragon,digikam,lyx,okular,gwenview,haruna,krita,elisa' \
    "$DEST/MeridianDusk.kvconfig"
mkdir -p /etc/xdg/Kvantum
printf '[General]\ntheme=MeridianDusk\n' > /etc/xdg/Kvantum/kvantum.kvconfig

# --- KDE colour scheme: Breeze Dark recoloured to Dusk ------------------------------
CS=/usr/share/color-schemes
sed -e 's/32,35,38/22,20,28/g; s/41,44,48/30,28,38/g; s/20,22,24/18,16,24/g; s/29,31,34/20,18,26/g' \
    -e 's/61,174,233/249,115,22/g; s/30,87,116/124,45,18/g; s/39,44,49/24,22,30/g; s/32,36,40/20,18,26/g' \
    -e 's/^ColorScheme=.*/ColorScheme=MeridianDusk/' -e 's/^Name=.*/Name=Meridian Dusk/' -e '/^Name\[/d' \
    "$CS/BreezeDark.colors" > "$CS/MeridianDusk.colors"

# --- Show the results in the build log ----------------------------------------------
echo "Kvantum theme:"; sed -n '1,12p' "$DEST/MeridianDusk.kvconfig"; grep -c -i '#f97316' "$DEST/MeridianDusk.svg"
grep -n -E '^(translucent_windows|blurring|popup_blurring|reduce_window_opacity|highlight\.color|transparent_dolphin_view)=' "$DEST/MeridianDusk.kvconfig"
cat /etc/xdg/Kvantum/kvantum.kvconfig
grep -n -E '^(Name|ColorScheme)=|^\[Colors:Window\]' -A2 "$CS/MeridianDusk.colors" | head -12
