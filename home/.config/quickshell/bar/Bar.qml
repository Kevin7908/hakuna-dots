// The top bar of one screen: the island in the middle, workspaces to its left
// and the modules to its right, each in its own capsule. Panels open in
// their own window under the island (PanelDrop.qml).
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.bar.modules
import qs.components
import qs.services
import qs.theme

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    id: root

    // Set by shell.qml; panels open on one screen at a time.
    required property string screenName

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    exclusiveZone: Theme.barHeight
    color: "transparent"

    // Only the capsules take clicks; everything else passes through.
    mask: Region {
        item: workspaces

        Region {
            item: island
            intersection: Intersection.Combine
        }

        Region {
            item: modules
            intersection: Intersection.Combine
        }
    }

    Island {
        id: island

        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.barMargin
    }

    Capsule {
        id: workspaces

        anchors.right: island.left
        anchors.rightMargin: Theme.capsuleSpacing
        y: Theme.barMargin
        padding: 10

        Workspaces {
            screen: root.screen
        }
    }

    Capsule {
        id: modules

        anchors.left: island.right
        anchors.leftMargin: Theme.capsuleSpacing
        y: Theme.barMargin

        TrayModule {}

        PowerProfileModule {}

        NetworkModule {
            active: Panels.isOpen("wifi", root.screenName)
            onClicked: Panels.toggle("wifi", root.screenName)
        }

        BluetoothModule {}

        VolumeModule {}

        BatteryModule {}

        PowerModule {
            active: Panels.isOpen("power", root.screenName)
            onClicked: Panels.toggle("power", root.screenName)
        }
    }
}
