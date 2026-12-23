// Power profile from power-profiles-daemon. Click cycles
// power saver → balanced → performance.
import QtQuick
import Quickshell.Services.UPower

import "../../theme"

BarModule {
    id: root

    readonly property int profile: PowerProfiles.profile

    readonly property bool performance: root.profile === PowerProfile.Performance
    readonly property bool saver: root.profile === PowerProfile.PowerSaver

    // Speedometer, leaf, scale.
    icon: String.fromCodePoint(root.performance ? 0xF04C5 : root.saver ? 0xF032A : 0xF05D1)
    iconColor: root.performance ? Theme.critical : root.saver ? Theme.green : Theme.text

    onClicked: {
        if (root.profile === PowerProfile.PowerSaver)
            PowerProfiles.profile = PowerProfile.Balanced
        else if (root.profile === PowerProfile.Balanced && PowerProfiles.hasPerformanceProfile)
            PowerProfiles.profile = PowerProfile.Performance
        else
            PowerProfiles.profile = PowerProfile.PowerSaver
    }
}
