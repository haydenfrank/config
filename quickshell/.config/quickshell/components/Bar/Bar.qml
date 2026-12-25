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
    id: root

    property bool wallpaperOpen: false
    property string wallpaperFocusScreenName: ""
    property int collapsedBarWidth: 0
    property int selectedWallpaperIndex: 0
    property real wallpaperExpansion: 0

    Behavior on wallpaperExpansion {
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    Colors {
        id: colors
    }

    function toggleWallpaper() {
        if (root.wallpaperOpen) {
            root.wallpaperOpen = false;
        } else {
            root.wallpaperFocusScreenName = Hyprland.focusedMonitor?.name
                ?? Quickshell.screens[0]?.name
                ?? "";
            root.wallpaperOpen = true;
        }
    }

    onWallpaperOpenChanged: root.wallpaperExpansion = root.wallpaperOpen ? 1 : 0

    IpcHandler {
        target: "wallpaper"

        function toggle() {
            root.toggleWallpaper();
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: barWindow

            required property var modelData

            readonly property bool keyboardTarget: modelData.name === root.wallpaperFocusScreenName

            screen: modelData
            color: "transparent"
            implicitHeight: barContainer.implicitHeight + 6
            WlrLayershell.namespace: "qs-glass"
            WlrLayershell.exclusiveZone: 42

            onKeyboardTargetChanged: {
                if (keyboardTarget)
                    root.collapsedBarWidth = barContainer.width;
            }

            anchors {
                top: true
                left: true
                right: true
            }

            Rectangle {
                id: barContainer

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                visible: !barWindow.keyboardTarget || !root.wallpaperOpen
                color: Theme.surface(colors.surface_container, colors.primary)
                implicitWidth: barContainerRow.implicitWidth + 36
                implicitHeight: 36
                radius: 18
                border.color: Theme.outline(colors.outline_variant, colors.primary)
                border.width: 2

                RowLayout {
                    id: barContainerRow

                    anchors.centerIn: parent
                    spacing: 18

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

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: wallpaperOverlay

            required property var modelData

            readonly property bool keyboardTarget: modelData.name === root.wallpaperFocusScreenName

            screen: modelData
            visible: root.wallpaperOpen && keyboardTarget
            color: "transparent"
            implicitHeight: wallpaperSelector.expandedHeight + 34

            WlrLayershell.namespace: "qs-glass"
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

            Wallpaper {
                id: wallpaperSelector

                anchors.fill: parent
                collapsedWidth: root.collapsedBarWidth
                expansion: root.wallpaperExpansion
                opened: wallpaperOverlay.visible
                keyboardInteractive: wallpaperOverlay.visible
                selectedIndex: root.selectedWallpaperIndex

                onClosed: root.wallpaperOpen = false
                onSelectionMoved: function (index) {
                    root.selectedWallpaperIndex = index;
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
