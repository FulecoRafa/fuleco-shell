// PipeWire/WirePlumber audio service via Quickshell PipeWire module
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Scope {
    readonly property PwNode sink:   PwObjectTracker { ids: [PipeWire.defaultAudioSink?.id   ?? -1] }.objects[0] ?? null
    readonly property PwNode source: PwObjectTracker { ids: [PipeWire.defaultAudioSource?.id ?? -1] }.objects[0] ?? null

    readonly property real  volume: sink?.audio?.volume ?? 0
    readonly property bool  muted:  sink?.audio?.muted  ?? false

    function setVolume(v)   { if (sink)   sink.audio.volume = Math.max(0, Math.min(1, v)) }
    function toggleMute()   { if (sink)   sink.audio.muted  = !sink.audio.muted }
    function adjustVolume(delta) { setVolume(volume + delta) }
}
