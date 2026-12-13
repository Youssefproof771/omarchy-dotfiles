import QtQuick
import QtQuick.Shapes

// A countdown ring: 44px, a faint track,
// an ink arc for the time left, the seconds in mono in the middle. Static:
// it only redraws when `value` changes (the caller ticks it once a second).
//   SgCountdownRing { value: secondsLeft; total: 7 }
Item {
  id: root
  property int value: 0
  property int total: 1
  property int size: 44
  readonly property real fraction: total > 0 ? Math.max(0, Math.min(1, value / total)) : 0
  readonly property real r: size / 2 - 3
  implicitWidth: size
  implicitHeight: size
  width: size
  height: size

  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
      strokeColor: SgTheme.light ? Qt.rgba(0.16, 0.18, 0.22, 0.12) : Qt.rgba(1, 1, 1, 0.12)
      strokeWidth: 2.5
      fillColor: "transparent"
      PathAngleArc { centerX: root.size / 2; centerY: root.size / 2; radiusX: root.r; radiusY: root.r; startAngle: 0; sweepAngle: 360 }
    }
    ShapePath {
      strokeColor: SgTheme.ink
      strokeWidth: 2.5
      fillColor: "transparent"
      capStyle: ShapePath.RoundCap
      PathAngleArc { centerX: root.size / 2; centerY: root.size / 2; radiusX: root.r; radiusY: root.r; startAngle: -90; sweepAngle: 360 * root.fraction }
    }
  }
  Text {
    anchors.centerIn: parent
    text: String(root.value)
    color: SgTheme.text
    font.family: SgTheme.mono
    font.pixelSize: 15
    font.weight: Font.Medium
  }
}
