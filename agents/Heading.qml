import QtQuick
import qs

// Big headline with one line underneath.
Column {
    property string title
    property string sub

    spacing: 6

    Text {
        text: parent.title
        font.family: Theme.fontDisplay
        font.pixelSize: 34
        font.weight: Font.Bold
        color: Theme.foreground
    }

    T {
        width: parent.width
        text: parent.sub
        elide: Text.ElideRight
        font.pixelSize: 14
        color: Theme.muted
    }
}
