// OSD — volume / brightness / mic — exact design spec
// Panel with + corners, 44×44 icon box, segmented progress + ticks
import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../"
import "../../components"

PanelWindow {
    id: root

    // A layer-shell surface anchored only to the bottom is centered horizontally.
    anchors { bottom: true }
    margins.bottom: 56

    implicitWidth:  504
    implicitHeight: 96
    color:  "transparent"

    visible: osdTimer.running

    property string kind:  "volume"    // "volume" | "brightness" | "mic"
    property int    value: 64          // 0-100

    readonly property var config: ({
        "volume":     { name: "AUDIO",      unit: "OUT", iconName: "volume" },
        "brightness": { name: "BRIGHTNESS", unit: "LCD", iconName: "brightness" },
        "mic":        { name: "MIC",        unit: "IN",  iconName: "mic" },
    })

    function show(newKind, newValue) {
        kind  = newKind
        value = newValue
        osdTimer.restart()
    }

    Timer { id: osdTimer; interval: 1800 }

    // Panel frame
    Rectangle {
        anchors.fill: parent
        color:  Appearance.bg
        border.color: Appearance.line
        border.width: 1

        PlusMarkers {}

        RowLayout {
            anchors { fill: parent; margins: 14 }
            spacing: 14

            // 44×44 lime-border icon box
            Rectangle {
                width:  44; height: 44
                color:  "transparent"
                border.color: Appearance.lime
                border.width: 1
                Layout.alignment: Qt.AlignVCenter

                PixIcon {
                    anchors.centerIn: parent
                    iconName: root.config[root.kind]?.iconName ?? "volume"
                    size:     22
                    color:    Appearance.lime
                }
            }

            // Label + slider
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true

                    RowLayout {
                        spacing: 6
                        Text {
                            text:  root.config[root.kind]?.name ?? ""
                            color: Appearance.lime
                            font { family: Appearance.fontDisplay; pixelSize: Appearance.fontSizeMid; weight: Font.Medium }
                            font.letterSpacing: 1
                        }
                        Text {
                            text:  "// " + (root.config[root.kind]?.unit ?? "")
                            color: Appearance.dim
                            font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text:  String(root.value).padStart(3, "0")
                        color: Appearance.lime
                        font { family: Appearance.fontDisplay; pixelSize: 22; weight: Font.Medium }
                        lineHeight: 1
                    }
                }

                // Segmented slider with 19 tick marks
                Item {
                    Layout.fillWidth: true
                    height: 12

                    // Track
                    Rectangle {
                        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                        height: 6
                        color:  Appearance.bg1
                        border.color: Appearance.line
                        border.width: 1

                        // Fill
                        Rectangle {
                            width:  parent.width * (root.value / 100)
                            height: parent.height
                            color:  Appearance.lime
                            Behavior on width { NumberAnimation { duration: 80 } }
                        }
                    }

                    // 19 tick marks at 5% intervals
                    Repeater {
                        model: 19
                        delegate: Rectangle {
                            required property int index
                            x:      parent.width * ((index + 1) / 20) - 1
                            y:      (parent.height - 10) / 2
                            width:  1
                            height: 10
                            color:  Appearance.bg
                            opacity: 0.6
                        }
                    }
                }
            }
        }
    }
}
