import QtQuick

// An app without an icon gets a letter tile: 24 (rows and tabs,
// radius 7, 12px), 36 (lists, radius 10, 15px), 48 (apps grid, radius 13,
// 20px). Geist SemiBold.
Rectangle {
  id: root
  property string letter: ""
  property int size: 24
  implicitWidth: size
  implicitHeight: size
  width: size
  height: size
  radius: size >= 48 ? 13 : size >= 36 ? 10 : 7
  color: enabled ? SgTheme.tile : SgTheme.tileOff
  border.width: 1
  border.color: enabled ? SgTheme.tileBorder : SgTheme.tileOffBorder
  Text {
    anchors.centerIn: parent
    text: String(root.letter).charAt(0).toUpperCase()
    textFormat: Text.PlainText
    color: root.enabled ? SgTheme.textSoft : SgTheme.disabled
    font.family: SgTheme.font
    font.pixelSize: root.size >= 48 ? 20 : root.size >= 36 ? 15 : 12
    font.weight: Font.DemiBold
  }
}
