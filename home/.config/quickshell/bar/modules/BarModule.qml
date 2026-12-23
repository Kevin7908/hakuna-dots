// Base for a bar module: an icon, an optional label, and mouse actions.
import QtQuick

import "../../theme"

Item {
    id: root

    property string icon: ""
    property string label: ""
    property color iconColor: Theme.text

    signal clicked
    signal rightClicked
    signal scrolled(int steps)

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.capsuleHeight

    Row {
        id: row

        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: mouse.containsMouse ? Theme.accent : root.iconColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.iconSize

            Behavior on color {
                ColorAnimation {
                    duration: Theme.durationFast
                }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.label !== ""
            text: root.label
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => event.button === Qt.RightButton ? root.rightClicked() : root.clicked()
        onWheel: event => root.scrolled(event.angleDelta.y > 0 ? 1 : -1)
    }
}
