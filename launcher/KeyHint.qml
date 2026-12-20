import QtQuick
import qs

// A key cap followed by what the key does, for the footer.
Row {
    id: root

    required property string key
    required property string label

    spacing: 7

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: cap.implicitWidth + 14
        implicitHeight: cap.implicitHeight + 6
        radius: Theme.launcherKeyRadius
        color: Theme.surfaceRaised

        Text {
            id: cap
            anchors.centerIn: parent
            text: root.key
            color: Theme.foreground
            font.family: Theme.fontMono
            font.pixelSize: Theme.launcherKeySize
            font.weight: Font.Medium
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        color: Theme.muted
        font.family: Theme.fontText
        font.pixelSize: Theme.fontSize
    }
}
