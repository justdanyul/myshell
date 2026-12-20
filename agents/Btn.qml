import QtQuick
import qs

Rectangle {
    id: root

    property string text
    property string look: "plain"   // primary | plain | danger

    signal clicked

    implicitHeight: Theme.agentsButtonHeight
    implicitWidth: label.implicitWidth + 32
    radius: height / 2
    color: look === "primary" ? Theme.accent : look === "danger" ? Theme.hotSurface : Theme.currentLine

    T {
        id: label
        anchors.centerIn: parent
        text: root.text
        font.weight: Font.DemiBold
        color: root.look === "primary" ? Theme.onAccent : root.look === "danger" ? Theme.dangerText : Theme.foreground
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
