import QtQuick
import QtQuick.Shapes
import qs

// Line icon drawn from an SVG path on the design's 24x24 grid.
Item {
    id: root

    property string path
    property color color: Theme.foreground

    implicitWidth: Theme.iconSize
    implicitHeight: Theme.iconSize

    Shape {
        anchors.centerIn: parent
        width: 24
        height: 24
        scale: root.width / 24
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: 2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root.path
            }
        }
    }
}
