import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: root

    property bool shown: false
    property bool shooting: false
    property bool dancing: false
    property bool enabled: true
    property int tipIndex: 0
    property int pictureIndex: 0
    property var pictureSources: [
        "./assets/minion-1.png",
        "./assets/minion-2.png",
        "./assets/minion-3.png",
        "./assets/minion-4.png",
        "./assets/minion-5.png"
    ]

    readonly property string currentPicture: pictureSources[pictureIndex]
    property var deadlockTips: [
        "Check the next flex slot: if a teammate needs an item, cover the lane that can be rejoined safely.",
        "Trade objectives, not just kills: one lane and one neutral objective can be worth more than a long chase.",
        "Before pushing, check enemy jungle routes. A free outer lane is only free if nobody rotates.",
        "When a team fight starts, identify the enemy healer or high-impact backline before chasing damage.",
        "Use recoil and range to win trades, then back off instead of forcing a kill through minions.",
        "If you're behind, preserve soul value and aim for fights near your own jungle and guardian.",
        "After getting a kill, clear the nearest lane or objective before leaving the map advantage unused.",
        "Keep one escape, sustain, or defensive tool available for the backline's counter-rotation.",
        "Before a deep lane push, make sure two lanes of rejoin routes are still under your control.",
        "If no one is pinging the objective, count enemy positions before showing on the map."
    ]

    readonly property string currentTip: deadlockTips[tipIndex]

    function showTip() {
        tipIndex = (tipIndex + 1) % deadlockTips.length;
        pictureIndex = (pictureIndex + 1) % pictureSources.length;
        shown = true;
        dancing = true;
        hideTimer.restart();
        danceTimer.restart();
        fire();
    }

    function fire() {
        root.shooting = true;
        laserTimer.restart();
    }

    Timer {
        id: autoFireTimer

        interval: 4200
        repeat: true
        running: root.shown

        onTriggered: root.fire()
    }

    Timer {
        id: popUpTimer

        interval: 30000
        repeat: true
        running: root.enabled

        onTriggered: root.showTip()
    }

    Timer {
        id: danceTimer

        interval: 30000
        repeat: false

        onTriggered: root.dancing = false
    }

    Timer {
        id: hideTimer

        interval: 30000
        repeat: false

        onTriggered: {
            root.shown = false;
            root.dancing = false;
        }
    }

    Timer {
        id: laserTimer

        interval: 260
        repeat: false

        onTriggered: root.shooting = false
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: minionWindow

            required property var modelData

            readonly property bool focusedMonitorMatch:
                modelData.name === Hyprland.focusedMonitor?.name

            screen: modelData
            visible: root.shown && focusedMonitorMatch
            color: "transparent"
            implicitWidth: 430
            implicitHeight: 230

            WlrLayershell.namespace: "corner-minion"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.exclusionMode: ExclusionMode.Ignore
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            anchors {
                right: true
                bottom: true
            }

            Item {
                anchors.fill: parent

                Rectangle {
                    id: upperLaserGlow

                    x: 26
                    y: 73
                    width: 294
                    height: 13
                    radius: 7
                    color: "#ff1838"
                    opacity: root.shooting ? 0.42 : 0

                    Behavior on opacity {
                        NumberAnimation { duration: 55 }
                    }
                }

                Rectangle {
                    id: upperLaser

                    x: 26
                    y: 77
                    width: 294
                    height: 5
                    radius: 3
                    color: "#ff304f"
                    opacity: root.shooting ? 1 : 0

                    Behavior on opacity {
                        NumberAnimation { duration: 55 }
                    }
                }

                Rectangle {
                    id: lowerLaserGlow

                    x: 26
                    y: 81
                    width: 335
                    height: 13
                    radius: 7
                    color: "#ff1838"
                    opacity: root.shooting ? 0.42 : 0

                    Behavior on opacity {
                        NumberAnimation { duration: 55 }
                    }
                }

                Rectangle {
                    id: lowerLaser

                    x: 26
                    y: 85
                    width: 335
                    height: 5
                    radius: 3
                    color: "#ff304f"
                    opacity: root.shooting ? 1 : 0

                    Behavior on opacity {
                        NumberAnimation { duration: 55 }
                    }
                }

                Rectangle {
                    id: chatBubble

                    x: 26
                    y: 18
                    width: 270
                    height: bubbleText.implicitHeight + 32
                    radius: 18
                    color: "#252936"
                    border.width: 2
                    border.color: "#50586b"

                    Text {
                        id: bubbleText

                        anchors {
                            left: parent.left
                            right: parent.right
                            top: parent.top
                            margins: 16
                        }
                        text: "Deadlock tip: " + root.currentTip
                        color: "#f7f8ff"
                        font.family: "SF Pro Text"
                        font.pixelSize: 15
                        font.weight: Font.Medium
                        wrapMode: Text.Wrap
                        lineHeight: 1.25
                    }

                    Rectangle {
                        x: parent.width - 25
                        y: parent.height - 9
                        width: 18
                        height: 18
                        rotation: 45
                        radius: 3
                        color: parent.color
                        border.width: 2
                        border.color: parent.border.color
                    }
                }

                Item {
                    id: character

                    x: 300
                    y: 49
                    width: 112
                    height: 166
                    transformOrigin: Item.Bottom

                    SequentialAnimation {
                        id: danceAnimation

                        running: root.shown && root.dancing
                        loops: Animation.Infinite

                        ParallelAnimation {
                            NumberAnimation { target: character; property: "rotation"; to: -12; duration: 260; easing.type: Easing.InOutQuad }
                            NumberAnimation { target: character; property: "y"; to: 38; duration: 260; easing.type: Easing.OutQuad }
                            NumberAnimation { target: leftArm; property: "rotation"; to: 150; duration: 260; easing.type: Easing.OutBack }
                            NumberAnimation { target: rightArm; property: "rotation"; to: -150; duration: 260; easing.type: Easing.OutBack }
                        }
                        ParallelAnimation {
                            NumberAnimation { target: character; property: "rotation"; to: 12; duration: 260; easing.type: Easing.InOutQuad }
                            NumberAnimation { target: character; property: "y"; to: 49; duration: 260; easing.type: Easing.InQuad }
                            NumberAnimation { target: leftArm; property: "rotation"; to: -150; duration: 260; easing.type: Easing.OutBack }
                            NumberAnimation { target: rightArm; property: "rotation"; to: 150; duration: 260; easing.type: Easing.OutBack }
                        }
                        ParallelAnimation {
                            NumberAnimation { target: character; property: "rotation"; to: 360; duration: 700; easing.type: Easing.InOutCubic }
                            NumberAnimation { target: character; property: "y"; to: 30; duration: 350; easing.type: Easing.OutQuad }
                            NumberAnimation { target: leftArm; property: "rotation"; to: 180; duration: 700; easing.type: Easing.InOutCubic }
                            NumberAnimation { target: rightArm; property: "rotation"; to: -180; duration: 700; easing.type: Easing.InOutCubic }
                        }
                        ParallelAnimation {
                            NumberAnimation { target: character; property: "rotation"; to: 0; duration: 100; easing.type: Easing.InOutQuad }
                            NumberAnimation { target: character; property: "y"; to: 49; duration: 300; easing.type: Easing.InQuad }
                            NumberAnimation { target: leftArm; property: "rotation"; to: 15; duration: 300; easing.type: Easing.OutQuad }
                            NumberAnimation { target: rightArm; property: "rotation"; to: -15; duration: 300; easing.type: Easing.OutQuad }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.fire()
                    }

                    Image {
                        id: minionPicture

                        anchors.fill: parent
                        source: Qt.resolvedUrl(root.currentPicture)
                        fillMode: Image.PreserveAspectFit
                        cache: true
                        asynchronous: true
                        smooth: true
                        mipmap: true
                        z: 10
                    }

                    Rectangle {
                        visible: false
                        x: 8
                        y: 0
                        width: 96
                        height: 119
                        radius: 44
                        color: "#ffd43b"
                        border.width: 2
                        border.color: "#dda91b"
                    }

                    Rectangle {
                        visible: false
                        x: 13
                        y: 89
                        width: 86
                        height: 48
                        radius: 12
                        color: "#2876c7"
                        border.width: 2
                        border.color: "#174f91"
                    }

                    Rectangle {
                        visible: false
                        x: 30
                        y: 127
                        width: 19
                        height: 24
                        radius: 7
                        color: "#285d9c"
                    }

                    Rectangle {
                        visible: false
                        x: 64
                        y: 127
                        width: 19
                        height: 24
                        radius: 7
                        color: "#285d9c"
                    }

                    Rectangle {
                        id: leftArm

                        x: 3
                        y: 103
                        width: 15
                        height: 38
                        radius: 8
                        rotation: 15
                        color: "#ffd43b"
                    }

                    Rectangle {
                        id: rightArm

                        x: 94
                        y: 103
                        width: 15
                        height: 38
                        radius: 8
                        rotation: -15
                        color: "#ffd43b"
                    }

                    Rectangle {
                        visible: false
                        x: 14
                        y: 22
                        width: 85
                        height: 17
                        radius: 8
                        color: "#8a929c"
                        border.width: 2
                        border.color: "#555d68"
                    }

                    Rectangle {
                        visible: false
                        x: 17
                        y: 11
                        width: 41
                        height: 42
                        radius: 21
                        color: "#b8c1cb"
                        border.width: 3
                        border.color: "#59636e"
                    }

                    Rectangle {
                        visible: false
                        x: 57
                        y: 11
                        width: 41
                        height: 42
                        radius: 21
                        color: "#b8c1cb"
                        border.width: 3
                        border.color: "#59636e"
                    }

                    Rectangle {
                        visible: false
                        x: 22
                        y: 16
                        width: 31
                        height: 32
                        radius: 16
                        color: "#fffdf4"
                    }

                    Rectangle {
                        visible: false
                        x: 62
                        y: 16
                        width: 31
                        height: 32
                        radius: 16
                        color: "#fffdf4"
                    }

                    Rectangle {
                        visible: false
                        x: 37
                        y: 24
                        width: 12
                        height: 15
                        radius: 6
                        color: "#343941"
                    }

                    Rectangle {
                        visible: false
                        x: 76
                        y: 24
                        width: 12
                        height: 15
                        radius: 6
                        color: "#343941"
                    }

                    Rectangle {
                        visible: false
                        x: 42
                        y: 27
                        width: 4
                        height: 4
                        radius: 2
                        color: "white"
                    }

                    Rectangle {
                        visible: false
                        x: 81
                        y: 27
                        width: 4
                        height: 4
                        radius: 2
                        color: "white"
                    }

                    Rectangle {
                        visible: false
                        x: 45
                        y: 69
                        width: 23
                        height: 7
                        radius: 4
                        color: "#513b2b"
                    }

                    Rectangle {
                        visible: false
                        x: 40
                        y: 95
                        width: 11
                        height: 29
                        radius: 5
                        rotation: -9
                        color: "#285d9c"
                        border.width: 2
                        border.color: "#174f91"
                    }

                    Rectangle {
                        visible: false
                        x: 63
                        y: 95
                        width: 11
                        height: 29
                        radius: 5
                        rotation: 9
                        color: "#285d9c"
                        border.width: 2
                        border.color: "#174f91"
                    }

                    Rectangle {
                        visible: false
                        x: 27
                        y: 149
                        width: 28
                        height: 12
                        radius: 6
                        color: "#282b33"
                    }

                    Rectangle {
                        visible: false
                        x: 59
                        y: 149
                        width: 28
                        height: 12
                        radius: 6
                        color: "#282b33"
                    }
                }
            }
        }
    }

    IpcHandler {
        target: "minion"

        function toggle() {
            root.enabled = !root.enabled;

            if (!root.enabled) {
                popUpTimer.stop();
                hideTimer.stop();
                danceTimer.stop();
                autoFireTimer.stop();
                laserTimer.stop();
                root.shown = false;
                root.dancing = false;
                root.shooting = false;
            } else {
                popUpTimer.restart();
                root.showTip();
            }
        }

        function fire() {
            root.fire();
        }
    }
}
