import QtQuick
import QtQuick.Layouts

RowLayout {
    spacing: 4

    Repeater {
        model: 5
        delegate: WorkspaceButton {
            required property int index
            workspaceId: index + 1
        }
    }
}
