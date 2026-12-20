import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import qs
import qs.bar

// Row of session actions. Each runs on a single click.
RowLayout {
    id: root

    signal chosen

    spacing: Theme.settingsTileGap
    uniformCellSizes: true

    Repeater {
        model: [
            // hypridle turns lock-session into hyprlock.
            { name: "Lock", icon: "M6 11h12v9H6zM8.5 11V8a3.5 3.5 0 0 1 7 0v3", command: ["loginctl", "lock-session"] },
            { name: "Log out", icon: "M14 4h4a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1h-4M10 8l-4 4 4 4M6 12h9", command: null },
            { name: "Sleep", icon: "M20 14.5A8.5 8.5 0 0 1 9.5 4 8.5 8.5 0 1 0 20 14.5z", command: ["systemctl", "suspend"] },
            { name: "Restart", icon: "M19 12a7 7 0 1 1-2.5-5.4M19 4v4h-4", command: ["systemctl", "reboot"] },
            { name: "Shut down", icon: "M12 3v8M6.5 7a8 8 0 1 0 11 0", command: ["systemctl", "poweroff"] }
        ]

        Rectangle {
            id: action
            required property var modelData

            Layout.fillWidth: true
            implicitHeight: Theme.settingsToggleHeight + 4
            radius: Theme.settingsTileRadius
            color: Theme.surfaceRaised

            Column {
                anchors.centerIn: parent
                spacing: 6

                Icon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 20
                    height: 20
                    path: action.modelData.icon
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: action.modelData.name
                    font.family: Theme.fontText
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Theme.foreground
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.chosen();
                    if (action.modelData.command)
                        Quickshell.execDetached(action.modelData.command);
                    else
                        Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.exit()" : "exit");
                }
            }
        }
    }
}
