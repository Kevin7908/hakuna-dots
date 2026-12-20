// Network state from NetworkManager. Click opens the rofi Wi-Fi menu, right
// click the connection editor.
import QtQuick
import Quickshell
import Quickshell.Networking

import "../../theme"

BarModule {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property NetworkDevice wifi: root.devices.find(device => device.type === DeviceType.Wifi) ?? null
    readonly property NetworkDevice wired: root.devices.find(device => device.type === DeviceType.Ethernet) ?? null
    readonly property bool wiredUp: root.wired !== null && root.wired.connected
    readonly property bool wifiUp: root.wifi !== null && root.wifi.connected

    // Signal of the connected Wi-Fi network, 0–1.
    readonly property real strength: {
        if (!root.wifiUp || !root.wifi.networks)
            return 0
        const active = root.wifi.networks.values.find(network => network.connected)
        const raw = active?.signalStrength ?? 0
        return raw > 1 ? raw / 100 : raw
    }

    // TODO: move wifi-menu.sh into the quickshell folder once Waybar is gone.
    readonly property string wifiMenu: Quickshell.env("HOME") + "/.config/waybar/scripts/wifi-menu.sh"

    icon: String.fromCodePoint(root.wiredUp ? 0xF0200
        : !root.wifiUp ? 0xF092E
        : root.strength < 0.25 ? 0xF091F
        : root.strength < 0.5 ? 0xF0922
        : root.strength < 0.75 ? 0xF0925 : 0xF0928)
    iconColor: root.wiredUp || root.wifiUp ? Theme.text : Theme.textMuted

    onClicked: Quickshell.execDetached([root.wifiMenu])
    onRightClicked: Quickshell.execDetached(["nm-connection-editor"])
}
