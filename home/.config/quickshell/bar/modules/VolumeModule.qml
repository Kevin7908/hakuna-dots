// Default output volume. Scroll to change it, right click to mute, click to
// open pavucontrol.
import QtQuick
import Quickshell

import qs.services
import qs.theme

BarModule {
    visible: Audio.ready
    icon: {
        if (Audio.muted)
            return String.fromCodePoint(0xF0581)
        if (Audio.headphones)
            return String.fromCodePoint(0xF02CB)
        // volume_low, volume_medium, volume_high
        return String.fromCodePoint(Audio.volume < 34 ? 0xF057F : Audio.volume < 67 ? 0xF0580 : 0xF057E)
    }
    iconColor: Audio.muted ? Theme.textMuted : Theme.text
    label: Audio.muted ? "" : `${Audio.volume}%`

    onClicked: Quickshell.execDetached(["pavucontrol"])
    onRightClicked: Audio.toggleMute()
    onScrolled: steps => Audio.step(steps)
}
