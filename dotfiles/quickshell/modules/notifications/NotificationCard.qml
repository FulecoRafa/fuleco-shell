// Notification card — exact design spec:
// [2px left stripe] [APP · CODE] [title in display] [body in mono] [ACK|DISMISS]
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications
import "../../"

Rectangle {
    required property Notification notification

    readonly property bool isWarn: notification.urgency === Notification.Critical

    color:  Appearance.bg1
    border.color: Appearance.line
    border.width: 1
    height: inner.implicitHeight + 24

    // Left accent stripe
    Rectangle {
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
        width: 2
        color: isWarn ? Appearance.red : Appearance.lime
    }

    ColumnLayout {
        id: inner
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12; leftMargin: 16 }
        spacing: 6

        // App · code + time
        RowLayout {
            Layout.fillWidth: true

            Text {
                text:  (notification.appName + " · " + notification.summary).toUpperCase().slice(0, 20)
                color: isWarn ? Appearance.red : Appearance.lime
                font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                font.letterSpacing: 2
                Layout.fillWidth: true
            }

            Text {
                text:  "NOW"
                color: Appearance.dim
                font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                font.letterSpacing: 2
            }
        }

        // Title
        Text {
            text:    notification.summary.toUpperCase()
            color:   isWarn ? Appearance.red : Appearance.fg
            font { family: Appearance.fontDisplay; pixelSize: 18; weight: Font.Medium }
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            visible: text !== ""
        }

        // Body
        Text {
            text:    notification.body.toUpperCase()
            color:   Appearance.fg2
            font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeSmall }
            wrapMode: Text.WordWrap
            lineHeight: 1.45
            Layout.fillWidth: true
            visible: text !== ""
        }

        // Action buttons
        RowLayout {
            spacing: 8

            // Primary (ACK / OPEN)
            Rectangle {
                color:  isWarn ? Appearance.red : Appearance.lime
                height: 24
                width:  ackLabel.implicitWidth + 20

                Text {
                    id: ackLabel
                    anchors.centerIn: parent
                    text: notification.actions.length > 0
                          ? notification.actions[0].text.toUpperCase()
                          : (isWarn ? "ACK" : "OPEN")
                    color: Appearance.ink
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS; weight: Font.Bold }
                    font.letterSpacing: 2
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (notification.actions.length > 0)
                            notification.actions[0].invoke()
                        else
                            notification.dismiss()
                    }
                }
            }

            // Dismiss
            Rectangle {
                color:  "transparent"
                border.color: Appearance.line
                border.width: 1
                height: 24
                width:  dismissLabel.implicitWidth + 20

                Text {
                    id: dismissLabel
                    anchors.centerIn: parent
                    text:  "DISMISS"
                    color: Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                    font.letterSpacing: 2
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: notification.dismiss() }
            }
        }
    }

    Timer {
        interval: notification.expireTimeout > 0 ? notification.expireTimeout : 5000
        running:  true
        onTriggered: notification.expire()
    }
}
