// Bluetooth adapter: power and connected devices. Named BluetoothState so it
// does not clash with Quickshell's own Bluetooth singleton.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter // qmllint disable unresolved-type
    readonly property bool available: root.adapter !== null
    readonly property bool powered: root.available && root.adapter.enabled
    // qmllint disable missing-property
    readonly property int connectedCount: root.powered ? root.adapter.devices.values.filter(device => device.connected).length : 0
    // qmllint enable missing-property

    function togglePower(): void {
        if (root.available)
            root.adapter.enabled = !root.adapter.enabled
    }
}
