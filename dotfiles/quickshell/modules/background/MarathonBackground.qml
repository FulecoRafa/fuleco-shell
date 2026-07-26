import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

import "../.."
import "../../components"
import "../../services"

PanelWindow {
    id: root

    anchors { top: true; bottom: true; left: true; right: true }
    color: "#000000"
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Background

    ShaderEffect {
        id: surface
        anchors.fill: parent
        property real time: 0
        property real viewportWidth: width
        property real viewportHeight: height
        fragmentShader: Qt.resolvedUrl("../../shaders/marathon-noise.frag.qsb")

        Timer {
            interval: 125
            running: true
            repeat: true
            onTriggered: surface.time += 0.125
        }
    }

    PlusMarkers { anchors.margins: 20 }

    Column {
        anchors {
            left: parent.left
            leftMargin: Math.max(48, parent.width * 0.045)
            top: parent.top
            topMargin: Math.max(118, parent.height * 0.135)
        }
        spacing: 2

        Text {
            text: "MARATHON"
            color: Appearance.lime
            font { family: Appearance.fontDisplay; pixelSize: Math.max(58, root.width * 0.047); weight: Font.Black }
            font.letterSpacing: -1
        }
        Text {
            text: "SHELL"
            color: Appearance.lime
            font { family: Appearance.fontDisplay; pixelSize: Math.max(34, root.width * 0.028); weight: Font.Black }
            topPadding: -14
        }
        Text {
            text: "// QUICKSHELL CONFIG  ·  CAELESTIA PARITY  ·  BUILD 28.93"
            color: Appearance.fg2
            font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
            font.letterSpacing: 3
            topPadding: 6
        }
        Text {
            width: Math.min(520, root.width * 0.43)
            text: "A LINUX DESKTOP SHELL FOR HYPRLAND + QUICKSHELL.\nBAR, LAUNCHER, DASHBOARD, NOTIFICATIONS, OSD,\nSESSION, LOCK SCREEN AND QUICK TOGGLES."
            color: Appearance.fg2
            font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
            font.letterSpacing: 2
            lineHeight: 1.65
            topPadding: 14
        }
        Rectangle {
            width: actionText.implicitWidth + 16
            height: 22
            color: "transparent"
            border.color: Appearance.red
            border.width: 1
            Text {
                id: actionText
                anchors.centerIn: parent
                text: "SUPER + R  //  OPEN LAUNCHER"
                color: Appearance.red
                font { family: Appearance.fontMono; pixelSize: 8 }
                font.letterSpacing: 1
            }
        }
    }

    Column {
        anchors { right: parent.right; rightMargin: 46; top: parent.top; topMargin: 68 }
        spacing: 2
        Text {
            anchors.right: parent.right
            text: "// MARATHON · SHELL"
            color: Appearance.lime
            font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS; weight: Font.Bold }
            font.letterSpacing: 4
        }
        Text {
            anchors.right: parent.right
            text: "TAU CETI IV / SURFACE DATA"
            color: Appearance.lime
            font { family: Appearance.fontDisplay; pixelSize: 24; weight: Font.Bold }
            font.letterSpacing: 1
        }
        Text {
            anchors.right: parent.right
            text: "'DEATH IS THE FIRST STEP'"
            color: Appearance.dim
            font { family: Appearance.fontMono; pixelSize: 8 }
            font.letterSpacing: 3
        }
    }

    Row {
        anchors { left: parent.left; leftMargin: 48; bottom: parent.bottom; bottomMargin: 50 }
        spacing: 58

        Repeater {
            model: [
                { label: "CONTAINER", value: "C24", detail: "" },
                { label: "MEMORY", value: SystemStatusService.memoryPercent + "%", detail: "LIVE" },
                { label: "NETWORK", value: SystemStatusService.connected ? "ONLINE" : "OFFLINE", detail: "LINK" },
                { label: "SURFACE", value: "66.40", detail: "CUM" }
            ]
            delegate: Column {
                required property var modelData
                spacing: 1
                Text {
                    text: modelData.label
                    color: Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: 7 }
                    font.letterSpacing: 2
                }
                Text { text: modelData.value; color: Appearance.lime; font { family: Appearance.fontDisplay; pixelSize: 17; weight: Font.Bold } }
                Text { text: modelData.detail; color: Appearance.dim2; font { family: Appearance.fontMono; pixelSize: 7 } }
            }
        }
    }

    Column {
        anchors { right: parent.right; rightMargin: 48; bottom: parent.bottom; bottomMargin: 38 }
        spacing: 0
        SystemClock { id: clock; precision: SystemClock.Seconds }
        Text {
            anchors.right: parent.right
            text: "// LOCAL TIME"
            color: Appearance.lime
            font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS; weight: Font.Bold }
            font.letterSpacing: 3
        }
        Text {
            anchors.right: parent.right
            text: Qt.formatTime(clock.date, "HH:mm")
            color: Appearance.fg
            font { family: Appearance.fontDisplay; pixelSize: Math.max(72, root.width * 0.058); weight: Font.Black }
        }
        Text {
            anchors.right: parent.right
            text: Qt.formatDate(clock.date, "ddd  ·  MM.dd.yyyy").toUpperCase() + "  ·  TAU CETI IV"
            color: Appearance.fg2
            font { family: Appearance.fontMono; pixelSize: 8 }
            font.letterSpacing: 2
        }
    }
}
