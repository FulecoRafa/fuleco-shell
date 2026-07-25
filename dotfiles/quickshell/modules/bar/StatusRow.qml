// Live network · audio · battery status and controls.
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower

import "../../"
import "../../components"
import "../../services"

RowLayout {
    id: root
    spacing: 8

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery.ready && battery.isLaptopBattery

    Item {
        width: 16; height: 20
        PixIcon {
            anchors.centerIn: parent
            iconName: "wifi"
            size: 12
            color: SystemStatusService.connected ? Appearance.lime : Appearance.dim
        }
        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: ShellState.toggle("toggles")
        }
    }

    Item {
        implicitWidth: audioContent.implicitWidth
        implicitHeight: 20
        RowLayout {
            id: audioContent
            anchors.centerIn: parent
            spacing: 4
            PixIcon {
                iconName: AudioService.muted ? "x" : "volume"
                size: 13
                color: AudioService.muted ? Appearance.dim : Appearance.lime
            }
            Text {
                text: Math.round(AudioService.volume * 100) + "%"
                color: Appearance.fg2
                font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeSmall }
            }
        }
        MouseArea {
            anchors.fill: parent
            anchors.margins: -3
            cursorShape: Qt.PointingHandCursor
            onClicked: AudioService.toggleMute()
            onWheel: wheel => AudioService.adjustVolume(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
        }
    }

    Item {
        implicitWidth: batteryContent.implicitWidth
        implicitHeight: 20
        RowLayout {
            id: batteryContent
            anchors.centerIn: parent
            spacing: 4
            PixIcon { iconName: "battery"; size: 14; color: UPower.onBattery ? Appearance.lime : Appearance.dim }
            Text {
                text: root.hasBattery ? Math.round(root.battery.percentage) + "%" : "AC"
                color: Appearance.fg2
                font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeSmall }
            }
        }
        MouseArea {
            anchors.fill: parent
            anchors.margins: -3
            cursorShape: Qt.PointingHandCursor
            onClicked: ShellState.toggle("toggles")
        }
    }
}
