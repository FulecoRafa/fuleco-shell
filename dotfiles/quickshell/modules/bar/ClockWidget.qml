// Clock — lime primary time and compact mission date.
import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../"

RowLayout {
    spacing: 7

    SystemClock { id: clock; precision: SystemClock.Seconds }

    Text {
        text:  Qt.formatTime(clock.date, "HH:mm")
        color: Appearance.lime
        font { family: Appearance.fontDisplay; pixelSize: 19; weight: Font.Bold }
        Layout.alignment: Qt.AlignVCenter
    }

    Text {
        text:  Qt.formatDate(clock.date, "ddd").toUpperCase()
              + "." + Qt.formatDate(clock.date, "MM.dd")
        color: Appearance.dim
        font { family: Appearance.fontMono; pixelSize: 8 }
        font.letterSpacing: 1
        Layout.alignment: Qt.AlignVCenter
    }
}
