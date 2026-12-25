// Zimba's eyes looking out of the dark (power menu). They sit in a window of
// their own, just big enough for them: while they move, only this piece of
// the screen is redrawn. Springs run at 60 steps per second and stop as soon
// as everything settles, so a still menu costs nothing.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import qs.theme

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    id: root

    // Point of the 1600×1000 design they look at.
    property real lookX: 800
    property real lookY: 352
    // Expression: { lid, pupil, brow, zoom }.
    property var mood: ({})
    // Close the lids slowly and lower the head (shutting down).
    property bool drowsy: false
    property real shown: 1
    // The design is drawn for 1600×1000; smaller screens scale it down.
    property real stageScale: 1
    // Mapped after the menu, so it goes on top of it.
    property bool ready: false

    // Springs: v value, s speed, t target, k stiffness, c damping.
    readonly property var springs: ({
            lookX: root.spring(800, 900, 60),
            lookY: root.spring(352, 900, 60),
            headX: root.spring(0, 95, 14),
            headY: root.spring(0, 95, 14),
            lid: root.spring(0, 260, 31),
            pupil: root.spring(0.07, 130, 22),
            brow: root.spring(0, 170, 22),
            zoom: root.spring(1, 120, 15),
            nod: root.spring(1, 50, 13)
        })
    // The springs' values, published once per step.
    property var pose: ({
            lookX: 800,
            lookY: 352,
            headX: 0,
            headY: 0,
            lid: 0,
            pupil: 0.07,
            brow: 0,
            zoom: 1,
            nod: 1
        })
    property real blinkLid: 1

    function spring(value: real, k: real, c: real): var {
        return {
            v: value,
            s: 0,
            t: value,
            k: k,
            c: c
        }
    }

    function blink(): void {
        blinking.restart()
    }

    function shakeHead(): void {
        shaking.restart()
    }

    function retarget(): void {
        const s = root.springs
        s.lookX.t = root.lookX
        s.lookY.t = root.lookY
        s.headX.t = Math.tanh((root.lookX - 800) / 520)
        s.headY.t = Math.tanh((root.lookY - 352) / 420)
        s.lid.t = root.mood.lid ?? 0
        s.lid.k = root.drowsy ? 62 : 260
        s.lid.c = root.drowsy ? 15.8 : 31
        s.pupil.t = root.mood.pupil ?? 0.07
        s.brow.t = root.mood.brow ?? 0
        s.zoom.t = root.mood.zoom ?? 1
        s.nod.t = root.drowsy ? 1 : 0
        if (!clock.running) {
            clock.last = Date.now()
            clock.start()
        }
    }

    function step(seconds: real): void {
        const next = {}
        let moving = false
        for (const name in root.springs) {
            const q = root.springs[name]
            for (let n = 0; n < 4; n++) {
                q.s += ((q.t - q.v) * q.k - q.s * q.c) * seconds / 4
                q.v += q.s * seconds / 4
            }
            const slack = name.startsWith("look") ? 0.5 : 0.002
            if (Theme.reduceMotion || (Math.abs(q.t - q.v) < slack && Math.abs(q.s) < slack * 6)) {
                q.v = q.t
                q.s = 0
            } else {
                moving = true
            }
            next[name] = q.v
        }
        root.pose = next
        if (!moving)
            clock.stop()
    }

    onLookXChanged: root.retarget()
    onLookYChanged: root.retarget()
    onMoodChanged: root.retarget()
    onDrowsyChanged: root.retarget()

    visible: root.ready
    anchors.top: true
    // qmllint disable missing-property
    margins.top: Math.round((root.screen.height - 1000 * root.stageScale) / 2 + 150 * root.stageScale)
    // qmllint enable missing-property
    implicitWidth: Math.ceil(880 * root.stageScale)
    implicitHeight: Math.ceil(380 * root.stageScale)
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    // Clicks and hover go to the menu behind.
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hakuna-power"

    Timer {
        id: clock

        property real last: 0

        interval: 16
        repeat: true
        onTriggered: {
            const now = Date.now()
            root.step(Math.min(0.034, (now - last) / 1000))
            last = now
        }
    }

    SequentialAnimation {
        id: blinking

        NumberAnimation {
            target: root
            property: "blinkLid"
            to: 0
            duration: Theme.reduceMotion ? 0 : 70
        }

        PauseAnimation {
            duration: Theme.reduceMotion ? 0 : 30
        }

        NumberAnimation {
            target: root
            property: "blinkLid"
            to: 1
            duration: Theme.durFast
        }
    }

    NumberAnimation {
        id: shaking

        target: head
        property: "wobble"
        from: 0
        to: 1
        duration: Theme.reduceMotion ? 0 : 550
    }

    Item {
        id: head

        property real wobble: 1
        readonly property real sway: Math.sin(wobble * Math.PI * 6) * 8 * (1 - wobble)

        width: 880
        height: 380
        scale: root.stageScale
        transformOrigin: Item.TopLeft
        opacity: root.shown
        // One layer while fading, so the parts do not show through each other.
        layer.enabled: root.shown > 0 && root.shown < 1

        Item {
            x: 440 + root.pose.headX * 38 + head.sway
            y: 190 + root.pose.headY * 20 + root.pose.nod * 16
            rotation: root.pose.headX * 2.4 + head.sway * 0.12
            scale: root.pose.zoom

            Repeater {
                model: [-1, 1]

                ZimbaEye {
                    id: eye

                    required property int modelData

                    readonly property real dx: root.pose.lookX - 800 - modelData * 23.5
                    readonly property real dy: root.pose.lookY - 340
                    readonly property real reach: Math.hypot(dx, dy) + 230

                    side: modelData
                    x: modelData * 196
                    gazeX: dx / reach
                    gazeY: dy / reach
                    lid: Math.max(0, root.pose.lid) * root.blinkLid
                    pupil: Math.max(0, Math.min(1, root.pose.pupil))
                    brow: root.pose.brow
                    transform: Scale {
                        xScale: 1 - eye.modelData * root.pose.headX * 0.09
                    }
                }
            }
        }
    }
}
