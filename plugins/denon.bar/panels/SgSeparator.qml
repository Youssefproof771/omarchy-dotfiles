import QtQuick

// Separators.
//   kind "hairline"  8%: under view headers, between blocks in a card
//   kind "row"       7%: between rows of an inset group, edge to edge
//   kind "vertical"  1 x 16, 10%: between items in a header bar or toolbar
// (Menus use SgMenuSeparator: 4 + 1 + 4.)
Rectangle {
  id: root
  property string kind: "hairline"
  readonly property bool vertical: kind === "vertical"
  implicitWidth: vertical ? 1 : 100
  implicitHeight: vertical ? 16 : 1
  width: vertical ? 1 : (parent ? parent.width : implicitWidth)
  height: vertical ? 16 : 1
  color: vertical ? SgTheme.vDivider : kind === "row" ? SgTheme.rowDivider : SgTheme.hairline
}
