import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Pam
import Quickshell.Wayland
import QtQml
import QtQuick
import qs.components.Bar
import qs.components.Bar.modules
import qs.components.Lock
import qs.components.Wallpaper

ShellRoot {
    id: root

    property bool lockRequested: false
    property bool fadingOut: false
    property string statusText: "Enter password"
    property bool statusIsError: false
    property string colorText: ""
    property string wallpaperPath: ""
    property string lockScreenName: ""
    property string passwordText: ""
    property string pendingPassword: ""

    function color(name, fallback) {
        const match = new RegExp("^\\$" + name + "\\s*=\\s*rgba\\(([0-9a-fA-F]{8})\\)", "m").exec(root.colorText);
        return match ? "#" + match[1].slice(0, 6) : fallback;
    }

    function value(name, fallback) {
        const match = new RegExp("^\\$" + name + "\\s*=\\s*(.+)$", "m").exec(root.colorText);
        return match ? match[1].trim() : fallback;
    }

    function beginAuthentication() {
        root.statusText = "Enter password";
        root.statusIsError = false;

        if (passwordPam.active)
            passwordPam.abort();
        root.pendingPassword = "";
    }

    function submitPassword(password) {
        if (password === "")
            return;

        root.passwordText = "";
        root.pendingPassword = password;

        if (passwordPam.responseRequired) {
            passwordPam.respond(password);
            root.pendingPassword = "";
        } else if (!passwordPam.active) {
            passwordPam.start();
        }
    }

    function requestLock() {
        if (!root.lockRequested) {
            const focusedMonitor = Hyprland.focusedMonitor;
            root.lockScreenName = focusedMonitor?.name
                ?? Quickshell.screens[0]?.name
                ?? "";
            root.lockRequested = true;
            root.beginAuthentication();
        }
    }

    Scope {
        Bar {}
        Notifications {}
    }

    FileView {
        id: colorsFile

        path: Quickshell.env("HOME") + "/.config/hypr/colors.conf"
        printErrors: false

        onLoaded: {
            root.colorText = colorsFile.text();
            root.wallpaperPath = root.value("image", "");
        }
    }

    Image {
        id: wallpaperCache

        source: root.wallpaperPath
        asynchronous: false
        cache: true
        sourceSize.width: 2560
        width: 1
        height: 1
        opacity: 0
    }

    PamContext {
        id: passwordPam

        config: "password"
        configDirectory: Quickshell.shellPath("pam.d")

        onPamMessage: {
            if (passwordPam.responseRequired) {
                if (root.pendingPassword !== "") {
                    const password = root.pendingPassword;
                    root.pendingPassword = "";
                    passwordPam.respond(password);
                } else {
                    root.statusText = passwordPam.responseVisible
                        ? "Enter password"
                        : passwordPam.message;
                    root.statusIsError = passwordPam.messageIsError;
                }
            } else if (passwordPam.message !== "") {
                root.statusText = passwordPam.message;
                root.statusIsError = passwordPam.messageIsError;
            }
        }

        onCompleted: function (result) {
            if (result === PamResult.Success) {
                root.fadingOut = true;
                unlockTimer.start();
            } else {
                root.statusText = result === PamResult.MaxTries
                    ? "Authentication temporarily unavailable"
                    : "Authentication failed";
                root.statusIsError = true;
            }
        }

        onError: function (error) {
            root.statusText = "Authentication error";
            root.statusIsError = true;
        }
    }

    WlSessionLock {
        id: sessionLock

        locked: root.lockRequested

        onSecureChanged: {
            if (secure)
                root.beginAuthentication();
        }

        WlSessionLockSurface {
            id: lockSurface

            color: "transparent"

            Lockscreen {
                anchors.fill: parent

                primary: Quickshell.screens.length === 1
                    || lockSurface.screen?.name === root.lockScreenName
                locked: root.lockRequested && sessionLock.secure
                fadingOut: root.fadingOut
                wallpaper: root.wallpaperPath
                passwordText: root.passwordText
                statusText: root.statusText
                statusIsError: root.statusIsError

                onPasswordSubmitted: function (password) {
                    root.submitPassword(password);
                }
                onPasswordEdited: function (password) {
                    root.passwordText = password;
                }
                onPowerAction: function (action) {
                    powerProcess.command = action === "shutdown"
                        ? ["shutdown", "-P", "now"]
                        : action === "reboot"
                            ? ["systemctl", "reboot"]
                            : ["systemctl", "suspend"];
                    powerProcess.running = true;
                }
            }
        }
    }

    Process {
        id: powerProcess
    }

    Timer {
        id: unlockTimer

        interval: 250
        repeat: false

        onTriggered: {
            root.lockRequested = false;
            root.fadingOut = false;
            root.passwordText = "";
            root.pendingPassword = "";
        }
    }

    IpcHandler {
        target: "lockScreen"

        function lock() {
            root.requestLock();
        }
    }

    Component.onCompleted: {
        colorsFile.reload();
    }
}
