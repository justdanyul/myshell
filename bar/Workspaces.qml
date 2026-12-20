import Quickshell.Hyprland
import QtQuick
import qs

Row {
    spacing: Theme.spacing / 2

    Repeater {
        // Named and special workspaces have negative ids; show numbered ones only.
        model: Hyprland.workspaces.values.filter(ws => ws.id > 0)

        Rectangle {
            id: pill
            required property HyprlandWorkspace modelData

            width: Theme.barHeight - 6
            height: Theme.barHeight - 8
            radius: Theme.radius
            color: modelData.focused ? Theme.purple : modelData.active ? Theme.currentLine : "transparent"

            Text {
                anchors.centerIn: parent
                text: pill.modelData.id
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.bold: pill.modelData.focused
                color: pill.modelData.focused ? Theme.background : pill.modelData.urgent ? Theme.red : Theme.foreground
            }

            MouseArea {
                anchors.fill: parent
                onClicked: pill.modelData.activate()
            }
        }
    }
}
