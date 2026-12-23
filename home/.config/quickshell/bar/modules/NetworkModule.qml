// Network state. Click opens the Wi-Fi menu, right click the connection editor.
import QtQuick
import Quickshell

import qs.services
import qs.theme

BarModule {
    id: root

    // rofi + nmcli menu; the Wi-Fi panel in the island replaces it.
    readonly property string wifiMenu: Quickshell.shellDir + "/scripts/wifi-menu.sh"

    icon: {
        if (NetworkState.wiredUp)
            return String.fromCodePoint(0xF0200)
        if (!NetworkState.wifiUp)
            return String.fromCodePoint(0xF092E)
        // wifi_strength_1 … wifi_strength_4, three code points apart.
        const level = Math.min(3, Math.floor(NetworkState.strength * 4))
        return String.fromCodePoint(0xF091F + 3 * level)
    }
    iconColor: NetworkState.wiredUp || NetworkState.wifiUp ? Theme.text : Theme.textMuted

    onClicked: Quickshell.execDetached([root.wifiMenu])
    onRightClicked: Quickshell.execDetached(["nm-connection-editor"])
}
