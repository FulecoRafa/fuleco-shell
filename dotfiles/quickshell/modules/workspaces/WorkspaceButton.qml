// Workspace button — "01" "02" mono, active = lime fill, occupied = lime border
import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../"

Rectangle {
    required property HyprlandWorkspace workspace

    readonly property bool active:   workspace.id === HyprlandMonitor.activeWorkspace?.id
    readonly property bool occupied: workspace.windowCount > 0

    width:  32; height: 22
    color:  active ? Appearance.lime : "transparent"
    border.color: active ? Appearance.lime : (occupied ? Appearance.lime : Appearance.dim2)
    border.width: 1

    Behavior on color        { ColorAnimation { duration: 100 } }
    Behavior on border.color { ColorAnimation { duration: 100 } }

    Text {
        anchors.centerIn: parent
        text:  String(workspace.id).padStart(2, "0")
        color: active ? Appearance.ink : (occupied ? Appearance.fg : Appearance.dim)
        font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeSmall; weight: Font.Normal }
        font.letterSpacing: 1
    }

    MouseArea {
        anchors.fill: parent
        cursorShape:  Qt.PointingHandCursor
        onClicked: Quickshell.execDetached([
            "hyprctl", "dispatch",
            "hl.dsp.focus({ workspace = " + workspace.id + " })"
        ])
    }
}
