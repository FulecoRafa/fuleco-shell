pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    property bool wifiEnabled: false
    property bool connected: false
    property string connectionName: "OFFLINE"
    property int memoryPercent: 0

    function refresh() {
        if (!wifiProc.running) wifiProc.running = true
        if (!connectionProc.running) connectionProc.running = true
        if (!memoryProc.running) memoryProc.running = true
    }

    function toggleWifi() {
        wifiToggle.command = ["nmcli", "radio", "wifi", wifiEnabled ? "off" : "on"]
        wifiToggle.running = true
    }

    function openNetworkManager() {
        Quickshell.execDetached(["ghostty", "-e", "nmtui"])
    }

    function openSystemMonitor() {
        Quickshell.execDetached(["ghostty", "-e", "btop"])
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: wifiProc
        command: ["nmcli", "-t", "-f", "WIFI", "general"]
        stdout: SplitParser {
            onRead: line => root.wifiEnabled = line.trim() === "enabled"
        }
    }

    Process {
        id: connectionProc
        command: ["sh", "-c", "nmcli -t -f TYPE,NAME,STATE connection show --active | sed -n '/^\\(802-11-wireless\\|wifi\\|802-3-ethernet\\|ethernet\\):/ { s/^[^:]*://; s/:activated$//; p; q; }'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim()
                root.connected = value.length > 0
                root.connectionName = value.length > 0 ? value.toUpperCase() : "OFFLINE"
            }
        }
    }

    Process {
        id: memoryProc
        command: ["sh", "-c", "free | awk '/Mem:/ { printf \"%d\", ($3 * 100) / $2 }'"]
        stdout: StdioCollector {
            onStreamFinished: root.memoryPercent = Math.max(0, Math.min(100, parseInt(text) || 0))
        }
    }

    Process {
        id: wifiToggle
        onExited: root.refresh()
    }
}
