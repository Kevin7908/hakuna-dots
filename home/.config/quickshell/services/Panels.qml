// Which island panel is open, and on which screen. The bar modules and the
// IPC handlers in shell.qml change it; each bar's island shows it.
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    // "" (closed), "wifi", "wallpapers" or "power".
    property string open: ""
    property string screen: ""
    // Panels drawn inside the island; the others have their own window.
    readonly property var islandPanels: ["wifi"]

    // Asks the power menu to fade out; it calls close() when it is done.
    signal dismissRequested

    function isOpen(name: string, screenName: string): bool {
        return root.open === name && root.screen === screenName
    }

    // Open `name` on `screenName`, or close it if it is already open there.
    function toggle(name: string, screenName: string): void {
        if (root.isOpen(name, screenName)) {
            if (name === "power")
                root.dismissRequested()
            else
                root.close()
            return
        }
        root.screen = screenName
        root.open = name
    }

    function close(): void {
        root.open = ""
    }
}
