import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import qs
import qs.settings

PanelWindow {
    id: bar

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
        SettingsButton {
            open: bar.settingsOpen
            caffeinate: Controls.caffeinate
            onClicked: bar.settingsOpen = !bar.settingsOpen
        }
    }

    SettingsPopup {
        id: popup
        screen: bar.screen
        visible: bar.settingsOpen
        onCloseRequested: bar.settingsOpen = false
    }

    // Clicking anywhere outside the popup and the bar closes the popup.
    HyprlandFocusGrab {
        windows: [popup, bar]
        active: bar.settingsOpen
        onCleared: bar.settingsOpen = false
    }

    // Caffeinate: an idle inhibitor needs a mapped window, and the bar always is.
    IdleInhibitor {
        window: bar
        enabled: Controls.caffeinate
    }
}
