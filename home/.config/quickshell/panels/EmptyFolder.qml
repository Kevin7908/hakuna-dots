// Shown by the wallpaper selector when the folder has no images: the cat's
// eyes blinking in the dark.
import QtQuick

import qs.theme

Column {
    id: root

    spacing: Theme.space24

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 36

        Eye {}

        Eye {}
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: "No hay fondos en ~/Pictures/Wallpapers"
        color: Theme.textSubtle
        font.family: Theme.fontFamily
        font.pixelSize: Theme.bodySize
    }

    component Eye: Rectangle {
        width: 28
        height: 28
        radius: 14
        color: Theme.green

        Rectangle {
            anchors.centerIn: parent
            width: 8
            height: 22
            radius: 4
            color: Theme.ground
        }

        SequentialAnimation on scale {
            running: !Theme.reduceMotion
            loops: Animation.Infinite

            PauseAnimation {
                duration: 4500
            }

            NumberAnimation {
                to: 0.1
                duration: 90
            }

            NumberAnimation {
                to: 1
                duration: 90
            }
        }
    }
}
