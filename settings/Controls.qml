pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Caffeinate, plus do-not-disturb and notification history, which both belong to dunst.
Singleton {
    id: root

    property bool caffeinate: false   // the bar holds the idle inhibitor
    property bool barVisible: true
    property bool dnd: false
    property var notes: []            // [{ id, title, body }], newest first

    // Runs a dunstctl command (if any), then re-reads dunst's state.
    function dunst(command) {
        reader.exec(["sh", "-c", `${command ? "dunstctl " + command + "; " : ""}dunstctl is-paused; dunstctl history`]);
    }

    function refresh() { dunst(""); }
    function setDnd(on) { dunst("set-paused " + (on ? "true" : "false")); }
    function dismiss(id) { dunst("history-rm " + Number(id)); }
    function clear() { dunst("history-clear"); }

    // qs -c myshell ipc call bar toggle
    IpcHandler {
        target: "bar"

        function toggle(): void { root.barVisible = !root.barVisible; }
    }

    Process {
        id: reader
        stdout: StdioCollector {
            onStreamFinished: {
                const split = text.indexOf("\n");
                root.dnd = text.slice(0, split).trim() === "true";
                try {
                    root.notes = JSON.parse(text.slice(split)).data[0].map(n => ({
                        id: n.id.data,
                        title: n.summary.data,
                        body: n.body.data
                    }));
                } catch (e) {
                    root.notes = [];
                }
            }
        }
    }
}
