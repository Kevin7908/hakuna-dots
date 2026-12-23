// Network state from NetworkManager. Click opens the rofi Wi-Fi menu, right
// click the connection editor.
import QtQuick
import Quickshell
import Quickshell.Networking

import "../../theme"

BarModule {
    id: root

    readonly property var devices: Networking.devices.values // qmllint disable missing-property
    readonly property NetworkDevice wifi: root.devices.find(device => device.type === DeviceType.Wifi) ?? null
    readonly property NetworkDevice wired: root.devices.find(device => device.type === DeviceType.Wired) ?? null
    readonly property bool wiredUp: root.wired !== null && root.wired.connected
    readonly property bool wifiUp: root.wifi !== null && root.wifi.connected

    // Signal of the connected Wi-Fi network, 0–1.
    readonly property real strength: {
        if (!root.wifiUp || !root.wifi.networks)
            return 0
        // qmllint disable missing-property
        const active = root.wifi.networks.values.find(network => network.connected)
        // qmllint enable missing-property
        const raw = active?.signalStrength ?? 0
        return raw > 1 ? raw / 100 : raw
    }

    // TODO: move wifi-menu.sh into the quickshell folder once Waybar is gone.
    readonly property string wifiMenu: Quickshell.env("HOME") + "/.config/waybar/scripts/wifi-menu.sh"

    icon: {
        if (root.wiredUp)
            return String.fromCodePoint(0xF0200)
        if (!root.wifiUp)
            return String.fromCodePoint(0xF092E)
        // wifi_strength_1 … wifi_strength_4, three code points apart.
        const level = Math.min(3, Math.floor(root.strength * 4))
        return String.fromCodePoint(0xF091F + 3 * level)
    }
    iconColor: root.wiredUp || root.wifiUp ? Theme.text : Theme.textMuted

    onClicked: Quickshell.execDetached([root.wifiMenu])
    onRightClicked: Quickshell.execDetached(["nm-connection-editor"])
}
