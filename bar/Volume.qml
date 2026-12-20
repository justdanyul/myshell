import Quickshell
import Quickshell.Io
import QtQuick
import qs

// This machine runs PulseAudio itself (PipeWire has no audio nodes here), so the
// default sink is read and changed with pactl rather than Quickshell's PipeWire service.
Pill {
    id: root

    property int percent: 0
    property bool muted: false

    function pactl(args) {
        Quickshell.execDetached(["pactl", ...args]);
    }

    implicitWidth: row.width + 26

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

    Row {
        id: row
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 7

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            path: "M11 5 6.5 9H3v6h3.5L11 19z" + (root.muted || root.percent === 0
                ? "M15.5 9.5l5 5M20.5 9.5l-5 5"
                : "M15 9a4.2 4.2 0 0 1 0 6M18 6a8.5 8.5 0 0 1 0 12")
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.muted ? "Muted" : root.percent + "%"
            font.family: Theme.fontDisplay
            font.pixelSize: Theme.fontSize
            font.weight: Font.DemiBold
            color: Theme.foreground
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.pactl(["set-sink-mute", "@DEFAULT_SINK@", "toggle"])
        onWheel: wheel => {
            const up = wheel.angleDelta.y > 0;
            if (!up || root.percent < 100)
                root.pactl(["set-sink-volume", "@DEFAULT_SINK@", up ? "+5%" : "-5%"]);
        }
    }
}
