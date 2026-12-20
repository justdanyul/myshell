import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import qs
import "Fuzzy.js" as Fuzzy

// One result: icon, name with its trail dimmed and matches highlighted, side note.
Rectangle {
    id: root

    required property var row  // { text, dim, hit, icon, side, folder, mono }
    property bool selected: false
    signal clicked

    implicitHeight: Theme.launcherRowHeight
    radius: Theme.launcherRowRadius
    color: selected ? Theme.selected : "transparent"

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 14
        spacing: 14

        IconImage {
            implicitSize: Theme.launcherRowIcon
            source: root.row.icon
        }

        Text {
            Layout.fillWidth: true
            textFormat: Text.StyledText
            text: Fuzzy.markup(root.row.text, root.row.dim, root.row.hit,
                               "" + Theme.foreground, "" + Theme.muted, "" + Theme.matchText)
            elide: root.row.mono ? Text.ElideLeft : Text.ElideRight  // keep the file name in view
            font.family: root.row.mono ? Theme.fontMono : Theme.fontText
            font.pixelSize: root.row.mono ? Theme.launcherPathSize : Theme.launcherNameSize
            font.weight: root.row.mono ? Font.Normal : Font.Medium
        }

        Text {
            Layout.maximumWidth: root.width * 0.4
            visible: text !== ""
            text: root.row.side
            elide: Text.ElideRight
            color: root.selected ? Theme.foreground : Theme.muted
            font.family: Theme.fontText
            font.pixelSize: Theme.fontSize
        }

        Glyph {
            visible: !!root.row.folder
            path: "M9 6l6 6-6 6"
            color: root.selected ? Theme.foreground : Theme.muted
            size: Theme.iconSize
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
