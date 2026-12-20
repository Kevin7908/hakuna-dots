// Default output volume. Scroll to change it, right click to mute, click to
// open pavucontrol.
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

import "../../theme"

BarModule {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool ready: root.sink !== null && root.sink.audio !== null
    readonly property int volume: root.ready ? Math.round(root.sink.audio.volume * 100) : 0
    readonly property bool muted: root.ready && root.sink.audio.muted
    // USB headsets report themselves as a headset or headphone form factor.
    readonly property bool headphones: {
        const formFactor = root.sink?.properties?.["device.form-factor"] ?? ""
        return formFactor === "headset" || formFactor === "headphone"
    }

    visible: root.ready
    icon: String.fromCodePoint(root.muted ? 0xF0581
        : root.headphones ? 0xF02CB
        : root.volume < 34 ? 0xF057F
        : root.volume < 67 ? 0xF0580 : 0xF057E)
    iconColor: root.muted ? Theme.textMuted : Theme.text
    label: root.muted ? "" : `${root.volume}%`

    // Pipewire only fills in a node's audio data while something tracks it.
    PwObjectTracker {
        objects: [root.sink]
    }

    onClicked: Quickshell.execDetached(["pavucontrol"])
    onRightClicked: root.sink.audio.muted = !root.sink.audio.muted
    onScrolled: steps => {
        const next = Math.max(0, Math.min(100, root.volume + steps * 5))
        root.sink.audio.volume = next / 100
    }
}
