import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import qs
import qs.bar

// Launch pad: what to do, how much freedom, where to run it.
ColumnLayout {
    id: root

    property string mode: "manual"   // plan | manual | auto
    property int envIndex: 0
    property string project: Agents.projects[0] ?? Agents.home
    property bool worktree: false
    property bool sendWindow: false
    property bool sendClipboard: false
    property string menu             // "env" | "project" | ""

    readonly property var env: Agents.environments[envIndex] ?? Agents.environments[0]
    readonly property string place: env.kind === "ssh" ? env.dir : project
    readonly property string windowTitle: Hyprland.activeToplevel?.title ?? ""
    readonly property string clipboard: Quickshell.clipboardText ?? ""

    signal started

    function start() {
        let prompt = input.text.trim();
        if (prompt === "")
            return;
        if (sendWindow && windowTitle)
            prompt += `\n\nMy focused window is: ${windowTitle}`;
        if (sendClipboard && clipboard)
            prompt += `\n\nMy clipboard holds:\n${clipboard}`;
        Agents.start({ prompt: prompt, cwd: place, mode: mode, env: env, worktree: worktree && env.kind === "local" });
        input.text = "";
        started();
    }

    component Picker: Rectangle {
        property string icon
        property string text
        signal clicked

        Layout.fillWidth: true
        implicitHeight: 44
        radius: 22
        color: Theme.surfaceRaised

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 10

            Icon { path: parent.parent.icon }
            T {
                Layout.fillWidth: true
                text: parent.parent.text
                elide: Text.ElideMiddle
                font.weight: Font.DemiBold
            }
            Icon { path: "M7 10l5 5 5-5" }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    component Tile: Rectangle {
        property bool on
        property string icon
        property string title
        property string detail
        readonly property color ink: on ? Theme.onAccent : Theme.foreground
        signal clicked

        Layout.fillWidth: true
        implicitHeight: 60
        radius: 18
        color: on ? Theme.accent : Theme.surfaceRaised

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 12

            Icon {
                width: 20
                height: 20
                path: parent.parent.icon
                color: parent.parent.ink
            }

            Column {
                Layout.fillWidth: true
                spacing: 1

                T {
                    text: parent.parent.parent.title
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: parent.parent.parent.ink
                }
                T {
                    width: parent.width
                    text: parent.parent.parent.detail
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: parent.parent.parent.ink
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    spacing: 16

    Heading {
        Layout.fillWidth: true
        title: "New job"
        sub: "in " + Agents.tilde(root.place) + ", on " + root.env.name
    }

    // Composer
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: composer.implicitHeight + 12
        radius: 22
        color: Theme.background
        border.color: Theme.comment

        ColumnLayout {
            id: composer
            x: 6
            y: 6
            width: parent.width - 12
            spacing: 0

            Item {
                Layout.fillWidth: true
                implicitHeight: 92

                T {
                    x: 14
                    y: 10
                    visible: input.text === ""
                    text: "What should Claude do?"
                    font.pixelSize: 15
                    color: Theme.muted
                }

                TextEdit {
                    id: input
                    anchors.fill: parent
                    anchors.margins: 10
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    clip: true
                    wrapMode: TextEdit.Wrap
                    font.family: Theme.fontText
                    font.pixelSize: 15
                    color: Theme.foreground
                    selectionColor: Theme.selected
                    // Tab would otherwise type a tab character here.
                    Keys.onTabPressed: Agents.cycleView(1)
                    Keys.onBacktabPressed: Agents.cycleView(-1)
                    // Enter starts the job; Shift+Enter adds a line.
                    Keys.onReturnPressed: event => {
                        if (event.modifiers & Qt.ShiftModifier)
                            event.accepted = false;
                        else
                            root.start();
                    }
                }
            }

            RowLayout {
                spacing: 12

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 36
                    radius: 18
                    color: Theme.surface

                    RowLayout {
                        anchors.fill: parent
                        spacing: 2
                        uniformCellSizes: true

                        Repeater {
                            model: [
                                { mode: "plan", label: "Plan first" },
                                { mode: "manual", label: "Ask me" },
                                { mode: "auto", label: "Auto" }
                            ]

                            Rectangle {
                                required property var modelData
                                readonly property bool on: root.mode === modelData.mode

                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 18
                                color: on ? Theme.currentLine : "transparent"

                                T {
                                    anchors.centerIn: parent
                                    text: parent.modelData.label
                                    font.weight: Font.DemiBold
                                    color: parent.on ? Theme.foreground : Theme.muted
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: root.mode = parent.modelData.mode
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    implicitWidth: 44
                    implicitHeight: 44
                    radius: 22
                    color: Theme.accent

                    Icon {
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        path: "M12 19V5M6 11l6-6 6 6"
                        color: Theme.onAccent
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.start()
                    }
                }
            }
        }
    }

    // Where to run
    ColumnLayout {
        spacing: 8

        RowLayout {
            spacing: 8
            uniformCellSizes: true

            Picker {
                icon: root.env.kind === "local" ? "M4 5h16v11H4zM9 20h6M12 16v4" : "M5 4h14v6H5zM5 14h14v6H5zM8.5 7h.01M8.5 17h.01"
                text: root.env.name
                onClicked: root.menu = root.menu === "env" ? "" : "env"
            }

            Picker {
                icon: "M4 6h6l2 2.5h8V18H4z"
                text: Agents.tilde(root.place)
                onClicked: root.menu = root.menu === "project" || root.env.kind === "ssh" ? "" : "project"
            }
        }

        Rectangle {
            readonly property var options: root.menu === "env" ? Agents.environments.map(e => e.name)
                : Agents.projects.map(p => Agents.tilde(p))

            Layout.fillWidth: true
            visible: root.menu !== ""
            implicitHeight: Math.min(options.length, 6) * 44 + 12
            radius: 18
            color: Theme.background
            border.color: Theme.comment

            ListView {
                anchors.fill: parent
                anchors.margins: 6
                clip: true
                model: parent.options

                delegate: Rectangle {
                    required property string modelData
                    required property int index
                    readonly property bool on: root.menu === "env" ? index === root.envIndex : Agents.projects[index] === root.project

                    width: ListView.view.width
                    height: 44
                    radius: 12
                    color: on ? Theme.selected : "transparent"

                    T {
                        x: 12
                        width: parent.width - 24
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.modelData
                        elide: Text.ElideMiddle
                        font.pixelSize: 14
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (root.menu === "env")
                                root.envIndex = parent.index;
                            else
                                root.project = Agents.projects[parent.index];
                            root.menu = "";
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.leftMargin: 14
            implicitHeight: Theme.pillHeight

            T {
                Layout.fillWidth: true
                text: root.env.kind === "ssh" ? "Runs over SSH, on the files there." : "The computer stays awake until it finishes."
                color: Theme.muted
            }

            T {
                visible: root.env.kind === "local"
                text: "Worktree"
                font.weight: Font.Medium
            }

            Rectangle {
                visible: root.env.kind === "local"
                implicitWidth: 36
                implicitHeight: 20
                radius: 10
                color: root.worktree ? Theme.accent : Theme.comment

                Rectangle {
                    x: root.worktree ? 18 : 2
                    y: 2
                    width: 16
                    height: 16
                    radius: 8
                    color: Theme.foreground
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.worktree = !root.worktree
                }
            }
        }
    }

    ColumnLayout {
        spacing: 8

        Text {
            text: "Send along"
            font.family: Theme.fontDisplay
            font.pixelSize: 16
            font.weight: Font.DemiBold
            color: Theme.foreground
        }

        RowLayout {
            spacing: 8
            uniformCellSizes: true

            Tile {
                on: root.sendWindow
                icon: "M4 5h16v14H4zM4 9h16"
                title: "Focused window"
                detail: root.windowTitle || "None"
                onClicked: root.sendWindow = !root.sendWindow
            }

            Tile {
                on: root.sendClipboard
                icon: "M8 5h8v3H8zM8 6H6v14h12V6h-2"
                title: "Clipboard"
                detail: root.clipboard ? root.clipboard.split("\n").length + " lines" : "Empty"
                onClicked: root.sendClipboard = !root.sendClipboard
            }
        }
    }

    ColumnLayout {
        spacing: 8

        Text {
            text: "Suggested"
            font.family: Theme.fontDisplay
            font.pixelSize: 16
            font.weight: Font.DemiBold
            color: Theme.foreground
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: suggestions.implicitHeight + 8
            radius: 18
            color: Theme.surfaceRaised

            Column {
                id: suggestions
                y: 4
                width: parent.width

                Repeater {
                    model: ["Review my uncommitted changes", "Tidy up and write the commit", "Explain what is on my clipboard"]

                    Item {
                        required property string modelData
                        width: parent.width
                        height: 44

                        T {
                            x: 16
                            anchors.verticalCenter: parent.verticalCenter
                            text: parent.modelData
                            font.pixelSize: 14
                            font.weight: Font.Medium
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: input.text = parent.modelData
                        }
                    }
                }
            }
        }
    }
}
