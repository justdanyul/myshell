import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import qs
import qs.agents
import qs.settings

PanelWindow {
    id: bar

    // At most one of the two popups is open.
    property bool settingsOpen: false

    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: Theme.barMarginTop
        left: Theme.barMarginSide
        right: Theme.barMarginSide
    }
    implicitHeight: Theme.pillHeight
    color: "transparent"
    visible: Controls.barVisible

    // Opening the agents window brings a hidden bar back; the launcher does not.
    Connections {
        target: Agents
        function onOpenChanged() {
            if (Agents.open)
                Controls.barVisible = true;
        }
    }

    onVisibleChanged: if (!visible) settingsOpen = false

    Workspaces {
        anchors.left: parent.left
    }

    Clock {
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Row {
        anchors.right: parent.right
        spacing: Theme.barGap

        Tray {}
        Volume {}
        AgentsButton {
            open: Agents.open
            onClicked: {
                bar.settingsOpen = false;
                Agents.open = !Agents.open;
            }
        }
        SettingsButton {
            open: bar.settingsOpen
            caffeinate: Controls.caffeinate
            onClicked: {
                Agents.open = false;
                bar.settingsOpen = !bar.settingsOpen;
            }
        }
    }

    SettingsPopup {
        id: popup
        screen: bar.screen
        visible: bar.settingsOpen
        onCloseRequested: bar.settingsOpen = false
    }

    AgentsPopup {
        id: agents
        screen: bar.screen
        visible: Agents.open
    }

    // Clicking anywhere outside the popups and the bar closes them.
    HyprlandFocusGrab {
        windows: [popup, agents, bar]
        active: bar.settingsOpen || Agents.open
        onCleared: {
            bar.settingsOpen = false;
            Agents.open = false;
        }
    }

    // Caffeinate, and while a hosted job is working: an idle inhibitor needs a mapped
    // window, and the bar always is.
    IdleInhibitor {
        window: bar
        enabled: Controls.caffeinate || Agents.busy
    }
}
