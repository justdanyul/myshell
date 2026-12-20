import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs
import qs.bar

PanelWindow {
    id: root

    anchors {
        top: true
        right: true
    }
    // Sits just under the bar, ignoring the space the bar reserves.
    exclusionMode: ExclusionMode.Ignore
    margins {
        top: Theme.barMarginTop + Theme.pillHeight + Theme.barGap
        right: Theme.barMarginSide
    }
    implicitWidth: Theme.agentsWidth
    implicitHeight: Math.min(column.implicitHeight + 2 * Theme.settingsPadding, screen.height - margins.top - Theme.barMarginSide)
    color: "transparent"
    // The text fields need the keyboard.
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    Rectangle {
        anchors.fill: parent
        radius: Theme.panelRadius
        color: Theme.surface
    }

    Flickable {
        anchors.fill: parent
        anchors.margins: Theme.settingsPadding
        contentHeight: column.implicitHeight
        clip: true

        ColumnLayout {
            id: column
            width: parent.width
            spacing: Theme.settingsGap

            // Tabs
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 48
                radius: 24
                color: Theme.surfaceRaised

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 4
                    spacing: 4
                    uniformCellSizes: true

                    Repeater {
                        model: [
                            { view: "inbox", label: "Inbox" },
                            { view: "processes", label: "Processes" },
                            { view: "new", label: "New job" }
                        ]

                        Rectangle {
                            id: tab
                            required property var modelData
                            readonly property bool on: Agents.view === modelData.view

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 20
                            color: on ? Theme.selected : "transparent"

                            Row {
                                anchors.centerIn: parent
                                spacing: 8

                                Rectangle {
                                    visible: tab.modelData.view === "inbox" && Agents.inbox.length > 0
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Math.max(20, count.implicitWidth + 12)
                                    height: 20
                                    radius: 10
                                    color: Theme.pink

                                    Text {
                                        id: count
                                        anchors.centerIn: parent
                                        text: Agents.inbox.length
                                        font.family: Theme.fontDisplay
                                        font.pixelSize: 12
                                        font.weight: Font.Bold
                                        color: Theme.onAccent
                                    }
                                }

                                Icon {
                                    visible: tab.modelData.view === "new"
                                    anchors.verticalCenter: parent.verticalCenter
                                    path: "M12 5v14M5 12h14"
                                    color: label.color
                                }

                                T {
                                    id: label
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: tab.modelData.label
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                    color: tab.on ? Theme.foreground : Theme.softText
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: Agents.view = tab.modelData.view
                            }
                        }
                    }
                }
            }

            Inbox {
                visible: Agents.view === "inbox"
                onShowProcess: key => {
                    processes.selectedKey = key;
                    Agents.view = "processes";
                }
            }

            Processes {
                id: processes
                visible: Agents.view === "processes"
                onAnswerInInbox: Agents.view = "inbox"
            }

            NewJob {
                visible: Agents.view === "new"
                onStarted: Agents.view = "inbox"
            }
        }
    }
}
