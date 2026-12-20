pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Default sink volume. This machine runs PulseAudio itself (PipeWire has no audio
// nodes here), so it goes through pactl rather than Quickshell's PipeWire service.
Singleton {
    id: root

    property int percent: 0
    property bool muted: false
    readonly property string label: muted ? "Muted" : percent + "%"
    readonly property string icon: "M11 5 6.5 9H3v6h3.5L11 19z" + (muted || percent === 0
        ? "M15.5 9.5l5 5M20.5 9.5l-5 5"
        : "M15 9a4.2 4.2 0 0 1 0 6M18 6a8.5 8.5 0 0 1 0 12")

    function pactl(args) {
        Quickshell.execDetached(["pactl", ...args]);
    }

    function toggleMute() {
        pactl(["set-sink-mute", "@DEFAULT_SINK@", "toggle"]);
    }

    function setPercent(value) {
        const v = Math.max(0, Math.min(100, Math.round(value)));
        if (muted)
            pactl(["set-sink-mute", "@DEFAULT_SINK@", "0"]);
        if (v !== percent || muted)
            pactl(["set-sink-volume", "@DEFAULT_SINK@", v + "%"]);
    }

    // Prints the volume and mute state now and again after every sink/server change.
    Process {
        running: true
        environment: ({ LC_ALL: "C" })
        command: ["sh", "-c", `
            state() {
                pactl get-sink-volume @DEFAULT_SINK@ | grep -o '[0-9]*%' | head -n 1
                pactl get-sink-mute @DEFAULT_SINK@
            }
            state
            pactl subscribe | grep --line-buffered -E "on (sink|server) " | while read -r _; do state; done
        `]
        stdout: SplitParser {
            onRead: line => {
                if (line.startsWith("Mute:"))
                    root.muted = line.endsWith("yes");
                else if (line.endsWith("%"))
                    root.percent = parseInt(line);
            }
        }
    }
}
