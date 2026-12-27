import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

PopupWindow {
    id: batteryPopup

    property bool isOpen: false
    required property var batteryModule
    property string cpuUsage: "—"
    property string cpuTemperature: "—"
    property string gpuTemperature: "—"
    property string memoryUsage: "—"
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
                cpuUsage = Math.round(100 * (totalDelta - idleDelta) / totalDelta) + "%";
            }
            previousCpuTotal = total;
            previousCpuIdle = idle;
        }

        const memory = values.memory ? values.memory.split(" ").map(Number) : [];
        if (memory.length >= 2 && memory[0] > 0 && memory.every(Number.isFinite)) {
            const usedGiB = (memory[0] - memory[1]) / 1048576;
            const totalGiB = memory[0] / 1048576;
            memoryUsage = usedGiB.toFixed(1) + " / " + totalGiB.toFixed(1) + " GiB ("
                + Math.round(100 * usedGiB / totalGiB) + "%)";
        }

        if (values.cpu_temp && Number.isFinite(Number(values.cpu_temp)))
            cpuTemperature = Math.round(Number(values.cpu_temp)) + "°C";
        if (values.gpu_temp && Number.isFinite(Number(values.gpu_temp)))
            gpuTemperature = Math.round(Number(values.gpu_temp)) + "°C";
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

        implicitWidth: 270
        implicitHeight: monitorContent.implicitHeight + 32
        radius: 18
        color: colors.surface_container
        border.color: colors.outline_variant
        border.width: 2

        ColumnLayout {
            id: monitorContent

            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            Text {
                text: "SYSTEM MONITOR"
                font.family: "SF Pro Text"
                font.styleName: "Bold"
                font.bold: true
                font.pixelSize: 12
                color: colors.primary
                Layout.bottomMargin: 1
            }

            Repeater {
                model: [
                    { label: "GPU TEMP", value: batteryPopup.gpuTemperature },
                    { label: "CPU USAGE", value: batteryPopup.cpuUsage },
                    { label: "CPU TEMP", value: batteryPopup.cpuTemperature },
                    { label: "MEMORY", value: batteryPopup.memoryUsage },
                    { label: "UPTIME", value: batteryPopup.systemUptime }
                ]

                delegate: RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 12

                    Text {
                        text: modelData.label
                        font.family: "SF Pro Text"
                        font.styleName: "Medium"
                        font.pixelSize: 12
                        color: colors.on_surface_variant
                        Layout.fillWidth: true
                    }

                    Text {
                        text: modelData.value
                        font.family: "SF Pro Text"
                        font.styleName: "Semibold"
                        font.bold: true
                        font.pixelSize: 13
                        color: colors.on_surface
                        horizontalAlignment: Text.AlignRight
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: colors.outline_variant
            }

            Text {
                Layout.fillWidth: true
                text: {
                    if (batteryModule.isCharging)
                        return "Battery " + batteryModule.batteryPercentage + "% · " + batteryModule.timeToFull + " until full";
                    if (batteryModule.isFull)
                        return "Battery " + batteryModule.batteryPercentage + "% · full";
                    return "Battery " + batteryModule.batteryPercentage + "% · " + batteryModule.timeToEmpty + " remaining";
                }
                font.family: "SF Pro Text"
                font.styleName: "Medium"
                font.pixelSize: 12
                color: colors.on_surface_variant
            }
        }
    }
}
