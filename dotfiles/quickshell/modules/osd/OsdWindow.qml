// On-screen display for volume / brightness changes
import QtQuick
import QtQuick.Layouts
import Quickshell

import "../../"

PanelWindow {
    id: root

    anchors { bottom: true; horizontalCenter: true }
    margins.bottom: 48

    width:  220
    height: 48
    color:  "transparent"

    visible: osdTimer.running

    property string icon:  "󰕾"
    property real   value: 0.5
    property string label: ""

    function show(newIcon, newValue, newLabel) {
        icon  = newIcon
        value = newValue
        label = newLabel
        osdTimer.restart()
    }

    Timer { id: osdTimer; interval: 1800 }

    Rectangle {
        anchors.fill: parent
        color:  Appearance.surface0
        radius: Appearance.radius

        RowLayout {
            anchors { fill: parent; margins: Appearance.paddingH }
            spacing: Appearance.spacing

            Text {
                text:  root.icon
                color: Appearance.accent
                font { family: "Symbols Nerd Font"; pixelSize: 18 }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 6
                radius: 3
                color:  Appearance.surface1

                Rectangle {
                    width:  parent.width * Math.max(0, Math.min(1, root.value))
                    height: parent.height
                    radius: parent.radius
                    color:  Appearance.accent

                    Behavior on width { NumberAnimation { duration: 80 } }
                }
            }

            Text {
                text:  Math.round(root.value * 100) + "%"
                color: Appearance.subtext0
                font { family: Appearance.fontFamily; pixelSize: Appearance.fontSizeSmall }
                width: 32
            }
        }
    }
}
