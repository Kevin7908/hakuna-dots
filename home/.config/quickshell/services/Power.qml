// What the power menu can do, and whether a package update is running (pacman
// keeps a lock file meanwhile), when shutting down could break the system.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // `confirm` asks first; `guarded` actions are held back during an update.
    readonly property var actions: [
        {
            name: "Bloquear",
            key: "B",
            glyph: 0xF033E,
            running: "Bloqueando…",
            command: [root.lockScript]
        },
        {
            name: "Suspender",
            key: "S",
            glyph: 0xF0594,
            running: "Suspendiendo…",
            command: [root.lockScript, "--suspend"]
        },
        {
            name: "Cerrar sesión",
            key: "C",
            glyph: 0xF0343,
            running: "Cerrando sesión…",
            confirm: "¿Cerrar?",
            verb: "cerrar sesión",
            command: ["sh", "-c", "command -v hyprshutdown > /dev/null 2>&1 && exec hyprshutdown; exec hyprctl dispatch 'hl.dsp.exit()'"]
        },
        {
            name: "Reiniciar",
            key: "R",
            glyph: 0xF0709,
            running: "Reiniciando…",
            confirm: "¿Reiniciar?",
            verb: "reiniciar",
            guarded: true,
            command: ["systemctl", "reboot"]
        },
        {
            name: "Apagar",
            key: "A",
            glyph: 0xF0425,
            running: "Apagando…",
            confirm: "¿Apagar?",
            verb: "apagar",
            guarded: true,
            command: ["systemctl", "poweroff"]
        }
    ]
    readonly property string lockScript: Quickshell.env("HOME") + "/.config/hypr/scripts/lock.sh"

    property bool updating: false
    // Set by the menu: the lock file is only looked at while it is open.
    property bool watching: false

    function run(index: int): void {
        Quickshell.execDetached(root.actions[index].command)
    }

    Timer {
        interval: 2000
        repeat: true
        triggeredOnStart: true
        running: root.watching
        onTriggered: lockFile.running = true
    }

    Process {
        id: lockFile

        command: ["test", "-e", "/var/lib/pacman/db.lck"]
        onExited: exitCode => root.updating = exitCode === 0
    }
}
