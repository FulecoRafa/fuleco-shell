// Tray icon button — 1px border, icon, lime when active
import QtQuick
import "../../"
import "../../components"

Rectangle {
    id: root
    property string iconName: ""
    property bool   active:   false
    signal clicked()

    width:  24; height: 24
    color:  "transparent"
    border.color: active ? Appearance.lime : (hov.containsMouse ? Appearance.lineStrong : Appearance.line)
    border.width: 1

    PixIcon {
        anchors.centerIn: parent
        iconName: root.iconName
        size:     12
        color:    root.active ? Appearance.lime : (hov.containsMouse ? Appearance.fg : Appearance.dim)
    }

    MouseArea { id: hov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
