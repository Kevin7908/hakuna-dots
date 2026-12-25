// One action of the power menu, drawn as a toe or as the big pad of a paw.
import QtQuick
import QtQuick.Shapes

import qs.theme

Item {
    id: root

    required property var action
    property bool pad: false
    property real turn: 0
    property bool current: false
    // Chosen with the keyboard: shows the focus ring.
    property bool ringed: false
    property bool asking: false
    property bool heldBack: false

    readonly property string outline: root.pad ? "M170 4C212 4 240 34 266 68C296 106 336 128 334 164C332 196 292 208 256 202C240 199 230 190 218 190C204 190 194 202 170 202C146 202 136 190 122 190C110 190 100 199 84 202C48 208 8 196 6 164C4 128 44 106 74 68C100 34 128 4 170 4Z" : "M69 2C104 2 134 40 134 88C134 128 108 154 69 154C30 154 4 128 4 88C4 40 34 2 69 2Z"
    readonly property color ink: root.asking ? Theme.textOnAccent : Theme.text

    signal hovered
    signal pressed
    signal released

    width: root.pad ? 340 : 138
    height: root.pad ? 206 : 156
    scale: root.current ? 0.97 : 1

    Behavior on scale {
        NumberAnimation {
            duration: Theme.durFast
            easing.type: Theme.easing
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.durFast
            easing.type: Theme.easing
        }
    }

    Shape {
        anchors.fill: parent
        rotation: root.turn
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: {
                if (root.asking)
                    return Theme.accent
                if (root.heldBack)
                    return Theme.warningSoft
                return root.current ? Theme.accentSoft : Theme.surfaceRaised
            }
            strokeColor: {
                if (root.asking)
                    return Theme.accent
                if (root.heldBack)
                    return Theme.warning
                return root.current ? Theme.rimStrong : Theme.rim
            }
            strokeWidth: Theme.sizeBorder

            Behavior on fillColor {
                ColorAnimation {
                    duration: Theme.durFast
                }
            }

            PathSvg {
                path: root.outline
            }
        }
    }

    Shape {
        anchors.fill: parent
        visible: root.ringed
        rotation: root.turn
        scale: 1.06
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.focus
            strokeWidth: Theme.sizeFocus

            PathSvg {
                path: root.outline
            }
        }
    }

    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.pad ? Theme.space12 : 0
        spacing: Theme.space6

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: String.fromCodePoint(root.action.glyph)
            color: root.current && !root.asking ? Theme.accent : root.ink
            font.family: Theme.fontFamily
            font.pixelSize: 26
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.asking ? root.action.confirm : root.action.name
            color: root.ink
            font.family: Theme.fontFamily
            font.pixelSize: root.pad ? Theme.titleSize : Theme.bodyStrongSize
            font.weight: Theme.bodyStrongWeight
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.action.key
            color: root.asking ? root.ink : Theme.textSubtle
            font.family: Theme.fontFamily
            font.pixelSize: Theme.labelSize
            font.weight: Theme.labelWeight
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: root.hovered()
        onPressed: root.pressed()
        onReleased: root.released()
        onCanceled: root.released()
    }
}
