// Top bar — left: workspaces | center: clock | right: systray + status
import QtQuick
import QtQuick.Layouts
import Quickshell

import "../../"          // Appearance singleton
import "../workspaces"

Rectangle {
    id: root
    color: Appearance.barBg
    radius: 0

    RowLayout {
        anchors {
            fill:        parent
            leftMargin:  Appearance.paddingH
            rightMargin: Appearance.paddingH
        }
        spacing: Appearance.spacing

        // Left
        WorkspaceRow {
            Layout.alignment: Qt.AlignVCenter
        }

        Item { Layout.fillWidth: true }

        // Center
        ClockWidget {
            Layout.alignment: Qt.AlignVCenter
        }

        Item { Layout.fillWidth: true }

        // Right
        StatusRow {
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
