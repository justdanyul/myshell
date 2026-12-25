import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.agents

// Holds the idle inhibitor for caffeinate, and while a hosted agents job is working.
// An inhibitor needs a mapped window, so this is a 1×1 transparent, click-through
// window of its own: hiding the bar does not drop it. It is only mapped while needed.
PanelWindow {
    id: root

    visible: Controls.caffeinate || Agents.busy
    anchors {
        top: true
        left: true
    }
    implicitWidth: 1
    implicitHeight: 1
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.namespace: "myshell-caffeinate"

    IdleInhibitor {
        window: root
        enabled: true
    }
}
