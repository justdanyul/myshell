import Quickshell
import QtQuick
import qs

Pill {
    implicitWidth: row.width + 32

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 10

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.family: Theme.fontDisplay
            font.pixelSize: Theme.barClockSize
            font.weight: Font.Bold
            color: Theme.foreground
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "ddd d MMM")
            font.family: Theme.fontText
            font.pixelSize: Theme.fontSize
            font.weight: Font.Medium
            color: Theme.muted
        }
    }
}
