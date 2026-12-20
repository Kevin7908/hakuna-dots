// Laptop battery, pushed by UPower. Hidden on machines without one.
import QtQuick
import Quickshell.Services.UPower

import "../../theme"

BarModule {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool available: root.device !== null && root.device.ready
        && root.device.isLaptopBattery
    // UPower reports a 0–1 fraction.
    readonly property int percent: root.available ? Math.round(root.device.percentage * 100) : 0
    readonly property bool charging: root.available
        && (root.device.state === UPowerDeviceState.Charging
            || root.device.state === UPowerDeviceState.FullyCharged)

    visible: root.available
    // battery_10 … battery_90 are consecutive code points; 100 % is "battery".
    icon: String.fromCodePoint(root.charging ? 0xF0084
        : root.percent >= 95 ? 0xF0079
        : 0xF007A + Math.max(0, Math.min(8, Math.floor(root.percent / 10) - 1)))
    iconColor: root.charging ? Theme.green
        : root.percent <= 15 ? Theme.critical
        : root.percent <= 30 ? Theme.warning : Theme.text
    label: `${root.percent}%`
}
