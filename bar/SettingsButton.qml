import QtQuick
import qs

Pill {
    id: root

    property bool open: false
    property bool caffeinate: false
    readonly property color iconColor: open ? Theme.onAccent : Theme.foreground

    signal clicked

    implicitWidth: row.width + 24
    color: open ? Theme.accent : Theme.surface

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Icon {
            visible: root.caffeinate
            color: root.iconColor
            path: "M4 9h13v7a4 4 0 0 1-4 4H8a4 4 0 0 1-4-4zM17 10h1.5a3 3 0 0 1 0 6H17M8 3v2.5M13 3v2.5"
        }

        Icon {
            color: root.iconColor
            // Sliders; the design's two circles are written as arcs.
            path: "M4 7h8M18 7h2M4 17h2M12 17h8M12 7a3 3 0 1 0 6 0a3 3 0 1 0-6 0M6 17a3 3 0 1 0 6 0a3 3 0 1 0-6 0"
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
