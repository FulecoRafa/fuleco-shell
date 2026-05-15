import QtQuick
import Quickshell.Hyprland

import "../../"

Rectangle {
    required property HyprlandWorkspace workspace

    width:  active ? 24 : 8
    height: 8
    radius: 4
    color:  active ? Appearance.accent : (occupied ? Appearance.surface1 : Appearance.overlay0)

    readonly property bool active:   workspace.id === HyprlandMonitor.activeWorkspace?.id
    readonly property bool occupied: workspace.windowCount > 0

    Behavior on width  { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    Behavior on color  { ColorAnimation  { duration: 150 } }

    MouseArea {
        anchors.fill: parent
        cursorShape:  Qt.PointingHandCursor
        onClicked:    Hyprland.dispatch("workspace " + workspace.id)
    }
}
