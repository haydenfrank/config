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
    readonly property int maxVisibleWallpapers: 4
    readonly property int wallpaperItemWidth: 194
    readonly property int wallpaperItemHeight: 144
    readonly property int visibleWallpaperCount: Math.max(
        1,
        Math.min(maxVisibleWallpapers, wallpaperModel.model.count)
    )
    readonly property int expandedWidth: visibleWallpaperCount * wallpaperItemWidth + 24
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

        property string currentWallpaperPath: ""
        property string pendingWallpaperPath: ""

        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim())
                    console.log(text.trim());
            }
        }

        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim())
                    console.error(text.trim());
            }
        }

        onStarted: console.info("Matugen started:", currentWallpaperPath)

        onExited: function (exitCode, exitStatus) {
            console.info("Matugen exited:", currentWallpaperPath, exitCode, exitStatus);
            if (exitCode !== 0)
                console.error("Matugen process failed:", exitCode, exitStatus);
        }

        onRunningChanged: {
            if (running || !pendingWallpaperPath)
                return;

            Qt.callLater(function () {
                if (matugenProcess.running || !matugenProcess.pendingWallpaperPath)
                    return;

                const nextPath = matugenProcess.pendingWallpaperPath;
                matugenProcess.pendingWallpaperPath = "";
                wallpaperWindow.runMatugen(nextPath);
            });
        }
    }

    function runMatugen(path) {
        console.info("Applying wallpaper and generating colors:", path);
        matugenProcess.currentWallpaperPath = path;
        matugenProcess.command = ["matugen", "image", path, "--source-color-index", "0"];
        matugenProcess.running = true;
    }

    function setWallpaper(path) {
        if (!path)
            return;

        if (path.startsWith("file://"))
            path = decodeURIComponent(path.substring(7));

        if (matugenProcess.running)
            matugenProcess.pendingWallpaperPath = path;
        else {
            matugenProcess.pendingWallpaperPath = "";
            wallpaperWindow.runMatugen(path);
        }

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
                }
            }
        }
    }

    Component.onCompleted: {
        ThumbnailCache;
    }

    onOpenedChanged: focusGrid()
}
