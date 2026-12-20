import QtQuick
import qs
import qs.agents

// Opens the agents window; shows how many things are waiting for the user.
Pill {
    id: root

    property bool open: false
    readonly property int count: Agents.inbox.length
    readonly property bool lit: open || count > 0

    signal clicked

    implicitWidth: row.width + (count > 0 ? 18 : 24)
    color: lit ? Theme.accent : Theme.surface

    Row {
        id: row
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            path: "M5 7l5 5-5 5M13 17h6"
            color: root.lit ? Theme.onAccent : Theme.foreground
        }

        Rectangle {
            visible: root.count > 0
            width: Math.max(20, badge.implicitWidth + 12)
            height: 20
            radius: 10
            color: Theme.surface

            Text {
                id: badge
                anchors.centerIn: parent
                text: root.count
                font.family: Theme.fontDisplay
                font.pixelSize: 12
                font.weight: Font.Bold
                color: Theme.foreground
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
