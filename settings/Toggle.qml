import QtQuick
import qs
import qs.bar

// Large on/off button with an icon, a title and a state line.
Rectangle {
    id: root

    property bool on: false
    property string title
    property string status
    property string icon

    readonly property color ink: on ? Theme.onAccent : Theme.foreground

    signal clicked

    implicitHeight: Theme.settingsToggleHeight
    radius: height / 2
    color: on ? Theme.accent : Theme.surfaceRaised

    Row {
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            height: 22
            path: root.icon
            color: root.ink
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Text {
                text: root.title
                font.family: Theme.fontText
                font.pixelSize: 14
                font.weight: Font.DemiBold
                color: root.ink
            }

            Text {
                text: root.status
                font.family: Theme.fontText
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.ink
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
