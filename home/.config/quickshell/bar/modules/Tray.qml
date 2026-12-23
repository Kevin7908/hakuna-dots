// System tray: icons that applications put there (Steam, Discord, ...).
// Hidden while empty. Click activates, right click opens the app's menu.
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

import "../../theme"

Row {
    id: root

    visible: SystemTray.items.values.length > 0 // qmllint disable missing-property
    spacing: 8
    height: Theme.capsuleHeight

    Repeater {
        model: SystemTray.items

        IconImage {
            id: trayIcon

            required property SystemTrayItem modelData

            anchors.verticalCenter: parent.verticalCenter
            implicitSize: 16
            source: trayIcon.modelData.icon

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor
                onClicked: event => {
                    const item = trayIcon.modelData
                    if (event.button === Qt.MiddleButton)
                        item.secondaryActivate()
                    else if (event.button === Qt.RightButton || item.onlyMenu)
                        item.display(QsWindow.window, trayIcon.mapToItem(null, 0, 0).x, Theme.barHeight)
                    else
                        item.activate()
                }
            }
        }
    }
}
