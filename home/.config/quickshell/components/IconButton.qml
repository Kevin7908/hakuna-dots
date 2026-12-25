// Round button that shows one icon glyph (Material Design Icons code point).
import QtQuick

import qs.theme

Rectangle {
    id: root

    property int glyph: 0
    property color glyphColor: Theme.textSubtle
    property int glyphSize: Theme.sizeIcon

    signal clicked

    implicitWidth: Theme.sizeCapsule
    implicitHeight: Theme.sizeCapsule
    radius: height / 2
    color: mouse.containsMouse ? Theme.groundHover : "transparent"

    Text {
        anchors.centerIn: parent
        text: String.fromCodePoint(root.glyph)
        color: root.glyphColor
        font.family: Theme.fontFamily
        font.pixelSize: root.glyphSize
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
