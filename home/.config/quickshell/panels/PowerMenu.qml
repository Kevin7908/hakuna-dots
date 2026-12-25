// Power menu (SUPER + M): the desktop goes dark little by little, Zimba opens
// his eyes in it and the actions wait below as the toes and pad of a paw.
// Arrows and Enter, the mouse, or one letter per action; Esc goes back.
// During a package update Timón sits on the button and only a long press
// gets past him. Lives only while it is open (see shell.qml).
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland

import qs.services
import qs.theme

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    id: root

    // 0 → 1: the dark, then the eyes and the buttons, then the last black.
    property real dim: 0
    property real shown: 0
    property real blackout: 0

    readonly property real stageScale: Math.min(1, root.width / 1600, root.height / 1000)
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hakuna-power"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Component.onCompleted: {
        Power.watching = true
        opening.start()
    }
    Component.onDestruction: Power.watching = false

    Connections {
        target: Panels

        function onDismissRequested(): void {
            logic.dismiss()
        }
    }

    PowerFlow {
        id: logic

        awake: root.dim > 0.9
        onBlinkWanted: eyes.blink()
        onShakeWanted: eyes.shakeHead()
        onAccepted: running.start()
        onDismissed: {
            opening.stop()
            leaving.start()
        }
    }

    // ── Motion ──────────────────────────────────────────────────────────────
    ParallelAnimation {
        id: opening

        NumberAnimation {
            target: root
            property: "dim"
            to: 1
            duration: Theme.durDim
            easing.type: Easing.InOutQuad
        }

        SequentialAnimation {
            PauseAnimation {
                duration: Theme.durDim / 2
            }

            NumberAnimation {
                target: root
                property: "shown"
                to: 1
                duration: Theme.durMedium
                easing.type: Theme.easing
            }
        }
    }

    SequentialAnimation {
        id: leaving

        // The eyes go first: their dark patch must not outlive the dark.
        NumberAnimation {
            target: root
            property: "shown"
            to: 0
            duration: Theme.durFast / 2
        }

        NumberAnimation {
            target: root
            property: "dim"
            to: 0
            duration: Theme.durMedium - Theme.durFast / 2
            easing.type: Easing.InOutQuad
        }

        ScriptAction {
            script: Panels.close()
        }
    }

    SequentialAnimation {
        id: running

        NumberAnimation {
            target: root
            property: "blackout"
            to: 1
            duration: Theme.durDim
            easing.type: Theme.easing
        }

        ScriptAction {
            script: Power.run(logic.current)
        }

        // Locking and suspending come back to the desktop. The others end the
        // session; if one fails, the menu goes away and gives the desktop back.
        PauseAnimation {
            duration: logic.current < 2 ? 1500 : 8000
        }

        ScriptAction {
            script: leaving.start()
        }
    }

    // ── The dark: solid around the eyes, lighter towards the edges ──────────
    Shape {
        anchors.fill: parent
        opacity: root.dim

        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: root.width / 2
                centerY: root.height * 0.4
                focalX: centerX
                focalY: centerY
                centerRadius: root.width * 0.65

                GradientStop {
                    position: 0.36
                    color: Theme.night
                }

                GradientStop {
                    position: 1
                    color: Qt.alpha(Theme.night, 0.82)
                }
            }

            PathRectangle {
                width: root.width
                height: root.height
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.night
        opacity: root.blackout * root.dim
        visible: opacity > 0
    }

    ZimbaEyes {
        id: eyes

        screen: root.screen
        stageScale: root.stageScale
        ready: root.dim > 0.1
        // Once it is dark enough: they bring their own patch of darkness.
        shown: root.shown * Math.max(0, Math.min(1, (root.dim - 0.88) / 0.12))
        lookX: logic.gaze.x
        lookY: logic.gaze.y
        mood: logic.mood
        drowsy: logic.phase === "running" && logic.current > 0
    }

    PowerPaw {
        x: (root.width - 1600 * root.stageScale) / 2
        y: (root.height - 1000 * root.stageScale) / 2
        scale: root.stageScale
        transformOrigin: Item.TopLeft
        opacity: root.shown
        flow: logic
    }
}
