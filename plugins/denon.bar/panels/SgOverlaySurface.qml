import QtQuick
import QtQuick.Effects

// What floats: the lighter grey pane, a lit top rim, a hairline
// and a deep shadow. Menus use radius 14, dialogs 20. Put content inside.
Item {
  id: root
  property real radius: SgTheme.radiusPane
  property color fill: SgTheme.overlay
  property color outline: SgTheme.overlayBorder
  property bool deep: false            // dialogs: a longer, darker shadow
  default property alias content: face.data
  RectangularShadow {
    anchors.fill: face
    radius: root.radius
    offset.y: root.deep ? 24 : 18
    blur: root.deep ? 60 : 44
    spread: -8
    color: SgTheme.overlayShadow
  }
  RectangularShadow {
    anchors.fill: face
    radius: root.radius
    offset.y: 2
    blur: 4
    color: SgTheme.overlayContact
  }
  Rectangle {
    id: face
    anchors.fill: parent
    radius: root.radius
    color: root.fill
    border.width: 1
    border.color: root.outline
    SolidEdge { force: true; edgeColor: "transparent"; rimColor: SgTheme.overlayTop }
  }
}
