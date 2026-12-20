pragma Singleton

import Quickshell
import QtQuick

// All colours, fonts and spacing live here.
Singleton {
    // Dracula
    readonly property color background: "#282a36"
    readonly property color currentLine: "#44475a"
    readonly property color foreground: "#f8f8f2"
    readonly property color comment: "#6272a4"
    readonly property color cyan: "#8be9fd"
    readonly property color green: "#50fa7b"
    readonly property color orange: "#ffb86c"
    readonly property color pink: "#ff79c6"
    readonly property color purple: "#bd93f9"
    readonly property color red: "#ff5555"
    readonly property color yellow: "#f1fa8c"

    readonly property string fontFamily: "monospace"
    readonly property int fontSize: 13

    readonly property int barHeight: 28
    readonly property int spacing: 8
    readonly property int padding: 10
    readonly property int radius: 6
    readonly property int iconSize: 16
}
