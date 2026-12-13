import QtQuick

// Solid Glass badge.
//   kind "key"    a key or shortcut chip: hairline outline, mono 11 (esc, Super N)
//   kind "count"  a small count: ink pill (only where a number asks to be seen)
//   kind "tag"    a neutral chip: clear glass (multi-select values, labels)
//   kind "status" a tag whose text takes `color` (colour kept for meaning)
Item {
  id: root
  property string text: ""
  property string kind: "key"
  property color color: SgTheme.text
  readonly property bool key: kind === "key"
  readonly property bool count: kind === "count"
  implicitHeight: key ? 20 : count ? 18 : 22
  implicitWidth: count ? Math.max(18, label.implicitWidth + 10) : label.implicitWidth + (key ? 12 : 16)

  Rectangle {
    anchors.fill: parent
    radius: root.count ? height / 2 : 6
    color: root.key ? "transparent" : root.count ? SgTheme.ink : SgTheme.ctlFill
    border.width: root.count ? 0 : 1
    border.color: root.key ? SgTheme.keyBorder : SgTheme.ctlBorder
  }
  Text {
    id: label
    anchors.centerIn: parent
    text: root.text
    textFormat: Text.PlainText
    color: root.key ? SgTheme.faint : root.count ? SgTheme.inkFg : root.kind === "status" ? root.color : SgTheme.text
    font.family: root.key || root.count ? SgTheme.mono : SgTheme.font
    font.pixelSize: root.key ? 11 : 12
    font.weight: root.count ? Font.DemiBold : Font.Medium
  }
}
