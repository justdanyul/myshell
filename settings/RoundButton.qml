import QtQuick
import qs
import qs.bar

// Circular icon button; filled with the accent while `active`.
Rectangle {
    id: root

    property string icon
    property bool active: false

    signal clicked

    implicitWidth: Theme.settingsButtonSize
    implicitHeight: Theme.settingsButtonSize
    radius: height / 2
    color: active ? Theme.accent : Theme.surfaceRaised

    Icon {
        anchors.centerIn: parent
        width: 20
        height: 20
        path: root.icon
        color: root.active ? Theme.onAccent : Theme.foreground
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
