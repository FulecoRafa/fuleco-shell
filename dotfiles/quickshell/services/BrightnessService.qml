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

    function set(value) {
        brightness = Math.max(0.05, Math.min(1, value))
        Process {
            command: ["brightnessctl", "set", Math.round(brightness * 100) + "%"]
            running: true
        }
    }

    function adjust(delta) { set(brightness + delta) }
}
