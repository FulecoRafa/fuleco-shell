pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    property string title: "NO ACTIVE SIGNAL"
    property string artist: "PLAYERCTL STANDBY"
    property string album: "OFFLINE"
    property bool playing: false

    function refresh() {
        if (!metadata.running)
            metadata.running = true
    }

    function previous() { Quickshell.execDetached(["playerctl", "previous"]) }
    function next() { Quickshell.execDetached(["playerctl", "next"]) }
    function playPause() { Quickshell.execDetached(["playerctl", "play-pause"]); refreshDelay.restart() }

    Timer {
        interval: 2500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Timer { id: refreshDelay; interval: 250; onTriggered: root.refresh() }

    Process {
        id: metadata
        command: ["sh", "-c", "playerctl metadata --format '{{status}}|{{title}}|{{artist}}|{{album}}' 2>/dev/null | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const values = text.trim().split("|")
                if (values.length >= 4) {
                    root.playing = values[0] === "Playing"
                    root.title = values[1].toUpperCase() || "UNTITLED SIGNAL"
                    root.artist = values[2].toUpperCase() || "UNKNOWN OPERATOR"
                    root.album = values[3].toUpperCase() || "NO ALBUM DATA"
                } else {
                    root.playing = false
                    root.title = "NO ACTIVE SIGNAL"
                    root.artist = "PLAYERCTL STANDBY"
                    root.album = "OFFLINE"
                }
            }
        }
    }
}
