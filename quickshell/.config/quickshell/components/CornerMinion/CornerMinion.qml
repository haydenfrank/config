import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: root

    property bool shown: true
    property bool shooting: false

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

                Item {
                    id: character

                    x: 300
                    y: 49
                    width: 112
                    height: 166

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.fire()
                    }

                    Rectangle {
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
                        x: 30
                        y: 127
                        width: 19
                        height: 24
                        radius: 7
                        color: "#285d9c"
                    }

                    Rectangle {
                        x: 64
                        y: 127
                        width: 19
                        height: 24
                        radius: 7
                        color: "#285d9c"
                    }

                    Rectangle {
                        x: 3
                        y: 103
                        width: 15
                        height: 38
                        radius: 8
                        rotation: 15
                        color: "#ffd43b"
                    }

                    Rectangle {
                        x: 94
                        y: 103
                        width: 15
                        height: 38
                        radius: 8
                        rotation: -15
                        color: "#ffd43b"
                    }

                    Rectangle {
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
                        x: 22
                        y: 16
                        width: 31
                        height: 32
                        radius: 16
                        color: "#fffdf4"
                    }

                    Rectangle {
                        x: 62
                        y: 16
                        width: 31
                        height: 32
                        radius: 16
                        color: "#fffdf4"
                    }

                    Rectangle {
                        x: 37
                        y: 24
                        width: 12
                        height: 15
                        radius: 6
                        color: "#343941"
                    }

                    Rectangle {
                        x: 76
                        y: 24
                        width: 12
                        height: 15
                        radius: 6
                        color: "#343941"
                    }

                    Rectangle {
                        x: 42
                        y: 27
                        width: 4
                        height: 4
                        radius: 2
                        color: "white"
                    }

                    Rectangle {
                        x: 81
                        y: 27
                        width: 4
                        height: 4
                        radius: 2
                        color: "white"
                    }

                    Rectangle {
                        x: 45
                        y: 69
                        width: 23
                        height: 7
                        radius: 4
                        color: "#513b2b"
                    }

                    Rectangle {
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
                        x: 27
                        y: 149
                        width: 28
                        height: 12
                        radius: 6
                        color: "#282b33"
                    }

                    Rectangle {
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
            root.shown = !root.shown;
        }

        function fire() {
            root.fire();
        }
    }
}
