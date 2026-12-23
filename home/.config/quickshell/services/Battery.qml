// Laptop battery from UPower. `available` is false on machines without one.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool available: root.device !== null && root.device.ready && root.device.isLaptopBattery
    // UPower reports a 0–1 fraction.
    readonly property int percent: root.available ? Math.round(root.device.percentage * 100) : 0
    readonly property bool charging: {
        const state = root.device?.state
        return root.available && (state === UPowerDeviceState.Charging || state === UPowerDeviceState.FullyCharged)
    }
}
