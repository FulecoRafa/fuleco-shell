// Notification popup manager — stub, expand with full design later
import QtQuick
import Quickshell

import "../../"
import "../../services"

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors { top: true; right: true }
            margins.top:   Appearance.barHeight + Appearance.spacing
            margins.right: Appearance.spacing

            implicitWidth:  320
            implicitHeight: notifColumn.implicitHeight
            color:  "transparent"

            Column {
                id: notifColumn
                spacing: Appearance.spacing / 2
                width: parent.width

                Repeater {
                    model: NotificationService.notifications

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
