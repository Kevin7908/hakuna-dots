// Power profile from power-profiles-daemon.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root

    readonly property int profile: PowerProfiles.profile
    readonly property bool performance: root.profile === PowerProfile.Performance
    readonly property bool saver: root.profile === PowerProfile.PowerSaver

    // Power saver → balanced → performance (when the machine has it) → saver.
    function cycle(): void {
        if (root.saver)
            PowerProfiles.profile = PowerProfile.Balanced
        else if (!root.performance && PowerProfiles.hasPerformanceProfile)
            PowerProfiles.profile = PowerProfile.Performance
        else
            PowerProfiles.profile = PowerProfile.PowerSaver
    }
}
