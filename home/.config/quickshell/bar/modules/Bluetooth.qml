// Bluetooth adapter. Click turns it on or off; hidden without an adapter.
import QtQuick
import Quickshell.Bluetooth

import "../../theme"

BarModule {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool enabled: root.adapter !== null && root.adapter.enabled
    readonly property int connected: root.enabled
        ? root.adapter.devices.values.filter(device => device.connected).length : 0

    visible: root.adapter !== null
    icon: String.fromCodePoint(!root.enabled ? 0xF00B2 : root.connected > 0 ? 0xF00B1 : 0xF00AF)
    iconColor: !root.enabled ? Theme.textMuted : root.connected > 0 ? Theme.accent : Theme.text

    onClicked: root.adapter.enabled = !root.adapter.enabled
}
