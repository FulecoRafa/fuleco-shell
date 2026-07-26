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
    property int cpuPercent: 0
    property int diskPercent: 0
    property int temperatureC: 0
    property bool bluetoothEnabled: false
    property bool vpnActive: false
    readonly property var wifiNetworks: networkModel

    ListModel { id: networkModel }

    function refresh() {
        if (!wifiProc.running) wifiProc.running = true
        if (!connectionProc.running) connectionProc.running = true
        if (!memoryProc.running) memoryProc.running = true
        if (!cpuProc.running) cpuProc.running = true
        if (!diskProc.running) diskProc.running = true
        if (!temperatureProc.running) temperatureProc.running = true
        if (!bluetoothProc.running) bluetoothProc.running = true
        if (!vpnProc.running) vpnProc.running = true
        if (!networkScan.running) networkScan.running = true
    }

    function toggleWifi() {
        wifiToggle.command = ["nmcli", "radio", "wifi", wifiEnabled ? "off" : "on"]
        wifiToggle.running = true
    }

    function toggleBluetooth() {
        bluetoothToggle.command = ["rfkill", bluetoothEnabled ? "block" : "unblock", "bluetooth"]
        bluetoothToggle.running = true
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
        id: cpuProc
        command: ["sh", "-c", "LC_ALL=C top -bn1 | awk '/Cpu\\(s\\)/ { printf \"%d\", 100 - $8; exit }'"]
        stdout: StdioCollector {
            onStreamFinished: root.cpuPercent = Math.max(0, Math.min(100, parseInt(text) || 0))
        }
    }

    Process {
        id: diskProc
        command: ["sh", "-c", "df -P / | awk 'NR == 2 { gsub(/%/, \"\", $5); print $5 }'"]
        stdout: StdioCollector {
            onStreamFinished: root.diskPercent = Math.max(0, Math.min(100, parseInt(text) || 0))
        }
    }

    Process {
        id: temperatureProc
        command: ["sh", "-c", "for f in /sys/class/thermal/thermal_zone*/temp; do test -r \"$f\" && awk '{ printf \"%d\", $1 / 1000 }' \"$f\" && break; done"]
        stdout: StdioCollector {
            onStreamFinished: root.temperatureC = Math.max(0, parseInt(text) || 0)
        }
    }

    Process {
        id: bluetoothProc
        command: ["sh", "-c", "rfkill list bluetooth 2>/dev/null | grep -q 'Soft blocked: no' && printf enabled || printf disabled"]
        stdout: StdioCollector {
            onStreamFinished: root.bluetoothEnabled = text.trim() === "enabled"
        }
    }

    Process {
        id: vpnProc
        command: ["sh", "-c", "nmcli -t -f TYPE connection show --active | grep -q '^vpn$' && printf active || printf inactive"]
        stdout: StdioCollector {
            onStreamFinished: root.vpnActive = text.trim() === "active"
        }
    }

    Process {
        id: networkScan
        command: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "device", "wifi", "list", "--rescan", "auto"]
        stdout: StdioCollector {
            onStreamFinished: {
                networkModel.clear()
                const rows = text.trim().split("\n")
                for (let index = 0; index < rows.length && networkModel.count < 4; ++index) {
                    const fields = rows[index].split(":")
                    const name = fields[1]?.trim() ?? ""
                    if (name.length > 0)
                        networkModel.append({
                            active: fields[0] === "*",
                            name: name.toUpperCase(),
                            signal: parseInt(fields[2]) || 0,
                            security: (fields[3] || "OPEN").toUpperCase()
                        })
                }
            }
        }
    }

    Process {
        id: wifiToggle
        onExited: root.refresh()
    }

    Process {
        id: bluetoothToggle
        onExited: root.refresh()
    }
}
