// Hyprland workspace indicators
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland

import "../../"

RowLayout {
    spacing: 4

    Repeater {
        model: HyprlandMonitor.activeWorkspace ? Hyprland.workspaces : []

        delegate: WorkspaceButton {
            required property var modelData
            workspace: modelData
        }
    }
}
