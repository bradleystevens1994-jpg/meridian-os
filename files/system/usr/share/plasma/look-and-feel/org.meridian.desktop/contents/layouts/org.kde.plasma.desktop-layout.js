// Meridian OS 2.0 "Dusk Glass" (Lagoon palette) default desktop layout.
// Plasma runs this the first time a user logs in with no Plasma settings of their own,
// and again whenever the Meridian Global Theme is applied with its desktop layout.

// --- Taskbar: a floating glass pill in the centre with the Start button and apps ---
var apps = new Panel;
apps.location = "bottom";
apps.height = 50;
apps.floating = true;
apps.lengthMode = "fit";
apps.alignment = "center";
try { apps.opacity = "translucent"; } catch (e) {}

var launcher = apps.addWidget("org.kde.plasma.kickoff");
launcher.currentConfigGroup = ["General"];
launcher.writeConfig("icon", "meridian-start");

// Azen Search is a third-party widget from the KDE Store; add it only if it's installed.
try {
    if (knownWidgetTypes.indexOf("com.azen.winsearch") !== -1) {
        var search = apps.addWidget("com.azen.winsearch");
        search.currentConfigGroup = ["General"];
        search.writeConfig("sizePreset", "large");
    }
} catch (e) {}

apps.addWidget("org.kde.plasma.marginsseparator");

var tasks = apps.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("fill", "false");
tasks.writeConfig("launchers", [
    "preferred://filemanager",
    "applications:org.kde.konsole.desktop",
    "preferred://browser",
    "applications:systemsettings.desktop",
    "applications:org.kde.discover.desktop",
    "applications:com.borgbase.Vorta.desktop"
]);

// --- A second glass pill on the right: tray (Wi-Fi, volume, battery), clock, Show Desktop ---
var tray = new Panel;
tray.location = "bottom";
tray.height = 50;
tray.floating = true;
tray.lengthMode = "fit";
tray.alignment = "right";
try { tray.opacity = "translucent"; } catch (e) {}

tray.addWidget("org.kde.plasma.systemtray");
var clock = tray.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("fontWeight", "400");
tray.addWidget("org.kde.plasma.showdesktop");

// --- Desktop: Lagoon wallpaper, glass clock and Brisbane weather cards on the left ---
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var desk = allDesktops[i];
    desk.wallpaperPlugin = "org.kde.image";
    desk.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desk.writeConfig("Image", "file:///usr/share/wallpapers/Meridian/");

    if (i === 0) {
        var analog = desk.addWidget("org.kde.plasma.analogclock", 48, 48, 224, 224);
        try { analog.userBackgroundHints = "StandardBackground"; } catch (e) {}

        var weather = desk.addWidget("org.kde.plasma.weather", 48, 288, 368, 336);
        try { weather.userBackgroundHints = "StandardBackground"; } catch (e) {}
        weather.currentConfigGroup = ["WeatherStation"];
        weather.writeConfig("provider", "bbcukmet");
        weather.writeConfig("placeInfo", "Brisbane, Australia, AU|2174003");
        weather.writeConfig("placeDisplayName", "Brisbane, Australia, AU");
        weather.currentConfigGroup = ["Units"];
        weather.writeConfig("temperatureUnit", "6001");
        weather.writeConfig("speedUnit", "9001");
        weather.writeConfig("pressureUnit", "5007");
        weather.writeConfig("visibilityUnit", "2007");
    }
}
