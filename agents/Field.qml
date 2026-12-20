import QtQuick
import qs

// One-line text field; Enter submits and clears it.
Rectangle {
    id: root

    property string placeholder

    signal submitted(string text)

    implicitHeight: Theme.agentsButtonHeight
    radius: height / 2
    color: Theme.surface
    border.color: Theme.comment

    T {
        anchors.fill: input
        verticalAlignment: Text.AlignVCenter
        visible: input.text === ""
        text: root.placeholder
        color: Theme.muted
    }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        font.family: Theme.fontText
        font.pixelSize: Theme.fontSize
        color: Theme.foreground
        onAccepted: {
            if (text.trim() === "")
                return;
            root.submitted(text.trim());
            text = "";
        }
    }
}
