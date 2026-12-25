// Zimba and Timón hugging the centre card of the wallpaper selector. The
// painted card in the picture is cut out, so the real card shows through.
// `home` false sends them away (up and faded); true brings them back.
import QtQuick
import QtQuick.Effects
import Quickshell

import qs.theme

Item {
    id: root

    property bool home: true
    // Overall opacity of the selector while it opens or closes.
    property real shown: 1

    implicitWidth: 361
    implicitHeight: 322
    opacity: root.home ? root.shown : 0
    transform: Translate {
        y: root.home ? 0 : -10

        Behavior on y {
            NumberAnimation {
                duration: root.home ? Theme.durMedium : Theme.durFast
                easing.type: Theme.easing
            }
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: root.home ? Theme.durMedium : Theme.durFast
            easing.type: Theme.easing
        }
    }

    Image {
        id: picture

        anchors.fill: parent
        source: Quickshell.shellDir + "/assets/zimba-timon.png"
        sourceSize.width: 722
        smooth: true
        // Drawn through the effect below, which adds the drop shadow (a layer
        // on the Image itself rendered nothing).
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: picture
        shadowEnabled: true
        shadowColor: Qt.rgba(0, 0, 0, 0.45)
        shadowBlur: 1
        blurMax: 18
        shadowVerticalOffset: 10
    }
}
