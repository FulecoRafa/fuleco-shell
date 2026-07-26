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
    property int calendarOffset: 0
    property int sessionSelection: 1

    onModeChanged: {
        if (mode === "session") sessionSelection = 1
    }

    readonly property string modeTitle: mode === "dashboard" ? "DASHBOARD"
        : mode === "toggles" ? "QUICK"
        : mode === "notifications" ? "INBOX"
        : mode === "time" ? "TIME"
        : "SESSION"
    readonly property string modeDetail: mode === "dashboard" ? "OPERATOR / LIVE DATA"
        : mode === "toggles" ? "// TOGGLES"
        : mode === "notifications" ? "// " + NotificationService.count + " NEW"
        : mode === "time" ? "// CHRONO"
        : "// END THE RUN"

    function executeSession(index) {
        ShellState.close()
        if (index === 0) Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.exit()"])
        else if (index === 1) Quickshell.execDetached(["hyprlock"])
        else if (index === 2) Quickshell.execDetached(["systemctl", "hibernate"])
        else if (index === 3) Quickshell.execDetached(["systemctl", "reboot"])
        else if (index === 4) Quickshell.execDetached(["systemctl", "poweroff"])
    }

    function selectSession(index) {
        sessionSelection = Math.max(0, Math.min(4, index))
    }

    function activateSession(index) {
        if (sessionSelection !== index) {
            selectSession(index)
            return
        }
        executeSession(index)
    }

    IpcHandler {
        target: "fuleco"
        function toggle(panel: string): void { ShellState.toggle(panel) }
        function chrono(tab: string): void {
            TimeService.selectedTab = tab
            ShellState.panel = "time"
        }
        function session(index: int): void {
            root.selectSession(index)
            ShellState.panel = "session"
        }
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

    component ChronoButton: Rectangle {
        id: chronoButton
        required property string label
        property bool active: false
        property color activeColor: Appearance.lime
        signal triggered()
        Layout.fillWidth: true
        height: 32
        color: active ? activeColor : (chronoMouse.containsMouse ? Appearance.bg2 : Appearance.bg1)
        border.color: active ? activeColor : Appearance.line
        border.width: 1
        Text {
            anchors.centerIn: parent
            text: chronoButton.label
            color: chronoButton.active ? Appearance.ink : Appearance.fg2
            font { family: Appearance.fontDisplay; pixelSize: Appearance.fontSizeSmall; weight: Font.Bold }
            font.letterSpacing: 1
        }
        MouseArea {
            id: chronoMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: chronoButton.triggered()
        }
    }

    component TimeDial: Rectangle {
        id: dial
        required property string part
        readonly property int value: TimeService.timerPart(part)
        Layout.fillWidth: true
        height: 76
        color: Appearance.bg
        border.color: Appearance.line
        border.width: 1
        ColumnLayout {
            anchors.fill: parent
            spacing: 0
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: TimeService.pad((dial.value - 1 + (dial.part === "hours" ? 24 : 60)) % (dial.part === "hours" ? 24 : 60), 2)
                color: Appearance.dim2
                font { family: Appearance.fontMono; pixelSize: 10 }
            }
            Rectangle {
                Layout.fillWidth: true
                height: 28
                color: Qt.rgba(202/255, 240/255, 58/255, 0.12)
                Rectangle {
                    anchors { left: parent.left; right: parent.right; top: parent.top }
                    height: 1
                    color: Appearance.lime
                }
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 1
                    color: Appearance.lime
                }
                Text {
                    anchors.centerIn: parent
                    text: TimeService.pad(dial.value, 2)
                    color: Appearance.lime
                    font { family: Appearance.fontDisplay; pixelSize: 20; weight: Font.Black }
                }
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: TimeService.pad((dial.value + 1) % (dial.part === "hours" ? 24 : 60), 2)
                color: Appearance.dim2
                font { family: Appearance.fontMono; pixelSize: 10 }
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.SizeVerCursor
            onWheel: wheel => TimeService.adjustTimer(dial.part, wheel.angleDelta.y > 0 ? 1 : -1)
            onClicked: TimeService.adjustTimer(dial.part, 1)
        }
    }

    component SessionAction: Rectangle {
        id: sessionAction
        required property int actionIndex
        required property string number
        required property string code
        required property string label
        required property string iconName
        property bool destructive: false
        readonly property bool selected: root.sessionSelection === actionIndex
        signal triggered()

        Layout.fillWidth: true
        Layout.preferredWidth: 160
        height: 144
        color: selected ? (destructive ? Appearance.red : Appearance.lime) : Appearance.bg1
        border.color: selected ? color : (sessionMouse.containsMouse ? Appearance.lineStrong : Appearance.line)
        border.width: 1

        ColumnLayout {
            anchors { fill: parent; margins: 10 }
            spacing: 4
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: sessionAction.number
                    color: sessionAction.selected ? Appearance.ink : Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: 7 }
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: sessionAction.code
                    color: sessionAction.selected ? Appearance.ink : Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: 6; weight: Font.Bold }
                    font.letterSpacing: 1
                }
            }
            Item { Layout.fillHeight: true }
            PixIcon {
                Layout.alignment: Qt.AlignHCenter
                iconName: sessionAction.iconName
                size: 27
                color: sessionAction.selected ? Appearance.ink : (sessionAction.destructive ? Appearance.red : Appearance.fg)
            }
            Item { Layout.fillHeight: true }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: sessionAction.label
                color: sessionAction.selected ? Appearance.ink : (sessionAction.destructive ? Appearance.red : Appearance.fg)
                font { family: Appearance.fontDisplay; pixelSize: 11; weight: Font.Bold }
            }
        }

        MouseArea {
            id: sessionMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: sessionAction.triggered()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.58)
        MouseArea { anchors.fill: parent; onClicked: ShellState.close() }
    }

    Rectangle {
        id: panel
        focus: root.mode === "session"
        width: root.mode === "session" ? Math.min(920, parent.width - 64) : Math.min(460, parent.width)
        height: root.mode === "session" ? 286 : parent.height - Appearance.barHeight
        x: root.mode === "session" ? Math.round((parent.width - width) / 2) : parent.width - width
        y: root.mode === "session" ? Math.round((parent.height - height) / 2) : Appearance.barHeight
        color: Appearance.bg
        border.color: Appearance.lime2
        border.width: 1

        Keys.onPressed: event => {
            if (root.mode !== "session") return
            if (event.key === Qt.Key_Left) root.selectSession(root.sessionSelection - 1)
            else if (event.key === Qt.Key_Right) root.selectSession(root.sessionSelection + 1)
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.executeSession(root.sessionSelection)
            else if (event.key === Qt.Key_Escape) ShellState.close()
            else return
            event.accepted = true
        }

        MouseArea { anchors.fill: parent }
        PlusMarkers {}

        ColumnLayout {
            anchors { fill: parent; margins: 16 }
            spacing: 10

            RowLayout {
                visible: root.mode !== "session"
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
                Rectangle {
                    visible: root.mode === "session"
                    width: destructiveText.implicitWidth + 16
                    height: 24
                    color: "transparent"
                    border.color: Appearance.red
                    border.width: 1
                    Text {
                        id: destructiveText
                        anchors.centerIn: parent
                        text: "DESTRUCTIVE"
                        color: Appearance.red
                        font { family: Appearance.fontMono; pixelSize: 7; weight: Font.Bold }
                        font.letterSpacing: 2
                    }
                }
                Text {
                    text: "×"
                    color: closeMouse.containsMouse ? Appearance.lime : Appearance.dim
                    font { family: Appearance.fontMono; pixelSize: 18 }
                    MouseArea { id: closeMouse; anchors.fill: parent; anchors.margins: -7; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.close() }
                }
            }

            Rectangle { visible: root.mode !== "session"; Layout.fillWidth: true; height: 1; color: Appearance.line }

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

            // TIME / CHRONO ----------------------------------------------
            ColumnLayout {
                id: timePanel
                visible: root.mode === "time"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8

                readonly property date displayMonth: new Date(chronoClock.date.getFullYear(), chronoClock.date.getMonth() + root.calendarOffset, 1)
                readonly property int firstDay: displayMonth.getDay()
                readonly property int daysInMonth: new Date(displayMonth.getFullYear(), displayMonth.getMonth() + 1, 0).getDate()

                SystemClock { id: chronoClock; precision: SystemClock.Seconds }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 3
                    Text {
                        text: Qt.formatTime(chronoClock.date, "HH:mm")
                        color: Appearance.lime
                        font { family: Appearance.fontDisplay; pixelSize: 48; weight: Font.Black }
                    }
                    Text {
                        Layout.alignment: Qt.AlignBottom
                        Layout.bottomMargin: 7
                        text: "." + Qt.formatTime(chronoClock.date, "ss")
                        color: Appearance.fg2
                        font { family: Appearance.fontDisplay; pixelSize: 19; weight: Font.Bold }
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        Layout.alignment: Qt.AlignTop
                        text: "NODE.A1 · UTC" + Qt.formatDateTime(chronoClock.date, "t")
                        color: Appearance.dim
                        font { family: Appearance.fontMono; pixelSize: 7; weight: Font.Bold }
                        font.letterSpacing: 1
                    }
                }
                Text {
                    text: Qt.formatDate(chronoClock.date, "dddd · MM.dd.yyyy").toUpperCase() + " · TAU CETI IV"
                    color: Appearance.fg2
                    font { family: Appearance.fontMono; pixelSize: 7; weight: Font.Bold }
                    font.letterSpacing: 2
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 218
                    color: Appearance.bg
                    border.color: Appearance.line
                    border.width: 1

                    ColumnLayout {
                        anchors { fill: parent; margins: 8 }
                        spacing: 3
                        RowLayout {
                            Layout.fillWidth: true
                            SquareAction { symbol: "◀"; onTriggered: root.calendarOffset-- }
                            Item { Layout.fillWidth: true }
                            ColumnLayout {
                                spacing: 0
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: Qt.formatDate(timePanel.displayMonth, "MMMM yyyy").toUpperCase()
                                    color: Appearance.lime
                                    font { family: Appearance.fontDisplay; pixelSize: 13; weight: Font.Bold }
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: root.calendarOffset === 0 ? "CURRENT CYCLE" : (root.calendarOffset > 0 ? "+" + root.calendarOffset + " CYCLES" : root.calendarOffset + " CYCLES")
                                    color: Appearance.dim
                                    font { family: Appearance.fontMono; pixelSize: 6 }
                                    font.letterSpacing: 1
                                }
                            }
                            Item { Layout.fillWidth: true }
                            SquareAction { symbol: "▶"; onTriggered: root.calendarOffset++ }
                        }
                        GridLayout {
                            Layout.fillWidth: true
                            columns: 7
                            rowSpacing: 2
                            columnSpacing: 2
                            Repeater {
                                model: ["S", "M", "T", "W", "T", "F", "S"]
                                delegate: Text {
                                    required property string modelData
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    text: modelData
                                    color: modelData === "S" ? Appearance.lime : Appearance.dim
                                    font { family: Appearance.fontMono; pixelSize: 6; weight: Font.Bold }
                                }
                            }
                        }
                        GridLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            columns: 7
                            rowSpacing: 2
                            columnSpacing: 2
                            Repeater {
                                model: 42
                                delegate: Rectangle {
                                    id: dayCell
                                    required property int index
                                    readonly property int day: index - timePanel.firstDay + 1
                                    readonly property bool validDay: day > 0 && day <= timePanel.daysInMonth
                                    readonly property bool today: validDay
                                        && root.calendarOffset === 0
                                        && day === chronoClock.date.getDate()
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    color: today ? Appearance.lime : "transparent"
                                    border.color: validDay ? Appearance.line : "transparent"
                                    border.width: 1
                                    Text {
                                        anchors.centerIn: parent
                                        text: dayCell.validDay ? TimeService.pad(dayCell.day, 2) : ""
                                        color: dayCell.today ? Appearance.ink
                                            : (dayCell.index % 7 === 0 || dayCell.index % 7 === 6 ? Appearance.lime2 : Appearance.fg2)
                                        font { family: Appearance.fontMono; pixelSize: 7; weight: dayCell.today ? Font.Bold : Font.Normal }
                                    }
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 3
                    ChronoButton { label: "TIMER"; active: TimeService.selectedTab === "timer"; onTriggered: TimeService.selectedTab = "timer" }
                    ChronoButton { label: "STOPWATCH"; active: TimeService.selectedTab === "stopwatch"; onTriggered: TimeService.selectedTab = "stopwatch" }
                    ChronoButton { label: "ALARM"; active: TimeService.selectedTab === "alarm"; onTriggered: TimeService.selectedTab = "alarm" }
                }

                ColumnLayout {
                    visible: TimeService.selectedTab === "timer"
                    Layout.fillWidth: true
                    spacing: 7
                    SectionLabel { label: "NEW TIMER · SCROLL TO SET" }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        TimeDial { part: "hours" }
                        TimeDial { part: "minutes" }
                        TimeDial { part: "seconds" }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        ChronoButton { label: "5M"; active: TimeService.timerDuration === 300; onTriggered: TimeService.setTimer(300) }
                        ChronoButton { label: "10M"; active: TimeService.timerDuration === 600; onTriggered: TimeService.setTimer(600) }
                        ChronoButton { label: "25M"; active: TimeService.timerDuration === 1500; onTriggered: TimeService.setTimer(1500) }
                        ChronoButton { label: "1H"; active: TimeService.timerDuration === 3600; onTriggered: TimeService.setTimer(3600) }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        ChronoButton {
                            label: TimeService.timerRunning ? "PAUSE TIMER" : "START TIMER"
                            active: true
                            onTriggered: TimeService.toggleTimer()
                        }
                        ChronoButton { label: "RESET"; onTriggered: TimeService.resetTimer() }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        height: 62
                        color: Appearance.bg
                        border.color: TimeService.timerRunning ? Appearance.lime : Appearance.line
                        border.width: 1
                        RowLayout {
                            anchors { fill: parent; margins: 9 }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3
                                Text {
                                    text: TimeService.timerRunning ? "// TIMER RUNNING" : "// TIMER ARMED"
                                    color: Appearance.dim
                                    font { family: Appearance.fontMono; pixelSize: 7; weight: Font.Bold }
                                    font.letterSpacing: 2
                                }
                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 3
                                    color: Appearance.bg2
                                    Rectangle {
                                        height: parent.height
                                        width: parent.width * (TimeService.timerDuration > 0 ? TimeService.timerRemaining / TimeService.timerDuration : 0)
                                        color: Appearance.lime
                                    }
                                }
                            }
                            Text {
                                text: TimeService.formatSeconds(TimeService.timerRemaining)
                                color: Appearance.lime
                                font { family: Appearance.fontDisplay; pixelSize: 24; weight: Font.Black }
                            }
                        }
                    }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout {
                    visible: TimeService.selectedTab === "stopwatch"
                    Layout.fillWidth: true
                    spacing: 7
                    SectionLabel { label: TimeService.stopwatchRunning ? "STOPWATCH · RUNNING" : "STOPWATCH · READY" }
                    Rectangle {
                        Layout.fillWidth: true
                        height: 74
                        color: Appearance.bg
                        border.color: Appearance.line
                        border.width: 1
                        Text {
                            anchors { left: parent.left; verticalCenter: parent.verticalCenter; leftMargin: 12 }
                            text: TimeService.formatStopwatch(TimeService.stopwatchMs)
                            color: Appearance.lime
                            font { family: Appearance.fontDisplay; pixelSize: 34; weight: Font.Black }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        ChronoButton { label: "LAP"; active: true; onTriggered: TimeService.addLap() }
                        ChronoButton { label: TimeService.stopwatchRunning ? "PAUSE" : "START"; onTriggered: TimeService.toggleStopwatch() }
                        ChronoButton { label: "RESET"; activeColor: Appearance.red; active: true; onTriggered: TimeService.resetStopwatch() }
                    }
                    SectionLabel { label: "LAPS · " + TimeService.laps.length }
                    Repeater {
                        model: TimeService.laps
                        delegate: RowLayout {
                            required property int index
                            required property var modelData
                            Layout.fillWidth: true
                            Text { text: TimeService.pad(TimeService.laps.length - index, 2); color: Appearance.dim; font { family: Appearance.fontMono; pixelSize: 7 } }
                            Text { text: TimeService.formatStopwatch(modelData); color: Appearance.fg; font { family: Appearance.fontDisplay; pixelSize: 11; weight: Font.Bold } }
                            Rectangle { Layout.fillWidth: true; height: 1; color: Appearance.line }
                        }
                    }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout {
                    visible: TimeService.selectedTab === "alarm"
                    Layout.fillWidth: true
                    spacing: 7
                    SectionLabel { label: "ALARMS · " + TimeService.alarms.count + " CONFIGURED" }
                    Repeater {
                        model: TimeService.alarms
                        delegate: Rectangle {
                            id: alarmRow
                            required property int index
                            required property int hour
                            required property int minute
                            required property string label
                            required property string repeat
                            required property bool enabled
                            Layout.fillWidth: true
                            height: 58
                            color: Appearance.bg
                            border.color: enabled ? Appearance.lime2 : Appearance.line
                            border.width: 1
                            RowLayout {
                                anchors { fill: parent; margins: 9 }
                                Text {
                                    text: TimeService.pad(alarmRow.hour, 2) + ":" + TimeService.pad(alarmRow.minute, 2)
                                    color: alarmRow.enabled ? Appearance.lime : Appearance.dim
                                    font { family: Appearance.fontDisplay; pixelSize: 23; weight: Font.Black }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0
                                    Text { text: alarmRow.label; color: alarmRow.enabled ? Appearance.fg : Appearance.dim; font { family: Appearance.fontDisplay; pixelSize: 12; weight: Font.Bold } }
                                    Text { text: alarmRow.repeat; color: Appearance.dim; font { family: Appearance.fontMono; pixelSize: 7 } }
                                }
                                Rectangle {
                                    width: 31
                                    height: 15
                                    color: alarmRow.enabled ? Appearance.lime : Appearance.bg2
                                    border.color: alarmRow.enabled ? Appearance.lime : Appearance.lineStrong
                                    border.width: 1
                                    Rectangle {
                                        width: 9; height: 9
                                        y: 3
                                        x: alarmRow.enabled ? parent.width - width - 3 : 3
                                        color: alarmRow.enabled ? Appearance.ink : Appearance.dim
                                    }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: TimeService.toggleAlarm(alarmRow.index) }
                                }
                            }
                        }
                    }
                    ChronoButton { label: "+ NEW ALARM"; onTriggered: TimeService.addAlarm() }
                    Item { Layout.fillHeight: true }
                }
            }

            // SESSION -----------------------------------------------------
            ColumnLayout {
                visible: root.mode === "session"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "SESSION"
                        color: Appearance.lime
                        font { family: Appearance.fontDisplay; pixelSize: 21; weight: Font.Black }
                    }
                    Text {
                        text: "// END THE RUN"
                        color: Appearance.dim
                        font { family: Appearance.fontMono; pixelSize: 8; weight: Font.Bold }
                        font.letterSpacing: 2
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle {
                        width: sessionDestructiveText.implicitWidth + 16
                        height: 24
                        color: "transparent"
                        border.color: Appearance.red
                        border.width: 1
                        Text {
                            id: sessionDestructiveText
                            anchors.centerIn: parent
                            text: "DESTRUCTIVE"
                            color: Appearance.red
                            font { family: Appearance.fontMono; pixelSize: 7; weight: Font.Bold }
                            font.letterSpacing: 2
                        }
                    }
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: Appearance.line }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    SessionAction { actionIndex: 0; number: "01"; code: "USR-OUT"; label: "LOGOUT"; iconName: "logout"; onTriggered: root.activateSession(actionIndex) }
                    SessionAction { actionIndex: 1; number: "02"; code: "SEC-LOCK"; label: "LOCK"; iconName: "lock"; onTriggered: root.activateSession(actionIndex) }
                    SessionAction { actionIndex: 2; number: "03"; code: "PWR-LOW"; label: "HIBERNATE"; iconName: "hibernate"; onTriggered: root.activateSession(actionIndex) }
                    SessionAction { actionIndex: 3; number: "04"; code: "RESTART"; label: "REBOOT"; iconName: "reboot"; onTriggered: root.activateSession(actionIndex) }
                    SessionAction { actionIndex: 4; number: "05"; code: "PWR-OFF"; label: "SHUTDOWN"; iconName: "shutdown"; destructive: true; onTriggered: root.activateSession(actionIndex) }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "← → SELECT · CLICK AGAIN CONFIRM · ESC ABORT"
                        color: Appearance.dim
                        font { family: Appearance.fontMono; pixelSize: 7 }
                        font.letterSpacing: 1
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "SESSION 089 28 · " + Qt.formatTime(new Date(), "HH:mm")
                        color: Appearance.dim
                        font { family: Appearance.fontMono; pixelSize: 7 }
                        font.letterSpacing: 1
                    }
                }
            }
        }
    }
}
