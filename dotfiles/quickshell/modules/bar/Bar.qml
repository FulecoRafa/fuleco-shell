// Marathon Shell bar — exact design spec:
// [logo] [workspaces] | [//FOCUSED · window title] | [tray] [clock] [status] [power]
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray

import "../../"
import "../../components"
import "../../services"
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
                    onClicked: Quickshell.execDetached(["fuzzel"])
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
                    font.letterSpacing: 1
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
                    text:  Hyprland.activeToplevel?.title?.toUpperCase() ?? "─"
                    color: Appearance.fg
                    font { family: Appearance.fontDisplay; pixelSize: Appearance.fontSizeMid; weight: Font.Medium }
                    font.letterSpacing: 1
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

                Repeater {
                    model: SystemTray.items
                    delegate: TrayIcon {
                        required property var modelData
                        trayEntry: modelData
                    }
                }

                TrayButton {
                    iconName: "bell"
                    active: NotificationService.count > 0
                    onClicked: ShellState.toggle("notifications")
                }
                TrayButton {
                    iconName: "ram"
                    active: SystemStatusService.memoryPercent >= 80
                    onClicked: ShellState.toggle("toggles")
                }
                TrayButton {
                    iconName: "vpn"
                    active: SystemStatusService.connected
                    onClicked: ShellState.toggle("toggles")
                }
            }

            // Clock (clickable — opens dashboard)
            Item {
                implicitWidth: clockWidget.implicitWidth
                implicitHeight: clockWidget.implicitHeight
                Layout.alignment: Qt.AlignVCenter

                ClockWidget {
                    id: clockWidget
                    anchors.fill: parent
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.toggle("dashboard") }
            }

            // Status icons (clickable — opens quick toggles)
            Item {
                implicitWidth: statusRow.implicitWidth
                implicitHeight: statusRow.implicitHeight
                Layout.alignment: Qt.AlignVCenter

                StatusRow { id: statusRow; anchors.fill: parent }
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

                MouseArea { id: powerHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.toggle("session") }
            }
        }
    }
}
