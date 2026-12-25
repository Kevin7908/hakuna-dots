// Wi-Fi panel shown in a box under the island (bar/PanelDrop.qml): on/off switch, the current
// network, and the nearby ones. Secured networks ask for the password in
// place, inside their own row.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Networking

import qs.components
import qs.services
import qs.theme

Item {
    id: root

    // Network whose row shows the password field, and whether its last try
    // failed (the field then shows what was typed, in red).
    property WifiNetwork asking: null
    property bool askFailed: false
    property string lastPassword: ""
    // Network we sent a password to, until it connects or fails.
    property WifiNetwork pending: null

    readonly property WifiNetwork connecting: NetworkState.networks.find(network => network.state === ConnectionState.Connecting) ?? null
    readonly property WifiNetwork current: root.connecting ?? NetworkState.active
    readonly property var others: NetworkState.networks.filter(network => network !== root.current)
    readonly property bool searching: root.others.length === 0 && searchTimer.running

    function choose(network: WifiNetwork): void {
        if (network.known || !NetworkState.isSecured(network)) {
            root.asking = null
            network.connect()
            return
        }
        root.askFailed = false
        root.lastPassword = ""
        root.asking = network
    }

    function submit(network: WifiNetwork, password: string): void {
        if (password === "")
            return
        root.lastPassword = password
        root.pending = network
        root.asking = null
        network.connectWithPsk(password)
    }

    function searchAgain(): void {
        NetworkState.rescan()
        searchTimer.restart()
    }

    implicitWidth: Theme.sizeIslandOpenW
    implicitHeight: 420

    // Scan only while the panel exists (it is created when the island opens).
    Component.onCompleted: NetworkState.scanning = true
    Component.onDestruction: NetworkState.scanning = false

    // How long an empty list counts as "still searching".
    Timer {
        id: searchTimer

        interval: 8000
        running: true
    }

    Connections {
        target: root.pending

        function onConnectionFailed(reason: int): void {
            const network = root.pending
            root.pending = null
            // Drop the profile a wrong password leaves behind, so the next try
            // asks again instead of reusing it.
            network.forget()
            root.askFailed = true
            root.asking = network
        }

        function onConnectedChanged(): void {
            if (root.pending?.connected)
                root.pending = null
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.space16
        spacing: Theme.space16

        // ── Header ──────────────────────────────────────────────────────────
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.sizeCapsule
            spacing: Theme.space8

            Text {
                Layout.fillWidth: true
                text: "Wi-Fi"
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.titleSize
                font.weight: Theme.titleWeight
            }

            IconButton {
                visible: NetworkState.wifiEnabled
                glyph: 0xF0450 // refresh
                glyphColor: root.searching ? Theme.accent : Theme.textSubtle
                onClicked: root.searchAgain()
            }

            Toggle {
                checked: NetworkState.wifiEnabled
                onToggled: NetworkState.setWifiEnabled(!NetworkState.wifiEnabled)
            }
        }

        // ── Current network ─────────────────────────────────────────────────
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: card.implicitHeight + 2 * Theme.space12
            visible: NetworkState.wifiEnabled && root.current !== null
            radius: Theme.radiusMd
            color: Theme.accentSoft

            RowLayout {
                id: card

                readonly property bool busy: root.current === root.connecting

                anchors.fill: parent
                anchors.margins: Theme.space12
                spacing: Theme.space12

                SignalBars {
                    level: root.current ? NetworkState.barsOf(root.current) : 0
                    color: card.busy ? Theme.textSubtle : Theme.accent
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.space2

                    Text {
                        Layout.fillWidth: true
                        text: root.current?.name ?? ""
                        elide: Text.ElideRight
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.bodyStrongSize
                        font.weight: Theme.bodyStrongWeight
                    }

                    Row {
                        spacing: Theme.space4

                        Text {
                            visible: !card.busy
                            text: String.fromCodePoint(0xF012C) // check
                            color: Theme.green
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.sizeIconSm
                        }

                        Text {
                            text: card.busy ? "Conectando…" : "Conectado"
                            color: Theme.textSubtle
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.labelSize
                            font.weight: Theme.labelWeight
                        }
                    }

                    ProgressLine {
                        Layout.fillWidth: true
                        Layout.topMargin: Theme.space4
                        visible: card.busy
                    }
                }

                Pill {
                    text: card.busy ? "Cancelar" : "Desconectar"
                    onClicked: root.current.disconnect()
                }
            }
        }

        // ── Nearby networks ─────────────────────────────────────────────────
        RowLayout {
            Layout.fillWidth: true
            visible: NetworkState.wifiEnabled && (root.others.length > 0 || root.searching)

            Caption {
                Layout.fillWidth: true
                text: root.searching ? "Buscando redes…" : "Redes disponibles"
            }

            Caption {
                visible: !root.searching
                text: `${root.others.length} ${root.others.length === 1 ? "red" : "redes"}`
            }
        }

        // Placeholder rows while the first scan comes in.
        Column {
            Layout.fillWidth: true
            visible: NetworkState.wifiEnabled && root.searching
            spacing: Theme.space2

            ProgressLine {
                width: parent.width
            }

            Repeater {
                model: [140, 96, 120, 84]

                Item {
                    required property int modelData

                    width: parent.width
                    height: Theme.sizeRow

                    Rectangle {
                        x: Theme.space12
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18
                        height: 13
                        radius: 2
                        color: Theme.groundHover
                    }

                    Rectangle {
                        x: Theme.space12 + 18 + Theme.space12
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.modelData
                        height: 10
                        radius: 5
                        color: Theme.groundHover
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: NetworkState.wifiEnabled && root.others.length > 0

            ListView {
                id: list

                anchors.fill: parent
                clip: true
                spacing: Theme.space2
                boundsBehavior: Flickable.StopAtBounds
                model: root.others

                delegate: NetworkRow {
                    width: list.width
                    expanded: modelData === root.asking
                    failed: expanded && root.askFailed
                    typedPassword: failed ? root.lastPassword : ""
                    onChosen: root.choose(modelData)
                    onSubmitted: password => root.submit(modelData, password)
                    onCancelled: root.asking = null
                }
            }

            // Thin scroll indicator just outside the list, only when it overflows.
            Rectangle {
                x: parent.width + Theme.space6
                y: list.visibleArea.yPosition * list.height
                width: 4
                height: list.visibleArea.heightRatio * list.height
                radius: 2
                color: Theme.rimStrong
                visible: list.visibleArea.heightRatio < 1
            }
        }

        // ── Empty states ────────────────────────────────────────────────────
        EmptyState {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !NetworkState.wifiEnabled
            glyph: 0xF092E // wifi off
            glyphColor: Theme.textDisabled
            title: "Wi-Fi apagado"
            detail: "Enciéndelo para ver las redes cercanas."
            action: "Encender"
            primary: true
            onActivated: NetworkState.setWifiEnabled(true)
        }

        EmptyState {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: NetworkState.wifiEnabled && root.current === null && root.others.length === 0 && !root.searching
            glyph: 0xF0928 // wifi
            title: "No hay redes cerca"
            detail: "Acércate al router o busca de nuevo."
            action: "Buscar de nuevo"
            onActivated: root.searchAgain()
        }

        // Keeps the header at the top when nothing below fills the space.
        Item {
            Layout.fillHeight: true
            visible: root.others.length === 0 && NetworkState.wifiEnabled && !(root.current === null && root.others.length === 0 && !root.searching)
        }
    }

    component Caption: Text {
        color: Theme.textSubtle
        font.family: Theme.fontFamily
        font.pixelSize: Theme.captionSize
        font.weight: Theme.captionWeight
        font.letterSpacing: 0.2
    }
}
