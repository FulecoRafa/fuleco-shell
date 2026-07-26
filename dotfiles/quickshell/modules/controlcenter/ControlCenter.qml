import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Wayland

import "../../"
import "../../components"
import "../../services"
import "../notifications"

PanelWindow {
    id: root

    visible: ShellState.panel !== ""
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay

    readonly property string mode: ShellState.panel
    readonly property var battery: UPower.displayDevice
    property bool dndEnabled: false
    property bool gameModeEnabled: false
    property string selectedOutput: "HEADSET"

    readonly property string modeTitle: mode === "dashboard" ? "DASHBOARD"
        : mode === "toggles" ? "QUICK"
        : mode === "notifications" ? "INBOX"
        : "SESSION"
    readonly property string modeDetail: mode === "dashboard" ? "OPERATOR / LIVE DATA"
        : mode === "toggles" ? "// TOGGLES"
        : mode === "notifications" ? "// " + NotificationService.count + " NEW"
        : "// POWER CONTROL"

    IpcHandler {
        target: "fuleco"
        function toggle(panel: string): void { ShellState.toggle(panel) }
        function close(): void { ShellState.close() }
    }

    component SectionLabel: RowLayout {
        required property string label
        Layout.fillWidth: true
        spacing: 8
        Text {
            text: "//"
            color: Appearance.lime
            font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeSmall; weight: Font.Bold }
        }
        Text {
            text: label
            color: Appearance.dim
            font { family: Appearance.fontMono; pixelSize: 8; weight: Font.Bold }
            font.letterSpacing: 3
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: Appearance.line }
    }

    component SquareAction: Rectangle {
        id: action
        property string symbol: "■"
        property bool active: false
        signal triggered()
        width: 25
        height: 25
        color: active ? Appearance.lime : (actionMouse.containsMouse ? Appearance.bg2 : Appearance.bg)
        border.color: active ? Appearance.lime : Appearance.lineStrong
        border.width: 1
        Text {
            anchors.centerIn: parent
            text: action.symbol
            color: action.active ? Appearance.ink : Appearance.fg
            font { family: Appearance.fontMono; pixelSize: 9; weight: Font.Bold }
        }
        MouseArea {
            id: actionMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: action.triggered()
        }
    }

    component ControlButton: Rectangle {
        id: button
        required property string label
        property string detail: ""
        property string iconName: "check"
        property bool active: false
        signal triggered()

        Layout.fillWidth: true
        implicitHeight: 58
        color: active ? Appearance.lime : (buttonMouse.containsMouse ? Appearance.bg2 : Appearance.bg1)
        border.color: active ? Appearance.lime : (buttonMouse.containsMouse ? Appearance.lineStrong : Appearance.line)
        border.width: 1

        RowLayout {
            anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
            spacing: 10
            Rectangle {
                width: 28
                height: 28
                color: "transparent"
                border.color: button.active ? Appearance.ink : Appearance.lineStrong
                border.width: 1
                PixIcon {
                    anchors.centerIn: parent
                    iconName: button.iconName
                    size: 13
                    color: button.active ? Appearance.ink : Appearance.fg
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Text {
                    text: button.label
                    color: button.active ? Appearance.ink : Appearance.fg
                    font { family: Appearance.fontDisplay; pixelSize: Appearance.fontSizeMid; weight: Font.Bold }
                }
                Text {
                    text: button.detail
                    color: button.active ? Appearance.ink : Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: 7 }
                    font.letterSpacing: 1
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
            Rectangle { width: 5; height: 5; color: button.active ? Appearance.ink : Appearance.dim2 }
        }

        MouseArea {
            id: buttonMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.triggered()
        }
    }

    component MetricBar: RowLayout {
        required property string label
        required property int value
        property string detail: value + "%"
        Layout.fillWidth: true
        spacing: 8
        Text {
            text: label
            color: Appearance.fg
            font { family: Appearance.fontDisplay; pixelSize: Appearance.fontSizeSmall; weight: Font.Bold }
            Layout.preferredWidth: 40
        }
        Rectangle {
            Layout.fillWidth: true
            height: 7
            color: Appearance.bg2
            border.color: Appearance.line
            border.width: 1
            Rectangle {
                anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 1 }
                width: Math.max(0, (parent.width - 2) * Math.min(100, value) / 100)
                color: Appearance.lime
                Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
            }
        }
        Text {
            text: detail
            color: Appearance.dim
            horizontalAlignment: Text.AlignRight
            font { family: Appearance.fontMono; pixelSize: 7 }
            Layout.preferredWidth: 62
        }
    }

    component OutputButton: Rectangle {
        id: output
        required property string label
        readonly property bool active: root.selectedOutput === label
        Layout.fillWidth: true
        height: 34
        color: active ? Appearance.lime : (outputMouse.containsMouse ? Appearance.bg2 : Appearance.bg1)
        border.color: active ? Appearance.lime : Appearance.line
        border.width: 1
        Text {
            anchors.centerIn: parent
            text: output.label
            color: output.active ? Appearance.ink : Appearance.fg2
            font { family: Appearance.fontDisplay; pixelSize: Appearance.fontSizeSmall; weight: Font.Bold }
        }
        MouseArea {
            id: outputMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.selectedOutput = output.label
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.58)
        MouseArea { anchors.fill: parent; onClicked: ShellState.close() }
    }

    Rectangle {
        id: panel
        anchors { top: parent.top; right: parent.right; bottom: parent.bottom; topMargin: Appearance.barHeight }
        width: Math.min(460, parent.width)
        color: Appearance.bg
        border.color: Appearance.lime2
        border.width: 1

        MouseArea { anchors.fill: parent }
        PlusMarkers {}

        ColumnLayout {
            anchors { fill: parent; margins: 16 }
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: root.modeTitle
                    color: Appearance.lime
                    font { family: Appearance.fontDisplay; pixelSize: 21; weight: Font.Black }
                }
                Text {
                    text: root.modeDetail
                    color: Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: 8; weight: Font.Bold }
                    font.letterSpacing: 2
                }
                Item { Layout.fillWidth: true }
                Rectangle {
                    visible: root.mode === "notifications" && NotificationService.count > 0
                    width: clearText.implicitWidth + 16
                    height: 24
                    color: clearMouse.containsMouse ? Appearance.bg2 : "transparent"
                    border.color: Appearance.lineStrong
                    border.width: 1
                    Text {
                        id: clearText
                        anchors.centerIn: parent
                        text: "CLEAR ALL"
                        color: Appearance.fg2
                        font { family: Appearance.fontMono; pixelSize: 8; weight: Font.Bold }
                        font.letterSpacing: 2
                    }
                    MouseArea { id: clearMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: NotificationService.dismissAll() }
                }
                Text {
                    text: "×"
                    color: closeMouse.containsMouse ? Appearance.lime : Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: 18 }
                    MouseArea { id: closeMouse; anchors.fill: parent; anchors.margins: -7; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.close() }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Appearance.line }

            // DASHBOARD ---------------------------------------------------
            ColumnLayout {
                visible: root.mode === "dashboard"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                Rectangle {
                    Layout.fillWidth: true
                    height: 64
                    color: Appearance.bg1
                    border.color: Appearance.line
                    border.width: 1
                    RowLayout {
                        anchors { fill: parent; margins: 10 }
                        spacing: 12
                        Rectangle {
                            width: 44; height: 44; color: Appearance.bg2; border.color: Appearance.line; border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: "PFP"
                                color: Appearance.dim
                                font { family: Appearance.fontMono; pixelSize: 8 }
                                font.letterSpacing: 2
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 0
                            Text { text: "RUNNER — 089"; color: Appearance.lime; font { family: Appearance.fontDisplay; pixelSize: 19; weight: Font.Black } }
                            Text {
                                text: "OPERATOR CLASS // T-S"
                                color: Appearance.dim
                                font { family: Appearance.fontMono; pixelSize: 7 }
                                font.letterSpacing: 2
                            }
                        }
                        Rectangle {
                            width: 64; height: 22; color: "transparent"; border.color: Appearance.red; border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: "CLEARED"
                                color: Appearance.red
                                font { family: Appearance.fontMono; pixelSize: 7 }
                                font.letterSpacing: 2
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 92
                    color: Appearance.bg
                    border.color: Appearance.line
                    border.width: 1
                    RowLayout {
                        anchors { fill: parent; margins: 10 }
                        spacing: 12
                        Rectangle {
                            width: 58; height: 58; color: Appearance.bg1; border.color: Appearance.line; border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: "ALBUM\n78×78"
                                horizontalAlignment: Text.AlignHCenter
                                color: Appearance.dim
                                font { family: Appearance.fontMono; pixelSize: 7 }
                                font.letterSpacing: 1
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 1
                            Text {
                                text: "// NOW PLAYING"
                                color: Appearance.dim
                                font { family: Appearance.fontMono; pixelSize: 7 }
                                font.letterSpacing: 2
                            }
                            Text {
                                text: MediaService.title
                                color: Appearance.fg
                                font { family: Appearance.fontDisplay; pixelSize: 15; weight: Font.Bold }
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: MediaService.artist + " · " + MediaService.album
                                color: Appearance.dim
                                font { family: Appearance.fontMono; pixelSize: 7 }
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Rectangle { Layout.fillWidth: true; height: 3; color: Appearance.bg2; Rectangle { width: parent.width * (MediaService.playing ? 0.58 : 0.08); height: parent.height; color: Appearance.lime } }
                        }
                        RowLayout {
                            spacing: 4
                            SquareAction { symbol: "◀"; onTriggered: MediaService.previous() }
                            SquareAction { symbol: MediaService.playing ? "Ⅱ" : "▶"; active: true; onTriggered: MediaService.playPause() }
                            SquareAction { symbol: "▶"; onTriggered: MediaService.next() }
                        }
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 8
                    Rectangle {
                        Layout.fillWidth: true; height: 96; color: Appearance.bg; border.color: Appearance.line; border.width: 1
                        Column {
                            anchors { fill: parent; margins: 10 }
                            spacing: 2
                            Text {
                                text: "// SURFACE"
                                color: Appearance.dim
                                font { family: Appearance.fontMono; pixelSize: 7 }
                                font.letterSpacing: 2
                            }
                            Text { text: SystemStatusService.temperatureC > 0 ? SystemStatusService.temperatureC + "°C" : "--°C"; color: Appearance.lime; font { family: Appearance.fontDisplay; pixelSize: 30; weight: Font.Black } }
                            Text {
                                text: SystemStatusService.connectionName
                                color: Appearance.fg2
                                font { family: Appearance.fontMono; pixelSize: 7 }
                                font.letterSpacing: 1
                            }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; height: 96; color: Appearance.bg; border.color: Appearance.line; border.width: 1
                        Column {
                            anchors { fill: parent; margins: 10 }
                            spacing: 4
                            Text {
                                text: "// " + Qt.formatDate(dashboardClock.date, "MM/dd")
                                color: Appearance.dim
                                font { family: Appearance.fontMono; pixelSize: 7 }
                                font.letterSpacing: 2
                            }
                            Text { text: "STANDUP"; color: Appearance.fg; font { family: Appearance.fontDisplay; pixelSize: 13; weight: Font.Bold } }
                            Text { text: "09:00 · CHANNEL.7"; color: Appearance.dim; font { family: Appearance.fontMono; pixelSize: 7 } }
                            Rectangle { width: parent.width; height: 1; color: Appearance.line }
                            Text { text: "SHIPPING / 14:30"; color: Appearance.fg; font { family: Appearance.fontDisplay; pixelSize: 12; weight: Font.Bold } }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 150
                    color: Appearance.bg
                    border.color: Appearance.line
                    border.width: 1
                    ColumnLayout {
                        anchors { fill: parent; margins: 10 }
                        spacing: 8
                        SectionLabel { label: "SYSTEM" }
                        MetricBar { label: "CPU"; value: SystemStatusService.cpuPercent; detail: SystemStatusService.cpuPercent + "%" }
                        MetricBar { label: "RAM"; value: SystemStatusService.memoryPercent; detail: SystemStatusService.memoryPercent + "%" }
                        MetricBar { label: "SSD"; value: SystemStatusService.diskPercent; detail: SystemStatusService.diskPercent + "%" }
                    }
                }

                Item { Layout.fillHeight: true }
                SystemClock { id: dashboardClock; precision: SystemClock.Seconds }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "UPLINK " + Qt.formatTime(dashboardClock.date, "HH:mm:ss") + " · BUILD 28.93 · NODE-A1"
                    color: Appearance.dim2
                    font { family: Appearance.fontMono; pixelSize: 7 }
                    font.letterSpacing: 2
                }
            }

            // QUICK TOGGLES ----------------------------------------------
            ColumnLayout {
                visible: root.mode === "toggles"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: 8
                    columnSpacing: 8
                    ControlButton { label: "WIFI"; detail: SystemStatusService.connectionName; iconName: "wifi"; active: SystemStatusService.wifiEnabled; onTriggered: SystemStatusService.toggleWifi() }
                    ControlButton { label: "BLUETOOTH"; detail: SystemStatusService.bluetoothEnabled ? "RADIO ENABLED" : "RADIO BLOCKED"; iconName: "bt"; active: SystemStatusService.bluetoothEnabled; onTriggered: SystemStatusService.toggleBluetooth() }
                    ControlButton { label: "MIC"; detail: AudioService.sourceMuted ? "MUTED" : "LIVE INPUT"; iconName: "mic"; active: !AudioService.sourceMuted; onTriggered: AudioService.toggleMic() }
                    ControlButton { label: "VPN"; detail: SystemStatusService.vpnActive ? "TUNNEL ACTIVE" : "NO TUNNEL"; iconName: "vpn"; active: SystemStatusService.vpnActive; onTriggered: SystemStatusService.openNetworkManager() }
                    ControlButton { label: "DND"; detail: dndEnabled ? "ALERTS OFF" : "ALERTS ON"; iconName: "bell"; active: dndEnabled; onTriggered: dndEnabled = !dndEnabled }
                    ControlButton { label: "GAME MODE"; detail: gameModeEnabled ? "PERFORMANCE" : "AUTO"; iconName: "cpu"; active: gameModeEnabled; onTriggered: gameModeEnabled = !gameModeEnabled }
                }

                SectionLabel { label: "WIFI / " + SystemStatusService.wifiNetworks.count + " IN RANGE" }

                Text {
                    visible: SystemStatusService.wifiNetworks.count === 0
                    text: "NO RADIO SURFACES DETECTED"
                    color: Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: 8 }
                    Layout.leftMargin: 8
                }

                Repeater {
                    model: SystemStatusService.wifiNetworks
                    delegate: Rectangle {
                        id: network
                        required property string name
                        required property int signal
                        required property string security
                        required property bool active
                        Layout.fillWidth: true
                        height: 48
                        color: active ? Appearance.lime : (networkMouse.containsMouse ? Appearance.bg2 : Appearance.bg)
                        border.color: active ? Appearance.lime : Appearance.line
                        border.width: 1
                        RowLayout {
                            anchors { fill: parent; leftMargin: 9; rightMargin: 9 }
                            SquareAction { symbol: "⌁"; active: network.active }
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 0
                                Text { text: network.name; color: network.active ? Appearance.ink : Appearance.fg; font { family: Appearance.fontDisplay; pixelSize: 13; weight: Font.Bold } }
                                Text { text: network.security + " · SIG " + Math.round(network.signal / 25) + "/4"; color: network.active ? Appearance.ink : Appearance.dim; font { family: Appearance.fontMono; pixelSize: 7 } }
                            }
                            Text { text: "▮".repeat(Math.max(1, Math.round(network.signal / 25))); color: network.active ? Appearance.ink : Appearance.lime; font { family: Appearance.fontMono; pixelSize: 9 } }
                        }
                        MouseArea { id: networkMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SystemStatusService.openNetworkManager() }
                    }
                }

                SectionLabel { label: "OUTPUT" }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    OutputButton { label: "SPEAKERS" }
                    OutputButton { label: "HEADSET" }
                    OutputButton { label: "HDMI" }
                }
                Item { Layout.fillHeight: true }
            }

            // INBOX -------------------------------------------------------
            ColumnLayout {
                visible: root.mode === "notifications"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8

                Text {
                    visible: NotificationService.count === 0
                    text: "NO ACTIVE EVENTS\n\nSYSTEM CHANNEL CLEAR"
                    color: Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeSmall }
                    font.letterSpacing: 2
                    lineHeight: 1.6
                }
                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 8
                    clip: true
                    model: NotificationService.notifications
                    delegate: NotificationCard {
                        required property var modelData
                        notification: modelData
                        width: ListView.view.width
                    }
                }
            }

            // SESSION -----------------------------------------------------
            ColumnLayout {
                visible: root.mode === "session"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8
                ControlButton { label: "LOCK SESSION"; detail: "HYPRLOCK"; iconName: "lock"; onTriggered: { ShellState.close(); Quickshell.execDetached(["hyprlock"]) } }
                ControlButton { label: "LOG OUT"; detail: "END HYPRLAND SESSION"; iconName: "x"; onTriggered: { ShellState.close(); Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.exit()"]) } }
                ControlButton { label: "REBOOT"; detail: "RESTART SYSTEM"; iconName: "power"; onTriggered: Quickshell.execDetached(["systemctl", "reboot"]) }
                ControlButton { label: "POWER OFF"; detail: "SHUT DOWN SYSTEM"; iconName: "power"; active: true; onTriggered: Quickshell.execDetached(["systemctl", "poweroff"]) }
                Item { Layout.fillHeight: true }
            }
        }
    }
}
