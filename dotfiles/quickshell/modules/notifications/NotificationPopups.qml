// Notification popup manager — stub, expand with full design later
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

import "../../"

Scope {
    NotificationServer {
        id: notifServer
        actionNamesEnabled:  true
        bodyMarkupEnabled:   true
        bodyHyperlinksEnabled: true
        imageSupportEnabled: true
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors { top: true; right: true }
            margins.top:   Appearance.barHeight + Appearance.spacing
            margins.right: Appearance.spacing

            width:  320
            height: notifColumn.implicitHeight
            color:  "transparent"

            Column {
                id: notifColumn
                spacing: Appearance.spacing / 2
                width: parent.width

                Repeater {
                    model: notifServer.trackedNotifications

                    delegate: NotificationCard {
                        required property var modelData
                        notification: modelData
                        width: notifColumn.width
                    }
                }
            }
        }
    }
}
