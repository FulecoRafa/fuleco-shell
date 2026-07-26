// fuleco-shell — Quickshell root
// https://quickshell.outfoxxed.me/
// Structure inspired by caelestia-dots/shell

import Quickshell
import Quickshell.Wayland
import QtQuick

import "modules/bar"
import "modules/background"
import "modules/controlcenter"
import "modules/notifications"
import "modules/osd"
import "services"

ShellRoot {
    // Animated desktop surface, below every application and shell layer.
    Variants {
        model: Quickshell.screens

        MarathonBackground {
            required property var modelData
            screen: modelData
        }
    }

    // Shared overlays controlled by the bar.
    ControlCenter {}

    // Bar on every screen
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors { top: true; left: true; right: true }
            implicitHeight: Appearance.barHeight
            color:  "transparent"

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
