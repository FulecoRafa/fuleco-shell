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

    IpcHandler {
        target: "fuleco"
        function toggle(panel: string): void { ShellState.toggle(panel) }
        function close(): void { ShellState.close() }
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
            anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
            spacing: 12
            PixIcon { iconName: button.iconName; size: 18; color: button.active ? Appearance.ink : Appearance.lime }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    text: button.label
                    color: button.active ? Appearance.ink : Appearance.fg
                    font { family: Appearance.fontDisplay; pixelSize: Appearance.fontSizeMid; weight: Font.Medium }
                    font.letterSpacing: 1
                }
                Text {
                    text: button.detail
                    color: button.active ? Appearance.ink : Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
            Text {
                text: "EXEC →"
                color: button.active ? Appearance.ink : Appearance.dim
                font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
            }
        }

        MouseArea {
            id: buttonMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.triggered()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.6)
        MouseArea { anchors.fill: parent; onClicked: ShellState.close() }
    }

    Rectangle {
        id: panel
        anchors { top: parent.top; right: parent.right; bottom: parent.bottom; topMargin: Appearance.barHeight }
        width: Math.min(460, parent.width)
        color: Appearance.bg
        border.color: Appearance.line
        border.width: 1

        MouseArea { anchors.fill: parent }
        PlusMarkers {}

        ColumnLayout {
            anchors { fill: parent; margins: 18 }
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "// " + root.mode.toUpperCase()
                    color: Appearance.lime
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeSmall; weight: Font.Bold }
                    font.letterSpacing: 2
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "CLOSE ×"
                    color: closeMouse.containsMouse ? Appearance.lime : Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                    MouseArea { id: closeMouse; anchors.fill: parent; anchors.margins: -8; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.close() }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Appearance.line }

            ColumnLayout {
                visible: root.mode === "toggles"
                Layout.fillWidth: true
                spacing: 8

                ControlButton {
                    label: SystemStatusService.wifiEnabled ? "WI-FI ENABLED" : "WI-FI DISABLED"
                    detail: SystemStatusService.connectionName
                    iconName: "wifi"
                    active: SystemStatusService.connected
                    onTriggered: SystemStatusService.toggleWifi()
                }
                ControlButton {
                    label: AudioService.muted ? "AUDIO MUTED" : "AUDIO OUTPUT"
                    detail: Math.round(AudioService.volume * 100) + "% · CLICK TO TOGGLE MUTE"
                    iconName: "volume"
                    active: !AudioService.muted
                    onTriggered: AudioService.toggleMute()
                }
                ControlButton {
                    label: "NETWORK MANAGER"
                    detail: "OPEN NMTUI"
                    iconName: "net"
                    onTriggered: { ShellState.close(); SystemStatusService.openNetworkManager() }
                }
                ControlButton {
                    label: "SYSTEM MONITOR"
                    detail: "MEMORY " + SystemStatusService.memoryPercent + "% · OPEN BTOP"
                    iconName: "ram"
                    active: SystemStatusService.memoryPercent >= 80
                    onTriggered: { ShellState.close(); SystemStatusService.openSystemMonitor() }
                }
                ControlButton {
                    label: root.battery.ready && root.battery.isLaptopBattery ? "BATTERY " + Math.round(root.battery.percentage) + "%" : "EXTERNAL POWER"
                    detail: UPower.onBattery ? "DISCHARGING" : "AC CONNECTED"
                    iconName: "battery"
                }
            }

            ColumnLayout {
                visible: root.mode === "dashboard"
                Layout.fillWidth: true
                spacing: 12
                SystemClock { id: panelClock; precision: SystemClock.Seconds }

                Text {
                    text: Qt.formatTime(panelClock.date, "HH:mm:ss")
                    color: Appearance.fg
                    font { family: Appearance.fontMono; pixelSize: 42 }
                }
                Text {
                    text: Qt.formatDate(panelClock.date, "dddd · dd MMMM yyyy").toUpperCase()
                    color: Appearance.lime
                    font { family: Appearance.fontDisplay; pixelSize: 18; weight: Font.Medium }
                    font.letterSpacing: 1
                }
                GridLayout {
                    Layout.fillWidth: true
                    columns: 7
                    columnSpacing: 3
                    rowSpacing: 3
                    Repeater {
                        model: 42
                        delegate: Rectangle {
                            required property int index
                            readonly property int firstDay: new Date(panelClock.date.getFullYear(), panelClock.date.getMonth(), 1).getDay()
                            readonly property int day: index - firstDay + 1
                            readonly property int daysInMonth: new Date(panelClock.date.getFullYear(), panelClock.date.getMonth() + 1, 0).getDate()
                            readonly property bool valid: day > 0 && day <= daysInMonth
                            readonly property bool today: valid && day === panelClock.date.getDate()
                            Layout.fillWidth: true
                            implicitHeight: 38
                            color: today ? Appearance.lime : Appearance.bg1
                            border.color: today ? Appearance.lime : Appearance.line
                            border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: parent.valid ? parent.day : ""
                                color: parent.today ? Appearance.ink : Appearance.fg2
                                font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeSmall }
                            }
                        }
                    }
                }
                Text {
                    text: "WORKSPACE " + (Hyprland.focusedMonitor?.activeWorkspace?.id ?? "-") + " · " + SystemStatusService.connectionName + " · RAM " + SystemStatusService.memoryPercent + "%"
                    color: Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }

            ColumnLayout {
                visible: root.mode === "notifications"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8

                Text {
                    visible: NotificationService.count === 0
                    text: "NO ACTIVE EVENTS"
                    color: Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeSmall }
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
                ControlButton {
                    visible: NotificationService.count > 0
                    label: "DISMISS ALL"
                    detail: NotificationService.count + " ACTIVE EVENTS"
                    iconName: "x"
                    onTriggered: NotificationService.dismissAll()
                }
            }

            ColumnLayout {
                visible: root.mode === "session"
                Layout.fillWidth: true
                spacing: 8
                ControlButton { label: "LOCK SESSION"; detail: "HYPRLOCK"; iconName: "lock"; onTriggered: { ShellState.close(); Quickshell.execDetached(["hyprlock"]) } }
                ControlButton { label: "LOG OUT"; detail: "END HYPRLAND SESSION"; iconName: "x"; onTriggered: { ShellState.close(); Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.exit()"]) } }
                ControlButton { label: "REBOOT"; detail: "RESTART SYSTEM"; iconName: "power"; onTriggered: Quickshell.execDetached(["systemctl", "reboot"]) }
                ControlButton { label: "POWER OFF"; detail: "SHUT DOWN SYSTEM"; iconName: "power"; active: true; onTriggered: Quickshell.execDetached(["systemctl", "poweroff"]) }
            }

            Item { Layout.fillHeight: true }
            Text {
                text: "FULECO CONTROL BUS · LIVE"
                color: Appearance.dim2
                font { family: Appearance.fontMono; pixelSize: Appearance.fontSizeXS }
                font.letterSpacing: 2
            }
        }
    }
}
