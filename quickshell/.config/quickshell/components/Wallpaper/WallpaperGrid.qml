import QtQuick
import qs.config

ListView {
    id: grid

    Colors {
        id: colors
    }

    property var wallpaperModel
    property bool keyboardInteractive: false
    property int selectedIndex: 0
    property int itemWidth: 200
    property int itemHeight: 150

    boundsBehavior: Flickable.StopAtBounds
    orientation: ListView.Horizontal
    contentWidth: count * itemWidth

    signal wallpaperSelected(string path)
    signal selectionMoved(int index)
    signal dismissed()

    NumberAnimation {
        id: scrollAnimation

        target: grid
        property: "contentX"
        duration: 300
        easing.type: Easing.OutCubic
    }

    model: wallpaperModel
    clip: true

    focus: keyboardInteractive
    activeFocusOnTab: keyboardInteractive
    keyNavigationEnabled: false
    currentIndex: 0

    onSelectedIndexChanged: {
        if (selectedIndex >= 0 && selectedIndex < grid.count && grid.currentIndex !== selectedIndex)
            grid.currentIndex = selectedIndex;
    }

    onCurrentIndexChanged: {
        if (grid.currentIndex >= 0 && grid.currentIndex < grid.count && grid.currentIndex !== grid.selectedIndex)
            grid.selectionMoved(grid.currentIndex);
    }

    function moveSelection(offset) {
        if (grid.count === 0)
            return;

        const index = Math.max(
            0,
            Math.min(grid.count - 1, grid.currentIndex + offset)
        );
        grid.currentIndex = index;
        grid.scrollToIndex(index);
    }

    function scrollToIndex(index) {
        if (index < 0 || index >= grid.count)
            return;

        const itemLeft = index * grid.itemWidth;
        const itemRight = itemLeft + grid.itemWidth;
        const maxContentX = Math.max(0, grid.contentWidth - grid.width);
        let targetContentX = grid.contentX;

        if (itemLeft < targetContentX)
            targetContentX = itemLeft;
        else if (itemRight > targetContentX + grid.width)
            targetContentX = itemRight - grid.width;

        scrollAnimation.stop();
        scrollAnimation.to = Math.max(0, Math.min(targetContentX, maxContentX));
        scrollAnimation.start();
    }

    function selectCurrentWallpaper() {
        if (grid.currentIndex < 0 || grid.currentIndex >= grid.count)
            return;

        const fileUrl = grid.wallpaperModel.get(grid.currentIndex, "fileUrl");
        grid.wallpaperSelected(fileUrl.toString());
    }

    delegate: Item {
        id: delegateItem

        required property int index
        required property url fileUrl
        required property string fileName

        width: grid.itemWidth
        height: grid.itemHeight

        Rectangle {
            id: outerRect

            anchors.centerIn: parent

            width: parent.width - 6
            height: parent.height - 6

            border.color: grid.currentIndex === index ? colors.primary : colors.outline_variant

            border.width: 2
            color: colors.surface_container_high
            radius: 18

            Rectangle {
                anchors.fill: parent
                anchors.margins: 18

                border.width: 2
                border.color: colors.outline_variant

                Image {
                    id: thumbnailImage

                    anchors.fill: parent
                    anchors.margins: 2

                    source: ThumbnailCache.thumbnail(fileUrl)

                    fillMode: Image.PreserveAspectCrop
                    cache: true
                }
            }

            MouseArea {
                anchors.fill: parent

                onClicked: {
                    if (grid.currentIndex !== index) {
                        grid.currentIndex = index;
                        if (grid.keyboardInteractive)
                            grid.forceActiveFocus();
                    } else {
                        grid.wallpaperSelected(fileUrl.toString());
                    }
                }
            }
        }
    }

    Keys.onLeftPressed: function (event) {
        event.accepted = true;
        grid.moveSelection(-1);
    }

    Keys.onRightPressed: function (event) {
        event.accepted = true;
        grid.moveSelection(1);
    }

    Keys.onReturnPressed: function (event) {
        event.accepted = true;
        grid.selectCurrentWallpaper();
    }

    Keys.onEnterPressed: function (event) {
        event.accepted = true;
        grid.selectCurrentWallpaper();
    }

    Keys.onEscapePressed: function (event) {
        event.accepted = true;
        grid.dismissed();
    }
}
