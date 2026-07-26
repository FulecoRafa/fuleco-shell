// Marathon Shell design tokens — import this singleton anywhere
pragma Singleton
import QtQuick

QtObject {
    // ── Palette (exact design CSS vars) ──────────────────────────────────
    readonly property color bg:          "#000000"   // --bg
    readonly property color bg1:         "#0a0a07"   // --bg-1
    readonly property color bg2:         "#14140e"   // --bg-2
    readonly property color dim:         "#6b6b5c"   // --dim
    readonly property color dim2:        "#3a3a32"   // --dim-2
    readonly property color fg:          "#f1f1e3"   // --fg
    readonly property color fg2:         "#c6c6b5"   // --fg-2
    readonly property color ink:         "#07070a"   // --ink (text on lime)
    readonly property color lime:        "#caf03a"   // --lime
    readonly property color lime2:       "#a8c82e"   // --lime-2 (approx oklch(0.86 0.22 122))
    readonly property color red:         "#c04545"   // --red  (approx oklch(0.66 0.22 22))
    readonly property color violet:      "#5516a8"
    readonly property color violetDeep:  "#21064f"
    readonly property color line:        Qt.rgba(241/255, 241/255, 227/255, 0.16)   // --line
    readonly property color lineStrong:  Qt.rgba(241/255, 241/255, 227/255, 0.55)  // --line-strong

    // ── Aliases for consistency with existing code ──────────────────────
    readonly property color base:     bg
    readonly property color surface0: bg1
    readonly property color surface1: bg2
    readonly property color overlay0: dim
    readonly property color text:     fg
    readonly property color accent:   lime
    readonly property color accent2:  lime2

    // ── Layout ───────────────────────────────────────────────────────────
    readonly property int barHeight:  48    // compact technical strip from the reference
    readonly property int radius:      0    // design is sharp — no rounding
    readonly property int spacing:     8
    readonly property int paddingH:   14
    readonly property int paddingV:   10

    // ── Typography ───────────────────────────────────────────────────────
    readonly property string fontDisplay: "Oswald, CaskaydiaCove Nerd Font, sans-serif"
    readonly property string fontMono:    "JetBrains Mono, CaskaydiaCove Nerd Font Mono, monospace"
    readonly property string fontPix:     "VT323, JetBrains Mono, monospace"

    // Compat aliases
    readonly property string fontFamily:      fontDisplay
    readonly property string fontFamilyMono:  fontMono
    readonly property string fontFamilyRetro: fontPix

    readonly property int fontSizeXS:    9
    readonly property int fontSizeSmall: 11
    readonly property int fontSizeBase:  12
    readonly property int fontSizeMid:   14
    readonly property int fontSizeLarge: 16

    // ── Bar bg (solid black, not translucent) ────────────────────────────
    readonly property color barBg: bg
}
