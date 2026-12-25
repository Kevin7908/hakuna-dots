// The paw of the power menu: five buttons, Timón and the texts, laid out on
// the 1600×1000 of the design. It also takes the keyboard and the pointer.
pragma ComponentBehavior: Bound

import QtQuick

import qs.services
import qs.theme

Item {
    id: root

    required property PowerFlow flow

    width: 1600
    height: 1000
    focus: true

    Keys.onPressed: event => root.flow.pressKey(event)
    Keys.onReleased: event => {
        if (!event.isAutoRepeat && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter))
            root.flow.release()
    }

    HoverHandler {
        enabled: root.flow.phase === "open"
        onPointChanged: root.flow.pointer = point.position
    }

    // A click outside the buttons steps back, like Esc.
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.flow.back()
        onEntered: {
            if (root.flow.phase === "open" && !root.flow.byKeyboard)
                root.flow.select(-1, false)
        }
    }

    Item {
        anchors.fill: parent
        opacity: root.flow.phase === "running" ? 0 : 1
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.durFast
            }
        }

        Repeater {
            model: Power.actions

            PawButton {
                id: button

                required property var modelData
                required property int index

                action: modelData
                pad: index === 4
                turn: root.flow.spots[index].turn
                x: root.flow.spots[index].x - width / 2
                y: root.flow.spots[index].y - height / 2
                current: root.flow.current === index
                ringed: current && root.flow.byKeyboard
                asking: current && root.flow.phase === "confirm"
                heldBack: current && root.flow.phase === "guarded"
                opacity: current || (root.flow.phase !== "confirm" && root.flow.phase !== "guarded") ? 1 : Theme.opacityDisabled
                onHovered: {
                    if (root.flow.phase === "open" && root.flow.current !== index)
                        root.flow.select(index, false)
                }
                onPressed: {
                    root.flow.byKeyboard = false
                    root.flow.choose(index)
                }
                onReleased: root.flow.release()
            }
        }

        Loader {
            active: Power.updating

            sourceComponent: TimonGuard {
                seat: root.flow.guardSpot === 3 ? Qt.point(1046, 612) : Qt.point(888, 890)
                drowsiness: root.flow.phase === "guarded" ? (root.flow.holding ? 0.42 : 1) : root.flow.guards(root.flow.current) ? 0 : 0.35
                annoyance: root.flow.holding ? 1 : 0
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 920
            visible: root.flow.phase === "guarded"
            text: "Timón no se quita: hay una actualización en curso."
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.titleSize
            font.weight: Theme.titleWeight
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 944
            text: root.flow.hint
            color: Theme.textSubtle
            font.family: Theme.fontFamily
            font.pixelSize: Theme.bodySize
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 972
            width: 240
            height: 4
            radius: 2
            visible: root.flow.phase === "guarded"
            color: Theme.rim

            Rectangle {
                width: parent.width * root.flow.held
                height: parent.height
                radius: 2
                color: Theme.warning
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 700
        opacity: root.flow.phase === "running" ? 1 : 0
        text: root.flow.action?.running ?? ""
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.displaySize
        font.weight: Theme.displayWeight

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.durFast
            }
        }
    }
}
