import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Item {
    id: wallpaperWindow

    property bool opened: false
    property bool keyboardInteractive: false
    property real expansion: opened ? 1 : 0
    property int selectedIndex: 0
    readonly property int expandedWidth: 800
    readonly property int expandedHeight: 600

    signal closed
    signal selectionMoved(int index)

    function focusGrid() {
        if (!opened || !keyboardInteractive)
            return;

        Qt.callLater(function () {
            if (wallpaperWindow.opened && wallpaperWindow.keyboardInteractive)
                grid.forceActiveFocus();
        });
    }

    implicitWidth: expandedWidth * expansion
    implicitHeight: expandedHeight * expansion
    visible: opened || expansion > 0
    clip: true

    Behavior on expansion {
        NumberAnimation {
            duration: 450
            easing.type: Easing.OutCubic
        }
    }

    Colors {
        id: colors
    }

    WallpaperModel {
        id: wallpaperModel
    }

    Process {
        id: matugenProcess
    }
    function setWallpaper(path) {
        if (!path)
            return;

        if (path.startsWith("file://"))
            path = path.substring(7);

        matugenProcess.command = ["setsid", "-f", "matugen", "image", path, "--source-color-index", "0"];

        matugenProcess.running = true;

        wallpaperWindow.closed();
    }

    // Click outside the panel to dismiss the selector.
    MouseArea {
        id: outsideArea

        anchors.fill: parent

        onClicked: {
            wallpaperWindow.closed();
        }

        Rectangle {
            anchors.fill: parent

            color: colors.surface_container
            radius: 20
            border.width: 2
            border.color: colors.outline_variant
            clip: true

            // Prevent clicks inside the panel from reaching outsideArea.
            MouseArea {
                anchors.fill: parent

                onClicked: {
                    mouse.accepted = true;
                }

                WallpaperGrid {
                    id: grid

                    anchors.centerIn: parent
                    width: wallpaperWindow.expandedWidth - 24
                    height: wallpaperWindow.expandedHeight - 24

                    wallpaperModel: wallpaperModel.model
                    keyboardInteractive: wallpaperWindow.keyboardInteractive
                    selectedIndex: wallpaperWindow.selectedIndex

                    onSelectionMoved: function (index) {
                        wallpaperWindow.selectionMoved(index);
                    }

                    onWallpaperSelected: function (path) {
                        wallpaperWindow.setWallpaper(path);
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        ThumbnailCache;
    }

    onOpenedChanged: focusGrid()
    onKeyboardInteractiveChanged: focusGrid()
}
