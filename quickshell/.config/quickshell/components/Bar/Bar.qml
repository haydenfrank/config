import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.config
import qs.components.Bar.modules
import qs.components.Services
import qs.components.Wallpaper

Scope {
    property bool wallpaperOpen: false
    property int selectedWallpaperIndex: 0

    Colors {
        id: colors
    }

    IpcHandler {
        target: "wallpaper"

        function toggle() {
            wallpaperOpen = !wallpaperOpen;
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: barWindow

            required property var modelData

            readonly property bool keyboardTarget: modelData.name === (Hyprland.focusedMonitor?.name ?? Quickshell.screens[0]?.name)

            screen: modelData
            color: "transparent"
            focusable: wallpaperOpen && keyboardTarget
            implicitHeight: wallpaperSelector.visible
                ? wallpaperSelector.expandedHeight + 34
                : 42
            WlrLayershell.exclusiveZone: 42

            anchors {
                top: true
                left: true
                right: true
            }

            Rectangle {
                id: barContainer

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 6
                color: colors.surface_container
                implicitWidth: barContainerRow.implicitWidth + 36
                    + (wallpaperSelector.expandedWidth + 28 - barContainerRow.implicitWidth - 36) * wallpaperSelector.expansion
                implicitHeight: 36
                    + (wallpaperSelector.expandedHeight + 28 - 36) * wallpaperSelector.expansion
                radius: 18
                border.color: colors.outline_variant
                border.width: 2

                Wallpaper {
                    id: wallpaperSelector

                    anchors.centerIn: parent
                    opened: wallpaperOpen
                    keyboardInteractive: wallpaperOpen && barWindow.keyboardTarget
                    selectedIndex: selectedWallpaperIndex

                    onClosed: wallpaperOpen = false;
                    onSelectionMoved: function (index) {
                        selectedWallpaperIndex = index;
                    }
                }

                RowLayout {
                    id: barContainerRow

                    anchors.centerIn: parent
                    spacing: 18
                    visible: !wallpaperOpen && wallpaperSelector.expansion === 0

                    Clock {
                        id: clockModule
                    }

                    Workspaces {
                        id: workspacesModule
                    }

                    Wifi {
                        id: wifiModule
                    }

                    Battery {
                        id: batteryModule
                    }
                }
            }
        }
    }

    IpcHandler {
        target: "bar"

        function refresh(): void {
            Quickshell.reload(false);
        }
    }
}
