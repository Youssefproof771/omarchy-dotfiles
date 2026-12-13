import QtQuick

// Solid Glass panes for content.
//   kind "group"    an inset settings group: radius 14, faint fill, hairline
//   kind "pane"     a view's body: the window grey, radius 20, lit top rim
//   kind "overlay"  what floats: the lighter grey pane with a deep shadow
// Content goes inside; `padding` insets it.
Item {
  id: root
  property string kind: "group"
  property real radius: kind === "pane" ? SgTheme.radiusDialog : SgTheme.radiusPane
  property real padding: 0
  default property alias content: holder.data
  implicitWidth: holder.childrenRect.width + padding * 2
  implicitHeight: holder.childrenRect.height + padding * 2

  Rectangle {
    visible: root.kind !== "overlay"
    anchors.fill: parent
    radius: root.radius
    color: root.kind === "pane" ? SgTheme.pane : SgTheme.group
    border.width: 1
    border.color: root.kind === "pane" ? SgTheme.paneBorder : SgTheme.groupBorder
    SolidEdge { force: true; shown: root.kind === "pane"; edgeColor: "transparent"; rimColor: SgTheme.paneTop }
  }
  SgOverlaySurface {
    visible: root.kind === "overlay"
    anchors.fill: parent
    radius: root.radius
  }
  Item {
    id: holder
    x: root.padding
    y: root.padding
    width: parent.width - root.padding * 2
    height: parent.height - root.padding * 2
  }
}
