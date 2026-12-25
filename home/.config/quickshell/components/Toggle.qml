// On/off switch. It only reports clicks: the owner decides the new state.
import QtQuick

import qs.theme

Rectangle {
    id: root

    property bool checked: false

    signal toggled

    implicitWidth: Theme.sizeSwitchW
    implicitHeight: Theme.sizeSwitchH
    radius: height / 2
    color: root.checked ? Theme.accent : "transparent"
    border.width: Theme.sizeBorder
    border.color: root.checked ? Theme.accent : Theme.rimStrong

    Behavior on color {
        ColorAnimation {
            duration: Theme.durFast
        }
    }

    Rectangle {
        readonly property int inset: (root.height - height) / 2

        width: Theme.sizeKnob
        height: Theme.sizeKnob
        radius: height / 2
        y: inset
        x: root.checked ? root.width - width - inset : inset
        color: root.checked ? Theme.ground : Theme.textSubtle

        Behavior on x {
            NumberAnimation {
                duration: Theme.durFast
                easing.type: Theme.easing
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
