import QtQuick
import QtQuick.Layouts
import qs

// Every claude session on this machine with what runs underneath it.
ColumnLayout {
    id: root

    property string selectedKey
    readonly property var rows: Agents.rows
    readonly property var selected: rows.find(r => r.key === selectedKey) ?? rows[0] ?? null
    property bool composing: false

    signal answerInInbox

    component Cell: T {
        Layout.rightMargin: 16
        horizontalAlignment: Text.AlignRight
        color: Theme.softText
    }

    function base(path) {
        return path.replace(/\/+$/, "").split("/").pop();
    }

    function title(r) {
        return r.job ? r.job.name : r.session ? (r.session.name || base(r.session.cwd)) : r.sub ? r.sub.what : r.proc.args;
    }

    function note(r) {
        if (r.job)
            return r.job.status === "waiting" ? "Waiting for you" : r.job.status === "working" ? r.job.activity
                : r.job.status === "done" ? "Finished" : "Stopped";
        if (r.session)
            return r.session.status === "waiting" ? "Waiting: " + (r.session.waitingFor || "needs you")
                : (r.session.status === "busy" ? "Working" : "Idle") + " in " + Agents.tilde(r.session.cwd);
        return r.sub ? r.sub.kind : "pid " + r.proc.pid;
    }

    function dot(r) {
        if (r.job)
            return ({ waiting: Theme.pink, working: Theme.cyan, done: Theme.green, failed: Theme.hot })[r.job.status];
        if (r.session)
            return r.session.status === "waiting" ? Theme.pink : r.session.status === "busy" ? Theme.cyan : "transparent";
        return r.sub || r.proc.cpu > 0 ? Theme.cyan : "transparent";
    }

    function age(r) {
        return r.job ? Agents.since(r.job.startedAt) : r.session ? Agents.since(r.session.startedAt)
            : r.sub ? Agents.since(r.sub.at) : Agents.duration(r.proc.seconds);
    }

    function detail(r) {
        return r.job ? r.job.log.filter(l => l !== "").slice(-4).join("\n")
            : r.session ? Agents.tilde(r.session.cwd) : r.sub ? r.sub.what : r.proc.args;
    }

    spacing: 16
    onSelectedChanged: composing = false

    Heading {
        readonly property var heads: root.rows.filter(r => r.depth === 0)
        readonly property var live: root.rows.filter(r => r.proc)

        Layout.fillWidth: true
        title: root.rows.length === 1 ? "1 process" : root.rows.length + " processes"
        sub: `${heads.length} sessions using ${live.reduce((sum, r) => sum + r.proc.cpu, 0)}% CPU and ${Agents.memory(live.reduce((sum, r) => sum + r.proc.rssKb, 0))}`
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: table.implicitHeight + 8
        radius: 18
        color: Theme.surfaceRaised
        clip: true

        ColumnLayout {
            id: table
            width: parent.width
            spacing: 0

            RowLayout {
                Layout.topMargin: 6
                implicitHeight: 30
                spacing: 0

                T {
                    Layout.fillWidth: true
                    Layout.leftMargin: 16
                    text: "Process"
                    font.weight: Font.Medium
                    color: Theme.muted
                }
                Cell { Layout.preferredWidth: 62; text: "Running"; font.weight: Font.Medium; color: Theme.muted }
                Cell { Layout.preferredWidth: 46; text: "CPU"; font.weight: Font.Medium; color: Theme.muted }
                Cell { Layout.preferredWidth: 70; text: "Memory"; font.weight: Font.Medium; color: Theme.muted }
            }

            Repeater {
                model: root.rows

                Rectangle {
                    id: row
                    required property var modelData
                    required property int index

                    Layout.fillWidth: true
                    implicitHeight: Theme.agentsRowHeight
                    color: root.selected?.key === modelData.key ? Theme.selected : "transparent"

                    // Line between one session's block and the next.
                    Rectangle {
                        visible: row.modelData.depth === 0 && row.index > 0
                        width: parent.width
                        height: 1
                        color: Theme.currentLine
                    }

                    RowLayout {
                        anchors.fill: parent
                        spacing: 0

                        Row {
                            Layout.leftMargin: 16
                            Layout.fillHeight: true
                            spacing: 0

                            Repeater {
                                model: row.modelData.depth

                                Item {
                                    width: 19
                                    height: parent.height

                                    Rectangle {
                                        x: 3
                                        width: 2
                                        height: parent.height
                                        color: Theme.comment
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.rightMargin: 10
                            implicitWidth: 8
                            implicitHeight: 8
                            radius: 4
                            color: root.dot(row.modelData)
                            border.width: 2
                            border.color: color.a > 0 ? color : Theme.dim
                        }

                        Column {
                            Layout.fillWidth: true
                            spacing: 1

                            T {
                                readonly property bool mono: !!row.modelData.proc && row.modelData.depth > 0
                                    || !!row.modelData.sub && row.modelData.sub.kind !== "Subagent"
                                width: parent.width
                                text: root.title(row.modelData)
                                elide: Text.ElideRight
                                maximumLineCount: 1
                                font.family: mono ? Theme.fontMono : Theme.fontText
                                font.pixelSize: mono ? 13 : 14
                                font.weight: mono ? Font.Medium : Font.DemiBold
                            }

                            T {
                                width: parent.width
                                text: root.note(row.modelData)
                                elide: Text.ElideRight
                                maximumLineCount: 1
                                color: (row.modelData.job ?? row.modelData.session)?.status === "waiting" ? Theme.waitingText : Theme.muted
                            }
                        }

                        Cell { Layout.preferredWidth: 62; text: root.age(row.modelData) }
                        Cell { Layout.preferredWidth: 46; text: row.modelData.proc ? row.modelData.proc.cpu + "%" : "" }
                        Cell { Layout.preferredWidth: 70; text: row.modelData.proc ? Agents.memory(row.modelData.proc.rssKb) : "" }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedKey = row.modelData.key
                    }
                }
            }
        }
    }

    Rectangle {
        id: card

        readonly property var r: root.selected
        readonly property var job: r?.depth === 0 ? (r.job ?? null) : null

        Layout.fillWidth: true
        visible: r !== null
        implicitHeight: info.implicitHeight + 32
        radius: 18
        color: Theme.surfaceRaised

        ColumnLayout {
            id: info
            x: 16
            y: 16
            width: parent.width - 32
            spacing: 12

            RowLayout {
                spacing: 12

                Text {
                    Layout.fillWidth: true
                    text: card.r ? root.title(card.r) : ""
                    elide: Text.ElideRight
                    font.family: Theme.fontDisplay
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    color: Theme.foreground
                }

                T {
                    text: !card.r ? "" : card.r.job ? "Session on " + card.r.job.env.name
                        : card.r.session ? "Session, " + card.r.session.kind
                        : card.r.sub ? card.r.sub.kind : "Process, pid " + card.r.proc.pid
                    color: Theme.muted
                }
            }

            Mono {
                Layout.fillWidth: true
                maximumLineCount: 4
                text: card.r ? root.detail(card.r) : ""
            }

            RowLayout {
                visible: card.job !== null
                spacing: 8

                Btn {
                    Layout.fillWidth: true
                    visible: card.job?.status === "waiting"
                    text: "Answer in Inbox"
                    look: "primary"
                    onClicked: root.answerInInbox()
                }

                Btn {
                    Layout.fillWidth: true
                    visible: card.job?.status !== "waiting" && card.job?.env.kind === "local" && card.job?.sessionId !== ""
                    text: "Open in terminal"
                    look: "primary"
                    onClicked: Agents.openInTerminal(card.job)
                }

                Btn {
                    Layout.fillWidth: true
                    visible: card.job?.status !== "failed"
                    text: "Send a message"
                    onClicked: root.composing = !root.composing
                }

                Btn {
                    readonly property bool live: card.job?.status === "working" || card.job?.status === "waiting"
                    text: live ? "Stop" : "Remove"
                    look: "danger"
                    onClicked: live ? card.job.stop() : Agents.remove(card.job)
                }
            }

            Btn {
                Layout.fillWidth: true
                visible: !!card.r?.session && card.r.depth === 0 && Agents.inDesktop(card.r.session)
                text: "Open in Claude"
                look: "primary"
                onClicked: Agents.openInDesktop(card.r.session, card.r.session.status === "waiting" ? "needs-input" : "continue")
            }

            Field {
                Layout.fillWidth: true
                visible: card.job !== null && root.composing
                placeholder: "Message for " + (card.job?.name ?? "")
                onSubmitted: text => {
                    card.job.send(text);
                    root.composing = false;
                }
            }
        }
    }
}
