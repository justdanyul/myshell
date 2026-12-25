pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Caffeinate, plus do-not-disturb and notification history, which both belong to dunst.
Singleton {
    id: root

    property bool caffeinate: false   // Caffeine.qml holds the idle inhibitor; saved across restarts
    property bool caffeinateRead: false
    property bool barVisible: true
    property bool dnd: false
    property var notes: []            // [{ id, title, body }], newest first

    // Runs a dunstctl command (if any), then re-reads dunst's state.
    function dunst(command) {
        reader.exec(["sh", "-c", `${command ? "dunstctl " + command + "; " : ""}dunstctl is-paused; dunstctl history`]);
    }

    // Saved in the shell's state folder (~/.local/state/quickshell/by-shell/<id>/caffeinate),
    // so a reload or restart keeps it.
    onCaffeinateChanged: {
        if (caffeinateRead)
            Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1" && printf %s "$2" > "$1/caffeinate"',
                "sh", Quickshell.stateDir, caffeinate ? "on" : "off"]);
    }

    FileView {
        path: Quickshell.statePath("caffeinate")
        printErrors: false
        onLoaded: {
            root.caffeinate = text().trim() === "on";
            root.caffeinateRead = true;
        }
        onLoadFailed: root.caffeinateRead = true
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

    // qs -c myshell ipc call caffeinate toggle
    IpcHandler {
        target: "caffeinate"

        function toggle(): void { root.caffeinate = !root.caffeinate; }
        function set(on: bool): void { root.caffeinate = on; }
        function get(): bool { return root.caffeinate; }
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
