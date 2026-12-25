// Timón sitting on a button of the power menu while packages are updating.
// Only his eyelids and ears move, one picture at a time from a strip.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.theme

Item {
    id: root

    // Where his paws rest.
    required property point seat
    // 0 eyes open … 1 closed; 0 ears up … 1 flat, annoyed.
    property real drowsiness: 0.35
    property real annoyance: 0

    // The strips have nine pictures each, one above the other.
    component Strip: Item {
        id: strip

        required property string file
        property int frame: 0

        clip: true

        Part {
            y: -strip.frame * strip.height
            width: strip.width
            height: strip.height * 9
            file: strip.file
        }
    }

    component Part: Image {
        required property string file

        source: Quickshell.shellDir + "/assets/power/" + file + ".png"
        smooth: true
        mipmap: true
    }

    x: root.seat.x - 80
    y: root.seat.y - 186

    // Moving to another button: fade out, jump, fade in.
    Behavior on seat {
        SequentialAnimation {
            NumberAnimation {
                target: cat
                property: "opacity"
                to: 0
                duration: Theme.durFast
            }

            PropertyAction {}

            NumberAnimation {
                target: cat
                property: "opacity"
                to: 1
                duration: Theme.durFast
            }
        }
    }

    Behavior on drowsiness {
        NumberAnimation {
            duration: Theme.durMedium
        }
    }

    Behavior on annoyance {
        NumberAnimation {
            duration: Theme.durMedium
        }
    }

    Item {
        id: cat

        scale: 0.485
        transformOrigin: Item.TopLeft

        Part {
            x: 213.3
            y: 178.9
            width: 210
            height: 210
            file: "timon-tail"
        }

        Part {
            x: 74
            y: 151.4
            width: 182.5
            height: 237.5
            file: "timon-body"
        }

        Part {
            x: 79.1
            y: 48.2
            width: 175.5
            height: 144.5
            file: "timon-face"
        }

        Strip {
            x: 79.1
            y: 44.7
            width: 175.5
            height: 71
            file: "timon-ears"
            frame: Math.round(1 + root.annoyance * 6)
        }

        Strip {
            x: 136.2
            y: 110.1
            width: 67.5
            height: 29
            file: "timon-lids"
            frame: Math.round(root.drowsiness * 8)
        }
    }
}
