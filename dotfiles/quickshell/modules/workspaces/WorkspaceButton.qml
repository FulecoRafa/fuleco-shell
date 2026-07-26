import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import "../../"

Rectangle {
    id: root
    required property int workspaceId

    function workspaceForId() {
        const values = Hyprland.workspaces.values
        for (let index = 0; index < values.length; ++index) {
            if (values[index].id === workspaceId)
                return values[index]
        }
        return null
    }

    readonly property var workspace: workspaceForId()
    readonly property bool active: workspaceId === Hyprland.focusedMonitor?.activeWorkspace?.id
    readonly property bool occupied: (workspace?.windowCount ?? 0) > 0

    Layout.preferredWidth: 32
    Layout.preferredHeight: 22
    color: active ? Appearance.lime : (workspaceMouse.containsMouse ? Appearance.bg2 : "transparent")
    border.color: active ? Appearance.lime : (occupied ? Appearance.lineStrong : Appearance.dim2)
    border.width: 1

    Behavior on color { ColorAnimation { duration: 100 } }
    Behavior on border.color { ColorAnimation { duration: 100 } }

    Text {
        anchors.centerIn: parent
        text: String(root.workspaceId).padStart(2, "0")
        color: root.active ? Appearance.ink : (root.occupied ? Appearance.fg : Appearance.dim)
        font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeSmall; weight: root.active ? Font.Bold : Font.Normal }
        font.letterSpacing: 1
    }

    MouseArea {
        id: workspaceMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Quickshell.execDetached([
            "hyprctl", "dispatch",
            "hl.dsp.focus({ workspace = " + root.workspaceId + " })"
        ])
    }
}
