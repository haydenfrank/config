import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Item {
    id: wallpaperWindow

    property bool opened: false
    property real expansion: opened ? 1 : 0

    signal closed

    implicitWidth: 800 * expansion
    implicitHeight: 600 * expansion
    visible: opened || expansion > 0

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

    // Transparent fullscreen click-catcher.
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

            // Prevent clicks inside the panel from reaching outsideArea.
            MouseArea {
                anchors.fill: parent

                onClicked: {
                    mouse.accepted = true;
                }

                WallpaperGrid {
                    id: grid

                    anchors.fill: parent
                    anchors.margins: Math.min(12, wallpaperWindow.implicitHeight / 2)

                    wallpaperModel: wallpaperModel.model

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

    onOpenedChanged: {
        if (opened) {
            Qt.callLater(function () {
                grid.forceActiveFocus();
            });
        }
    }
}
