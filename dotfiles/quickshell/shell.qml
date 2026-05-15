// fuleco-shell — Quickshell root
// https://quickshell.outfoxxed.me/
// Structure inspired by caelestia-dots/shell

import Quickshell
import Quickshell.Wayland
import QtQuick

import "modules/bar"
import "modules/notifications"
import "modules/osd"
import "services"

ShellRoot {
    // Global services (single instances)
    HyprlandService { id: hyprlandSvc }
    AudioService     { id: audioSvc }
    BrightnessService { id: brightnessSvc }

    // Bar on every screen
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors { top: true; left: true; right: true }
            height: Appearance.barHeight
            color:  "transparent"
            exclusionMode: ExclusionMode.Exclusive

            Bar { anchors.fill: parent }
        }
    }

    // OSD overlay (volume/brightness)
    Variants {
        model: Quickshell.screens

        OsdWindow {
            required property var modelData
            screen: modelData
        }
    }

    // Notification popups
    NotificationPopups {}
}
