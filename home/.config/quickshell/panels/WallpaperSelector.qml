// Wallpaper selector (SUPER + W): a fan of cards over the blurred, dimmed
// desktop. ← → or the wheel move, a click brings a card to the centre,
// Enter or a double click applies it, R spins the roulette, Esc or a click
// outside closes. Zimba and Timón hug the centre card. The window lives only while it is open (see shell.qml).
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

import qs.services
import qs.theme

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    id: root

    property int selected: Math.max(0, Wallpapers.currentIndex)
    readonly property var image: Wallpapers.images[root.selected] ?? null
    readonly property bool empty: Wallpapers.images.length === 0
    // 0 → 1 while opening; fades back to 0 when applying or closing.
    property real shown: 0
    property bool leaving: false

    // Positions in the design are for a 1000 px tall screen, from its top;
    // this window starts under the bar.
    readonly property real originY: (root.height + Theme.barHeight - 1000) / 2 - Theme.barHeight
    // The centre card (WallpaperCard keeps the full fan layout).
    readonly property real cardTop: root.originY + 220
    readonly property real cardCenterY: root.cardTop + 260
    readonly property real cardBottom: root.cardTop + 520

    // Roulette state (see spin()).
    property bool spinning: false
    property int spinFrom: 0
    property int spinSteps: 0
    property int spinStep: 0
    property bool spinStopSoon: false
    // The cats step away while the fan moves and come back when it settles.
    property bool fanMoving: false

    function move(steps: int): void {
        const count = Wallpapers.images.length
        if (count === 0)
            return
        root.selected = (root.selected + steps + count) % count
        root.fanMoving = true
        settle.restart()
    }

    // Roulette: 14–22 steps that slow down (40 → 300 ms each) and never
    // stop on the wallpaper in use.
    function spin(): void {
        const count = Wallpapers.images.length
        if (root.spinning || root.leaving || count < 2)
            return
        let steps = 14 + Math.floor(Math.random() * 9)
        if ((root.selected + steps) % count === Wallpapers.currentIndex)
            steps++
        if (Theme.reduceMotion) {
            root.move(steps)
            return
        }
        root.spinFrom = root.selected
        root.spinSteps = steps
        root.spinStep = 0
        root.spinStopSoon = false
        root.spinning = true
        spinTimer.interval = root.stepDuration(1)
        spinTimer.start()
    }

    function stepDuration(step: int): int {
        const t = step / root.spinSteps
        return Math.round(40 + 260 * t * t * t)
    }

    function stopSpin(): void {
        spinTimer.stop()
        root.spinning = false
        settle.restart()
    }

    function close(): void {
        // During the roulette, Esc cancels it and goes back to where it was.
        if (root.spinning) {
            root.stopSpin()
            root.selected = root.spinFrom
            return
        }
        if (root.leaving)
            return
        root.leaving = true
        closing.start()
    }

    function applySelected(): void {
        // During the roulette, Enter only brakes on the next card.
        if (root.spinning) {
            root.spinStopSoon = true
            return
        }
        if (root.leaving || !root.image)
            return
        root.leaving = true
        reveal.source = "file://" + root.image.path
        stampIn.start()
    }

    // The reveal starts once the paw is down and the full image is decoded.
    function tryReveal(): void {
        if (root.leaving && !stampIn.running && reveal.ready && reveal.diameter === 0 && !revealing.running)
            revealing.start()
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    // Leave the bar uncovered: it stays on top, not dimmed.
    exclusionMode: ExclusionMode.Normal
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hakuna-wallpapers"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Component.onCompleted: opening.start()

    // ── Motion ──────────────────────────────────────────────────────────────
    Timer {
        id: spinTimer

        onTriggered: {
            root.spinStep++
            root.move(1)
            if (root.spinStep >= root.spinSteps || root.spinStopSoon) {
                root.stopSpin()
                return
            }
            interval = root.stepDuration(root.spinStep + 1)
            start()
        }
    }

    // The fan counts as settled a moment after the last move.
    Timer {
        id: settle

        interval: Theme.durMedium + 40
        onTriggered: root.fanMoving = root.spinning
    }

    NumberAnimation {
        id: opening

        target: root
        property: "shown"
        to: 1
        duration: Theme.durFast
    }

    SequentialAnimation {
        id: closing

        NumberAnimation {
            target: root
            property: "shown"
            to: 0
            duration: Theme.durFast
        }

        ScriptAction {
            script: Panels.close()
        }
    }

    NumberAnimation {
        id: stampIn

        target: stamp
        property: "opacity"
        to: 1
        duration: Theme.durFast
        onFinished: root.tryReveal()
    }

    SequentialAnimation {
        id: revealing

        ParallelAnimation {
            NumberAnimation {
                target: reveal
                property: "diameter"
                to: 2 * Math.hypot(root.width, root.height + Theme.barHeight)
                duration: Theme.reduceMotion ? 0 : 700
                easing.type: Easing.InOutCubic
            }

            NumberAnimation {
                target: stamp
                property: "opacity"
                to: 0
                duration: Theme.durFast
            }
        }

        ScriptAction {
            script: Wallpapers.apply(root.image.path)
        }

        // Give awww a moment to draw before the selector goes.
        PauseAnimation {
            duration: 120
        }

        NumberAnimation {
            target: root
            property: "shown"
            to: 0
            duration: Theme.durFast
        }

        ScriptAction {
            script: Panels.close()
        }
    }

    // ── Background: the selected wallpaper, blurred and dimmed ─────────────
    SelectorBackdrop {
        anchors.fill: parent
        opacity: root.shown
        source: root.image ? "file://" + root.image.path : ""
        onClicked: root.close()
        onScrolled: steps => wheelThrottle.step(steps)
    }

    // ── Fan of cards ────────────────────────────────────────────────────────
    Item {
        id: stage

        anchors.fill: parent
        focus: true

        Keys.onLeftPressed: root.move(-1)
        Keys.onRightPressed: root.move(1)
        Keys.onReturnPressed: root.applySelected()
        Keys.onEnterPressed: root.applySelected()
        Keys.onEscapePressed: root.close()
        Keys.onPressed: event => {
            if (event.key === Qt.Key_R)
                root.spin()
        }

        // Fast roulette steps blur the cards a little.
        layer.enabled: root.spinning && spinTimer.interval < 120
        layer.effect: MultiEffect {
            blurEnabled: true
            blur: 0.5
            blurMax: 3
        }

        Repeater {
            model: Wallpapers.images

            WallpaperCard {
                id: card

                required property var modelData
                required property int index

                image: modelData
                offset: index - root.selected
                centerX: root.width / 2
                baseY: root.originY
                glideDuration: root.spinning ? spinTimer.interval : Theme.durMedium
                opacity: (slotOpacity * spread) * (root.leaving ? root.shown : 1)
                onPicked: {
                    if (!root.spinning) {
                        root.move(index - root.selected)
                    }
                }
                onApplied: {
                    if (root.spinning)
                        return
                    root.selected = index
                    root.applySelected()
                }

                // Out of the deck one card per side every 30 ms.
                SequentialAnimation on spread {
                    PauseAnimation {
                        duration: Theme.reduceMotion ? 0 : Theme.durFast + 30 * Math.abs(card.offset)
                    }

                    NumberAnimation {
                        to: 1
                        duration: Theme.durMedium
                        easing.type: Theme.easing
                    }
                }
            }
        }

        // Paw stamp over the centre card when a wallpaper is applied.
        Text {
            id: stamp

            z: 30
            x: (root.width - width) / 2
            y: root.cardCenterY - height / 2
            opacity: 0
            text: String.fromCodePoint(0xF03E9) // paw
            color: Theme.accent
            font.family: Theme.fontFamily
            font.pixelSize: 72
        }
    }

    // ── Zimba and Timón: away while the fan moves, back once it settles ─────
    HuggingCats {
        z: 15
        x: root.width / 2 - 156
        y: root.originY + 43
        home: !root.fanMoving && !root.spinning && !root.empty && !root.leaving
        shown: root.shown
    }

    // ── The new wallpaper growing in a circle from the centre card ─────────
    CircleReveal {
        id: reveal

        z: 40
        centerX: root.width / 2
        centerY: root.cardCenterY
        screenWidth: root.width
        screenHeight: root.height
        opacity: root.shown
        onReadyChanged: root.tryReveal()
    }

    // ── Paw prints under the centre card ────────────────────────────────────
    PawPrints {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.cardBottom + Theme.space24
        visible: !root.empty
        opacity: root.shown
        count: Wallpapers.images.length
        current: root.selected
    }

    // ── Empty folder ────────────────────────────────────────────────────────
    EmptyFolder {
        anchors.centerIn: parent
        visible: root.empty
        opacity: root.shown
    }

    // ── Key hints ───────────────────────────────────────────────────────────
    KeyHints {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 36
        opacity: root.shown
        onMoveRequested: steps => root.move(steps)
        onSpinRequested: root.spin()
    }

    // One step per wheel notch, at most one every 120 ms.
    Timer {
        id: wheelThrottle

        function step(steps: int): void {
            if (running)
                return
            root.move(steps)
            start()
        }

        interval: 120
    }
}
