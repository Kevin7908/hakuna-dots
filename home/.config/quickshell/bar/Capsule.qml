// A black pill that holds bar pieces in a row.
import QtQuick

import "../theme"

Rectangle {
    id: root

    default property alias content: row.data
    property int padding: Theme.capsulePadding
    property int spacing: Theme.moduleSpacing

    implicitWidth: row.implicitWidth + 2 * root.padding
    implicitHeight: Theme.capsuleHeight
    radius: height / 2
    color: Theme.ground
    border.color: Theme.rim
    border.width: 1

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Theme.durationMedium
            easing.type: Theme.easing
        }
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: root.spacing
    }
}
