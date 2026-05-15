// Right side of bar: battery, volume, network, tray
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

import "../../"

RowLayout {
    spacing: Appearance.spacing / 2

    // System tray
    Repeater {
        model: SystemTrayModel { }
        delegate: TrayIcon { required property var modelData; trayEntry: modelData }
    }

    // Battery (stub — wire up UPower service when ready)
    Text {
        id: batteryLabel
        text: "🔋"
        color: Appearance.text
        font.pixelSize: Appearance.fontSizeBase
        visible: false   // enable when BatteryService is implemented
    }

    // Volume indicator (stub)
    Text {
        text: "󰕾"
        color: Appearance.subtext0
        font { family: "Symbols Nerd Font"; pixelSize: Appearance.fontSizeBase }
    }
}
