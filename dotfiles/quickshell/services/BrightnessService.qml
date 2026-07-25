// Backlight brightness via brightnessctl (subprocess)
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    property real brightness: 0.5

    Process {
        id: getProc
        command: ["brightnessctl", "get"]
        running: true
        stdout: SplitParser {
            onRead: (line) => {
                const max = 255  // TODO: read from `brightnessctl max`
                brightness = parseInt(line) / max
            }
        }
    }

    Process {
        id: setProc
    }

    function set(value) {
        brightness = Math.max(0.05, Math.min(1, value))
        setProc.command = ["brightnessctl", "set", Math.round(brightness * 100) + "%"]
        setProc.running = true
    }

    function adjust(delta) { set(brightness + delta) }
}
