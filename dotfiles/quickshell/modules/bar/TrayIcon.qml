import QtQuick
import Quickshell.Services.SystemTray

import "../../"

Item {
    required property SystemTrayItem trayEntry

    width:  20
    height: 20

    Image {
        anchors.fill: parent
        source:       trayEntry.icon
        smooth:       true
        mipmap:       true
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (event) => {
            if (event.button === Qt.LeftButton)
                trayEntry.activate()
            else
                trayEntry.secondaryActivate()
        }
    }
}
