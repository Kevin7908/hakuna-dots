// Rounded text button: quiet (outline) or primary (ginger fill).
import QtQuick

import qs.theme

Rectangle {
    id: root

    property string text: ""
    property bool primary: false

    signal clicked

    implicitWidth: label.implicitWidth + 2 * Theme.space12
    implicitHeight: Theme.sizeCapsule
    radius: height / 2
    color: {
        if (root.primary)
            return mouse.containsMouse ? Theme.accentHover : Theme.accent
        return mouse.containsMouse ? Theme.groundHover : "transparent"
    }
    border.width: Theme.sizeBorder
    border.color: root.primary ? root.color : Theme.rimStrong

    Behavior on color {
        ColorAnimation {
            duration: Theme.durFast
        }
    }

    Text {
        id: label

        anchors.centerIn: parent
        text: root.text
        color: root.primary ? Theme.textOnAccent : Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.bodyStrongSize
        font.weight: Theme.bodyStrongWeight
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
