import QtQuick
import QtQuick.Layouts
import Quickshell

import "../../"

Rectangle {
    required property var app  // { name, icon, exec, description }

    signal launched()

    height: 44
    radius: Appearance.radius / 2
    color:  hovered ? Appearance.surface1 : "transparent"

    property bool hovered: false

    RowLayout {
        anchors { fill: parent; leftMargin: Appearance.paddingH; rightMargin: Appearance.paddingH }
        spacing: Appearance.spacing

        Image {
            source: app.icon ?? ""
            width:  28; height: 28
            smooth: true; mipmap: true
            visible: source !== ""
        }

        Rectangle {
            width: 28; height: 28
            radius: 6
            color: Appearance.accent
            visible: !appIcon.visible

            Text {
                anchors.centerIn: parent
                text:  (app.name ?? "?")[0].toUpperCase()
                color: Appearance.base
                font { family: Appearance.fontFamily; pixelSize: 14; weight: Font.Bold }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                text:  app.name ?? ""
                color: Appearance.text
                font { family: Appearance.fontFamily; pixelSize: Appearance.fontSizeBase }
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text:    app.description ?? ""
                color:   Appearance.subtext0
                font { family: Appearance.fontFamily; pixelSize: Appearance.fontSizeSmall }
                elide:   Text.ElideRight
                visible: text !== ""
                Layout.fillWidth: true
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered:    parent.hovered = true
        onExited:     parent.hovered = false
        onClicked: {
            Quickshell.execDetached(app.exec)
            launched()
        }
    }
}
