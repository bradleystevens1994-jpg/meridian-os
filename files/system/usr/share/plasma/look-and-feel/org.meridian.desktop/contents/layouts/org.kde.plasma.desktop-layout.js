// Meridian OS default desktop layout.
// Plasma runs this once, the first time a user logs in with no Plasma settings of their own.
// Existing users keep their own layout.

// --- Taskbar: bottom, 48 px, opaque, not floating, Windows 11-style centred group ---
var panel = new Panel;
panel.location = "bottom";
panel.height = 48;
panel.floating = false;
try { panel.opacity = "opaque"; } catch (e) {}

panel.addWidget("org.kde.plasma.panelspacer");

var launcher = panel.addWidget("org.kde.plasma.kickoff");
launcher.currentConfigGroup = ["General"];
launcher.writeConfig("icon", "meridian-start");

// Azen Search is a third-party widget from the KDE Store; add it only if it's installed.
try {
    if (knownWidgetTypes.indexOf("com.azen.winsearch") !== -1) {
        var search = panel.addWidget("com.azen.winsearch");
        search.currentConfigGroup = ["General"];
        search.writeConfig("sizePreset", "large");
    }
} catch (e) {}

var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("fill", "false");
tasks.writeConfig("launchers", [
    "applications:org.kde.konsole.desktop",
    "preferred://filemanager",
    "preferred://browser",
    "applications:systemsettings.desktop",
    "applications:org.kde.discover.desktop"
]);

panel.addWidget("org.kde.plasma.panelspacer");
panel.addWidget("org.kde.plasma.pager");
panel.addWidget("org.kde.plasma.marginsseparator");
panel.addWidget("org.kde.plasma.systemtray");

var clock = panel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("fontWeight", "400");

panel.addWidget("org.kde.plasma.showdesktop");

// --- Desktop: Meridian wallpaper, analogue clock and Brisbane weather on the left ---
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var desk = allDesktops[i];
    desk.wallpaperPlugin = "org.kde.image";
    desk.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desk.writeConfig("Image", "file:///usr/share/wallpapers/Meridian/");

    if (i === 0) {
        desk.addWidget("org.kde.plasma.analogclock", 48, 48, 224, 224);

        var weather = desk.addWidget("org.kde.plasma.weather", 48, 288, 368, 336);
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
