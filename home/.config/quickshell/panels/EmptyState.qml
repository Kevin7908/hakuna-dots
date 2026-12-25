// Centred icon, title, detail and one action, for a panel with nothing to list.
import QtQuick
import QtQuick.Layouts

import qs.components
import qs.theme

ColumnLayout {
    id: empty

    property int glyph
    property color glyphColor: Theme.textSubtle
    property string title
    property string detail
    property string action
    property bool primary: false

    signal activated

    spacing: Theme.space16

    Item {
        Layout.fillHeight: true
    }

    Rectangle {
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: 56
        implicitHeight: 56
        radius: 28
        color: Theme.surfaceRaised

        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(empty.glyph)
            color: empty.glyphColor
            font.family: Theme.fontFamily
            font.pixelSize: 24
        }
    }

    Column {
        Layout.alignment: Qt.AlignHCenter
        spacing: Theme.space4

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: empty.title
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.bodyStrongSize
            font.weight: Theme.bodyStrongWeight
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: empty.detail
            color: Theme.textSubtle
            font.family: Theme.fontFamily
            font.pixelSize: Theme.labelSize
            font.weight: Theme.labelWeight
        }
    }

    Pill {
        Layout.alignment: Qt.AlignHCenter
        text: empty.action
        primary: empty.primary
        onClicked: empty.activated()
    }

    Item {
        Layout.fillHeight: true
        Layout.preferredHeight: Theme.space32
    }
}
