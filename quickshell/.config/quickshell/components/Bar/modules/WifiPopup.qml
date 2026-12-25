import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import Quickshell.Wayland
import qs.config

Scope {
    id: wifiPopup

    property bool opened: false
    property string focusScreenName: ""
    property int collapsedWidth: 0
    property real expansion: 0
    property int selectedNetworkIndex: -1
    property var passwordNetwork: null
    property string passwordText: ""
    property string statusText: ""
    property bool statusIsError: false

    readonly property int expandedWidth: 450
    readonly property int expandedHeight: 420
    readonly property var wifiDevice: Networking.devices.values.find(
        device => device.type === DeviceType.Wifi
    ) ?? null
    readonly property var connectedNetwork: wifiDevice
        ? wifiDevice.networks.values.find(network => network.connected) ?? null
        : null

    signal closed

    Colors {
        id: colors
    }

    function scanNetworks() {
        if (!wifiDevice || !Networking.wifiEnabled || !Networking.wifiHardwareEnabled)
            return;

        wifiDevice.scannerEnabled = false;
        Qt.callLater(function () {
            if (wifiPopup.opened && wifiPopup.wifiDevice)
                wifiPopup.wifiDevice.scannerEnabled = true;
        });
    }

    function connectNetwork(network) {
        passwordNetwork = null;
        passwordText = "";
        statusText = "Connecting to " + network.name + "...";
        statusIsError = false;

        if (network.connected) {
            statusText = "Disconnecting from " + network.name + "...";
            network.disconnect();
        } else {
            network.connect();
        }
    }

    function forgetNetwork(network) {
        if (!network || !network.known || network.stateChanging)
            return;

        const networkName = network.name;
        network.forget();
        statusText = "Forgot " + networkName + ".";
        statusIsError = false;
    }

    function supportsPsk(security) {
        return security === WifiSecurityType.WpaPsk
            || security === WifiSecurityType.Wpa2Psk
            || security === WifiSecurityType.Sae;
    }

    function handleConnectionFailure(network, reason) {
        if (reason === ConnectionFailReason.NoSecrets && supportsPsk(network.security)) {
            passwordNetwork = network;
            passwordText = "";
            statusText = "";
            statusIsError = false;
            return;
        }

        statusText = reason === ConnectionFailReason.NoSecrets
            ? "This network requires credentials this menu cannot provide."
            : reason === ConnectionFailReason.WifiAuthTimeout
                ? "Wi-Fi authentication timed out."
                : reason === ConnectionFailReason.WifiNetworkLost
                    ? "The Wi-Fi network is no longer available."
                    : "Could not connect to " + network.name + ".";
        statusIsError = true;
    }

    function submitPassword() {
        if (!passwordNetwork || passwordText === "")
            return;

        const network = passwordNetwork;
        const password = passwordText;
        passwordNetwork = null;
        passwordText = "";
        statusText = "Connecting to " + network.name + "...";
        statusIsError = false;
        network.connectWithPsk(password);
    }

    onOpenedChanged: {
        selectedNetworkIndex = -1;
        if (opened) {
            if (wifiDevice && Networking.wifiEnabled && Networking.wifiHardwareEnabled)
                wifiDevice.scannerEnabled = true;
        } else {
            if (wifiDevice)
                wifiDevice.scannerEnabled = false;
            passwordNetwork = null;
            passwordText = "";
            statusText = "";
            statusIsError = false;
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: wifiMenuWindow

            required property var modelData

            readonly property bool keyboardTarget: modelData.name === wifiPopup.focusScreenName

            screen: modelData
            visible: wifiPopup.opened && keyboardTarget
            color: "transparent"
            implicitHeight: wifiPopup.expandedHeight + 34

            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.exclusionMode: ExclusionMode.Ignore
            WlrLayershell.keyboardFocus: visible
                ? WlrKeyboardFocus.Exclusive
                : WlrKeyboardFocus.None

            anchors {
                top: true
                left: true
                right: true
            }

            MouseArea {
                anchors.fill: parent

                onClicked: wifiPopup.closed()

                Rectangle {
                    id: outerFrame

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 6
                    width: wifiPopup.collapsedWidth
                        + (wifiPopup.expandedWidth + 28 - wifiPopup.collapsedWidth) * wifiPopup.expansion
                    height: 36 + (wifiPopup.expandedHeight + 28 - 36) * wifiPopup.expansion

                    color: colors.surface_container
                    radius: 18
                    border.width: 2
                    border.color: colors.outline_variant

                    Rectangle {
                        id: innerPanel

                        anchors.centerIn: parent
                        width: wifiPopup.expandedWidth * wifiPopup.expansion
                        height: wifiPopup.expandedHeight * wifiPopup.expansion

                        color: colors.surface_container
                        radius: 20
                        border.width: 2
                        border.color: colors.outline_variant
                        clip: true

                        MouseArea {
                            anchors.fill: parent

                            onClicked: mouse.accepted = true

                            FocusScope {
                                id: content

                                anchors.fill: parent
                                focus: wifiPopup.opened

                                Keys.onEscapePressed: function (event) {
                                    event.accepted = true;
                                    wifiPopup.closed();
                                }

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 16
                                    spacing: 8

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 34
                                        spacing: 8

                                        Text {
                                            Layout.fillWidth: true
                                            text: "Wi-Fi"
                                            color: colors.on_surface
                                            font.bold: true
                                            font.family: "SF Pro Text"
                                            font.pixelSize: 20
                                        }

                                        Rectangle {
                                            implicitWidth: 94
                                            implicitHeight: 30
                                            radius: 15
                                            color: Networking.wifiEnabled
                                                ? colors.primary_container
                                                : colors.surface_container_high

                                            Text {
                                                anchors.centerIn: parent
                                                text: Networking.wifiEnabled ? "Wi-Fi On" : "Wi-Fi Off"
                                                color: Networking.wifiEnabled
                                                    ? colors.on_primary_container
                                                    : colors.on_surface_variant
                                                font.family: "SF Pro Text"
                                                font.pixelSize: 12
                                            }

                                            MouseArea {
                                                anchors.fill: parent
                                                enabled: Networking.wifiHardwareEnabled
                                                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                                onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                                            }
                                        }

                                        Rectangle {
                                            implicitWidth: 58
                                            implicitHeight: 30
                                            radius: 15
                                            color: colors.surface_container_high

                                            Text {
                                                anchors.centerIn: parent
                                                text: "Scan"
                                                color: colors.on_surface_variant
                                                font.family: "SF Pro Text"
                                                font.pixelSize: 12
                                            }

                                            MouseArea {
                                                anchors.fill: parent
                                                enabled: !!wifiPopup.wifiDevice
                                                    && Networking.wifiEnabled
                                                    && Networking.wifiHardwareEnabled
                                                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                                onClicked: wifiPopup.scanNetworks()
                                            }
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 20

                                        Text {
                                            Layout.fillWidth: true
                                            text: wifiPopup.statusText !== ""
                                                ? wifiPopup.statusText
                                                : wifiPopup.connectedNetwork
                                                    ? "Connected to " + wifiPopup.connectedNetwork.name
                                                    : !wifiPopup.wifiDevice
                                                        ? "No Wi-Fi adapter found"
                                                        : !Networking.wifiHardwareEnabled
                                                            ? "Wi-Fi hardware is disabled"
                                                            : !Networking.wifiEnabled
                                                                ? "Wi-Fi is turned off"
                                                                : "Available networks"
                                            color: wifiPopup.statusIsError && wifiPopup.statusText !== ""
                                                ? colors.error
                                                : colors.on_surface_variant
                                            font.family: "SF Pro Text"
                                            font.pixelSize: 12
                                            elide: Text.ElideRight
                                        }
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 1
                                        color: colors.outline_variant
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        clip: true

                                        ListView {
                                            id: networkList

                                            anchors.fill: parent
                                            model: wifiPopup.wifiDevice
                                                ? wifiPopup.wifiDevice.networks.values
                                                : []
                                            spacing: 4
                                            clip: true
                                            boundsBehavior: Flickable.StopAtBounds
                                            currentIndex: -1
                                            focus: wifiPopup.opened && !wifiPopup.passwordNetwork

                                            delegate: Rectangle {
                                                id: networkRow

                                                required property var modelData
                                                required property int index

                                                property var network: modelData
                                                property bool actionsVisible: wifiPopup.selectedNetworkIndex === index
                                                property real actionsProgress: actionsVisible ? 1 : 0

                                                width: networkList.width
                                                height: 48
                                                radius: 12
                                                color: network.connected
                                                    ? colors.primary_container
                                                    : actionsVisible
                                                        ? colors.surface_container_high
                                                        : "transparent"

                                                Behavior on actionsProgress {
                                                    NumberAnimation {
                                                        duration: 240
                                                        easing.type: Easing.OutCubic
                                                    }
                                                }

                                                RowLayout {
                                                    anchors.fill: parent
                                                    anchors.leftMargin: 12
                                                    anchors.rightMargin: 12 + 162 * networkRow.actionsProgress
                                                    spacing: 10

                                                    ColumnLayout {
                                                        Layout.fillWidth: true
                                                        spacing: 2

                                                        Text {
                                                            Layout.fillWidth: true
                                                            text: networkRow.network.name
                                                            color: colors.on_surface
                                                            font.bold: networkRow.network.connected
                                                            font.family: "SF Pro Text"
                                                            font.pixelSize: 14
                                                            elide: Text.ElideRight
                                                        }

                                                        Text {
                                                            Layout.fillWidth: true
                                                            text: networkRow.network.state === ConnectionState.Connecting
                                                                ? "Connecting..."
                                                                : networkRow.network.connected
                                                                    ? "Connected"
                                                                    : networkRow.network.security === WifiSecurityType.Open
                                                                        ? "Open"
                                                                        : "Secured"
                                                            color: colors.on_surface_variant
                                                            font.family: "SF Pro Text"
                                                            font.pixelSize: 11
                                                            elide: Text.ElideRight
                                                        }
                                                    }

                                                    Item {
                                                        Layout.preferredWidth: 24
                                                        Layout.preferredHeight: 18

                                                        Row {
                                                            anchors.right: parent.right
                                                            anchors.bottom: parent.bottom
                                                            spacing: 2

                                                            Repeater {
                                                                model: 4

                                                                delegate: Rectangle {
                                                                    required property int index

                                                                    width: 3
                                                                    height: 5 + index * 3
                                                                    radius: 1
                                                                    color: index < Math.ceil(
                                                                        Math.max(0, Math.min(1, networkRow.network.signalStrength)) * 4
                                                                    )
                                                                        ? networkRow.network.connected
                                                                            ? colors.on_primary_container
                                                                            : colors.primary
                                                                        : colors.outline_variant
                                                                }
                                                            }
                                                        }
                                                    }

                                                }

                                                Row {
                                                    anchors.right: parent.right
                                                    anchors.rightMargin: 12
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    width: 152 * networkRow.actionsProgress
                                                    height: 30
                                                    spacing: 8
                                                    clip: true
                                                    visible: networkRow.actionsProgress > 0
                                                    opacity: networkRow.actionsProgress

                                                    Rectangle {
                                                        width: 82
                                                        height: 30
                                                        radius: 10
                                                        color: connectOptionMouseArea.enabled
                                                            ? colors.surface_container_high
                                                            : colors.surface_container
                                                        border.width: 1
                                                        border.color: colors.outline_variant

                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: networkRow.network.connected
                                                                ? "Disconnect"
                                                                : "Connect"
                                                            color: connectOptionMouseArea.enabled
                                                                ? colors.on_surface
                                                                : colors.outline
                                                            font.family: "SF Pro Text"
                                                            font.pixelSize: 11
                                                        }

                                                        MouseArea {
                                                            id: connectOptionMouseArea

                                                            anchors.fill: parent
                                                            enabled: networkRow.actionsProgress > 0.98
                                                                && !networkRow.network.stateChanging
                                                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                                            onClicked: wifiPopup.connectNetwork(networkRow.network)
                                                        }
                                                    }

                                                    Rectangle {
                                                        width: 62
                                                        height: 30
                                                        radius: 10
                                                        color: forgetOptionMouseArea.enabled
                                                            ? colors.surface_container_high
                                                            : colors.surface_container
                                                        border.width: 1
                                                        border.color: colors.outline_variant

                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: "Forget"
                                                            color: forgetOptionMouseArea.enabled
                                                                ? colors.on_surface
                                                                : colors.outline
                                                            font.family: "SF Pro Text"
                                                            font.pixelSize: 11
                                                        }

                                                        MouseArea {
                                                            id: forgetOptionMouseArea

                                                            anchors.fill: parent
                                                            enabled: networkRow.actionsProgress > 0.98
                                                                && networkRow.network.known
                                                                && !networkRow.network.stateChanging
                                                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                                            onClicked: {
                                                                wifiPopup.selectedNetworkIndex = -1;
                                                                networkList.currentIndex = -1;
                                                                wifiPopup.forgetNetwork(networkRow.network);
                                                            }
                                                        }
                                                    }
                                                }

                                                MouseArea {
                                                    id: networkMouseArea

                                                    anchors.left: parent.left
                                                    anchors.top: parent.top
                                                    anchors.bottom: parent.bottom
                                                    anchors.right: parent.right
                                                    anchors.rightMargin: 12 + 162 * networkRow.actionsProgress
                                                    enabled: !networkRow.network.stateChanging
                                                    hoverEnabled: true
                                                    cursorShape: Qt.PointingHandCursor
                                                    onPositionChanged: {
                                                        wifiPopup.selectedNetworkIndex = networkRow.index;
                                                        networkList.currentIndex = networkRow.index;
                                                    }
                                                    onClicked: wifiPopup.connectNetwork(networkRow.network)
                                                }

                                                Connections {
                                                    target: networkRow.network

                                                    function onConnectedChanged() {
                                                        const connectingText = "Connecting to " + networkRow.network.name + "...";
                                                        const disconnectingText = "Disconnecting from " + networkRow.network.name + "...";

                                                        if (wifiPopup.statusText === connectingText
                                                            || wifiPopup.statusText === disconnectingText) {
                                                            wifiPopup.statusText = "";
                                                            wifiPopup.statusIsError = false;
                                                        }
                                                    }

                                                    function onConnectionFailed(reason) {
                                                        wifiPopup.handleConnectionFailure(networkRow.network, reason);
                                                    }
                                                }
                                            }
                                        }

                                        Text {
                                            anchors.centerIn: parent
                                            visible: networkList.count === 0
                                            text: !wifiPopup.wifiDevice
                                                ? "No Wi-Fi adapter is available."
                                                : !Networking.wifiHardwareEnabled
                                                    ? "Wi-Fi hardware is disabled."
                                                : !Networking.wifiEnabled
                                                    ? "Turn Wi-Fi on to scan for networks."
                                                    : wifiPopup.wifiDevice.scannerEnabled
                                                        ? "Scanning for networks..."
                                                        : "No networks found."
                                            color: colors.on_surface_variant
                                            font.family: "SF Pro Text"
                                            font.pixelSize: 13
                                        }

                                        Keys.onUpPressed: function (event) {
                                            event.accepted = true;
                                            if (networkList.count > 0) {
                                                wifiPopup.selectedNetworkIndex = Math.max(
                                                    0,
                                                    wifiPopup.selectedNetworkIndex - 1
                                                );
                                                networkList.currentIndex = wifiPopup.selectedNetworkIndex;
                                            }
                                        }

                                        Keys.onDownPressed: function (event) {
                                            event.accepted = true;
                                            if (networkList.count > 0) {
                                                wifiPopup.selectedNetworkIndex = Math.min(
                                                    networkList.count - 1,
                                                    wifiPopup.selectedNetworkIndex + 1
                                                );
                                                networkList.currentIndex = wifiPopup.selectedNetworkIndex;
                                            }
                                        }

                                        Keys.onReturnPressed: function (event) {
                                            event.accepted = true;
                                            if (wifiPopup.selectedNetworkIndex >= 0
                                                && networkList.currentItem) {
                                                wifiPopup.connectNetwork(networkList.currentItem.network);
                                            }
                                        }

                                        Rectangle {
                                            id: passwordOverlay

                                            anchors.centerIn: parent
                                            width: Math.min(parent.width - 24, 380)
                                            height: 104
                                            radius: 16
                                            color: colors.surface_container
                                            border.width: 1
                                            border.color: colors.outline_variant
                                            visible: wifiPopup.passwordNetwork !== null
                                            z: 2

                                            MouseArea {
                                                anchors.fill: parent
                                                onClicked: mouse.accepted = true
                                            }

                                            ColumnLayout {
                                                anchors.fill: parent
                                                anchors.margins: 12
                                                spacing: 6

                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 16
                                                    text: "Password for " + (wifiPopup.passwordNetwork?.name ?? "")
                                                    color: colors.on_surface_variant
                                                    font.family: "SF Pro Text"
                                                    font.pixelSize: 12
                                                    elide: Text.ElideRight
                                                }

                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 42
                                                    spacing: 8

                                                    Rectangle {
                                                        Layout.fillWidth: true
                                                        Layout.fillHeight: true
                                                        radius: 12
                                                        color: colors.surface_container_high
                                                        border.width: 1
                                                        border.color: colors.outline_variant

                                                        TextInput {
                                                            id: passwordInput

                                                            anchors.fill: parent
                                                            anchors.leftMargin: 10
                                                            anchors.rightMargin: 10
                                                            verticalAlignment: TextInput.AlignVCenter
                                                            text: wifiPopup.passwordText
                                                            echoMode: TextInput.Password
                                                            color: colors.on_surface
                                                            font.family: "SF Pro Text"
                                                            clip: true
                                                            focus: wifiPopup.opened
                                                                && wifiPopup.passwordNetwork !== null

                                                            onTextEdited: wifiPopup.passwordText = text

                                                            Keys.onReturnPressed: function (event) {
                                                                event.accepted = true;
                                                                wifiPopup.submitPassword();
                                                            }
                                                        }
                                                    }

                                                    Rectangle {
                                                        implicitWidth: 62
                                                        Layout.fillHeight: true
                                                        radius: 12
                                                        color: colors.surface_container_high

                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: "Cancel"
                                                            color: colors.on_surface_variant
                                                            font.family: "SF Pro Text"
                                                            font.pixelSize: 12
                                                        }

                                                        MouseArea {
                                                            anchors.fill: parent
                                                            cursorShape: Qt.PointingHandCursor
                                                            onClicked: {
                                                                wifiPopup.passwordNetwork = null;
                                                                wifiPopup.passwordText = "";
                                                            }
                                                        }
                                                    }

                                                    Rectangle {
                                                        implicitWidth: 72
                                                        Layout.fillHeight: true
                                                        radius: 12
                                                        color: colors.primary_container

                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: "Connect"
                                                            color: colors.on_primary_container
                                                            font.family: "SF Pro Text"
                                                            font.pixelSize: 12
                                                        }

                                                        MouseArea {
                                                            anchors.fill: parent
                                                            cursorShape: Qt.PointingHandCursor
                                                            onClicked: wifiPopup.submitPassword()
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }

                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
