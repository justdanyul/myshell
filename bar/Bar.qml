import Quickshell
import QtQuick
import qs

PanelWindow {
    id: bar

    // Nothing listens to these yet: the settings popup and caffeinate come later.
    property bool settingsOpen: false
    property bool caffeinate: false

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
            caffeinate: bar.caffeinate
            onClicked: bar.settingsOpen = !bar.settingsOpen
        }
    }
}
