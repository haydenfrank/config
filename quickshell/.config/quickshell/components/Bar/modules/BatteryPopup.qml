pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

PopupWindow {
    id: batteryPopup

    property bool isOpen: false
    required property var batteryModule
    property real cpuLoad: -1
    property string cpuTemperature: "—"
    property real gpuTemperatureValue: -1
    property string memoryValue: "—"
    property real memoryPercent: 0
    property string systemUptime: "—"
    property real previousCpuTotal: -1
    property real previousCpuIdle: -1

    function toggle() {
        isOpen = !isOpen;
    }

    function refreshMonitor() {
        if (!monitorProcess.running)
            monitorProcess.running = true;
    }

    function formatUptime(seconds) {
        var days = Math.floor(seconds / 86400);
        var hours = Math.floor((seconds % 86400) / 3600);
        var minutes = Math.floor((seconds % 3600) / 60);

        if (days > 0)
            return days + "d " + hours + "h";
        if (hours > 0)
            return hours + "h " + minutes + "m";
        return minutes + "m";
    }

    function updateMonitor(output) {
        const values = {};
        const lines = output.trim().split("\n");

        for (let i = 0; i < lines.length; ++i) {
            const separator = lines[i].indexOf("=");
            if (separator > 0)
                values[lines[i].substring(0, separator)] = lines[i].substring(separator + 1).trim();
        }

        const cpuCounters = values.cpu ? values.cpu.split(" ").map(Number) : [];
        if (cpuCounters.length >= 2 && cpuCounters.every(Number.isFinite)) {
            const total = cpuCounters[0];
            const idle = cpuCounters[1];
            if (previousCpuTotal >= 0 && total > previousCpuTotal) {
                const totalDelta = total - previousCpuTotal;
                const idleDelta = idle - previousCpuIdle;
                cpuLoad = Math.max(0, Math.min(100, 100 * (totalDelta - idleDelta) / totalDelta));
            }
            previousCpuTotal = total;
            previousCpuIdle = idle;
        }

        const memory = values.memory ? values.memory.split(" ").map(Number) : [];
        if (memory.length >= 2 && memory[0] > 0 && memory.every(Number.isFinite)) {
            const usedGiB = (memory[0] - memory[1]) / 1048576;
            const totalGiB = memory[0] / 1048576;
            memoryPercent = Math.max(0, Math.min(100, 100 * usedGiB / totalGiB));
            memoryValue = usedGiB.toFixed(1);
        }

        if (values.cpu_temp && Number.isFinite(Number(values.cpu_temp)))
            cpuTemperature = Math.round(Number(values.cpu_temp)) + "°C";
        if (values.gpu_temp && Number.isFinite(Number(values.gpu_temp))) {
            gpuTemperatureValue = Number(values.gpu_temp);
        }
        if (values.uptime && Number.isFinite(Number(values.uptime)))
            systemUptime = formatUptime(Number(values.uptime));
    }

    visible: isOpen
    color: "transparent"

    implicitWidth: monitorCard.implicitWidth
    implicitHeight: monitorCard.implicitHeight

    anchor.item: batteryModule
    anchor.rect.x: (batteryModule.width - implicitWidth) / 2
    anchor.rect.y: batteryModule.height + 8

    onVisibleChanged: {
        if (visible)
            refreshMonitor();
    }

    Process {
        id: monitorProcess

        command: ["sh", "-c", "cpu=$(awk '/^cpu / { total=0; for (i=2; i<=NF; i++) total += $i; print total, $5+$6; exit }' /proc/stat); "
            + "memory=$(awk '/MemTotal:/ { total=$2 } /MemAvailable:/ { available=$2 } END { print total, available }' /proc/meminfo); "
            + "uptime=$(awk '{ print int($1) }' /proc/uptime); "
            + "cpu_temp=$(sensors 2>/dev/null | awk '/Package id 0:/ { value=$4; found=1; print value; exit } /^Tctl:/ { tctl=$2 } /^CPU:/ { cpu=$2 } END { if (!found) if (tctl != \"\") print tctl; else if (cpu != \"\") print cpu }' | sed 's/[^0-9.]//g'); "
            + "gpu_temp=$(nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits 2>/dev/null | head -n 1); "
            + "if [ -z \"$gpu_temp\" ]; then gpu_temp=$(sensors 2>/dev/null | awk '/^Video:/ { print $2; exit }' | sed 's/[^0-9.]//g'); fi; "
            + "printf 'cpu=%s\\nmemory=%s\\nuptime=%s\\ncpu_temp=%s\\ngpu_temp=%s\\n' \"$cpu\" \"$memory\" \"$uptime\" \"$cpu_temp\" \"$gpu_temp\""]

        stdout: StdioCollector {
            onStreamFinished: batteryPopup.updateMonitor(text)
        }
    }

    Timer {
        interval: 3000
        repeat: true
        running: batteryPopup.visible
        onTriggered: batteryPopup.refreshMonitor()
    }

    Rectangle {
        id: monitorCard

        implicitWidth: 360
        implicitHeight: monitorContent.implicitHeight + 28
        radius: 18
        color: colors.surface_container
        border.color: colors.outline_variant
        border.width: 2

        ColumnLayout {
            id: monitorContent

            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                Repeater {
                    model: [0, 1, 2]

                    delegate: ColumnLayout {
                        id: gaugeDelegate

                        required property int modelData
                        readonly property string gaugeLabel: modelData === 0 ? "Cpu Usage"
                            : modelData === 1 ? "Gpu Temp" : "Memory"
                        readonly property string gaugeValue: modelData === 0
                            ? batteryPopup.cpuLoad < 0 ? "—" : Math.round(batteryPopup.cpuLoad) + "%"
                            : modelData === 1
                                ? batteryPopup.gpuTemperatureValue < 0 ? "—" : Math.round(batteryPopup.gpuTemperatureValue) + "°"
                                : batteryPopup.memoryValue
                        readonly property string gaugeUnit: modelData === 2 ? "GiB" : ""
                        readonly property real gaugeProgress: modelData === 0
                            ? batteryPopup.cpuLoad < 0 ? 0 : batteryPopup.cpuLoad / 100
                            : modelData === 1
                                ? batteryPopup.gpuTemperatureValue < 0 ? 0 : batteryPopup.gpuTemperatureValue / 100
                                : batteryPopup.memoryPercent / 100
                        readonly property color gaugeColor: modelData === 0 ? colors.primary
                            : modelData === 1 ? colors.tertiary : colors.secondary
                        Layout.preferredWidth: 108
                        Layout.minimumWidth: 108
                        Layout.maximumWidth: 108
                        spacing: 4

                        Item {
                            Layout.alignment: Qt.AlignHCenter
                            implicitWidth: 72
                            implicitHeight: 72

                            Shape {
                                anchors.fill: parent

                                ShapePath {
                                    strokeColor: colors.outline_variant
                                    strokeWidth: 4
                                    capStyle: ShapePath.RoundCap
                                    fillColor: "transparent"

                                    PathAngleArc {
                                        centerX: 36
                                        centerY: 36
                                        radiusX: 32
                                        radiusY: 32
                                        startAngle: -90
                                        sweepAngle: 360
                                    }
                                }

                                ShapePath {
                                    strokeColor: gaugeDelegate.gaugeColor
                                    strokeWidth: 4
                                    capStyle: ShapePath.RoundCap
                                    fillColor: "transparent"

                                    PathAngleArc {
                                        centerX: 36
                                        centerY: 36
                                        radiusX: 32
                                        radiusY: 32
                                        startAngle: -90
                                        sweepAngle: 360 * Math.max(0, Math.min(1, gaugeDelegate.gaugeProgress))
                                    }
                                }
                            }

                            Column {
                                anchors.centerIn: parent
                                spacing: -1

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: gaugeDelegate.gaugeValue
                                    font.family: "SF Pro Text"
                                    font.styleName: "Medium"
                                    font.bold: true
                                    font.pixelSize: 16
                                    color: colors.on_surface_variant
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    visible: gaugeDelegate.gaugeUnit.length > 0
                                    text: gaugeDelegate.gaugeUnit
                                    font.family: "SF Pro Text"
                                    font.styleName: "Medium"
                                    font.bold: true
                                    font.pixelSize: 16
                                    color: colors.on_surface_variant
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: gaugeDelegate.gaugeLabel
                            wrapMode: Text.NoWrap
                            horizontalAlignment: Text.AlignHCenter
                            font.family: "SF Pro Text"
                            font.styleName: "Medium"
                            font.bold: true
                            font.pixelSize: 16
                            color: colors.on_surface_variant
                        }

                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: colors.outline_variant
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Cpu Temp"
                    font.family: "SF Pro Text"
                    font.styleName: "Medium"
                    font.bold: true
                    font.pixelSize: 16
                    color: colors.on_surface_variant
                }

                Text {
                    Layout.fillWidth: true
                    text: batteryPopup.cpuTemperature
                    horizontalAlignment: Text.AlignRight
                    font.family: "SF Pro Text"
                    font.styleName: "Medium"
                    font.bold: true
                    font.pixelSize: 16
                    color: colors.on_surface_variant
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Mem Percent"
                    font.family: "SF Pro Text"
                    font.styleName: "Medium"
                    font.bold: true
                    font.pixelSize: 16
                    color: colors.on_surface_variant
                }

                Text {
                    Layout.fillWidth: true
                    text: Math.round(batteryPopup.memoryPercent) + "%"
                    horizontalAlignment: Text.AlignRight
                    font.family: "SF Pro Text"
                    font.styleName: "Medium"
                    font.bold: true
                    font.pixelSize: 16
                    color: colors.on_surface_variant
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Uptime"
                    font.family: "SF Pro Text"
                    font.styleName: "Medium"
                    font.bold: true
                    font.pixelSize: 16
                    color: colors.on_surface_variant
                }

                Text {
                    Layout.fillWidth: true
                    text: batteryPopup.systemUptime
                    horizontalAlignment: Text.AlignRight
                    font.family: "SF Pro Text"
                    font.styleName: "Medium"
                    font.bold: true
                    font.pixelSize: 16
                    color: colors.on_surface_variant
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Battery"
                    font.family: "SF Pro Text"
                    font.styleName: "Medium"
                    font.bold: true
                    font.pixelSize: 16
                    color: colors.on_surface_variant
                }

                Text {
                    Layout.fillWidth: true
                    text: {
                        if (batteryModule.isCharging)
                            return batteryModule.batteryPercentage + "% · " + batteryModule.timeToFull + " until full";
                        if (batteryModule.isFull)
                            return batteryModule.batteryPercentage + "% · full";
                        return batteryModule.batteryPercentage + "% · " + batteryModule.timeToEmpty + " remaining";
                    }
                    horizontalAlignment: Text.AlignRight
                    font.family: "SF Pro Text"
                    font.styleName: "Medium"
                    font.bold: true
                    font.pixelSize: 16
                    color: colors.on_surface_variant
                }
            }
        }
    }
}
