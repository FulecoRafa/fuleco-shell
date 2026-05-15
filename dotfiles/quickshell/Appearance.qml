// Global appearance constants — import this singleton anywhere
pragma Singleton
import QtQuick

QtObject {
    // Palette (matches themes/hypr/colors.lua)
    readonly property color base:     "#1e1e2e"
    readonly property color mantle:   "#181825"
    readonly property color crust:    "#11111b"
    readonly property color surface0: "#313244"
    readonly property color surface1: "#45475a"
    readonly property color overlay0: "#6c7086"
    readonly property color text:     "#cdd6f4"
    readonly property color subtext0: "#a6adc8"
    readonly property color accent:   "#cba6f7"
    readonly property color accent2:  "#89b4fa"
    readonly property color red:      "#f38ba8"
    readonly property color green:    "#a6e3a1"
    readonly property color yellow:   "#f9e2af"
    readonly property color peach:    "#fab387"

    // Layout
    readonly property int barHeight:   36
    readonly property int radius:       8
    readonly property int spacing:      8
    readonly property int paddingH:    12
    readonly property int paddingV:     6

    // Typography
    readonly property string fontFamily: "Inter"
    readonly property int fontSizeSmall:  11
    readonly property int fontSizeBase:   13
    readonly property int fontSizeLarge:  15

    // Transparency
    readonly property color barBg: Qt.rgba(
        parseInt("1e", 16) / 255,
        parseInt("1e", 16) / 255,
        parseInt("2e", 16) / 255,
        0.85
    )
}
