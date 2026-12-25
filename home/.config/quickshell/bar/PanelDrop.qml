// Window under the island that holds the open panel (see services/Panels.qml).
// It is a window of its own, centred under the clock, so the bar never
// changes size (resizing it left stale stripes on screen for a frame).
// It drops from the clock: the shape grows first and the panel fades in near
// the end; closing, box and panel fold up and fade out together.
// The island itself keeps showing the time.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
// Quickshell.Hyprland keeps its types inside the plugin, out of the linter's reach.
// qmllint disable import
import Quickshell.Hyprland
// qmllint enable import
import Quickshell.Wayland

import qs.panels
import qs.services
import qs.theme

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    id: root

    required property string screenName
    // The bar of the same screen: clicks on it do not count as "outside".
    required property var bar

    // The panel open on this screen; set by sync() when Panels changes.
    property string panel: ""
    readonly property bool expanded: root.panel !== ""

    readonly property real panelWidth: (content.item as Item)?.implicitWidth ?? Theme.sizeIslandOpenW
    readonly property real panelHeight: (content.item as Item)?.implicitHeight ?? 420

    // Driven by the animations below.
    property real dropHeight: 0
    property real contentOpacity: 0
    property real boxOpacity: 0
    // The panel stays loaded while it fades out after Panels.open is cleared.
    property string shownPanel: ""

    // Reads Panels directly rather than through a binding, so the open and
    // close sequences always see the new state.
    function sync(): void {
        const mine = Panels.screen === root.screenName && Panels.islandPanels.includes(Panels.open)
        const wanted = mine ? Panels.open : ""
        if (wanted === root.panel)
            return
        root.panel = wanted
        if (wanted !== "") {
            closing.stop()
            root.shownPanel = wanted
            opening.restart()
            box.forceActiveFocus()
        } else {
            opening.stop()
            closing.restart()
        }
    }

    // Anchored only to the top: the compositor centres it horizontally.
    anchors {
        top: true
    }
    // qmllint disable missing-property
    margins {
        top: Theme.barHeight + Theme.space8
    }
    // qmllint enable missing-property
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: root.panelWidth
    implicitHeight: root.panelHeight
    color: "transparent"
    // Mapped only while the box shows.
    visible: root.expanded || root.dropHeight > 0
    WlrLayershell.namespace: "hakuna-panel"
    WlrLayershell.keyboardFocus: root.expanded ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // A click anywhere outside the panel and the bar closes the panel. The
    // grab starts a moment after the window maps; started earlier, Hyprland
    // drops it at once.
    // qmllint disable import
    HyprlandFocusGrab {
        windows: [root, root.bar]
        active: root.expanded && grabDelay.done
        onCleared: Panels.close()
    }
    // qmllint enable import

    Timer {
        id: grabDelay

        property bool done: false

        interval: 100
        running: root.expanded
        onTriggered: done = true
        onRunningChanged: {
            if (running)
                done = false
        }
    }

    Connections {
        target: Panels

        function onOpenChanged(): void {
            root.sync()
        }

        function onScreenChanged(): void {
            root.sync()
        }
    }

    Rectangle {
        id: box

        width: parent.width
        height: root.dropHeight
        opacity: root.boxOpacity
        radius: Theme.radiusLg
        color: Theme.ground
        border.color: Theme.rim
        border.width: Theme.sizeBorder
        clip: true

        Keys.onEscapePressed: Panels.close()

        Loader {
            id: content

            active: root.shownPanel !== ""
            opacity: root.contentOpacity
            visible: opacity > 0
            focus: true
            sourceComponent: {
                switch (root.shownPanel) {
                case "wifi":
                    return wifiPanel
                default:
                    return null
                }
            }
        }
    }

    ParallelAnimation {
        id: opening

        Anim {
            property: "dropHeight"
            to: root.panelHeight
            duration: Theme.durMedium
        }

        Anim {
            property: "boxOpacity"
            to: 1
            duration: Theme.durFast
        }

        SequentialAnimation {
            PauseAnimation {
                duration: Theme.delayContent
            }

            Anim {
                property: "contentOpacity"
                to: 1
                duration: Theme.durFast
            }
        }
    }

    // Closing folds and fades the box together with its content, so an empty
    // box never lingers on screen.
    SequentialAnimation {
        id: closing

        ParallelAnimation {
            Anim {
                property: "contentOpacity"
                to: 0
                duration: Theme.durFast
            }

            Anim {
                property: "boxOpacity"
                to: 0
                duration: Theme.durMedium
            }

            Anim {
                property: "dropHeight"
                to: 0
                duration: Theme.durMedium
            }
        }

        ScriptAction {
            script: root.shownPanel = ""
        }
    }

    Component {
        id: wifiPanel

        WifiPanel {}
    }

    component Anim: NumberAnimation {
        target: root
        easing.type: Theme.easing
    }
}
