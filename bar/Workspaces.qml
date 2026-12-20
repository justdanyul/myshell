import Quickshell.Hyprland
import QtQuick
import qs

Pill {
    id: root

    // Four to start with; once the last one shown is in use, two more appear, up to nine.
    readonly property int highest: Math.max(0, ...Hyprland.workspaces.values.map(ws => ws.id))
    readonly property int count: highest < 4 ? 4 : Math.min(9, (Math.floor(highest / 2) + 1) * 2)

    implicitWidth: row.width + 8

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 4

        Repeater {
            model: root.count

            Rectangle {
                id: button
                required property int index
                readonly property int wsId: index + 1
                readonly property bool current: Hyprland.focusedWorkspace?.id === wsId
                // Hyprland only keeps a workspace around while it has windows or is shown.
                readonly property bool occupied: Hyprland.workspaces.values.some(ws => ws.id === wsId)

                width: current ? Theme.workspaceCurrentWidth : Theme.workspaceSize
                height: Theme.workspaceSize
                radius: height / 2
                color: current ? Theme.accent : occupied ? Theme.currentLine : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: button.wsId
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.fontSize
                    font.weight: Font.DemiBold
                    color: button.current ? Theme.onAccent : button.occupied ? Theme.foreground : Theme.dim
                }

                MouseArea {
                    anchors.fill: parent
                    // Not HyprlandWorkspace.activate(): empty workspaces have no object.
                    onClicked: Hyprland.dispatch(Hyprland.usingLua
                        ? `hl.dsp.focus({ workspace = ${button.wsId} })`
                        : `workspace ${button.wsId}`)
                }
            }
        }
    }
}
