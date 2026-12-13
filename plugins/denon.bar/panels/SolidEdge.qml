import QtQuick
import QtQuick.Shapes

// Solid Glass: the finish at a pane's edge. Put one inside any rounded
// Rectangle (it fills its parent and draws nothing while the material is off):
// a hairline all round, and the line of light along the top that follows the
// corners and is gone where they finish turning (CSS: inset 0 1px 0).
//
//   kind "pane"     a panel, card or popover
//   kind "control"  small clear glass
//   kind "state"    the one state: hovered, chosen, held open
//   kind "well"     a groove: shaded under its upper lip, lit along the lower
//   kind "ink"      the solid pane that asks to be pressed
Item {
  id: root
  property real radius: parent && parent.radius !== undefined ? parent.radius : 0
  property string kind: "pane"
  property bool shown: true
  // Legacy kit callers request a rim. Pebble never draws a glass highlight.
  property bool force: false
  readonly property bool well: kind === "well"
  property color rimColor: kind === "control" ? SolidGlass.controlRim
    : kind === "state" ? SolidGlass.stateRim
    : kind === "ink" ? SolidGlass.primaryRim
    : well ? SolidGlass.wellShade : SolidGlass.rim
  property color edgeColor: kind === "state" ? SolidGlass.stateEdge
    : kind === "ink" ? "transparent"
    : well ? "transparent" : SolidGlass.edge
  property color underColor: well ? SolidGlass.wellRim : kind === "ink" ? SolidGlass.primaryUnder : "transparent"

  anchors.fill: parent
  visible: SolidGlass.on && shown && width > 2 && height > 2
  z: 1000

  readonly property real r: Math.max(0, Math.min(radius, width / 2, height / 2))
  // The pane's outline as an SVG path, at its place and moved one pixel down
  // or up. Built inside the binding: a method called from a binding outlives
  // its context when a plugin reloads.
  readonly property var paths: {
    var w = width, h = height, k = r
    var rr = function(y) {
      if (k <= 0) return "M0," + y + " H" + w + " V" + (y + h) + " H0 Z"
      return "M" + k + "," + y + " H" + (w - k) + " A" + k + "," + k + " 0 0 1 " + w + "," + (y + k)
        + " V" + (y + h - k) + " A" + k + "," + k + " 0 0 1 " + (w - k) + "," + (y + h)
        + " H" + k + " A" + k + "," + k + " 0 0 1 0," + (y + h - k)
        + " V" + (y + k) + " A" + k + "," + k + " 0 0 1 " + k + "," + y + " Z"
    }
    return { top: rr(0) + " " + rr(1), bottom: rr(0) + " " + rr(-1) }
  }

  // The hairline all round.
  Rectangle {
    anchors.fill: parent
    radius: root.r
    color: "transparent"
    border.width: 1
    border.color: root.edgeColor
    visible: root.edgeColor.a > 0
  }
  // The line along the top: the pane less itself moved one pixel down.
  Item {
    width: parent.width
    height: Math.min(parent.height, root.r + 2)
    clip: true
    visible: root.rimColor.a > 0
    Shape {
      width: root.width
      height: root.height
      preferredRendererType: Shape.CurveRenderer
      ShapePath {
        strokeWidth: -1
        strokeColor: "transparent"
        fillColor: root.rimColor
        fillRule: ShapePath.OddEvenFill
        PathSvg { path: root.paths.top }
      }
    }
  }
  // The line along the bottom, where a groove catches the light or the ink
  // turns away from it.
  Item {
    y: parent.height - height
    width: parent.width
    height: Math.min(parent.height, root.r + 2)
    clip: true
    visible: root.underColor.a > 0
    Shape {
      y: -(root.height - parent.height)
      width: root.width
      height: root.height
      preferredRendererType: Shape.CurveRenderer
      ShapePath {
        strokeWidth: -1
        strokeColor: "transparent"
        fillColor: root.underColor
        fillRule: ShapePath.OddEvenFill
        PathSvg { path: root.paths.bottom }
      }
    }
  }
}
