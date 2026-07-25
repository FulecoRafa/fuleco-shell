// Action row — glyph | name + desc | EXEC →
import QtQuick
import QtQuick.Layouts
import "../../"

Rectangle {
    property var action: ({})
    signal triggered()

    height: 44
    color:  hov.containsMouse ? Appearance.bg1 : "transparent"
    border.color: hov.containsMouse ? Appearance.line : "transparent"
    border.width: 1

    RowLayout {
        anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
        spacing: 12

        // Glyph block
        Rectangle {
            width:  28; height: 28
            color:  "transparent"
            border.color: Appearance.line
            border.width: 1

            Text {
                anchors.centerIn: parent
                text:  action.glyph ?? ">"
                color: Appearance.fg
                font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeMid }
            }
        }

        // Name + desc
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                text:  action.name ?? ""
                color: Appearance.fg
                font { family: Appearance.fontDisplay; pixelSize: Appearance.fontSizeMid; weight: Font.Medium }
                font.letterSpacing: 1
            }

            Text {
                text:  action.desc ?? ""
                color: Appearance.dim
                font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                font.letterSpacing: 2
            }
        }

        Text {
            text:  "EXEC →"
            color: Appearance.dim
            font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
            font.letterSpacing: 2
        }
    }

    MouseArea {
        id: hov
        anchors.fill: parent
        hoverEnabled: true
        cursorShape:  Qt.PointingHandCursor
        onClicked: {
            if (action.exec) Quickshell.execDetached(action.exec.split(" "))
            triggered()
        }
    }
}
