pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs
import "Fuzzy.js" as Fuzzy

// Keyboard launcher with three tabs: Apps, Terminal (files and folders) and
// Custom (shortcuts from launcher.json). Toggle it with
//   qs -c myshell ipc call launcher toggle
PanelWindow {
    id: root

    // The terminal the Terminal tab opens, and its flag for the starting directory.
    readonly property string terminal: "ghostty"
    readonly property string terminalDirFlag: "--working-directory="

    readonly property string home: Quickshell.env("HOME")
    readonly property string configFile: (Quickshell.env("XDG_CONFIG_HOME") || home + "/.config") + "/quickshell/launcher.json"

    readonly property var tabs: ["apps", "term", "custom"]
    readonly property var kinds: ["all", "dirs", "files"]
    property string tab: "apps"
    property string kind: "all"   // what the Terminal tab lists
    property var path: []         // folder names leading to the open Custom folder
    property var tree: []         // parsed launcher.json
    property alias query: input.text
    property int sel: 0

    readonly property bool deep: tab === "custom" && path.length > 0
    readonly property var rows: tab === "apps" ? Fuzzy.rank(query, apps) : tab === "term" ? pathRows() : customRows()
    readonly property int current: Math.max(0, Math.min(sel, rows.length - 1))
    readonly property var cur: rows[current] ?? null

    readonly property var apps: Array.from(DesktopEntries.applications.values).filter(e => !e.noDisplay).map(e => ({
                text: e.name,
                dim: 0,
                icon: icon(e.icon, "application-x-executable"),
                side: e.genericName || e.comment,
                foot: e.execString,
                entry: e
            })).sort((a, b) => a.text.localeCompare(b.text))

    function icon(name, fallback) {
        if (name && name.startsWith("/")) return "file://" + name;
        // Checked lookups give "" (no image) rather than a missing-texture tile.
        return (name && Quickshell.iconPath(name, true)) || Quickshell.iconPath(fallback, true);
    }

    function pathRows() {
        return paths.results.map(p => {
            const text = "~/" + p, isDir = p.endsWith("/");
            const dim = text.replace(/\/$/, "").lastIndexOf("/") + 1;
            const dir = isDir ? text : text.slice(0, dim);
            const parts = dir.replace(/\/$/, "").split("/");
            const row = {
                text: text,
                dim: dim,
                icon: icon(isDir ? "folder" : "text-x-generic", "text-x-generic"),
                side: "",
                mono: true,
                dir: home + dir.slice(1),
                foot: terminal + " " + terminalDirFlag + (parts.length > 3 ? "…/" + parts.slice(-2).join("/") : dir)
            };
            row.hit = query.trim() ? Fuzzy.hits(query, row) : null;
            return row;
        });
    }

    // The folder that `path` points at; names that no longer exist are skipped.
    function level(names) {
        let at = tree;
        for (const name of names) {
            const f = at.find(n => n.name === name && Array.isArray(n.items));
            if (f) at = f.items;
        }
        return at;
    }

    function customRows() {
        const node = (n, trail) => {
            const pre = trail.length ? trail.join(" / ") + " / " : "";
            const folder = Array.isArray(n.items);
            return {
                text: pre + n.name,
                dim: pre.length,
                icon: icon(n.icon, folder ? "folder" : "application-x-executable"),
                folder: folder,
                side: folder ? String(n.items.length) : "",
                foot: folder ? n.items.length + " items" : n.run ?? "",
                run: n.run,
                to: path.concat(trail, n.name)
            };
        };
        const named = ns => ns.filter(n => n && typeof n.name === "string");
        const all = (ns, trail) => named(ns).reduce((out, n) => out.concat([node(n, trail)], Array.isArray(n.items) ? all(n.items, trail.concat(n.name)) : []), []);
        const here = named(level(path));
        return query.trim() ? Fuzzy.rank(query, all(here, [])) : here.map(n => node(n, []));
    }

    function show() {
        const monitor = Hyprland.focusedMonitor;
        for (const s of Quickshell.screens)
            if (monitor && s.name === monitor.name) screen = s;
        goTab("apps");
        visible = true;
        input.forceActiveFocus();
    }

    function goTab(t) {
        tab = t;
        path = [];
        query = "";
        sel = 0;
    }

    function open(row) {
        if (!row) return;
        if (row.folder) {
            path = row.to;
            query = "";
            sel = 0;
            return;
        }
        if (row.entry && row.entry.runInTerminal)
            Quickshell.execDetached({ command: [terminal, "-e"].concat(row.entry.command), workingDirectory: row.entry.workingDirectory });
        else if (row.entry)
            row.entry.execute();
        else if (row.dir)
            Quickshell.execDetached([terminal, terminalDirFlag + row.dir]);
        else if (row.run)
            Quickshell.execDetached(["sh", "-c", row.run]);
        visible = false;
    }

    // Leave the open Custom folder, landing on it in its parent.
    function up() {
        if (!deep) return;
        const left = path[path.length - 1];
        path = path.slice(0, -1);
        query = "";
        sel = Math.max(0, level(path).findIndex(n => n.name === left));
    }

    function nextKind() {
        kind = kinds[(kinds.indexOf(kind) + 1) % 3];
        sel = 0;
    }

    // Returns whether the key was used; anything else goes to the text input.
    function key(k, mods, cursorAtEnd) {
        const ctrl = mods & Qt.ControlModifier, n = rows.length;
        if (k === Qt.Key_Down || (ctrl && (k === Qt.Key_N || k === Qt.Key_J)))
            sel = n ? (current + 1) % n : 0;
        else if (k === Qt.Key_Up || (ctrl && (k === Qt.Key_P || k === Qt.Key_K)))
            sel = n ? (current - 1 + n) % n : 0;
        else if (k === Qt.Key_Return || k === Qt.Key_Enter)
            open(cur);
        else if (k === Qt.Key_Backtab || (k === Qt.Key_Tab && (mods & Qt.ShiftModifier)))
            goTab(tabs[(tabs.indexOf(tab) + 2) % 3]);
        else if (k === Qt.Key_Tab)
            goTab(tabs[(tabs.indexOf(tab) + 1) % 3]);
        else if (ctrl && k === Qt.Key_Slash && tab === "term")
            nextKind();
        else if (k === Qt.Key_Right && cur && cur.folder && cursorAtEnd)
            open(cur);
        else if ((k === Qt.Key_Left || k === Qt.Key_Backspace) && query === "" && deep)
            up();
        else if (k === Qt.Key_Escape) {
            if (query !== "") query = "";
            else if (deep) up();
            else visible = false;
        } else
            return false;
        return true;
    }

    visible: false
    color: "transparent"
    implicitWidth: Theme.launcherWidth
    implicitHeight: panel.implicitHeight
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    onQueryChanged: sel = 0
    onCurrentChanged: list.positionViewAtIndex(current, ListView.Contain)
    onRowsChanged: list.positionViewAtIndex(current, ListView.Contain)

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            if (root.visible) root.visible = false;
            else root.show();
        }
    }

    PathSearch {
        id: paths
        active: root.visible && root.tab === "term"
        query: root.query
        kind: root.kind
    }

    FileView {
        path: root.configFile
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoadFailed: root.tree = []
        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                root.tree = Array.isArray(parsed) ? parsed : [];
            } catch (e) {
                root.tree = [];
            }
        }
    }

    component TabButton: Rectangle {
        id: button

        required property string name
        required property string label
        readonly property bool on: root.tab === name

        implicitWidth: tabLabel.implicitWidth + 28
        implicitHeight: Theme.pillHeight
        radius: Theme.pillRadius
        color: on ? Theme.selected : "transparent"

        Text {
            id: tabLabel
            anchors.centerIn: parent
            text: button.label
            color: button.on ? Theme.foreground : Theme.muted
            font.family: Theme.fontText
            font.pixelSize: Theme.fontSize
            font.weight: Font.DemiBold
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.goTab(button.name)
        }
    }

    Rectangle {
        id: panel

        anchors.fill: parent
        implicitHeight: column.implicitHeight
        radius: Theme.panelRadius
        color: Theme.surface

        ColumnLayout {
            id: column

            anchors.fill: parent
            spacing: 0

            // Search row
            RowLayout {
                Layout.preferredHeight: Theme.launcherHeaderHeight
                Layout.leftMargin: 22
                Layout.rightMargin: 16
                spacing: 12

                Glyph {
                    path: "M11 4.5a6.5 6.5 0 1 0 0 13 6.5 6.5 0 0 0 0-13zM16 16l4.5 4.5"
                    color: Theme.muted
                    size: 18
                }

                Repeater {
                    model: root.path

                    Rectangle {
                        id: crumb

                        required property string modelData
                        required property int index

                        implicitWidth: crumbLabel.implicitWidth + 24
                        implicitHeight: Theme.pillHeight
                        radius: Theme.pillRadius
                        color: Theme.surfaceRaised

                        Text {
                            id: crumbLabel
                            anchors.centerIn: parent
                            text: crumb.modelData
                            color: Theme.foreground
                            font.family: Theme.fontText
                            font.pixelSize: Theme.fontSize
                            font.weight: Font.DemiBold
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.path = root.path.slice(0, crumb.index + 1);
                                root.query = "";
                            }
                        }
                    }
                }

                TextInput {
                    id: input

                    Layout.fillWidth: true
                    clip: true
                    focus: true
                    color: Theme.foreground
                    selectionColor: Theme.comment
                    selectedTextColor: Theme.foreground
                    font.family: Theme.fontText
                    font.pixelSize: Theme.launcherQuerySize
                    font.weight: Font.Medium

                    Keys.onPressed: event => event.accepted = root.key(event.key, event.modifiers, cursorPosition === length)

                    Text {
                        visible: input.text === ""
                        text: root.tab === "apps" ? "Open an app" : root.tab === "term" ? "Find a file or folder" : root.deep ? "Search in here" : "Search all shortcuts"
                        color: Theme.muted
                        font: input.font
                    }
                }

                Row {
                    spacing: 2

                    TabButton { name: "apps"; label: "Apps" }
                    TabButton { name: "term"; label: "Terminal" }
                    TabButton { name: "custom"; label: "Custom" }
                }
            }

            // Results
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: Theme.launcherRows * Theme.launcherRowHeight + 2 * Theme.launcherListPadding

                Rectangle { width: parent.width; height: 1; color: Theme.surfaceRaised }
                Rectangle { width: parent.width; height: 1; color: Theme.surfaceRaised; anchors.bottom: parent.bottom }

                ListView {
                    id: list

                    anchors.fill: parent
                    anchors.margins: Theme.launcherListPadding
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: root.rows

                    delegate: ResultRow {
                        required property var modelData
                        required property int index

                        width: list.width
                        row: modelData
                        selected: index === root.current
                        onClicked: {
                            root.sel = index;
                            root.open(modelData);
                        }
                    }
                }

                Text {
                    visible: root.rows.length === 0
                    x: Theme.launcherListPadding + 14
                    y: Theme.launcherListPadding + 14
                    text: "Nothing matches that here."
                    color: Theme.muted
                    font.family: Theme.fontText
                    font.pixelSize: Theme.launcherPathSize
                }

                // Scroll thumb
                Rectangle {
                    readonly property real track: parent.height - 24

                    visible: list.visibleArea.heightRatio < 1
                    anchors.right: parent.right
                    anchors.rightMargin: 3
                    y: 12 + track * list.visibleArea.yPosition
                    width: 3
                    height: track * list.visibleArea.heightRatio
                    radius: 2
                    color: Theme.comment
                }
            }

            // Footer: what Enter will run, and the keys
            RowLayout {
                Layout.preferredHeight: Theme.launcherFooterHeight
                Layout.leftMargin: 22
                Layout.rightMargin: 16
                spacing: 16

                Text {
                    Layout.fillWidth: true
                    Layout.rightMargin: 4
                    text: root.cur ? root.cur.foot : ""
                    elide: Text.ElideRight
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.launcherFootSize
                }

                KeyHint {
                    visible: root.tab === "term"
                    key: "Ctrl /"
                    label: root.kind === "all" ? "Files and folders" : root.kind === "dirs" ? "Folders only" : "Files only"

                    TapHandler {
                        onTapped: root.nextKind()
                    }
                }

                KeyHint {
                    visible: root.deep
                    key: "←"
                    label: "Back"
                }

                KeyHint {
                    key: "Enter"
                    label: root.cur && root.cur.folder ? "Open folder" : root.tab === "term" ? "Open terminal" : root.tab === "custom" ? "Run" : "Open"
                }
            }
        }
    }
}
