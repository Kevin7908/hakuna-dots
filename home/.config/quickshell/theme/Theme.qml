// Hakuna theme: colours, sizes and motion shared by every piece of the shell.
// The palette comes from Zimba (ginger and cream) and Timón (black, with
// yellow-green eyes).
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    // ── Colours ─────────────────────────────────────────────────────────────
    readonly property color ground: "#0e0d0c"        // capsules and island
    readonly property color groundHover: "#1f1c19"
    readonly property color rim: "#2a2520"           // hairline around capsules
    readonly property color text: "#f2e8d5"          // cream
    readonly property color textMuted: "#8c8278"
    readonly property color accent: "#e07b39"        // ginger
    readonly property color green: "#b8c93a"         // yellow-green
    readonly property color warning: "#e0a030"
    readonly property color critical: "#e0533a"

    // ── Sizes ───────────────────────────────────────────────────────────────
    readonly property int barMargin: 6               // gap above the capsules
    readonly property int capsuleHeight: 30
    readonly property int capsuleSpacing: 8          // gap between capsules
    readonly property int capsulePadding: 12         // inner left/right padding
    readonly property int moduleSpacing: 14          // gap between modules
    // Space the bar keeps for itself. Stays at Waybar's 34 px or less above
    // the windows' gaps, so switching bars does not move anything much.
    readonly property int barHeight: barMargin + capsuleHeight

    // ── Text ────────────────────────────────────────────────────────────────
    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 13
    readonly property int iconSize: 15

    // ── Motion ──────────────────────────────────────────────────────────────
    readonly property int durationFast: 150
    readonly property int durationMedium: 280
    readonly property int easing: Easing.OutCubic
}
