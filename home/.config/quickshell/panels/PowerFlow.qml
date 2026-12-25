// The logic of the power menu, without drawing: which action is chosen, what
// was asked, the keys, and the face Zimba makes at each step.
import QtQuick

import qs.services
import qs.theme

Item {
    id: root

    // "open", "confirm", "guarded" (Timón says no), "running" or "leaving".
    property string phase: "open"
    property int current: -1
    property bool byKeyboard: false
    // Last toe chosen, where the up arrow returns from the pad.
    property int lastToe: 1
    property bool holding: false
    // 0 → 1 while Enter or the button is held to get past Timón.
    property real held: 0

    // The dark has settled: he may open his eyes.
    property bool awake: false

    // Pointer in design coordinates (1600×1000).
    property point pointer: Qt.point(800, 352)
    readonly property var action: Power.actions[root.current] ?? null

    signal blinkWanted
    signal shakeWanted
    // Run Power.actions[current], or close the menu.
    signal accepted
    signal dismissed

    // Timón only guards restarting and shutting down.
    readonly property int guardSpot: root.current === 3 ? 3 : 4

    // Zimba's face for each action, and where he looks when it is not at it.
    readonly property var moods: [root.face(1, 0.55, 0, 1), root.face(0.32, 0.3, -0.5, 0.96), root.face(0.62, 0.14, 0.2, 0.97), root.face(0.68, 0.1, 0.3, 1.02), root.face(0.47, 0, 1, 1.1)]
    readonly property var spots: [
        {
            x: 560,
            y: 680,
            turn: -20
        },
        {
            x: 716,
            y: 604,
            turn: -6
        },
        {
            x: 884,
            y: 604,
            turn: 6
        },
        {
            x: 1040,
            y: 680,
            turn: 20
        },
        {
            x: 800,
            y: 809,
            turn: 0
        }
    ]

    readonly property var mood: {
        if (!root.awake)
            return root.face(0, 0.07, 0, 1)
        if (root.phase === "running")
            return root.current === 0 ? root.face(1, 0.75, 0, 1) : root.face(0, 0.4, 0, 0.97)
        if (root.phase === "confirm")
            return root.face(0.6, 0.85, 1, 1.2)
        if (root.phase === "guarded")
            return root.holding ? root.face(0.95, 0.8, 0, 1) : root.face(0.5, 0.12, 0.7, 1)
        return root.moods[root.current] ?? root.face(0.6, 0.07, 0.35, 1)
    }

    readonly property point gaze: {
        if (root.phase === "confirm" || root.phase === "running")
            return Qt.point(800, 352)
        if (root.phase === "guarded")
            return Qt.point(root.spots[root.current].x, root.spots[root.current].y - 90)
        // Signing out: he looks aside, as if watching someone leave.
        if (root.current === 2)
            return Qt.point(1560, 370)
        if (root.byKeyboard && root.current >= 0)
            return Qt.point(root.spots[root.current].x, root.spots[root.current].y)
        return root.pointer
    }

    // Only Timón needs explaining: how to get past him.
    readonly property string hint: root.phase === "guarded" ? `Esc para esperar · Mantén Enter o el clic para ${root.action.verb} de todos modos` : ""

    function face(lid: real, pupil: real, brow: real, zoom: real): var {
        return {
            lid: lid,
            pupil: pupil,
            brow: brow,
            zoom: zoom
        }
    }

    function guards(index: int): bool {
        return Power.updating && (Power.actions[index]?.guarded ?? false)
    }

    function select(index: int, keyboard: bool): void {
        if (root.phase === "running" || root.phase === "leaving")
            return
        if (index !== root.current && index >= 0 && root.current >= 0)
            root.blinkWanted()
        if (index >= 0 && index < 4)
            root.lastToe = index
        root.release()
        root.phase = "open"
        root.byKeyboard = keyboard
        root.current = index
    }

    // Enter, a click or the letter of an action.
    function choose(index: int): void {
        const again = index === root.current
        if (index < 0 || root.phase === "running" || root.phase === "leaving")
            return
        if (root.guards(index)) {
            if (again && root.phase === "guarded")
                root.hold()
            else
                root.ask(index, "guarded")
        } else if (Power.actions[index].confirm && !(again && root.phase === "confirm")) {
            root.ask(index, "confirm")
            root.shakeWanted()
        } else {
            root.execute(index)
        }
    }

    function ask(index: int, phase: string): void {
        root.select(index, root.byKeyboard)
        root.phase = phase
    }

    function hold(): void {
        root.holding = true
        letGo.stop()
        insist.start()
    }

    function release(): void {
        if (!root.holding)
            return
        root.holding = false
        insist.stop()
        letGo.start()
    }

    function execute(index: int): void {
        root.holding = false
        root.current = index
        root.phase = "running"
        root.accepted()
    }

    // Esc steps back from a question, or closes the menu.
    function back(): void {
        if (root.phase === "confirm" || root.phase === "guarded")
            root.select(root.current, true)
        else
            root.dismiss()
    }

    function dismiss(): void {
        if (root.phase === "running" || root.phase === "leaving")
            return
        root.phase = "leaving"
        root.dismissed()
    }

    function pressKey(event: var): void {
        const at = root.current
        const letter = Power.actions.findIndex(action => action.key === event.text.toUpperCase())
        event.accepted = true
        if (event.key === Qt.Key_Escape)
            root.back()
        else if (event.key === Qt.Key_Right)
            root.select(at < 0 ? 0 : (at + 1) % 5, true)
        else if (event.key === Qt.Key_Left)
            root.select(at < 0 ? 3 : (at + 4) % 5, true)
        else if (event.key === Qt.Key_Down)
            root.select(4, true)
        else if (event.key === Qt.Key_Up)
            root.select(at === 4 || at < 0 ? root.lastToe : at, true)
        else if (event.isAutoRepeat)
            return
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
            root.choose(at)
        else if (letter >= 0 && event.modifiers === Qt.NoModifier && !(letter === at && root.phase !== "open")) {
            // A letter asks; only Enter or a click confirms.
            root.byKeyboard = true
            root.choose(letter)
        }
    }

    NumberAnimation {
        id: insist

        target: root
        property: "held"
        to: 1
        duration: 1500 * (1 - root.held)
        onFinished: {
            if (root.holding)
                root.execute(root.current)
        }
    }

    NumberAnimation {
        id: letGo

        target: root
        property: "held"
        to: 0
        duration: Theme.durFast
    }
}
