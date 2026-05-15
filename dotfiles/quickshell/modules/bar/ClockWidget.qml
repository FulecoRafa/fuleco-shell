import QtQuick
import QtQuick.Layouts
import Quickshell

import "../../"

RowLayout {
    spacing: 6

    SystemClock { id: clock; precision: SystemClock.Seconds }

    Text {
        text: Qt.formatTime(clock.time, "HH:mm")
        color: Appearance.text
        font { family: Appearance.fontFamily; pixelSize: Appearance.fontSizeBase; weight: Font.Medium }
    }

    Text {
        text: Qt.formatDate(clock.time, "ddd d MMM")
        color: Appearance.subtext0
        font { family: Appearance.fontFamily; pixelSize: Appearance.fontSizeSmall }
    }
}
