import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import qs

Pill {
    implicitWidth: row.width + 12
    visible: SystemTray.items.values.length > 0

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: SystemTray.items.values

            MouseArea {
                id: entry
                required property SystemTrayItem modelData

                width: Theme.trayButtonSize
                height: Theme.trayButtonSize
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                onClicked: mouse => {
                    if (mouse.button === Qt.MiddleButton)
                        modelData.secondaryActivate();
                    else if (mouse.button === Qt.RightButton || modelData.onlyMenu) {
                        if (modelData.hasMenu)
                            menu.open();
                    } else
                        modelData.activate();
                }
                onWheel: wheel => modelData.scroll(wheel.angleDelta.y, false)

                IconImage {
                    anchors.centerIn: parent
                    // Some apps (e.g. Dropbox) send "image://icon/<name>?path=<dir>",
                    // where <dir> is an extra icon theme path the icon provider does not
                    // search; load the file from its hicolor layout directly.
                    source: {
                        const icon = entry.modelData.icon;
                        if (!icon.includes("?path="))
                            return icon;
                        const [name, path] = icon.split("?path=");
                        return `file://${path}/hicolor/16x16/status/${name.slice(name.lastIndexOf("/") + 1)}.png`;
                    }
                    implicitSize: Theme.iconSize
                }

                QsMenuAnchor {
                    id: menu
                    menu: entry.modelData.menu
                    anchor.item: entry
                    anchor.edges: Edges.Bottom | Edges.Left
                    anchor.gravity: Edges.Bottom | Edges.Right
                }
            }
        }
    }
}
