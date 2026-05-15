// Right status: wifi · bt · battery%
import QtQuick
import QtQuick.Layouts
import "../../"
import "../../components"

RowLayout {
    spacing: 8

    PixIcon { iconName: "wifi"; size: 12; color: Appearance.lime }
    PixIcon { iconName: "bt";   size: 12; color: Appearance.lime }

    RowLayout {
        spacing: 4
        PixIcon { iconName: "battery"; size: 14; color: Appearance.lime }
        Text {
            text:  "76%"   // TODO: wire BatteryService
            color: Appearance.fg2
            font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeSmall }
        }
    }
}
