// Clock — large mono time in fg, date in dim — both uppercase
import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../"

RowLayout {
    spacing: 8

    SystemClock { id: clock; precision: SystemClock.Seconds }

    Text {
        text:  Qt.formatTime(clock.time, "HH:mm")
        color: Appearance.fg
        font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeLarge; weight: Font.Normal }
        Layout.alignment: Qt.AlignVCenter
    }

    Text {
        text:  Qt.formatDate(clock.time, "ddd").toUpperCase()
              + "." + Qt.formatDate(clock.time, "MM.dd")
        color: Appearance.dim
        font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeSmall }
        Layout.alignment: Qt.AlignVCenter
    }
}
