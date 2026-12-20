import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import qs

// One reading with a sparkline of its recent history (values 0-100).
Rectangle {
    id: root

    property string name
    property int value
    property string unit
    property string note
    property color noteColor: Theme.muted
    property color lineColor: Theme.accent
    property var history: []

    implicitHeight: Theme.settingsTileHeight
    radius: Theme.settingsTileRadius
    color: Theme.surfaceRaised

    Text {
        x: 16
        y: 14
        text: root.name
        font.family: Theme.fontText
        font.pixelSize: 14
        font.weight: Font.Medium
        color: Theme.foreground
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 16
        y: 16
        text: root.note
        font.family: Theme.fontText
        font.pixelSize: 12
        font.weight: Font.Medium
        color: root.noteColor
    }

    Row {
        x: 16
        y: 40
        spacing: 3

        Text {
            id: number
            text: root.value
            font.family: Theme.fontDisplay
            font.pixelSize: 38
            font.weight: Font.DemiBold
            color: Theme.foreground
        }

        Text {
            anchors.baseline: number.baseline
            text: root.unit
            font.family: Theme.fontDisplay
            font.pixelSize: 18
            font.weight: Font.Medium
            color: Theme.muted
        }
    }

    // The sparkline runs edge to edge, so it is masked to the tile's rounded corners.
    Rectangle {
        id: mask
        anchors.fill: parent
        radius: root.radius
        visible: false
        layer.enabled: true
    }

    Shape {
        id: spark

        // Newest sample at the right edge; drawn in the bottom 52px like the design.
        readonly property string line: {
            const h = root.history, n = Stats.samples;
            if (h.length < 2)
                return "";
            return "M" + h.map((v, i) =>
                ((i + n - h.length) * width / (n - 1)).toFixed(1) + " " + (height - 1 - v * 0.48).toFixed(1)
            ).join("L");
        }
        readonly property real startX: (Stats.samples - root.history.length) * width / (Stats.samples - 1)

        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        layer.enabled: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: mask
        }

        ShapePath {
            strokeColor: "transparent"
            fillColor: Qt.rgba(root.lineColor.r, root.lineColor.g, root.lineColor.b, 0.22)
            PathSvg {
                path: spark.line ? `${spark.line}L${spark.width} ${spark.height}L${spark.startX} ${spark.height}Z` : ""
            }
        }

        ShapePath {
            strokeColor: root.lineColor
            strokeWidth: 2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg {
                path: spark.line
            }
        }
    }
}
