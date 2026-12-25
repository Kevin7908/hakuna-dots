// Indeterminate progress: a ginger segment sliding along a dark track.
import QtQuick

import qs.theme

Rectangle {
    id: track

    implicitHeight: 2
    radius: 1
    color: Theme.separator
    clip: true

    Rectangle {
        width: track.width * 0.4
        height: track.height
        radius: 1
        color: Theme.accent

        NumberAnimation on x {
            from: -track.width * 0.4
            to: track.width
            duration: 1200
            loops: Animation.Infinite
            running: track.visible && !Theme.reduceMotion
        }
    }
}
