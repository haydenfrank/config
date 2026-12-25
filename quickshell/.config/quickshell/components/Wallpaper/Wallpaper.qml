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
    readonly property int maxVisibleWallpapers: 4
    readonly property int wallpaperHeaderHeight: 44
    readonly property int wallpaperItemWidth: 194
    readonly property int wallpaperItemHeight: 144
    readonly property int visibleWallpaperCount: Math.max(
        1,
        Math.min(maxVisibleWallpapers, wallpaperModel.model.count)
    )
    readonly property int expandedWidth: Math.max(360, visibleWallpaperCount * wallpaperItemWidth + 24)
    readonly property int expandedHeight: wallpaperItemHeight + wallpaperHeaderHeight + 36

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

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.preferredHeight: wallpaperWindow.wallpaperHeaderHeight
                            spacing: 12

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    Layout.fillWidth: true
                                    text: "Choose a wallpaper"
                                    color: colors.on_surface
                                    font.family: "SF Pro Text"
                                    font.bold: true
                                    font.pixelSize: 18
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: "Select an image to set your background."
                                    color: colors.on_surface_variant
                                    font.family: "SF Pro Text"
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                            }

                            Rectangle {
                                implicitWidth: wallpaperCountLabel.implicitWidth + 20
                                implicitHeight: 28
                                radius: 14
                                color: colors.primary_container

                                Text {
                                    id: wallpaperCountLabel

                                    anchors.centerIn: parent
                                    text: wallpaperModel.model.count === 1
                                        ? "1 wallpaper"
                                        : wallpaperModel.model.count + " wallpapers"
                                    color: colors.on_primary_container
                                    font.family: "SF Pro Text"
                                    font.pixelSize: 11
                                }
                            }
                        }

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
