// Marathon Shell top strip — rigid geometry, live controls, no ornamental dead zones.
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

    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 1
        color: Appearance.line
    }
    Rectangle {
        anchors { left: parent.left; right: parent.right; top: parent.top }
        height: 1
        color: Appearance.dim2
        opacity: 0.45
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            id: launcherButton
            Layout.preferredWidth: Appearance.barHeight
            Layout.fillHeight: true
            color: launcherMouse.containsMouse ? Appearance.fg : Appearance.lime

            Item {
                anchors.centerIn: parent
                width: 20
                height: 20

                Rectangle { anchors.fill: parent; color: "transparent"; border.color: Appearance.ink; border.width: 2 }
                Rectangle { x: 5; y: 5; width: 10; height: 10; color: "transparent"; border.color: Appearance.ink; border.width: 1 }
                Rectangle { x: 8; y: 3; width: 4; height: 14; color: Appearance.ink }
                Rectangle { x: 3; y: 8; width: 14; height: 4; color: Appearance.ink }
                Rectangle { x: 8; y: 8; width: 4; height: 4; color: launcherButton.color }
            }

            MouseArea {
                id: launcherMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Quickshell.execDetached(["fuzzel"])
            }
        }

        Item { Layout.preferredWidth: 12 }
        WorkspaceRow { Layout.alignment: Qt.AlignVCenter }
        Item { Layout.preferredWidth: 12 }
        BarDivider {}

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 16
            Layout.rightMargin: 14
            spacing: 10

            Text {
                text: "//FOCUSED"
                color: Appearance.lime
                font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS; weight: Font.Bold }
                font.letterSpacing: 1
                Layout.alignment: Qt.AlignVCenter
            }

            PixIcon {
                iconName: "check"
                color: Appearance.lime
                size: 11
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: Hyprland.activeToplevel?.title?.toUpperCase() ?? "MARATHON SHELL"
                color: Appearance.fg2
                font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS; weight: Font.Medium }
                font.letterSpacing: 1
                elide: Text.ElideRight
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }
        }

        BarDivider {}

        RowLayout {
            spacing: 6
            Layout.leftMargin: 12
            Layout.rightMargin: 8

            RowLayout {
                spacing: 4
                Repeater {
                    model: SystemTray.items
                    delegate: TrayIcon {
                        required property var modelData
                        trayEntry: modelData
                    }
                }
            }

            TrayButton {
                iconName: "cpu"
                active: ShellState.panel === "dashboard"
                onClicked: ShellState.toggle("dashboard")
            }
            TrayButton {
                iconName: "vpn"
                active: ShellState.panel === "toggles"
                onClicked: ShellState.toggle("toggles")
            }
            TrayButton {
                iconName: "bell"
                active: ShellState.panel === "notifications" || NotificationService.count > 0
                onClicked: ShellState.toggle("notifications")
            }

            Item { Layout.preferredWidth: 4 }
            BarDivider {}
            Item { Layout.preferredWidth: 8 }

            Item {
                implicitWidth: clockWidget.implicitWidth
                implicitHeight: clockWidget.implicitHeight
                Layout.alignment: Qt.AlignVCenter

                ClockWidget {
                    id: clockWidget
                    anchors.fill: parent
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -5
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ShellState.toggle("time")
                }
            }

            Item { Layout.preferredWidth: 4 }
            StatusRow { Layout.alignment: Qt.AlignVCenter }
        }

        BarDivider {}

        Rectangle {
            id: powerButton
            Layout.preferredWidth: Appearance.barHeight
            Layout.fillHeight: true
            color: powerMouse.containsMouse ? Appearance.bg2 : Appearance.bg

            PixIcon {
                anchors.centerIn: parent
                iconName: "power"
                size: 14
                color: powerMouse.containsMouse ? Appearance.red : Appearance.dim
            }
            MouseArea {
                id: powerMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ShellState.toggle("session")
            }
        }
    }
}
