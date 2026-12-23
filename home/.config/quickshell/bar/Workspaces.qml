// Workspace strip: one dot per workspace on this screen. The active one is a
// wide ginger pill; occupied ones are cream, empty ones dim.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
// Quickshell.Hyprland keeps its types inside the plugin, out of the linter's reach.
// qmllint disable import unresolved-type unqualified
import Quickshell.Hyprland

import "../theme"

Row {
    id: root

    required property ShellScreen screen

    // Always 1–5. A higher one shows up only while it is active or has windows.
    readonly property int shownCount: 5

    readonly property var workspaces: {
        const onThisScreen = ws => ws.id > 0 && ws.monitor?.name === root.screen?.name
        const worthShowing = ws => ws.id <= root.shownCount || ws.active || ws.toplevels.values.length > 0
        return Hyprland.workspaces.values.filter(ws => onThisScreen(ws) && worthShowing(ws)).sort((a, b) => a.id - b.id)
    }

    spacing: 6
    height: Theme.capsuleHeight

    Repeater {
        model: root.workspaces

        Rectangle {
            id: dot

            required property HyprlandWorkspace modelData
            readonly property bool occupied: dot.modelData.toplevels.values.length > 0

            anchors.verticalCenter: parent.verticalCenter
            width: dot.modelData.active ? 22 : 8
            height: 8
            radius: height / 2
            color: {
                if (dot.modelData.active)
                    return Theme.accent
                return mouse.containsMouse || dot.occupied ? Theme.text : Theme.textMuted
            }
            opacity: dot.modelData.active || dot.occupied || mouse.containsMouse ? 1 : 0.5

            Behavior on width {
                NumberAnimation {
                    duration: Theme.durationMedium
                    easing.type: Theme.easing
                }
            }
            Behavior on color {
                ColorAnimation {
                    duration: Theme.durationFast
                }
            }

            MouseArea {
                id: mouse

                // A bigger target than the dot itself.
                anchors.centerIn: parent
                width: parent.width + 6
                height: Theme.capsuleHeight
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${dot.modelData.id} })`)
            }
        }
    }
}
