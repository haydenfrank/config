import QtQuick
import QtQuick.Layouts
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
    readonly property string activeWallpaperPath: Quickshell.env("HOME")
        + "/Pictures/Wallpapers/active_wallpaper"
    readonly property int maxVisibleWallpapers: 4
    readonly property int wallpaperItemWidth: 194
    readonly property int wallpaperItemHeight: 144
    readonly property int visibleWallpaperCount: Math.max(
        1,
        Math.min(maxVisibleWallpapers, wallpaperModel.model.count)
    )
    readonly property int expandedWidth: Math.max(360, visibleWallpaperCount * wallpaperItemWidth + 24)
    readonly property int expandedHeight: wallpaperItemHeight + 24

    signal closed
    signal selectionMoved(int index)

    function focusGrid() {
        if (!opened || !keyboardInteractive)
            return;

        Qt.callLater(function () {
            if (wallpaperWindow.opened && wallpaperWindow.keyboardInteractive) {
                grid.scrollToIndex(grid.currentIndex);
                grid.forceActiveFocus();
            }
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

    Process {
        id: copyWallpaperProcess

        onExited: function (exitCode) {
            if (exitCode !== 0) {
                console.error("Failed to copy wallpaper to "
                    + wallpaperWindow.activeWallpaperPath + " (exit code " + exitCode + ")");
                return;
            }

            matugenProcess.command = [
                "setsid", "-f", "matugen", "image",
                wallpaperWindow.activeWallpaperPath,
                "--source-color-index", "0"
            ];
            matugenProcess.running = true;
        }
    }

    function setWallpaper(path) {
        if (!path)
            return;

        if (path.startsWith("file://"))
            path = decodeURIComponent(path.substring(7));

        copyWallpaperProcess.command = ["cp", "--", path, wallpaperWindow.activeWallpaperPath];
        copyWallpaperProcess.running = true;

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
                + (wallpaperWindow.expandedWidth + 4 - wallpaperWindow.collapsedWidth) * wallpaperWindow.expansion
            height: 36 + (wallpaperWindow.expandedHeight + 4 - 36) * wallpaperWindow.expansion

            color: colors.surface_container
            radius: 18
            border.width: 2
            border.color: colors.outline_variant

            Item {
                id: innerPanel

                anchors.centerIn: parent
                width: wallpaperWindow.expandedWidth * wallpaperWindow.expansion
                height: wallpaperWindow.expandedHeight * wallpaperWindow.expansion

                clip: true

                MouseArea {
                    anchors.fill: parent

                    onClicked: {
                        mouse.accepted = true;
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 0

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            WallpaperGrid {
                                id: grid

                                anchors.centerIn: parent
                                width: wallpaperWindow.visibleWallpaperCount * wallpaperWindow.wallpaperItemWidth
                                height: wallpaperWindow.wallpaperItemHeight

                                wallpaperModel: wallpaperModel.model
                                itemWidth: wallpaperWindow.wallpaperItemWidth
                                itemHeight: wallpaperWindow.wallpaperItemHeight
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

                            Text {
                                anchors.centerIn: parent
                                visible: wallpaperModel.model.count === 0
                                text: "No wallpapers found"
                                color: colors.on_surface_variant
                                font.family: "SF Pro Text"
                                font.pixelSize: 13
                            }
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
