// Bluetooth adapter. Click turns it on or off; hidden without an adapter.
import QtQuick

import qs.services
import qs.theme

BarModule {
    visible: BluetoothState.available
    icon: String.fromCodePoint(!BluetoothState.powered ? 0xF00B2 : BluetoothState.connectedCount > 0 ? 0xF00B1 : 0xF00AF)
    iconColor: !BluetoothState.powered ? Theme.textMuted : BluetoothState.connectedCount > 0 ? Theme.accent : Theme.text

    onClicked: BluetoothState.togglePower()
}
