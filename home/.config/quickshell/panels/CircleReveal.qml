// A wallpaper growing in a circle from (centerX, centerY), laid out exactly
// like the real one (which also covers the bar), so the swap is seamless.
// The wallpaper selector animates `diameter`.
import Quickshell.Widgets
import QtQuick

import qs.theme

ClippingRectangle {
    id: root

    property real diameter: 0
    property real centerX: 0
    property real centerY: 0
    // Size of the screen area the window covers (under the bar).
    property real screenWidth: 0
    property real screenHeight: 0
    property alias source: picture.source
    readonly property bool ready: picture.status === Image.Ready

    visible: root.diameter > 0
    x: root.centerX - root.diameter / 2
    y: root.centerY - root.diameter / 2
    width: root.diameter
    height: root.diameter
    radius: root.diameter / 2
    color: "transparent"

    Image {
        id: picture

        x: -root.x
        y: -root.y - Theme.barHeight
        width: root.screenWidth
        height: root.screenHeight + Theme.barHeight
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: Math.max(1, root.screenWidth)
        asynchronous: true
    }
}
