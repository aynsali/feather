pragma Singleton
import QtQuick

// macOS-neutral design tokens, light + dark. Emerald is the only accent.
// Wallpaper choice changes the desktop behind the surfaces, never the
// neutral surface colours (light/dark must work on every wallpaper).
QtObject {
    id: theme

    property bool dark: false
    property bool animations: true        // potato toggle (sidebar menu)
    property string wallpaper: "emerald"  // emerald | ocean | sand | graphite
    readonly property int animMs: animations ? 220 : 0
    readonly property int animFastMs: animations ? 140 : 0

    readonly property string fontFamily: "Inter"
    readonly property int railWidth: 46
    readonly property int menuWidth: 430
    readonly property int topBarHeight: 30
    readonly property int radius: 14
    readonly property int radiusSmall: 9

    // Surfaces / text (macOS system neutrals)
    readonly property color bg: dark ? "#1c1c1e" : "#f5f5f7"
    readonly property color surface: dark ? "#2c2c2e" : "#ffffff"
    readonly property color surfaceMuted: dark ? "#242426" : "#ececf0"
    readonly property color surfaceHover: dark ? "#3a3a3c" : "#e8e8ed"
    readonly property color text: dark ? "#f5f5f7" : "#1d1d1f"
    readonly property color textSecondary: dark ? "#98989f" : "#6e6e73"
    readonly property color separator: dark ? "#33ffffff" : "#14000000"
    readonly property color shadow: dark ? "#66000000" : "#1f000000"

    // Emerald accent + semantic colours
    readonly property color accent: dark ? "#2fbf71" : "#0a7a55"
    readonly property color accentSoft: dark ? "#1d3a2a" : "#e2f2e9"
    readonly property color onAccent: "#ffffff"
    readonly property color gold: dark ? "#ffd60a" : "#b8860b"
    readonly property color danger: "#ff3b30"
    readonly property color warning: "#ff9500"
    readonly property color info: "#0a84ff"

    readonly property var wallpapers: [
        { id: "emerald",  name: "Emerald Forest", file: "emerald-forest.png", swatch: "#0b3d2e" },
        { id: "ocean",    name: "Deep Ocean",     file: "deep-ocean.png",     swatch: "#0a2e4a" },
        { id: "sand",     name: "Warm Sand",      file: "warm-sand.png",      swatch: "#c9a86a" },
        { id: "graphite", name: "Graphite",       file: "graphite.png",       swatch: "#2c2c2e" }
    ]

    function wallpaperFile(id) {
        for (var i = 0; i < wallpapers.length; i++)
            if (wallpapers[i].id === id) return wallpapers[i].file;
        return wallpapers[0].file;
    }
}
