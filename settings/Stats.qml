pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// CPU, memory and temperature readings, with about a minute of history each.
Singleton {
    id: root

    readonly property int samples: 40
    readonly property int intervalMs: 1500

    property int cpu: 0        // %
    property int cpuTemp: 0    // °C
    property int gpuTemp: 0
    property int mem: 0        // %
    property int memUsedGb: 0
    property int memTotalGb: 0

    property var cpuHistory: []
    property var cpuTempHistory: []
    property var gpuTempHistory: []
    property var memHistory: []

    property var lastCpu: null // [total, idle] jiffies at the previous sample

    function push(list, value) {
        return list.concat(value).slice(-samples);
    }

    // One line per sample: cpu total jiffies, idle jiffies, MemTotal kB, MemAvailable kB,
    // CPU package temperature in millidegrees.
    Process {
        running: true
        command: ["sh", "-c", `
            for h in /sys/class/hwmon/hwmon*; do
                read -r name < "$h/name"
                [ "$name" = coretemp ] && temp="$h/temp1_input"
            done
            while :; do
                read -r _ u n s i io irq sirq st _ < /proc/stat
                while read -r key value _; do
                    case $key in MemTotal:) mt=$value ;; MemAvailable:) ma=$value ;; esac
                done < /proc/meminfo
                ct=0
                [ -n "$temp" ] && read -r ct < "$temp"
                echo "$((u + n + s + i + io + irq + sirq + st)) $((i + io)) $mt $ma $ct"
                sleep ${root.intervalMs / 1000}
            done
        `]
        stdout: SplitParser {
            onRead: line => {
                const [total, idle, memTotal, memAvailable, temp] = line.split(" ").map(Number);
                if (root.lastCpu && total > root.lastCpu[0]) {
                    const busy = 1 - (idle - root.lastCpu[1]) / (total - root.lastCpu[0]);
                    root.cpu = Math.round(busy * 100);
                    root.cpuHistory = root.push(root.cpuHistory, root.cpu);
                }
                root.lastCpu = [total, idle];

                root.mem = Math.round((1 - memAvailable / memTotal) * 100);
                root.memTotalGb = Math.round(memTotal / 1048576);
                root.memUsedGb = Math.round((memTotal - memAvailable) / 1048576);
                root.memHistory = root.push(root.memHistory, root.mem);

                root.cpuTemp = Math.round(temp / 1000);
                root.cpuTempHistory = root.push(root.cpuTempHistory, root.cpuTemp);
            }
        }
    }

    Process {
        running: true
        command: ["nvidia-smi", "--query-gpu=temperature.gpu", "--format=csv,noheader,nounits", "-lms", root.intervalMs]
        stdout: SplitParser {
            onRead: line => {
                root.gpuTemp = parseInt(line);
                root.gpuTempHistory = root.push(root.gpuTempHistory, root.gpuTemp);
            }
        }
    }
}
