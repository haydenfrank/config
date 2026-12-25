import Quickshell
import QtQuick
import Quickshell.Networking

Text {
    id: wifiModule
    signal menuRequested

    property bool menuOpen: false

    property var wifiIcons: ["󰤯" // disconnected
        , "󰤟" // 1-25%
        , "󰤢" // 26-50%
        , "󰤥" // 51-75%
        , "󰤨"  // 76-100%
    ]

    property string ethernetIcon: "󰈀"

    property var wifiDevice: Networking.devices.values.find(device => device.type === DeviceType.Wifi)

    property var ethernetDevice: Networking.devices.values.find(device => device.type === DeviceType.Ethernet)

    property var wifiNetwork: wifiDevice ? wifiDevice.networks.values.find(network => network.connected) : null

    property real signalStrength: wifiNetwork ? wifiNetwork.signalStrength * 100 : 0

    text: {
        // Ethernet connected
        if (ethernetDevice && ethernetDevice.connected)
            return ethernetIcon;

        // Wi-Fi disconnected
        if (!wifiNetwork)
            return wifiIcons[0];

        // Wi-Fi signal strength
        if (signalStrength < 25)
            return wifiIcons[1];

        if (signalStrength < 50)
            return wifiIcons[2];

        if (signalStrength < 75)
            return wifiIcons[3];

        return wifiIcons[4];
    }

    font.family: "JetBrainsMono Nerd Font"
    font.styleName: "Propo"
    font.pixelSize: 16
    color: colors.primary

    PopupWindow {
        id: wifiInfoPopup

        visible: wifiModuleMouseArea.containsMouse && !wifiModule.menuOpen
        color: "transparent"
        implicitWidth: 260
        implicitHeight: wifiInfoColumn.implicitHeight + 28

        anchor.item: wifiModule
        anchor.rect.x: (wifiModule.width - implicitWidth) / 2
        anchor.rect.y: wifiModule.height + 8

        Rectangle {
            anchors.fill: parent
            radius: 18
            color: colors.surface_container
            border.color: colors.outline_variant
            border.width: 2

            Column {
                id: wifiInfoColumn

                anchors.fill: parent
                anchors.margins: 12
                spacing: 4

                Text {
                    width: parent.width
                    text: wifiModule.ethernetDevice && wifiModule.ethernetDevice.connected
                        ? "Ethernet"
                        : wifiModule.wifiNetwork
                            ? wifiModule.wifiNetwork.name
                            : "Disconnected"
                    font.family: "SF Pro Text"
                    font.styleName: "Medium"
                    font.bold: true
                    font.pixelSize: 15
                    color: colors.on_surface_variant
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    text: wifiModule.ethernetDevice && wifiModule.ethernetDevice.connected
                        ? "Wired connection"
                        : wifiModule.wifiNetwork
                            ? "Signal strength: " + Math.round(
                                Math.max(0, Math.min(100, wifiModule.signalStrength))
                            ) + "%"
                            : "Signal strength: 0%"
                    font.family: "SF Pro Text"
                    font.pixelSize: 13
                    color: colors.on_surface_variant
                }
            }
        }
    }

    MouseArea {
        id: wifiModuleMouseArea

        anchors.fill: parent
        hoverEnabled: true
        onEntered:
            cursorShape = Qt.PointingHandCursor;
        onClicked: wifiModule.menuRequested()
    }
}
