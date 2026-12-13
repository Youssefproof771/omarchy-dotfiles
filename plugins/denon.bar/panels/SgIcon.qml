import QtQuick
import QtQuick.Shapes
import "SgIcons.js" as Icons

// Solid Glass line icon (SgIcons.js). 24 grid scaled to `size`; stroke 1.8
// at 16 and smaller, 1.7 at 24. Static: drawn once, no redraw
// until the name, size or colour changes.
Item {
  id: root
  property string name: ""
  // A raw 24-grid path: draws a one-off icon without adding it to
  // SgIcons.js. Wins over `name`.
  property string path: ""
  property real size: 16
  property color color: SgTheme.muted
  property real stroke: size >= 20 ? 1.7 : 1.8
  readonly property bool known: path !== "" || Icons.paths[name] !== undefined
  implicitWidth: size
  implicitHeight: size
  width: size
  height: size
  visible: known

  Shape {
    width: 24
    height: 24
    scale: root.size / 24
    transformOrigin: Item.TopLeft
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
      strokeColor: root.color
      strokeWidth: root.stroke
      fillColor: "transparent"
      capStyle: ShapePath.RoundCap
      joinStyle: ShapePath.RoundJoin
      PathSvg { path: root.path !== "" ? root.path : root.known ? Icons.paths[root.name] : "" }
    }
  }
}
