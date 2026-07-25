// Marathon Shell launcher — center-stage panel:
// header | search field | 5×2 app tile grid | actions list | footer hints
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../"
import "../../components"

PopupWindow {
    id: root
    visible: false
    color:   "transparent"
    anchors { left: true; right: true; top: true; bottom: true }

    IpcHandler { target: "toggleLauncher"; function onCalled(args) { root.visible = !root.visible } }

    // Dim overlay
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.55)
        MouseArea { anchors.fill: parent; onClicked: root.visible = false }
    }

    // Panel — 780px wide centered, sharp edges, --line border
    Rectangle {
        id: panel
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top:              parent.top
        anchors.topMargin:        parent.height * 0.06

        width:  780
        height: content.implicitHeight
        color:  Appearance.bg
        border.color: Appearance.line
        border.width: 1

        PlusMarkers {}

        ColumnLayout {
            id: content
            anchors { left: parent.left; right: parent.right; top: parent.top }
            spacing: 0

            // ── Header ────────────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 24
                Layout.leftMargin: 24
                Layout.rightMargin: 24
                Layout.bottomMargin: 16

                RowLayout {
                    spacing: 10
                    Text {
                        text:  "LAUNCHER"
                        color: Appearance.fg
                        font { family: Appearance.fontDisplay; pixelSize: 22; weight: Font.Bold }
                        font.letterSpacing: 1
                    }
                    Text {
                        text:  "// QUERY"
                        color: Appearance.dim
                        font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeBase }
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text:  "SECT.A1 / 089"
                    color: Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                    font.letterSpacing: 2
                }
            }

            // ── Search field ──────────────────────────────────────────
            Item {
                Layout.fillWidth: true
                Layout.leftMargin: 24
                Layout.rightMargin: 24
                Layout.bottomMargin: 18
                height: 48

                Rectangle {
                    anchors.fill: parent
                    color: Appearance.bg1
                    border.color: searchField.activeFocus ? Appearance.lime : Appearance.line
                    border.width: 1
                }

                PixIcon {
                    id: searchIcon
                    anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                    iconName: "search"; size: 16; color: Appearance.lime
                }

                TextInput {
                    id: searchField
                    anchors { left: searchIcon.right; leftMargin: 12; right: hitsLabel.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    color: Appearance.fg
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeMid }
                    selectByMouse: true
                    clip: true

                    Text { anchors.fill: parent; text: "SEARCH APPS"; color: Appearance.dim; font: parent.font; visible: parent.text === "" }
                    onVisibleChanged: if (visible) forceActiveFocus()
                    Keys.onEscapePressed: root.visible = false
                }

                Text {
                    id: hitsLabel
                    anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    text:  String(appGrid.visibleCount).padStart(2, "0") + " HITS"
                    color: Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                    font.letterSpacing: 2
                }
            }

            // ── App tile grid (5 cols × 2 rows) ──────────────────────
            Grid {
                id: appGrid
                Layout.leftMargin: 24
                Layout.rightMargin: 24
                Layout.bottomMargin: 18

                columns: 5
                spacing: 10

                readonly property int visibleCount: repeater.count
                readonly property var apps: [
                    { name: "TERMINAL",  code: "GHOSTTY",  glyph: "█▌", exec: "ghostty" },
                    { name: "FILES",     code: "DOLPHIN",  glyph: "▤",  exec: "dolphin" },
                    { name: "WEB",       code: "FIREFOX",  glyph: "◉",  exec: "firefox" },
                    { name: "CODE",      code: "NVIM",     glyph: "{}",  exec: "ghostty -e nvim" },
                    { name: "MEDIA",     code: "MPV",      glyph: "▶",  exec: "mpv" },
                    { name: "MUSIC",     code: "SPOTIFY",  glyph: "♪",  exec: "spotify" },
                    { name: "IMAGE",     code: "GRADIA",   glyph: "◇",  exec: "gradia" },
                    { name: "MAIL",      code: "GEARY",    glyph: "✉",  exec: "geary" },
                    { name: "CALC",      code: "QALC",     glyph: "+×", exec: "qalculate-gtk" },
                    { name: "SETTINGS",  code: "CTRL",     glyph: "⚙",  exec: "systemsettings" },
                ]

                Repeater {
                    id: repeater
                    model: appGrid.apps.filter(a =>
                        searchField.text === "" ||
                        a.name.startsWith(searchField.text.toUpperCase()) ||
                        a.code.startsWith(searchField.text.toUpperCase())
                    )

                    delegate: AppTile {
                        required property var  modelData
                        required property int  index
                        app:      modelData
                        appIndex: index
                        tileSize: (780 - 48 - 40) / 5   // (panel - margins - gaps) / cols
                        onLaunched: root.visible = false
                    }
                }
            }

            // ── Actions divider ───────────────────────────────────────
            RowLayout {
                Layout.leftMargin: 24
                Layout.rightMargin: 24
                Layout.bottomMargin: 8
                spacing: 8

                Text { text: "//"; color: Appearance.lime; font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS } }
                Text { text: "ACTIONS"; color: Appearance.dim; font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }; font.letterSpacing: 2 }
                Rectangle { Layout.fillWidth: true; height: 1; color: Appearance.dim2 }
            }

            // ── Actions list ──────────────────────────────────────────
            ColumnLayout {
                Layout.leftMargin: 24
                Layout.rightMargin: 24
                Layout.bottomMargin: 14
                spacing: 0

                Repeater {
                    model: [
                        { glyph: ">",  name: "CALCULATOR",       desc: "DO SIMPLE MATH (QALC)",         exec: "qalculate-gtk" },
                        { glyph: "W",  name: "WALLPAPER ─ RANDOM", desc: "SWITCH TO A RANDOM WALLPAPER", exec: "hyprpaper-random" },
                        { glyph: "◐",  name: "SET MODE ─ DARK",  desc: "FORCE DARK SCHEME",              exec: "" },
                    ]
                    delegate: ActionRow {
                        required property var modelData
                        action: modelData
                        Layout.fillWidth: true
                        onTriggered: root.visible = false
                    }
                }
            }

            // ── Footer hints ──────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 24
                Layout.rightMargin: 24
                Layout.bottomMargin: 24

                Text {
                    text:  "↑↓ NAV · ⏎ EXEC · ESC EXIT"
                    color: Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                    font.letterSpacing: 2
                }
                Item { Layout.fillWidth: true }
                Text {
                    text:  "BUILD 28.93"
                    color: Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                    font.letterSpacing: 2
                }
            }
        }
    }

    onVisibleChanged: if (!visible) searchField.text = ""
}
