// Hakuna shell: Quickshell entry point.
// Layout inspired by impasto (github.com/andreumassanet/impasto), "grouped"
// style: workspaces, island and modules together in the middle of the bar.

pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
// Quickshell.Hyprland keeps its types inside the plugin, out of the linter's reach.
// qmllint disable import unqualified
import Quickshell.Hyprland
// qmllint enable import unqualified

import qs.bar
import qs.panels
import qs.services

ShellRoot {
    id: root

    property bool barHidden: false

    // One bar per screen. Variants rebuilds a bar when a monitor is plugged
    // in or out, which a PanelWindow cannot do on its own.
    Variants {
        model: Quickshell.screens

        Scope {
            id: perScreen

            required property ShellScreen modelData

            Bar {
                id: bar

                screen: perScreen.modelData
                screenName: perScreen.modelData.name
                // Hidden, the bar gives its space back and the windows grow into it.
                visible: !root.barHidden
            }

            PanelDrop {
                screen: perScreen.modelData
                screenName: perScreen.modelData.name
                bar: bar
            }
        }
    }

    // The full-screen panels exist only while they are open, on one screen.
    Variants {
        model: Quickshell.screens

        Scope {
            id: fullScreen

            required property ShellScreen modelData

            LazyLoader {
                active: Panels.isOpen("wallpapers", fullScreen.modelData.name)

                WallpaperSelector {
                    screen: fullScreen.modelData
                }
            }

            LazyLoader {
                active: Panels.isOpen("power", fullScreen.modelData.name)

                PowerMenu {
                    screen: fullScreen.modelData
                }
            }
        }
    }

    // `qs ipc call panels toggle wifi` opens a panel on the focused screen.
    IpcHandler {
        target: "panels"

        function toggle(name: string): void {
            Panels.toggle(name, Hyprland.focusedMonitor?.name ?? "")
        }

        function close(): void {
            Panels.close()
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
