import QtQuick
import qs
import qs.settings

Pill {
    implicitWidth: row.width + 26

    Row {
        id: row
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 7

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            path: Audio.icon
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Audio.label
            font.family: Theme.fontDisplay
            font.pixelSize: Theme.fontSize
            font.weight: Font.DemiBold
            color: Theme.foreground
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Audio.toggleMute()
        onWheel: wheel => Audio.setPercent(Audio.percent + (wheel.angleDelta.y > 0 ? 5 : -5))
    }
}
