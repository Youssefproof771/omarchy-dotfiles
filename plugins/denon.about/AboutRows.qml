import QtQuick
import "../denon.bar/panels" as Kit

// The facts table of Paper X7: an inset group (radius 14), 36px rows, a
// 120px label lane in the faint colour, values in Geist medium (Geist Mono
// for the kernel and uptime), a row divider between rows.
Rectangle {
  id: root
  property var rows: []
  property real labelWidth: 120

  implicitHeight: col.height + 2
  height: implicitHeight
  radius: Kit.SgTheme.radiusPane
  color: Kit.SgTheme.group
  border.width: 1
  border.color: Kit.SgTheme.groupBorder

  Column {
    id: col
    x: 1
    y: 1
    width: parent.width - 2
    Repeater {
      model: root.rows
      Item {
        id: row
        required property var modelData
        required property int index
        width: col.width
        height: 36
        Text {
          x: 13
          width: root.labelWidth
          anchors.verticalCenter: parent.verticalCenter
          text: row.modelData.label
          textFormat: Text.PlainText
          color: Kit.SgTheme.faint
          font.family: Kit.SgTheme.font
          font.pixelSize: 13
        }
        Text {
          x: 13 + root.labelWidth
          width: parent.width - x - 13
          anchors.verticalCenter: parent.verticalCenter
          text: row.modelData.value
          textFormat: Text.PlainText
          elide: Text.ElideRight
          color: Kit.SgTheme.textSoft
          font.family: row.modelData.mono ? Kit.SgTheme.mono : Kit.SgTheme.font
          font.pixelSize: row.modelData.mono ? 12 : 13
          font.weight: row.modelData.mono ? Font.Normal : Font.Medium
        }
        Rectangle {
          visible: row.index < root.rows.length - 1
          anchors.bottom: parent.bottom
          width: parent.width
          height: 1
          color: Kit.SgTheme.rowDivider
        }
      }
    }
  }
}
