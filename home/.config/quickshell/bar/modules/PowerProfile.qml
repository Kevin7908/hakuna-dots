// Power profile from power-profiles-daemon. Click cycles
// power saver → balanced → performance.
import QtQuick
import Quickshell.Services.UPower

import "../../theme"

BarModule {
    id: root

    readonly property int profile: PowerProfiles.profile

    // Speedometer, scale, leaf.
    icon: String.fromCodePoint(root.profile === PowerProfile.Performance ? 0xF04C5
        : root.profile === PowerProfile.PowerSaver ? 0xF032A : 0xF05D1)
    iconColor: root.profile === PowerProfile.Performance ? Theme.critical
        : root.profile === PowerProfile.PowerSaver ? Theme.green : Theme.text

    onClicked: {
        if (root.profile === PowerProfile.PowerSaver)
            PowerProfiles.profile = PowerProfile.Balanced
        else if (root.profile === PowerProfile.Balanced && PowerProfiles.hasPerformanceProfile)
            PowerProfiles.profile = PowerProfile.Performance
        else
            PowerProfiles.profile = PowerProfile.PowerSaver
    }
}
