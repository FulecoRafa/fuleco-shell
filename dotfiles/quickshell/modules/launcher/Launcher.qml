// Application launcher — fullscreen overlay with fuzzy search
// Triggered via Hyprland bind or quickshell IPC
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

import "../../"

PopupWindow {
    id: root

    visible: false
    color:   "transparent"

    anchors { left: true; right: true; top: true; bottom: true }

    // Toggle from Hyprland keybind via: qs ipc call toggleLauncher
    IpcHandler {
        target: "toggleLauncher"
        function onCalled(args) { root.visible = !root.visible }
    }

    // Dim background
    Rectangle {
        anchors.fill: parent
        color:        "#99000000"

        MouseArea {
            anchors.fill: parent
            onClicked:    root.visible = false
        }
    }

    // Search box + results
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top:              parent.top
        anchors.topMargin:        parent.height * 0.15

        width:  480
        height: searchColumn.implicitHeight + Appearance.paddingV * 2
        color:  Appearance.surface0
        radius: Appearance.radius * 2

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowBlur:    0.5
            shadowColor:   "#60000000"
        }

        ColumnLayout {
            id: searchColumn
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: Appearance.paddingH }
            spacing: Appearance.spacing

            // Search field
            TextField {
                id: searchField
                Layout.fillWidth:   true
                placeholderText:    "Search apps..."
                color:              Appearance.text
                placeholderTextColor: Appearance.overlay0
                background: Rectangle { color: "transparent" }
                font { family: Appearance.fontFamily; pixelSize: Appearance.fontSizeLarge }

                onVisibleChanged: if (visible) forceActiveFocus()
                Keys.onEscapePressed: root.visible = false
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Appearance.surface1 }

            // Results — populated by AppSearch service (TODO: wire up)
            Repeater {
                model: AppSearch.results(searchField.text)
                delegate: AppEntry {
                    required property var modelData
                    app: modelData
                    Layout.fillWidth: true
                    onLaunched: root.visible = false
                }
            }
        }
    }

    onVisibleChanged: if (!visible) searchField.text = ""
}
