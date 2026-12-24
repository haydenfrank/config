import QtQuick
import QtQuick.Effects
import qs.config

Item {
    id: root

    Colors {
        id: colors
    }

    property bool primary: false
    property bool locked: false
    property bool fadingOut: false
    property string wallpaper: ""
    property string statusText: ""
    property bool statusIsError: false
    property string passwordText: ""
    readonly property bool wallpaperReady: wallpaper === ""
        || backgroundImage.status === Image.Ready
        || backgroundImage.status === Image.Error

    signal passwordSubmitted(string password)
    signal passwordEdited(string password)
    signal powerAction(string action)

    function focusPasswordInput() {
        if (!root.primary || !root.locked)
            return;

        Qt.callLater(function () {
            if (root.primary && root.locked)
                passwordInput.forceActiveFocus();
        });
    }

    onPasswordTextChanged: {
        if (passwordInput.text !== root.passwordText)
            passwordInput.text = root.passwordText;
    }

    onPrimaryChanged: focusPasswordInput()
    onLockedChanged: if (locked) focusPasswordInput()
    onVisibleChanged: if (visible) focusPasswordInput()

    opacity: fadingOut ? 0 : wallpaperReady ? 1 : 0

    Behavior on opacity {
        enabled: root.wallpaperReady

        NumberAnimation {
            duration: 250
            easing.type: Easing.InOutCubic
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"

        Item {
            id: backgroundSource

            anchors.fill: parent
            visible: false

            Image {
                id: backgroundImage

                anchors.fill: parent
                source: root.wallpaper
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                sourceSize.width: 2560
            }
        }

        MultiEffect {
            anchors.fill: backgroundSource
            source: backgroundSource
            blurEnabled: true
            blur: 0.8
            blurMax: 32
            opacity: 0.5
        }

        Rectangle {
            anchors.fill: parent
            color: "#33000000"
        }
    }

    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -200

        text: Qt.formatTime(new Date(), "h:mm")
        color: colors.on_surface
        font.family: "SF Pro"
        font.pixelSize: 95
        font.weight: Font.Black

        Timer {
            interval: 1000
            repeat: true
            running: true
            triggeredOnStart: true
            onTriggered: parent.text = Qt.formatTime(new Date(), "h:mm")
        }
    }

    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -100

        text: Qt.formatDate(new Date(), "dddd, MMMM dd")
        color: colors.on_surface_variant
        font.family: "SF Pro"
        font.pixelSize: 22

        Timer {
            interval: 60000
            repeat: true
            running: true
            triggeredOnStart: true
            onTriggered: parent.text = Qt.formatDate(new Date(), "dddd, MMMM dd")
        }
    }

    Rectangle {
        id: passwordField

        anchors.centerIn: parent
        anchors.verticalCenterOffset: 100

        width: 360
        height: 60
        radius: 18
        color: colors.surface_container_high
        border.width: 2
        border.color: colors.outline_variant

        TextInput {
            id: passwordInput

            anchors.fill: parent

            color: colors.on_surface
            font.family: "SF Pro"
            font.pixelSize: 18
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            passwordCharacter: "•"
            selectByMouse: false
            enabled: root.primary
            focus: root.primary && root.locked
            cursorVisible: false
            cursorDelegate: Item {}
            activeFocusOnPress: root.primary

            onAccepted: {
                root.passwordSubmitted(passwordInput.text);
            }

            onTextChanged: {
                if (root.primary && text !== root.passwordText)
                    root.passwordEdited(text);
            }

            Component.onCompleted: {
                passwordInput.text = root.passwordText;
                root.focusPasswordInput();
            }

            Timer {
                interval: 100
                running: root.primary && root.locked
                repeat: false
                onTriggered: root.focusPasswordInput()
            }
        }

        Text {
            anchors.fill: parent
            visible: passwordInput.text === ""
            text: "Enter password"
            color: colors.on_surface_variant
            font.family: "SF Pro"
            font.pixelSize: 14
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }

    Row {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 350
        spacing: 30

        ActionButton {
            icon: ""
            color: colors.secondary
            action: "shutdown"
            onTriggered: root.powerAction(action)
        }

        ActionButton {
            icon: ""
            color: colors.secondary
            action: "reboot"
            onTriggered: root.powerAction(action)
        }

        ActionButton {
            icon: "󰤄"
            color: colors.secondary
            action: "suspend"
            onTriggered: root.powerAction(action)
        }
    }
}
