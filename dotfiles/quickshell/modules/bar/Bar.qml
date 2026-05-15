// Marathon Shell bar — exact design spec:
// [logo] [workspaces] | [//FOCUSED · window title] | [tray] [clock] [status] [power]
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

import "../../"
import "../../components"
import "../workspaces"

Rectangle {
    id: root
    color: Appearance.bg
    height: Appearance.barHeight

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ── LEFT: logo + workspaces ──────────────────────────────────────
        RowLayout {
            spacing: 8
            Layout.leftMargin: 10

            // Logo mark button (square lime block — opens launcher)
            Rectangle {
                width:  20; height: 20
                color:  Appearance.lime
                Layout.alignment: Qt.AlignVCenter

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.ipc("toggleLauncher")
                }
            }

            WorkspaceRow { Layout.alignment: Qt.AlignVCenter }
        }

        // ── DIVIDER ──────────────────────────────────────────────────────
        BarDivider {}

        // ── CENTER: focused tag + window title ───────────────────────────
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 14
            Layout.rightMargin: 14
            spacing: 10

            // //FOCUSED tag
            Rectangle {
                color:   "transparent"
                border.color: Appearance.lime
                border.width: 1
                height:  18
                width:   focusedLabel.implicitWidth + 12
                Layout.alignment: Qt.AlignVCenter

                Text {
                    id: focusedLabel
                    anchors.centerIn: parent
                    text:  "//FOCUSED"
                    color: Appearance.lime
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS; weight: Font.Medium }
                    letterSpacing: 1
                }
            }

            // Check icon + window title
            RowLayout {
                spacing: 6
                Layout.alignment: Qt.AlignVCenter

                PixIcon {
                    iconName: "check"
                    color:    Appearance.lime
                    size:     12
                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    text:  HyprlandData.activeWindow?.title?.toUpperCase() ?? "─"
                    color: Appearance.fg
                    font { family: Appearance.fontDisplay; pixelSize: Appearance.fontSizeMid; weight: Font.Medium }
                    letterSpacing: 1
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
        }

        // ── DIVIDER ──────────────────────────────────────────────────────
        BarDivider {}

        // ── RIGHT: tray + clock + status + power ─────────────────────────
        RowLayout {
            spacing: 10
            Layout.rightMargin: 0

            // Tray icons
            RowLayout {
                spacing: 4
                Layout.alignment: Qt.AlignVCenter

                TrayButton { iconName: "bell";  onClicked: Quickshell.ipc("toggleNotifications") }
                TrayButton { iconName: "ram";   onClicked: Quickshell.ipc("toggleToggles") }
                TrayButton { iconName: "vpn";   active: true; onClicked: Quickshell.ipc("toggleToggles") }
            }

            // Clock (clickable — opens dashboard)
            ClockWidget {
                Layout.alignment: Qt.AlignVCenter
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.ipc("toggleDashboard") }
            }

            // Status icons (clickable — opens quick toggles)
            StatusRow {
                Layout.alignment: Qt.AlignVCenter
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.ipc("toggleToggles") }
            }

            // Power button
            Rectangle {
                id: powerBtn
                width:  Appearance.barHeight; height: Appearance.barHeight
                color:  powerHover.containsMouse ? Appearance.bg1 : Appearance.bg
                Layout.alignment: Qt.AlignVCenter

                PixIcon {
                    anchors.centerIn: parent
                    iconName: "power"
                    size:     14
                    color:    powerHover.containsMouse ? Appearance.lime : Appearance.dim
                }

                MouseArea { id: powerHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.ipc("toggleSession") }
            }
        }
    }
}
