import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications

import "../../"

Rectangle {
    required property Notification notification

    color:  Appearance.surface0
    radius: Appearance.radius
    height: contentLayout.implicitHeight + Appearance.paddingV * 2

    layer.enabled: true
    layer.effect: MultiEffect { shadowEnabled: true; shadowBlur: 0.4; shadowColor: "#40000000" }

    ColumnLayout {
        id: contentLayout
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: Appearance.paddingH }
        spacing: 2

        RowLayout {
            spacing: 8

            Image {
                source:  notification.appIcon
                width:   16; height: 16
                visible: source !== ""
                smooth:  true
            }

            Text {
                text:  notification.appName
                color: Appearance.subtext0
                font { family: Appearance.fontFamily; pixelSize: Appearance.fontSizeSmall }
                Layout.fillWidth: true
            }

            Text {
                text:  "✕"
                color: Appearance.overlay0
                font.pixelSize: Appearance.fontSizeSmall
                MouseArea { anchors.fill: parent; onClicked: notification.dismiss() }
            }
        }

        Text {
            text:    notification.summary
            color:   Appearance.text
            font { family: Appearance.fontFamily; pixelSize: Appearance.fontSizeBase; weight: Font.Medium }
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            visible: text !== ""
        }

        Text {
            text:    notification.body
            color:   Appearance.subtext0
            font { family: Appearance.fontFamily; pixelSize: Appearance.fontSizeSmall }
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            visible: text !== ""
        }
    }

    // Auto-dismiss
    Timer {
        interval: notification.expireTimeout > 0 ? notification.expireTimeout : 5000
        running:  true
        onTriggered: notification.dismiss()
    }
}
