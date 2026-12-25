// Key hints at the bottom of the wallpaper selector. ← → and R also work
// as buttons.
pragma ComponentBehavior: Bound

import QtQuick

import qs.theme

Rectangle {
    id: root

    signal moveRequested(int steps)
    signal spinRequested

    width: hints.implicitWidth + 2 * Theme.space12
    height: Theme.sizeCapsule
    radius: height / 2
    color: Theme.ground
    border.color: Theme.rim

    Row {
        id: hints

        anchors.centerIn: parent
        spacing: Theme.space12

        Hint {
            keys: ["←", "→"]
            action: "Moverse"
            clickable: true
            onKeyClicked: index => root.moveRequested(index === 0 ? -1 : 1)
        }

        Hint {
            keys: ["Enter"]
            action: "Aplicar"
        }

        Hint {
            keys: ["R"]
            action: "Ruleta"
            clickable: true
            onKeyClicked: root.spinRequested()
        }

        Hint {
            keys: ["Esc"]
            action: "Cerrar"
        }
    }

    component Hint: Row {
        id: hint

        property var keys: []
        property string action
        property bool clickable: false

        signal keyClicked(int index)

        anchors.verticalCenter: parent?.verticalCenter
        spacing: Theme.space6

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.space4

            Repeater {
                model: hint.keys

                Rectangle {
                    id: key

                    required property string modelData
                    required property int index

                    width: Math.max(20, keyText.implicitWidth + 2 * 5)
                    height: 20
                    radius: Theme.radiusXs
                    color: keyMouse.containsMouse ? Theme.groundHover : Theme.surfaceRaised
                    border.color: Theme.rimStrong

                    Text {
                        id: keyText

                        anchors.centerIn: parent
                        text: key.modelData
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.captionSize
                        font.weight: Theme.captionWeight
                    }

                    MouseArea {
                        id: keyMouse

                        anchors.fill: parent
                        enabled: hint.clickable
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: hint.keyClicked(key.index)
                    }
                }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: hint.action
            color: Theme.textMuted
            font.family: Theme.fontFamily
            font.pixelSize: Theme.labelSize
            font.weight: Theme.labelWeight
        }
    }
}
