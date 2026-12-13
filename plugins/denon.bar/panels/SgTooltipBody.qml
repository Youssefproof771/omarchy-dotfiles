import QtQuick
import QtQuick.Effects

// The tooltip's body: dark in both modes, 26 tall, radius 8; a
// second line makes it a 208-wide card with radius 10. SgTooltip shows it on
// hover; use the body directly to draw one in place.
Item {
  id: root
  property string text: ""
  property string shortcut: ""
  property string subtitle: ""
  readonly property bool twoLine: subtitle !== ""
  implicitWidth: twoLine ? 208 : row.implicitWidth + 9 + (shortcut !== "" ? 6 : 9)
  implicitHeight: twoLine ? col.implicitHeight + 16 : 26

  RectangularShadow {
    anchors.fill: face
    radius: face.radius
    offset.y: 6
    blur: 16
    spread: -2
    color: SgTheme.tipShadow
  }
  Rectangle {
    id: face
    anchors.fill: parent
    radius: root.twoLine ? 10 : 8
    color: SgTheme.tipFill
    border.width: 1
    border.color: SgTheme.tipBorder
    SolidEdge { force: true; edgeColor: "transparent"; rimColor: SgTheme.tipTop }
  }
  Row {
    id: row
    visible: !root.twoLine
    x: 9
    anchors.verticalCenter: parent.verticalCenter
    spacing: 10
    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.text
      textFormat: Text.PlainText
      color: SgTheme.tipText
      font.family: SgTheme.font
      font.pixelSize: 12
      font.weight: Font.Medium
    }
    Text {
      visible: root.shortcut !== ""
      anchors.verticalCenter: parent.verticalCenter
      text: root.shortcut
      textFormat: Text.PlainText
      color: SgTheme.tipMuted
      font.family: SgTheme.mono
      font.pixelSize: 11
    }
  }
  Column {
    id: col
    visible: root.twoLine
    x: 10
    y: 8
    width: parent.width - 20
    spacing: 2
    Text {
      width: parent.width
      text: root.text
      textFormat: Text.PlainText
      color: SgTheme.tipText
      font.family: SgTheme.font
      font.pixelSize: 12
      font.weight: Font.Medium
      wrapMode: Text.Wrap
    }
    Text {
      width: parent.width
      text: root.subtitle
      textFormat: Text.PlainText
      color: SgTheme.tipMuted
      font.family: SgTheme.font
      font.pixelSize: 12
      wrapMode: Text.Wrap
    }
  }
}
