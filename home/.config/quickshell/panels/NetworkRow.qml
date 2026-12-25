// One network in the Wi-Fi panel. Expanded, it holds the password field and
// the Cancel / Connect buttons.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Networking

import qs.components
import qs.services
import qs.theme

Rectangle {
    id: root

    required property WifiNetwork modelData
    property bool expanded: false
    property bool failed: false
    // Shown again after a failed try, so the typo is easy to spot.
    property string typedPassword: ""
    property bool reveal: root.failed

    signal chosen
    signal submitted(string password)
    signal cancelled

    implicitHeight: root.expanded ? content.implicitHeight : Theme.sizeRow
    radius: root.expanded ? Theme.radiusMd : Theme.radiusSm
    color: {
        if (root.expanded)
            return root.failed ? Theme.criticalSoft : Theme.surfaceRaised
        return mouse.containsMouse ? Theme.groundHover : "transparent"
    }

    onExpandedChanged: {
        if (root.expanded) {
            input.text = root.typedPassword
            input.forceActiveFocus()
        }
    }
    onTypedPasswordChanged: {
        if (root.typedPassword !== "")
            input.text = root.typedPassword
    }

    Column {
        id: content

        width: parent.width

        Item {
            width: parent.width
            height: Theme.sizeRow

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.space12
                anchors.rightMargin: Theme.space12
                spacing: Theme.space12

                SignalBars {
                    level: NetworkState.barsOf(root.modelData)
                }

                Text {
                    Layout.fillWidth: true
                    text: root.modelData.name
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.bodySize
                    font.weight: root.expanded ? Theme.bodyStrongWeight : Theme.bodyWeight
                }

                Text {
                    visible: NetworkState.isSecured(root.modelData)
                    text: String.fromCodePoint(0xF033E) // lock
                    color: Theme.textSubtle
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.sizeIconSm
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                enabled: !root.expanded
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.chosen()
            }
        }

        Column {
            visible: root.expanded
            width: parent.width
            leftPadding: Theme.space12
            rightPadding: Theme.space12
            bottomPadding: Theme.space12
            spacing: Theme.space8

            Rectangle {
                width: parent.width - parent.leftPadding - parent.rightPadding
                height: Theme.sizeField
                radius: Theme.radiusSm
                color: Theme.ground
                border.width: Theme.sizeBorder
                border.color: root.failed ? Theme.critical : Theme.accent

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.space12
                    anchors.rightMargin: Theme.space4
                    spacing: Theme.space4

                    TextInput {
                        id: input

                        Layout.fillWidth: true
                        clip: true
                        echoMode: root.reveal ? TextInput.Normal : TextInput.Password
                        color: Theme.text
                        selectionColor: Theme.accentSoft
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.bodySize
                        onAccepted: root.submitted(input.text)
                        Keys.onEscapePressed: root.cancelled()
                    }

                    IconButton {
                        implicitWidth: 28
                        implicitHeight: 28
                        glyph: root.reveal ? 0xF0209 : 0xF0208 // eye-off / eye
                        glyphSize: Theme.sizeIconSm
                        onClicked: root.reveal = !root.reveal
                    }
                }
            }

            Row {
                visible: root.failed
                spacing: Theme.space6

                Text {
                    text: String.fromCodePoint(0xF0028) // alert-circle
                    color: Theme.critical
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.sizeIconSm
                }

                Text {
                    text: "Contraseña incorrecta. Intenta de nuevo."
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.labelSize
                    font.weight: Theme.labelWeight
                }
            }

            Row {
                anchors.right: parent.right
                anchors.rightMargin: parent.rightPadding
                spacing: Theme.space8

                Pill {
                    text: "Cancelar"
                    onClicked: root.cancelled()
                }

                Pill {
                    text: "Conectar"
                    primary: true
                    onClicked: root.submitted(input.text)
                }
            }
        }
    }
}
