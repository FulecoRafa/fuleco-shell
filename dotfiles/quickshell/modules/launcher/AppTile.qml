// App tile — square, number top-left, glyph center, name+code bottom
// active = lime bg + ink text, inactive = transparent + --line border
import QtQuick
import QtQuick.Layouts
import "../../"

Rectangle {
    id: root
    property var    app:      ({})
    property int    appIndex: 0
    property real   tileSize: 130
    signal launched()

    width:  tileSize; height: tileSize
    color:  (active || hov.containsMouse) ? Appearance.lime : "transparent"
    border.color: (active || hov.containsMouse) ? Appearance.lime : Appearance.line
    border.width: 1

    readonly property bool active: false  // TODO: wire to selected index

    Behavior on color        { ColorAnimation { duration: 80 } }
    Behavior on border.color { ColorAnimation { duration: 80 } }

    // Index (top-left)
    Text {
        anchors { top: parent.top; left: parent.left; margins: 10 }
        text:  String(appIndex + 1).padStart(2, "0")
        color: (root.active || hov.containsMouse) ? Qt.rgba(Appearance.ink.r, Appearance.ink.g, Appearance.ink.b, 0.75) : Qt.rgba(Appearance.fg.r, Appearance.fg.g, Appearance.fg.b, 0.5)
        font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
        font.letterSpacing: 2
    }

    // Glyph (center)
    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -8
        text:  app.glyph ?? ""
        color: (root.active || hov.containsMouse) ? Appearance.ink : Appearance.fg
        font { family: Appearance.fontDisplay; pixelSize: 28; weight: Font.Bold }
    }

    // Name + code (bottom)
    ColumnLayout {
        anchors { bottom: parent.bottom; left: parent.left; right: parent.right; margins: 10 }
        spacing: 1

        Text {
            text:  app.name ?? ""
            color: (root.active || hov.containsMouse) ? Appearance.ink : Appearance.fg
            font { family: Appearance.fontDisplay; pixelSize: 12; weight: Font.Medium }
            font.letterSpacing: 1
            Layout.fillWidth: true
            elide: Text.ElideRight
        }

        Text {
            text:  app.code ?? ""
            color: (root.active || hov.containsMouse) ? Qt.rgba(Appearance.ink.r, Appearance.ink.g, Appearance.ink.b, 0.65) : Appearance.dim
            font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
            font.letterSpacing: 2
            Layout.fillWidth: true
        }
    }

    MouseArea {
        id: hov
        anchors.fill: parent
        hoverEnabled: true
        cursorShape:  Qt.PointingHandCursor
        onClicked: {
            if (app.exec) Quickshell.execDetached(app.exec.split(" "))
            root.launched()
        }
    }
}
