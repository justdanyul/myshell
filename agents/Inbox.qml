import QtQuick
import QtQuick.Layouts
import qs

ColumnLayout {
    id: root

    // "-" means the user closed everything; otherwise the picked item, or the first.
    property string picked
    readonly property string openKey: picked === "-" ? ""
        : Agents.inbox.some(i => i.key === picked) ? picked : (Agents.inbox[0]?.key ?? "")
    property int openJob: -1
    readonly property var running: Agents.jobs.filter(j => j.status === "working" || j.status === "waiting")

    signal showProcess(string key)

    spacing: 16

    Heading {
        Layout.fillWidth: true
        title: Agents.inbox.length === 0 ? "All clear"
            : Agents.inbox.length === 1 ? "1 needs you" : Agents.inbox.length + " need you"
        sub: root.running.length + " working in the background"
    }

    ColumnLayout {
        visible: Agents.inbox.length > 0
        spacing: 8

        Repeater {
            model: Agents.inbox

            InboxItem {
                required property var modelData
                Layout.fillWidth: true
                item: modelData
                open: root.openKey === modelData.key
                onToggled: root.picked = open ? "-" : modelData.key
            }
        }
    }

    ColumnLayout {
        spacing: 8

        Text {
            text: "Running"
            font.family: Theme.fontDisplay
            font.pixelSize: 16
            font.weight: Font.DemiBold
            color: Theme.foreground
        }

        T {
            visible: root.running.length === 0
            text: "Nothing running. Start one from New job."
            color: Theme.muted
        }

        Rectangle {
            Layout.fillWidth: true
            visible: root.running.length > 0
            implicitHeight: list.implicitHeight + 8
            radius: 18
            color: Theme.surfaceRaised

            ColumnLayout {
                id: list
                y: 4
                width: parent.width
                spacing: 0

                Repeater {
                    model: root.running

                    ColumnLayout {
                        id: entry
                        required property var modelData
                        readonly property bool open: root.openJob === modelData.uid

                        Layout.fillWidth: true
                        spacing: 0

                        Item {
                            Layout.fillWidth: true
                            implicitHeight: 52

                            Rectangle {
                                id: dot
                                x: 26
                                anchors.verticalCenter: parent.verticalCenter
                                width: 8
                                height: 8
                                radius: 4
                                color: entry.modelData.status === "waiting" ? Theme.pink : Theme.cyan
                            }

                            Column {
                                anchors.left: dot.right
                                anchors.leftMargin: 22
                                anchors.right: side.left
                                anchors.rightMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 1

                                T {
                                    text: entry.modelData.name
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                }

                                T {
                                    width: parent.width
                                    text: entry.modelData.activity
                                    elide: Text.ElideRight
                                    maximumLineCount: 1
                                    color: Theme.muted
                                }
                            }

                            T {
                                id: side
                                anchors.right: parent.right
                                anchors.rightMargin: 16
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignRight
                                text: entry.modelData.env.name + "\n" + Agents.since(entry.modelData.startedAt)
                                color: Theme.muted
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.openJob = entry.open ? -1 : entry.modelData.uid
                            }
                        }

                        ColumnLayout {
                            visible: entry.open
                            Layout.leftMargin: 56
                            Layout.rightMargin: 16
                            Layout.bottomMargin: 10
                            spacing: 6

                            Repeater {
                                model: entry.modelData.subs

                                RowLayout {
                                    required property var modelData
                                    spacing: 10

                                    T {
                                        Layout.preferredWidth: 62
                                        text: modelData.kind
                                        elide: Text.ElideRight
                                        font.weight: Font.Medium
                                        color: Theme.cyan
                                    }

                                    T {
                                        Layout.fillWidth: true
                                        text: modelData.what
                                        elide: Text.ElideRight
                                        maximumLineCount: 1
                                        font.family: Theme.fontMono
                                        font.pixelSize: 12
                                    }

                                    T {
                                        text: Agents.since(modelData.at)
                                        color: Theme.muted
                                    }
                                }
                            }

                            Btn {
                                Layout.topMargin: 4
                                implicitHeight: Theme.pillHeight
                                text: "Show in Processes"
                                onClicked: root.showProcess("j" + entry.modelData.uid)
                            }
                        }
                    }
                }
            }
        }
    }
}
