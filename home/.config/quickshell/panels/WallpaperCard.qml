// One card of the wallpaper fan. Its place comes from `offset`, how far it is
// from the selected card; `spread` (0–1) moves it from the deck under the
// clock to that place while the selector opens.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell.Widgets

import qs.theme

Item {
    id: root

    required property var image
    required property int offset
    required property real centerX
    required property real baseY
    property real spread: 0
    // Glide time between slots; the roulette shortens it as it speeds up.
    property int glideDuration: Theme.durMedium

    signal picked
    signal applied

    // Slot of the fan for this offset. Side cards step out with these
    // [x of the centre, top, angle, light]; the fourth one is already hidden.
    readonly property var sideSteps: [[225, 290, 5, 0.6], [410, 320, 10, 0.45], [595, 370, 15, 0.32], [760, 440, 20, 0.32]]
    readonly property rect slot: {
        const distance = Math.abs(root.offset)
        if (distance === 0)
            return Qt.rect(0, 220, 240, 520)
        const step = root.sideSteps[Math.min(distance, 4) - 1]
        return Qt.rect(Math.sign(root.offset) * step[0], step[1], 190, 410)
    }
    readonly property real slotAngleTarget: {
        const distance = Math.min(Math.abs(root.offset), 4)
        return distance === 0 ? 0 : Math.sign(root.offset) * root.sideSteps[distance - 1][2]
    }
    readonly property real slotLightTarget: {
        const distance = Math.min(Math.abs(root.offset), 4)
        return distance === 0 ? 1 : root.sideSteps[distance - 1][3]
    }
    readonly property real slotOpacity: Math.abs(root.offset) >= 4 ? 0 : 1

    // Animated copies of the slot, so moving through the fan glides.
    property real slotX: root.slot.x
    property real slotY: root.slot.y
    property real slotWidth: root.slot.width
    property real slotHeight: root.slot.height
    property real slotAngle: root.slotAngleTarget
    property real slotLight: root.slotLightTarget

    Behavior on slotX {
        Glide {}
    }
    Behavior on slotY {
        Glide {}
    }
    Behavior on slotWidth {
        Glide {}
    }
    Behavior on slotHeight {
        Glide {}
    }
    Behavior on slotAngle {
        Glide {}
    }
    Behavior on slotLight {
        Glide {}
    }

    // Closed, every card sits small and hidden under the clock.
    width: 60 + (root.slotWidth - 60) * root.spread
    height: 130 + (root.slotHeight - 130) * root.spread
    x: root.centerX + root.slotX * root.spread - width / 2
    y: root.baseY + root.slotY * root.spread
    rotation: root.slotAngle * root.spread
    opacity: root.slotOpacity * root.spread
    visible: opacity > 0
    z: 10 - Math.abs(root.offset)

    // Ring around the selected card.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -5
        visible: root.offset === 0
        radius: Theme.radiusXs + 5
        color: "transparent"
        border.width: Theme.sizeFocus
        border.color: Theme.accent
    }

    ClippingRectangle {
        id: picture

        anchors.fill: parent
        radius: Theme.radiusXs
        color: Theme.surfaceRaised

        layer.enabled: root.offset === 0
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.55)
            shadowBlur: 1
            blurMax: 36
            shadowVerticalOffset: 14
        }

        Image {
            anchors.fill: parent
            source: "file://" + root.image.path
            fillMode: Image.PreserveAspectCrop
            // Decode a small copy: cards never need the full image.
            sourceSize.height: 520
            asynchronous: true
        }

        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: 1 - root.slotLight
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.picked()
        onDoubleClicked: root.applied()
    }

    component Glide: NumberAnimation {
        duration: root.glideDuration
        easing.type: Theme.easing
    }
}
