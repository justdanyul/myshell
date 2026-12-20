import QtQuick
import qs

// Dark block of monospace text: a command, some output.
Rectangle {
    property alias text: label.text
    property alias maximumLineCount: label.maximumLineCount

    implicitHeight: label.implicitHeight + 24
    radius: 12
    color: Theme.surface

    Text {
        id: label
        x: 14
        y: 12
        width: parent.width - 28
        wrapMode: Text.WrapAnywhere
        elide: Text.ElideRight
        maximumLineCount: 8
        textFormat: Text.PlainText
        font.family: Theme.fontMono
        font.pixelSize: 12
        lineHeight: 1.5
        color: Theme.softText
    }
}
