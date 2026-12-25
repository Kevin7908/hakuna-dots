// One of Zimba's eyes, 250 px wide around its centre. The lids are drawn as a
// dark cover with an almond hole over the iris: cheaper than a mask, because
// moving the gaze only moves items and redraws no path.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell

import qs.theme

Item {
    id: root

    // -1 the eye on the left of the screen, 1 the one on the right.
    required property int side
    // Where it looks, -1..1 on each axis.
    property real gazeX: 0
    property real gazeY: 0
    // 0 closed … 1 wide open.
    property real lid: 0
    property real pupil: 0
    property real brow: 0

    // ── Lid curves: upper from outer (a) to inner corner (i), then lower ────
    readonly property real up: root.round(root.lid * (1 - 0.14 * Math.max(0, root.gazeY)))
    readonly property real low: root.round(Math.pow(root.lid, 0.6))
    readonly property real frown: root.round(root.brow * Math.min(1, root.up * 2))
    readonly property point a: Qt.point(root.side * 82, -20 + 5 * Math.max(0, -root.frown))
    readonly property point i: Qt.point(-root.side * 80, 23 + 3 * root.frown)
    readonly property point u: Qt.point(root.side * 46, 34 - 110 * root.up - 3 * root.frown)
    readonly property point v: Qt.point(-root.side * 44, 47 - 111 * root.up + 22 * root.frown)
    readonly property point w: Qt.point(-root.side * (44 + 28 * root.low), 47 + 23 * root.low)
    readonly property point e: Qt.point(root.side * (46 - 26 * root.low), 34 + 38 * root.low)
    readonly property string upper: `M${root.a.x} ${root.a.y}C${root.u.x} ${root.u.y} ${root.v.x} ${root.v.y} ${root.i.x} ${root.i.y}`
    readonly property string lower: `C${root.w.x} ${root.w.y} ${root.e.x} ${root.e.y} ${root.a.x} ${root.a.y}`

    // The lashes follow the lid in steps, not on every frame.
    readonly property int lashStep: Math.round(root.up * 30)
    property string lashes: ""

    readonly property real pupilX: (6.5 + 35.5 * root.pupil) * 1.33
    readonly property real pupilY: 39 + 8 * root.pupil
    readonly property real pupilC: (0.42 + 0.58 * root.pupil) * root.pupilY

    function round(value: real): real {
        return Math.round(value * 250) / 250
    }

    function onLid(t: real, axis: string): real {
        const c = 1 - t
        return c * c * c * root.a[axis] + 3 * c * c * t * root.u[axis] + 3 * c * t * t * root.v[axis] + t * t * t * root.i[axis]
    }

    function drawLashes(): void {
        let path = ""
        for (let n = 0; n < 44; n++) {
            // Same irregular lashes every time.
            const noise = Math.abs(Math.sin(n * 12.9898) * 43758.5453) % 1
            const t = 0.03 + (n + noise * 0.8) / 44 * 0.94
            const length = 4 + 5 * ((noise * 7) % 1)
            const lean = root.side * (0.5 - t * 0.5 + (noise - 0.5) * 0.5) * length
            path += `M${root.onLid(t, "x").toFixed(1)} ${(root.onLid(t, "y") - 3).toFixed(1)}q${(lean * 0.2).toFixed(1)} ${(length * 0.6).toFixed(1)} ${lean.toFixed(1)} ${length.toFixed(1)}`
        }
        root.lashes = path
    }

    onLashStepChanged: root.drawLashes()
    Component.onCompleted: root.drawLashes()

    // ── Iris, pupil and glint: they only move ───────────────────────────────
    Image {
        x: root.gazeX * 26 - 90
        y: root.gazeY * 15 + 6 - 90
        width: 180
        height: 180
        source: Quickshell.shellDir + "/assets/power/zimba-iris.png"
        smooth: true
    }

    Rectangle {
        x: -110
        y: -110
        width: 220
        height: 220
        gradient: Gradient {
            orientation: Gradient.Horizontal

            GradientStop {
                position: 0.12
                color: Qt.alpha(root.side < 0 ? Theme.eyeMoss : Theme.eyeGold, 0.45)
            }

            GradientStop {
                position: 0.5
                color: "transparent"
            }

            GradientStop {
                position: 0.88
                color: Qt.alpha(root.side < 0 ? Theme.eyeGold : Theme.eyeMoss, 0.45)
            }
        }
    }

    Shape {
        x: root.gazeX * 28
        y: root.gazeY * 15 + 6
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: Theme.eyeRim
            strokeWidth: -1
            startY: -root.pupilY

            PathCubic {
                x: 0
                y: root.pupilY
                control1X: root.pupilX
                control1Y: -root.pupilC
                control2X: root.pupilX
                control2Y: root.pupilC
            }

            PathCubic {
                x: 0
                y: -root.pupilY
                control1X: -root.pupilX
                control1Y: root.pupilC
                control2X: -root.pupilX
                control2Y: -root.pupilC
            }
        }
    }

    // Light on the wet lower edge and a soft reflection; never change.
    Shape {
        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: -root.side * 22
                centerY: 50
                focalX: centerX
                focalY: centerY
                centerRadius: 62

                GradientStop {
                    position: 0
                    color: Qt.alpha(Theme.eyeGlow, 0.28)
                }

                GradientStop {
                    position: 1
                    color: Qt.alpha(Theme.eyeGlow, 0)
                }
            }

            PathRectangle {
                x: -110
                y: -14
                width: 220
                height: 110
            }
        }
    }

    // ── Shade the lids cast on the eye: soft, out of thin wide strokes ──────
    component Shade: ShapePath {
        fillColor: "transparent"
        strokeColor: Qt.alpha(Theme.eyeRim, 0.2)

        PathSvg {
            path: root.upper + root.lower
        }
    }

    Shape {
        preferredRendererType: Shape.CurveRenderer

        Shade {
            strokeWidth: 40
        }

        Shade {
            strokeWidth: 33
        }

        Shade {
            strokeWidth: 26
        }

        Shade {
            strokeWidth: 19
        }

        Shade {
            strokeWidth: 12
        }
    }

    Rectangle {
        x: root.gazeX * 9 - 27
        y: root.gazeY * 4 + root.onLid(0.6, "y") + 10
        width: 12
        height: 9
        radius: 4.5
        rotation: -18
        color: Theme.eyeGlint
    }

    Rectangle {
        x: root.gazeX * 9 - 13
        y: root.gazeY * 4 + root.onLid(0.6, "y") + 21
        width: 4
        height: 4
        radius: 2
        color: Qt.alpha(Theme.eyeGlint, 0.55)
    }

    // ── Lids ────────────────────────────────────────────────────────────────
    Shape {
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: Qt.alpha(Theme.eyeRim, 0.75)
            strokeWidth: 1.1

            PathSvg {
                path: root.lashes
            }
        }

        // The cover: a dark square with the eye cut out of it.
        ShapePath {
            fillColor: Theme.night
            fillRule: ShapePath.OddEvenFill
            strokeWidth: -1

            PathSvg {
                path: "M-124 -124H124V124H-124Z" + root.upper + root.lower + "Z"
            }
        }

        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.eyeRim
            strokeWidth: 5
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root.upper + root.lower
            }
        }

        ShapePath {
            fillColor: "transparent"
            strokeColor: Qt.alpha(Theme.eyeLine, 0.6)
            strokeWidth: 1.6
            capStyle: ShapePath.RoundCap

            PathSvg {
                path: `M${root.i.x} ${root.i.y}` + root.lower
            }
        }
    }
}
