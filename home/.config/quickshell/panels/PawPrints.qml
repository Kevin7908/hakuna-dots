// Position indicator of the wallpaper selector: one paw per wallpaper (up to
// 8) in a zigzag, the selected one bigger and ginger.
pragma ComponentBehavior: Bound

import QtQuick

import qs.theme

Row {
    id: root

    required property int count
    required property int current

    spacing: 10

    Repeater {
        model: Math.min(8, root.count)

        Text {
            required property int index
            readonly property bool current: index === root.current % 8

            y: index % 2 === 0 ? -3 : 3
            text: String.fromCodePoint(0xF03E9) // paw
            color: current ? Theme.accent : Theme.textDisabled
            font.family: Theme.fontFamily
            font.pixelSize: current ? 14 : 11
        }
    }
}
