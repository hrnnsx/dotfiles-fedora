import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Wayland
import qs.config
import qs.services

PanelWindow {
    id: root

    readonly property int cols: 56
    readonly property var wifiDevice: [...Networking.devices.values]
        .find(device => device.type === DeviceType.Wifi) ?? null
    readonly property var wifiNetworks: wifiDevice
        ? [...wifiDevice.networks.values]
        : []
    readonly property var activeNetwork: wifiNetworks.find(network => network.connected) ?? null
    readonly property var bluetoothAdapter: Bluetooth.defaultAdapter
    readonly property var bluetoothDevices: bluetoothAdapter
        ? [...bluetoothAdapter.devices.values]
        : []

    property string tab: "wifi"
    property var selectedNetwork: null

    function toggle(screenName) {
        if (visible) {
            visible = false
            return
        }

        screen = [...Quickshell.screens]
            .find(s => s.name === screenName) ?? Quickshell.screens[0]

        tab = "wifi"
        selectedNetwork = null
        passwordInput.text = ""
        visible = true
        box.forceActiveFocus()
    }

    function connectNetwork(network) {
        if (network.connected) {
            network.disconnect()
            return
        }

        if (network.known) {
            network.connect()
            return
        }

        if (network.security === WifiSecurityType.Open
            || network.security === WifiSecurityType.Owe) {
            network.connect()
            return
        }

        if (network.security === WifiSecurityType.Sae
            || network.security === WifiSecurityType.Wpa2Psk
            || network.security === WifiSecurityType.WpaPsk) {
            selectedNetwork = network
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
            return
        }

        statusText.text = "unsupported security type"
    }

    function submitPassword() {
        if (!selectedNetwork || passwordInput.text.length === 0)
            return

        selectedNetwork.connectWithPsk(passwordInput.text)
        selectedNetwork = null
        passwordInput.text = ""
        box.forceActiveFocus()
    }

    function handleBluetoothDevice(device) {
        if (device.connected) {
            device.disconnect()
        } else if (device.paired || device.bonded) {
            device.connect()
        } else {
            device.pair()
        }
    }

    visible: false

    anchors {
        top: true
        right: true
    }

    margins {
        top: 4
        right: 9
    }

    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "asciibar-connectivity"
    WlrLayershell.keyboardFocus: visible
        ? WlrKeyboardFocus.Exclusive
        : WlrKeyboardFocus.None

    implicitWidth: box.width
    implicitHeight: box.height

    Connections {
        target: Popups

        function onConnectivityRequested(screenName) {
            root.toggle(screenName)
        }
    }

    HyprlandFocusGrab {
        active: root.visible
        windows: [root]
        onCleared: root.visible = false
    }

    Box {
        id: box

        cols: root.cols
        rows: 24
        title: "connectivity"
        focus: true

        Keys.onEscapePressed: {
            if (root.selectedNetwork) {
                root.selectedNetwork = null
                passwordInput.text = ""
            } else {
                root.visible = false
            }
        }

        // Tabs
        Row {
            x: 2 * Ascii.cw
            y: Ascii.ch
            spacing: 4 * Ascii.cw

            FooterButton {
                text: root.tab === "wifi" ? "[ wifi ]" : "  wifi  "
                color: root.tab === "wifi" ? Ascii.acc : Ascii.dim
                onClicked: {
                    root.tab = "wifi"
                    root.selectedNetwork = null
                }
            }

            FooterButton {
                text: root.tab === "bluetooth" ? "[ bluetooth ]" : "  bluetooth  "
                color: root.tab === "bluetooth" ? Ascii.acc : Ascii.dim
                onClicked: {
                    root.tab = "bluetooth"
                    root.selectedNetwork = null
                }
            }
        }

        AsciiText {
            x: 2 * Ascii.cw
            y: 3 * Ascii.ch
            text: "├" + "─".repeat(root.cols - 2) + "┤"
            color: Ascii.frame
        }

        // Wi-Fi tab
        Item {
            x: Ascii.cw
            y: 4 * Ascii.ch
            width: (root.cols - 2) * Ascii.cw
            height: 17 * Ascii.ch
            visible: root.tab === "wifi"

            AsciiText {
                x: Ascii.cw
                text: "wifi"
                color: Ascii.dim
            }

            FooterButton {
                x: parent.width - 13 * Ascii.cw
                text: Networking.wifiEnabled ? "[ turn off ]" : "[ turn on ]"
                color: Networking.wifiEnabled ? Ascii.acc : Ascii.dim
                onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
            }

            AsciiText {
                x: Ascii.cw
                y: Ascii.ch
                width: parent.width - 2 * Ascii.cw
                text: {
                    if (!Networking.wifiEnabled)
                        return "status: disabled"
                    if (!root.wifiDevice)
                        return "status: no wireless device"
                    if (root.activeNetwork)
                        return "connected: " + root.activeNetwork.name
                    return "status: disconnected"
                }
                color: root.activeNetwork ? Ascii.acc : Ascii.dim
                elide: Text.ElideRight
            }

            AsciiText {
                x: Ascii.cw
                y: 3 * Ascii.ch
                text: "available networks"
                color: Ascii.dim
            }

            FooterButton {
                x: parent.width - 13 * Ascii.cw
                y: 3 * Ascii.ch
                text: root.wifiDevice?.scannerEnabled ? "scanning..." : "[ refresh ]"
                color: Ascii.acc
                onClicked: {
                    if (root.wifiDevice)
                        root.wifiDevice.scannerEnabled = true
                }
            }

            ListView {
                id: wifiList

                x: Ascii.cw
                y: 4 * Ascii.ch
                width: parent.width - 2 * Ascii.cw
                height: 9 * Ascii.ch
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.wifiNetworks

                delegate: Item {
                    id: wifiRow

                    required property var modelData
                    required property int index

                    width: wifiList.width
                    height: Ascii.ch

                    Rectangle {
                        anchors.fill: parent
                        visible: mouse.containsMouse
                        color: Ascii.line
                    }

                    AsciiText {
                        x: Ascii.cw
                        width: parent.width - 24 * Ascii.cw
                        text: (wifiRow.modelData.connected ? "* " : "  ")
                            + wifiRow.modelData.name
                        color: wifiRow.modelData.connected ? Ascii.acc : Ascii.fg
                        elide: Text.ElideRight
                    }

                    AsciiText {
                        x: parent.width - 22 * Ascii.cw
                        width: 7 * Ascii.cw
                        text: Math.round(wifiRow.modelData.signalStrength) + "%"
                        color: Ascii.dim
                    }

                    AsciiText {
                        x: parent.width - 14 * Ascii.cw
                        width: 12 * Ascii.cw
                        text: wifiRow.modelData.connected
                            ? "[ disconnect ]"
                            : wifiRow.modelData.known
                                ? "[ connect ]"
                                : "[ select ]"
                        color: mouse.containsMouse ? Ascii.acc : Ascii.dim
                    }

                    MouseArea {
                        id: mouse

                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.connectNetwork(wifiRow.modelData)
                    }
                }
            }

            AsciiText {
                x: Ascii.cw
                y: 4 * Ascii.ch
                visible: root.wifiNetworks.length === 0
                text: Networking.wifiEnabled
                    ? "no networks found"
                    : "enable wifi to scan"
                color: Ascii.dim
            }

            AsciiText {
                x: Ascii.cw
                y: 14 * Ascii.ch
                visible: root.selectedNetwork !== null
                text: "password for " + (root.selectedNetwork?.name ?? "")
                color: Ascii.acc
                elide: Text.ElideRight
                width: parent.width - 2 * Ascii.cw
            }

            Rectangle {
                x: Ascii.cw
                y: 15 * Ascii.ch
                width: parent.width - 16 * Ascii.cw
                height: Ascii.ch
                visible: root.selectedNetwork !== null
                color: Ascii.line
            }

            TextInput {
                id: passwordInput

                x: 2 * Ascii.cw
                y: 15 * Ascii.ch
                width: parent.width - 18 * Ascii.cw
                height: Ascii.ch
                visible: root.selectedNetwork !== null
                color: Ascii.fg
                selectionColor: Ascii.acc
                selectedTextColor: Ascii.bg
                font.family: Ascii.family
                font.pixelSize: Ascii.pixelSize
                echoMode: TextInput.Password
                clip: true
                verticalAlignment: TextInput.AlignVCenter

                Keys.onReturnPressed: root.submitPassword()
                Keys.onEnterPressed: root.submitPassword()
            }

            FooterButton {
                x: parent.width - 13 * Ascii.cw
                y: 15 * Ascii.ch
                visible: root.selectedNetwork !== null
                text: "[ connect ]"
                color: Ascii.acc
                onClicked: root.submitPassword()
            }
        }

        // Bluetooth tab
        Item {
            x: Ascii.cw
            y: 4 * Ascii.ch
            width: (root.cols - 2) * Ascii.cw
            height: 17 * Ascii.ch
            visible: root.tab === "bluetooth"

            AsciiText {
                x: Ascii.cw
                text: "bluetooth"
                color: Ascii.dim
            }

            FooterButton {
                x: parent.width - 13 * Ascii.cw
                text: root.bluetoothAdapter?.enabled ? "[ turn off ]" : "[ turn on ]"
                color: root.bluetoothAdapter?.enabled ? Ascii.acc : Ascii.dim
                onClicked: {
                    if (root.bluetoothAdapter)
                        root.bluetoothAdapter.enabled = !root.bluetoothAdapter.enabled
                }
            }

            AsciiText {
                x: Ascii.cw
                y: Ascii.ch
                text: root.bluetoothAdapter?.enabled
                    ? "adapter: " + root.bluetoothAdapter.name
                    : "status: disabled"
                color: root.bluetoothAdapter?.enabled ? Ascii.acc : Ascii.dim
                width: parent.width - 2 * Ascii.cw
                elide: Text.ElideRight
            }

            FooterButton {
                x: Ascii.cw
                y: 3 * Ascii.ch
                text: root.bluetoothAdapter?.discovering
                    ? "[ stop scan ]"
                    : "[ scan devices ]"
                color: Ascii.acc
                onClicked: {
                    if (root.bluetoothAdapter)
                        root.bluetoothAdapter.discovering = !root.bluetoothAdapter.discovering
                }
            }

            ListView {
                id: bluetoothList

                x: Ascii.cw
                y: 5 * Ascii.ch
                width: parent.width - 2 * Ascii.cw
                height: 11 * Ascii.ch
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.bluetoothDevices

                delegate: Item {
                    id: bluetoothRow

                    required property var modelData

                    width: bluetoothList.width
                    height: 2 * Ascii.ch

                    Rectangle {
                        anchors.fill: parent
                        visible: mouse.containsMouse
                        color: Ascii.line
                    }

                    AsciiText {
                        x: Ascii.cw
                        y: 0
                        width: parent.width - 20 * Ascii.cw
                        text: bluetoothRow.modelData.name || bluetoothRow.modelData.deviceName
                        color: bluetoothRow.modelData.connected ? Ascii.acc : Ascii.fg
                        elide: Text.ElideRight
                    }

                    AsciiText {
                        x: Ascii.cw
                        y: Ascii.ch
                        width: parent.width - 20 * Ascii.cw
                        text: {
                            const device = bluetoothRow.modelData
                            if (device.connected)
                                return "connected"
                            if (device.pairing)
                                return "pairing..."
                            if (device.paired || device.bonded)
                                return "paired"
                            return device.address
                        }
                        color: Ascii.dim
                        elide: Text.ElideRight
                    }

                    AsciiText {
                        x: parent.width - 19 * Ascii.cw
                        y: 0
                        text: bluetoothRow.modelData.connected
                            ? "[ disconnect ]"
                            : bluetoothRow.modelData.paired || bluetoothRow.modelData.bonded
                                ? "[ connect ]"
                                : "[ pair ]"
                        color: mouse.containsMouse ? Ascii.acc : Ascii.dim
                    }

                    AsciiText {
                        x: parent.width - 19 * Ascii.cw
                        y: Ascii.ch
                        text: bluetoothRow.modelData.batteryAvailable
                            ? "battery " + Math.round(bluetoothRow.modelData.battery) + "%"
                            : bluetoothRow.modelData.paired ? "[ forget ]" : ""
                        color: Ascii.dim
                    }

                    MouseArea {
                        id: mouse

                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton

                        onClicked: mouse => {
                            const device = bluetoothRow.modelData

                            if (mouse.button === Qt.RightButton) {
                                if (device.paired || device.bonded)
                                    device.forget()
                                return
                            }

                            root.handleBluetoothDevice(device)
                        }
                    }
                }
            }

            AsciiText {
                x: Ascii.cw
                y: 5 * Ascii.ch
                visible: root.bluetoothDevices.length === 0
                text: root.bluetoothAdapter?.enabled
                    ? "no devices found; start scanning"
                    : "enable bluetooth to continue"
                color: Ascii.dim
            }

            AsciiText {
                x: Ascii.cw
                y: 16 * Ascii.ch
                text: "left click: connect / pair    right click: forget"
                color: Ascii.dim
            }
        }

        AsciiText {
            x: 2 * Ascii.cw
            y: 22 * Ascii.ch
            text: "esc: close"
            color: Ascii.dim
        }

        AsciiText {
            x: root.cols - 8
            y: 22 * Ascii.ch
            text: "close"
            color: Ascii.dim

            MouseArea {
                anchors.fill: parent
                onClicked: root.visible = false
            }
        }
    }

    component FooterButton: AsciiText {
        id: button

        signal clicked()

        color: hover.containsMouse ? Ascii.acc : Ascii.dim

        MouseArea {
            id: hover

            anchors.fill: parent
            hoverEnabled: true
            onClicked: button.clicked()
        }
    }

    AsciiText {
        id: statusText
        visible: false
    }
}
