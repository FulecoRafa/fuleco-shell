// PipeWire/WirePlumber audio service via Quickshell PipeWire module
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Scope {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    readonly property real  volume: sink?.audio?.volume ?? 0
    readonly property bool  muted:  sink?.audio?.muted  ?? false
    readonly property bool  sourceMuted: source?.audio?.muted ?? false

    function setVolume(v)   { if (sink)   sink.audio.volume = Math.max(0, Math.min(1, v)) }
    function toggleMute()   { if (sink)   sink.audio.muted  = !sink.audio.muted }
    function toggleMic()    { if (source) source.audio.muted = !source.audio.muted }
    function adjustVolume(delta) { setVolume(volume + delta) }
}
