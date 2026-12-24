import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Item {
    id: wallpaperWindow

    property bool opened: false
    property bool keyboardInteractive: false
    property real expansion: 0
    property int selectedIndex: 0
    required property int collapsedWidth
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
            id: outerFrame

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 6
            width: wallpaperWindow.collapsedWidth
                + (wallpaperWindow.expandedWidth + 28 - wallpaperWindow.collapsedWidth) * wallpaperWindow.expansion
            height: 36 + (wallpaperWindow.expandedHeight + 28 - 36) * wallpaperWindow.expansion

            color: colors.surface_container
            radius: 18
            border.width: 2
            border.color: colors.outline_variant
            opacity: wallpaperWindow.expansion

            Rectangle {
                id: innerPanel

                anchors.centerIn: parent
                width: wallpaperWindow.expandedWidth * wallpaperWindow.expansion
                height: wallpaperWindow.expandedHeight * wallpaperWindow.expansion

                color: colors.surface_container
                radius: 20
                border.width: 2
                border.color: colors.outline_variant
                clip: true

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

                        onDismissed: wallpaperWindow.closed()

                        onWallpaperSelected: function (path) {
                            wallpaperWindow.setWallpaper(path);
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        ThumbnailCache;
    }

    onOpenedChanged: focusGrid()
}
