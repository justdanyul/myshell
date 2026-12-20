import Quickshell
import Quickshell.Io
import QtQuick

// Files and folders under the home directory: fd lists them, fzf filters and
// ranks. `results` holds paths relative to home, folders ending in "/".
Scope {
    id: root

    property bool active: false
    property string query: ""
    property string kind: "all"  // all | dirs | files
    property var results: []

    readonly property int limit: 200
    readonly property string list: "fd --hidden --exclude .git --exclude node_modules --exclude .cache"
    property int serial: 0

    onActiveChanged: active ? run() : results = []
    onQueryChanged: debounce.restart()
    onKindChanged: debounce.restart()

    function run() {
        if (!active) return;
        const q = query.trim();
        const type = kind === "dirs" ? " --type d" : kind === "files" ? " --type f" : "";
        // Without a query, show the top of the home directory.
        const find = q ? root.list + type + " . | fzf --scheme=path --filter \"$2\" | head -n " + limit
                       : root.list + type + " --max-depth 1 . | sort";
        // exec() stops a search that is still running; the serial on the first
        // line lets us drop the output of one that was overtaken anyway.
        fd.exec(["sh", "-c", "echo \"$1\"; cd; " + find, "sh", String(++serial), q]);
    }

    Timer {
        id: debounce
        interval: 80
        onTriggered: root.run()
    }

    Process {
        id: fd

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n");
                if (lines.shift() === String(root.serial) && root.active)
                    root.results = lines.filter(l => l !== "");
            }
        }
    }
}
