// Network state and actions (Wi-Fi and wired), shared by the bar and the Wi-Fi panel.
// Wraps Quickshell.Networking: NetworkManager over D-Bus, driven by events,
// with no helper processes.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    // qmllint disable missing-property
    readonly property var devices: Networking.devices.values
    // qmllint enable missing-property
    readonly property WifiDevice wifi: root.devices.find(device => device.type === DeviceType.Wifi) ?? null
    readonly property WiredDevice wired: root.devices.find(device => device.type === DeviceType.Wired) ?? null

    readonly property bool wiredUp: root.wired?.connected ?? false
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property bool wifiUp: root.wifi?.connected ?? false

    // Visible networks: the connected one first, then by signal. Hidden
    // networks (no name) are left out.
    readonly property var networks: {
        if (!root.wifi)
            return []
        // qmllint disable missing-property
        const all = root.wifi.networks.values
        // qmllint enable missing-property
        return all.filter(network => network.name !== "").sort((a, b) => {
            if (a.connected !== b.connected)
                return a.connected ? -1 : 1
            return b.signalStrength - a.signalStrength
        })
    }
    readonly property WifiNetwork active: root.networks.find(network => network.connected) ?? null

    // Signal of the connected network, 0–1.
    readonly property real strength: root.active ? root.signalOf(root.active) : 0

    // Scanning keeps the radio busy, so it only runs while something asks for
    // it (the Wi-Fi panel while it is open).
    property bool scanning: false

    // NetworkManager reports 0–100 on some versions and 0–1 on others.
    function signalOf(network: WifiNetwork): real {
        const raw = network?.signalStrength ?? 0
        return raw > 1 ? raw / 100 : raw
    }

    // Signal as 1–4 bars for a visible network.
    function barsOf(network: WifiNetwork): int {
        return Math.max(1, Math.min(4, Math.round(root.signalOf(network) * 4)))
    }

    // Ask NetworkManager for a fresh scan (only while scanning is on).
    function rescan(): void {
        if (!root.wifi || !root.scanning)
            return
        root.wifi.scannerEnabled = false
        Qt.callLater(() => {
            if (root.wifi)
                root.wifi.scannerEnabled = root.scanning
        })
    }

    function isSecured(network: WifiNetwork): bool {
        // qmllint disable unresolved-type
        return network !== null && network.security !== WifiSecurityType.Open && network.security !== WifiSecurityType.Unknown
        // qmllint enable unresolved-type
    }

    function setWifiEnabled(enabled: bool): void {
        Networking.wifiEnabled = enabled
    }

    Binding {
        target: root.wifi
        property: "scannerEnabled"
        value: root.scanning
        when: root.wifi !== null
    }
}
