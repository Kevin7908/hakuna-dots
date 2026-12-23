// Hakuna shell: Quickshell entry point.
// Layout inspired by impasto (github.com/andreumassanet/impasto), "grouped"
// style: workspaces, island and modules together in the middle of the bar.

pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import "./bar"

ShellRoot {
    id: root

    property bool barHidden: false

    // One bar per screen. Variants rebuilds a bar when a monitor is plugged
    // in or out, which a PanelWindow cannot do on its own.
    Variants {
        model: Quickshell.screens

        Bar {
            required property var modelData

            screen: modelData
            // Hidden, the bar gives its space back and the windows grow into it.
            visible: !root.barHidden
        }
    }

    // `qs ipc call bar toggle` (SUPER + B in binds.lua)
    IpcHandler {
        target: "bar"

        function toggle(): void {
            root.barHidden = !root.barHidden
        }
    }
}
