// Laptop battery, pushed by UPower. Hidden on machines without one.
import QtQuick
import Quickshell.Services.UPower

import "../../theme"

BarModule {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool available: root.device !== null && root.device.ready && root.device.isLaptopBattery
    // UPower reports a 0–1 fraction.
    readonly property int percent: root.available ? Math.round(root.device.percentage * 100) : 0
    readonly property bool charging: {
        const state = root.device?.state
        return root.available && (state === UPowerDeviceState.Charging || state === UPowerDeviceState.FullyCharged)
    }

    visible: root.available
    icon: {
        if (root.charging)
            return String.fromCodePoint(0xF0084)
        if (root.percent >= 95)
            return String.fromCodePoint(0xF0079)
        // battery_10 … battery_90 are consecutive code points.
        const step = Math.max(0, Math.min(8, Math.floor(root.percent / 10) - 1))
        return String.fromCodePoint(0xF007A + step)
    }
    iconColor: {
        if (root.charging)
            return Theme.green
        if (root.percent <= 15)
            return Theme.critical
        return root.percent <= 30 ? Theme.warning : Theme.text
    }
    label: `${root.percent}%`
}
