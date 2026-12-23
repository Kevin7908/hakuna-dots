// The top bar of one screen: workspaces, island and modules grouped in the
// middle, each in its own capsule.
import QtQuick
import Quickshell

import qs.bar.modules
import qs.components
import qs.theme

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    id: root

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    exclusiveZone: Theme.barHeight
    color: "transparent"

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        spacing: Theme.capsuleSpacing

        Capsule {
            padding: 10
            Workspaces {
                screen: root.screen
            }
        }

        Island {}

        Capsule {
            TrayModule {}
            PowerProfileModule {}
            NetworkModule {}
            BluetoothModule {}
            VolumeModule {}
            BatteryModule {}
        }
    }
}
