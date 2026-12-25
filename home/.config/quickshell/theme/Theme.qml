// Hakuna theme: colours, sizes and motion shared by every piece of the shell.
// The palette comes from Timón (ginger and cream) and Zimba (black, with
// yellow-green eyes). Values follow the Hakuna design system; the names
// under "Legacy names" keep the older modules working until they move over.
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    // "timon" or "zimba": only changes the tint (glow of the open island).
    property string theme: "timon"
    property bool reduceMotion: false

    // ── Colours ─────────────────────────────────────────────────────────────
    readonly property color ground: "#0e0d0c"        // capsules, island, terminal
    readonly property color groundHover: "#1f1c19"
    readonly property color surface: "#eb0e0d0c"     // floating panels, ground at 92 % (alpha first)
    readonly property color surfaceRaised: "#181614" // fields and cards inside panels
    readonly property color rim: "#2a2520"           // hairline around capsules
    readonly property color rimStrong: "#776d63"     // border of controls
    readonly property color separator: "#26211d"     // between list rows
    readonly property color text: "#f2e8d5"          // cream
    readonly property color textSubtle: "#a39887"    // secondary text inside panels
    readonly property color textMuted: "#8c8278"     // secondary text on the bar
    readonly property color textDisabled: "#58514a"
    readonly property color accent: "#e07b39"        // ginger
    readonly property color accentHover: "#ea8d4f"
    readonly property color accentSoft: "#301f13"
    readonly property color textOnAccent: "#0e0d0c"  // text on an accent fill ("onAccent" would be a signal handler)
    readonly property color selected: accentSoft     // selected row (connected network…)
    readonly property color focus: "#f2b483"         // keyboard focus ring
    readonly property color green: "#b8c93a"         // yellow-green: good states
    readonly property color greenSoft: "#262712"
    readonly property color warning: "#e0a030"
    readonly property color warningSoft: "#2b2211"
    readonly property color critical: "#e0533a"
    readonly property color criticalSoft: "#301813"
    readonly property color tintTimon: "#d4a76a"
    readonly property color tintZimba: "#5fa898"
    readonly property color tint: theme === "zimba" ? tintZimba : tintTimon // decoration only

    // Power menu: the dark that covers the desktop, and Zimba's eyes in it.
    readonly property color night: "#0a0908"
    readonly property color eyeRim: "#060505"
    readonly property color eyeLine: "#a08a68"
    readonly property color eyeMoss: "#6f8f4a"
    readonly property color eyeGold: "#d9a544"
    readonly property color eyeGlow: "#f3dd92"
    readonly property color eyeGlint: "#fffdf0"

    // ── Spacing and radii (logical px) ──────────────────────────────────────
    readonly property int space2: 2
    readonly property int space4: 4
    readonly property int space6: 6
    readonly property int space8: 8
    readonly property int space12: 12
    readonly property int space14: 14
    readonly property int space16: 16
    readonly property int space20: 20
    readonly property int space24: 24
    readonly property int space32: 32
    readonly property int radiusXs: 6
    readonly property int radiusSm: 10
    readonly property int radiusMd: 14
    readonly property int radiusCapsule: 15
    readonly property int radiusLg: 20
    readonly property int radiusFull: 999

    // ── Sizes ───────────────────────────────────────────────────────────────
    readonly property int sizeCapsule: 30
    readonly property int sizeBorder: 1
    readonly property int sizeFocus: 2
    readonly property int sizeIcon: 15
    readonly property int sizeIconSm: 13
    readonly property int sizeIconLg: 18
    readonly property int sizeDot: 6
    readonly property int sizeDotActive: 18
    readonly property int sizeRow: 40
    readonly property int sizeField: 36
    readonly property int sizeSwitchW: 34
    readonly property int sizeSwitchH: 20
    readonly property int sizeKnob: 14
    readonly property int sizeTrack: 6
    readonly property int sizeBadge: 18
    readonly property int sizeSignalBar: 3
    readonly property int sizePanelW: 340
    readonly property int sizeIslandOpenW: 380
    // Space the bar keeps for itself: gap above the capsules + capsule.
    readonly property int barHeight: space6 + sizeCapsule

    // ── Opacity ─────────────────────────────────────────────────────────────
    readonly property real opacityPanel: 0.92
    readonly property real opacityDisabled: 0.4
    readonly property real opacityPressed: 0.85

    // ── Text ────────────────────────────────────────────────────────────────
    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int displaySize: 28
    readonly property int displayWeight: 600
    readonly property int titleSize: 15
    readonly property int titleWeight: 600
    readonly property int clockSize: 14
    readonly property int clockWeight: 600
    readonly property int bodySize: 13
    readonly property int bodyWeight: 400
    readonly property int bodyStrongSize: 13
    readonly property int bodyStrongWeight: 600
    readonly property int labelSize: 12
    readonly property int labelWeight: 500
    readonly property int captionSize: 11
    readonly property int captionWeight: 500

    // ── Motion (0 with reduceMotion) ────────────────────────────────────────
    readonly property int durFast: reduceMotion ? 0 : 150      // colour, opacity
    readonly property int durMedium: reduceMotion ? 0 : 280    // size, shape
    readonly property int durDim: reduceMotion ? 0 : 600       // the desktop going dark
    readonly property int delayContent: reduceMotion ? 0 : 180 // island content after the shape
    readonly property int delayHoverOpen: reduceMotion ? 0 : 80
    readonly property int delayHoverClose: reduceMotion ? 0 : 250
    readonly property int easing: Easing.OutCubic

    // ── Legacy names (used by the current bar modules) ──────────────────────
    readonly property int barMargin: space6
    readonly property int capsuleHeight: sizeCapsule
    readonly property int capsuleSpacing: space8
    readonly property int capsulePadding: space12
    readonly property int moduleSpacing: space14
    readonly property int fontSize: bodySize
    readonly property int iconSize: sizeIcon
    readonly property int durationFast: durFast
    readonly property int durationMedium: durMedium
}
