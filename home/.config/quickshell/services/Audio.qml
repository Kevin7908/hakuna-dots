// Default output (sink) from PipeWire: volume, mute and the kind of device.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool ready: root.sink?.audio != null
    readonly property int volume: root.ready ? Math.round(root.sink.audio.volume * 100) : 0
    readonly property bool muted: root.ready && root.sink.audio.muted
    // USB headsets report themselves as a headset or headphone form factor.
    readonly property bool headphones: {
        const formFactor = root.sink?.properties["device.form-factor"] ?? ""
        return formFactor === "headset" || formFactor === "headphone"
    }

    // Change the volume by `steps` × 5 %, kept within 0–100 %.
    function step(steps: int): void {
        if (!root.ready)
            return
        root.sink.audio.volume = Math.max(0, Math.min(100, root.volume + steps * 5)) / 100
    }

    function toggleMute(): void {
        if (root.ready)
            root.sink.audio.muted = !root.sink.audio.muted
    }

    // PipeWire only fills in a node's audio data while something tracks it.
    PwObjectTracker {
        objects: [root.sink]
    }
}
