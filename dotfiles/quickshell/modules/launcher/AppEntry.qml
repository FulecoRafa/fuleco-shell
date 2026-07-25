import QtQuick
import QtQuick.Layouts
import Quickshell

import "../../"

Rectangle {
    required property var app

    signal launched()

    height:  44
    radius:  0
    color:   hovered ? Appearance.surface1 : "transparent"

    property bool hovered: false

    // Left accent on hover
    Rectangle {
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
        width:   2
        color:   Appearance.accent
        visible: parent.hovered
    }

    RowLayout {
        anchors { fill: parent; leftMargin: Appearance.paddingH + 4; rightMargin: Appearance.paddingH }
        spacing: Appearance.spacing

        Image {
            id: appIcon
            source: app.icon ?? ""
            width:  24; height: 24
            smooth: true; mipmap: true
            visible: status === Image.Ready
        }

        // Fallback initial block
        Rectangle {
            width: 24; height: 24
            color:   "transparent"
            visible: !appIcon.visible

            Text {
                anchors.centerIn: parent
                text:  (app.name ?? "?")[0].toUpperCase()
                color: Appearance.accent
                font { family: Appearance.fontFamily; pixelSize: 14; weight: Font.Bold }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                text:  (app.name ?? "").toUpperCase()
                color: hovered ? Appearance.text : Appearance.subtext1
                font { family: Appearance.fontFamily; pixelSize: Appearance.fontSizeBase; weight: Font.Medium }
                font.letterSpacing: 1
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text:    app.description ?? ""
                color:   Appearance.overlay0
                font { family: Appearance.fontFamilyMono; pixelSize: Appearance.fontSizeSmall }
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
