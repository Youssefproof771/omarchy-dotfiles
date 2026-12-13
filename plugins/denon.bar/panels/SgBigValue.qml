import QtQuick

// The big reading of a quick card: a 34px semibold
// value with an optional small label above, a unit or note on its baseline
// ("PM", "4 h 12 min remaining") and a caption below.
//   SgBigValue { value: "78%"; suffix: "4 h 12 min remaining" }
//   SgBigValue { value: "5:02"; suffix: "PM"; suffixStrong: true; caption: "Sunday, November 22" }
//   SgBigValue { label: "Processor"; value: "23%" }
Column {
  id: root
  property string label: ""
  property string value: ""
  property string suffix: ""
  property bool suffixStrong: false    // 15 medium ("PM") instead of 13 regular
  property string caption: ""
  property color valueColor: SgTheme.text
  spacing: 2

  Text {
    visible: root.label !== ""
    text: root.label
    textFormat: Text.PlainText
    color: SgTheme.faint
    font.family: SgTheme.font
    font.pixelSize: 12
    font.weight: Font.Medium
  }
  Row {
    spacing: root.suffixStrong ? 6 : 10
    width: parent.width
    Text {
      id: big
      text: root.value
      textFormat: Text.PlainText
      color: root.valueColor
      font.family: SgTheme.font
      font.pixelSize: 34
      font.weight: Font.DemiBold
      font.letterSpacing: -1.02
      height: 38
      verticalAlignment: Text.AlignVCenter
    }
    Text {
      visible: root.suffix !== ""
      width: Math.max(0, parent.width - big.width - parent.spacing)
      y: big.baselineOffset - baselineOffset
      text: root.suffix
      textFormat: Text.PlainText
      elide: Text.ElideRight
      color: SgTheme.muted
      font.family: SgTheme.font
      font.pixelSize: root.suffixStrong ? 15 : 13
      font.weight: root.suffixStrong ? Font.Medium : Font.Normal
    }
  }
  Text {
    visible: root.caption !== ""
    width: parent.width
    text: root.caption
    textFormat: Text.PlainText
    elide: Text.ElideRight
    color: SgTheme.muted
    font.family: SgTheme.font
    font.pixelSize: 13
  }
}
