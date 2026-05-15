// Hyprland IPC service — exposes active window, workspace, etc.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

Scope {
    readonly property var activeWindow:    HyprlandData.activeWindow
    readonly property var focusedMonitor:  HyprlandData.focusedMonitor
    readonly property var workspaces:      Hyprland.workspaces

    function dispatch(cmd) { Hyprland.dispatch(cmd) }
}
