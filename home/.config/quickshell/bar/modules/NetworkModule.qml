// Network state. Click opens the Wi-Fi panel under the island (wired in
// Bar.qml), right click the connection editor.
import QtQuick
import Quickshell

import qs.services
import qs.theme

BarModule {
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

    onRightClicked: Quickshell.execDetached(["nm-connection-editor"])
}
