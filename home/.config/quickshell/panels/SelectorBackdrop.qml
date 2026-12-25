// Background of the wallpaper selector: the selected wallpaper blurred and
// dimmed over an opaque base, so the windows never show through.
import QtQuick
import QtQuick.Effects

import qs.theme

Item {
    id: root

    // Image shown blurred.
    property string source: ""

    signal clicked
    signal scrolled(int steps)

    // Opaque base: the windows never show through, not even for a frame.
    Rectangle {
        anchors.fill: parent
        color: Theme.ground
    }

    Image {
        id: backdrop

        anchors.fill: parent
        source: root.source
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: Math.max(1, root.width / 2)
        asynchronous: true
        // Keep showing the previous wallpaper while the next one decodes.
        retainWhileLoading: true
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: backdrop
        blurEnabled: true
        blur: 1
        blurMax: 24
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(14 / 255, 13 / 255, 12 / 255, 0.66)
    }

    // A click on the background closes.
    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
        onWheel: wheel => root.scrolled(wheel.angleDelta.y > 0 ? -1 : 1)
    }
}
