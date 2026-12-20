// The island: a black capsule in the middle of the bar that rests on the time
// and grows to show the date while the pointer is over it.
//
// Opening, the capsule grows first and the date fades in once it is wide;
// closing, the date fades out first and then the capsule shrinks. The text
// never spills out of a capsule that is still moving.
import QtQuick
import Quickshell

import "../theme"

Rectangle {
    id: root

    readonly property int padding: 18
    readonly property int gap: 10

    // 12-hour clock without AM/PM, like the old Waybar one.
    readonly property string time: {
        const date = clock.date
        const hours = date.getHours() % 12 || 12
        return `${String(hours).padStart(2, "0")}:${Qt.formatTime(date, "mm")}`
    }

    readonly property real compactWidth: timeText.implicitWidth + 2 * root.padding
    readonly property real fullWidth: root.compactWidth + root.gap + dateText.implicitWidth

    // Animated by the transitions below, not bound directly.
    property real islandWidth: root.compactWidth
    property real dateOpacity: 0

    implicitWidth: root.islandWidth
    implicitHeight: Theme.capsuleHeight
    radius: height / 2
    color: Theme.ground
    border.color: Theme.rim
    border.width: 1
    clip: true

    states: State {
        name: "open"
        when: hover.hovered

        PropertyChanges {
            root.islandWidth: root.fullWidth
            root.dateOpacity: 1
        }
    }

    transitions: [
        Transition {
            to: "open"

            SequentialAnimation {
                NumberAnimation {
                    property: "islandWidth"
                    duration: Theme.durationMedium
                    easing.type: Theme.easing
                }
                NumberAnimation {
                    property: "dateOpacity"
                    duration: Theme.durationFast
                }
            }
        },
        Transition {
            from: "open"

            SequentialAnimation {
                NumberAnimation {
                    property: "dateOpacity"
                    duration: 100
                }
                NumberAnimation {
                    property: "islandWidth"
                    duration: Theme.durationMedium
                    easing.type: Theme.easing
                }
            }
        }
    ]

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    HoverHandler {
        id: hover
    }

    // The time keeps its place at the left padding, so it sits centred while
    // the island is compact and the date opens to its right.
    Text {
        id: timeText

        x: root.padding
        anchors.verticalCenter: parent.verticalCenter
        text: root.time
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.weight: Font.DemiBold
    }

    Text {
        id: dateText

        x: timeText.x + timeText.implicitWidth + root.gap
        anchors.verticalCenter: parent.verticalCenter
        opacity: root.dateOpacity
        visible: opacity > 0
        text: Qt.formatDate(clock.date, "ddd d MMM")
        color: Theme.accent
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }
}
