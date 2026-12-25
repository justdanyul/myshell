import Quickshell
import QtQuick
import QtQuick.Layouts
import qs
import qs.bar

PanelWindow {
    id: root

    signal closeRequested
    property bool powerOpen: false

    function tempLook(value) {
        return value >= Theme.hotAt ? { note: "Hot", line: Theme.hot, noteColor: Theme.hotText, tile: Theme.hotSurface }
            : value >= Theme.warmAt ? { note: "Warm", line: Theme.orange, noteColor: Theme.orange, tile: Theme.surfaceRaised }
            : { note: "", line: Theme.cyan, noteColor: Theme.muted, tile: Theme.surfaceRaised };
    }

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
    implicitWidth: Theme.settingsWidth
    implicitHeight: column.implicitHeight + 2 * Theme.settingsPadding
    color: "transparent"

    onVisibleChanged: {
        powerOpen = false;
        if (visible)
            Controls.refresh();
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.panelRadius
        color: Theme.surface
    }

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: Theme.settingsPadding
        spacing: Theme.settingsGap

        RowLayout {
            spacing: Theme.settingsTileGap

            Column {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: Qt.formatDateTime(clock.date, "HH:mm")
                    font.family: Theme.fontDisplay
                    font.pixelSize: 34
                    font.weight: Font.Bold
                    color: Theme.foreground
                }

                Text {
                    text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
                    font.family: Theme.fontText
                    font.pixelSize: 14
                    color: Theme.muted
                }
            }

            RoundButton {
                // Screenshot: four corners; the design's centre circle is written as arcs.
                icon: "M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3M9.5 12a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0"
                onClicked: {
                    root.closeRequested();
                    // Select a region; the image is saved to ~/Pictures/Screenshots and copied.
                    // Cancelling the selection (Escape) saves nothing.
                    Quickshell.execDetached(["sh", "-c", `
                        d="$HOME/Pictures/Screenshots"
                        g=$(slurp) || exit
                        mkdir -p "$d"
                        f="$d/$(date +%Y-%m-%d_%H-%M-%S).png"
                        grim -g "$g" "$f" && wl-copy --type image/png < "$f"
                    `]);
                }
            }

            RoundButton {
                icon: "M12 3v8M6.5 7a8 8 0 1 0 11 0"
                active: root.powerOpen
                onClicked: root.powerOpen = !root.powerOpen
            }
        }

        PowerMenu {
            visible: root.powerOpen
            onChosen: root.closeRequested()
        }

        GridLayout {
            columns: 2
            rowSpacing: Theme.settingsTileGap
            columnSpacing: Theme.settingsTileGap
            uniformCellWidths: true

            StatTile {
                Layout.fillWidth: true
                name: "CPU use"
                value: Stats.cpu
                unit: "%"
                history: Stats.cpuHistory
            }

            StatTile {
                readonly property var look: root.tempLook(Stats.cpuTemp)
                Layout.fillWidth: true
                name: "CPU temp"
                value: Stats.cpuTemp
                unit: "°C"
                note: look.note
                noteColor: look.noteColor
                lineColor: look.line
                color: look.tile
                history: Stats.cpuTempHistory
            }

            StatTile {
                Layout.fillWidth: true
                name: "Memory"
                value: Stats.mem
                unit: "%"
                note: `${Stats.memUsedGb} of ${Stats.memTotalGb} GB`
                history: Stats.memHistory
            }

            StatTile {
                readonly property var look: root.tempLook(Stats.gpuTemp)
                Layout.fillWidth: true
                name: "GPU temp"
                value: Stats.gpuTemp
                unit: "°C"
                note: look.note
                noteColor: look.noteColor
                lineColor: look.line
                color: look.tile
                history: Stats.gpuTempHistory
            }
        }

        RowLayout {
            spacing: Theme.settingsTileGap
            uniformCellSizes: true

            Toggle {
                Layout.fillWidth: true
                title: "Caffeinate"
                status: on ? "Staying awake" : "Off"
                icon: "M4 9h13v7a4 4 0 0 1-4 4H8a4 4 0 0 1-4-4zM17 10h1.5a3 3 0 0 1 0 6H17M8 3v2.5M13 3v2.5"
                on: Controls.caffeinate
                onClicked: Controls.caffeinate = !Controls.caffeinate
            }

            Toggle {
                Layout.fillWidth: true
                title: "Do not disturb"
                status: on ? "On" : "Off"
                icon: "M20 14.5A8.5 8.5 0 0 1 9.5 4 8.5 8.5 0 1 0 20 14.5z"
                on: Controls.dnd
                onClicked: Controls.setDnd(!Controls.dnd)
            }
        }

        // Volume slider
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: Theme.settingsSliderHeight
            radius: height / 2
            color: Theme.surfaceRaised

            Rectangle {
                width: Math.max(parent.height, parent.width * (Audio.muted ? 0 : Audio.percent) / 100)
                height: parent.height
                radius: height / 2
                color: Theme.comment
            }

            Icon {
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                width: 20
                height: 20
                path: Audio.icon
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                text: Audio.label
                font.family: Theme.fontDisplay
                font.pixelSize: 14
                font.weight: Font.DemiBold
                color: Theme.foreground
            }

            MouseArea {
                anchors.fill: parent
                onPressed: mouse => Audio.setPercent(mouse.x / width * 100)
                onPositionChanged: mouse => Audio.setPercent(mouse.x / width * 100)
            }
        }

        ColumnLayout {
            spacing: 8

            RowLayout {
                implicitHeight: Theme.pillHeight

                Text {
                    Layout.fillWidth: true
                    text: "Notifications"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    color: Theme.foreground
                }

                Pill {
                    visible: Controls.notes.length > 0
                    implicitWidth: clearText.width + 28
                    color: Theme.surfaceRaised

                    Text {
                        id: clearText
                        anchors.centerIn: parent
                        text: "Clear all"
                        font.family: Theme.fontText
                        font.pixelSize: Theme.fontSize
                        font.weight: Font.Medium
                        color: Theme.foreground
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: Controls.clear()
                    }
                }
            }

            Repeater {
                // Newest few, so the panel stays on screen.
                model: Controls.notes.slice(0, 4)

                Rectangle {
                    id: note
                    required property var modelData

                    Layout.fillWidth: true
                    implicitHeight: noteText.implicitHeight + 24
                    radius: Theme.settingsTileRadius
                    color: Theme.surfaceRaised

                    Column {
                        id: noteText
                        x: 16
                        width: parent.width - 16 - 12 - dismiss.width - 8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3

                        Text {
                            width: parent.width
                            text: note.modelData.title
                            elide: Text.ElideRight
                            font.family: Theme.fontText
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            color: Theme.foreground
                        }

                        Text {
                            width: parent.width
                            visible: text !== ""
                            text: note.modelData.body
                            textFormat: Text.StyledText
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            font.family: Theme.fontText
                            font.pixelSize: Theme.fontSize
                            color: Theme.mutedBright
                        }
                    }

                    MouseArea {
                        id: dismiss
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 36
                        height: 36
                        onClicked: Controls.dismiss(note.modelData.id)

                        Icon {
                            anchors.centerIn: parent
                            path: "M5 5l14 14M19 5 5 19"
                            color: Theme.mutedBright
                        }
                    }
                }
            }

            Text {
                visible: Controls.notes.length === 0
                bottomPadding: 8
                text: "Nothing new."
                font.family: Theme.fontText
                font.pixelSize: Theme.fontSize
                color: Theme.muted
            }
        }
    }
}
