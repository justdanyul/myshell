import Quickshell
import QtQuick
import qs

Text {
    text: Qt.formatDateTime(clock.date, "ddd d MMM  HH:mm")
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    color: Theme.foreground

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
