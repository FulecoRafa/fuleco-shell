// Hyprland IPC service — exposes active window, workspace, etc.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

Scope {
    readonly property var activeWindow:    Hyprland.activeToplevel
    readonly property var focusedMonitor:  Hyprland.focusedMonitor
    readonly property var workspaces:      Hyprland.workspaces

    function dispatchLua(cmd) { Quickshell.execDetached(["hyprctl", "dispatch", cmd]) }
}
