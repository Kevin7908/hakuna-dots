// Four rising bars for a signal level from 0 to 4.
pragma ComponentBehavior: Bound

import QtQuick

import qs.theme

Row {
    id: root

    property int level: 0
    // Lit bars; one bar alone is drawn as a warning unless a colour is given.
    property color color: root.level === 1 ? Theme.warning : Theme.text

    spacing: Theme.space2
    height: 13

    Repeater {
        model: [4, 7, 10, 13]

        Rectangle {
            required property int modelData
            required property int index

            y: root.height - height
            width: Theme.sizeSignalBar
            height: modelData
            radius: 1
            color: index < root.level ? root.color : Theme.textDisabled
        }
    }
}
