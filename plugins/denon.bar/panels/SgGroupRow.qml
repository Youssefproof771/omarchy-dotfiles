import QtQuick

// A row in a SgGroup: title, an optional subtitle under it,
// and the control on the right (put it inside). 44 tall with one line,
// 14px padding with two. Disabled dims the text; disable the control too.
//   SgGroupRow { title: "Night light"; subtitle: "Warmer screen after sunset"; SgSwitch { } }
//   SgGroupRow { title: "Corners"; value: "20px" }
Item {
  id: root
  property string title: ""
  property string subtitle: ""
  property string value: ""            // mono value on the right, when there is no control
  property bool divider: false         // set by SgGroup
  default property alias control: slot.data
  signal clicked()

  width: parent ? parent.width : implicitWidth
  implicitWidth: 450
  implicitHeight: subtitle !== "" ? texts.implicitHeight + 28 : 44

  Column {
    id: texts
    x: 16
    anchors.verticalCenter: parent.verticalCenter
    width: parent.width - 32 - slot.width - (slot.width > 0 ? 16 : 0) - (valueText.visible ? valueText.implicitWidth + 16 : 0)
    spacing: 2
    Text {
      width: parent.width
      text: root.title
      textFormat: Text.PlainText
      elide: Text.ElideRight
      color: root.enabled ? SgTheme.text : SgTheme.disabled
      font.family: SgTheme.font
      font.pixelSize: 13
      font.weight: Font.Medium
    }
    Text {
      visible: root.subtitle !== ""
      width: parent.width
      text: root.subtitle
      textFormat: Text.PlainText
      wrapMode: Text.Wrap
      color: root.enabled ? SgTheme.faint : SgTheme.disabled
      font.family: SgTheme.font
      font.pixelSize: 13
    }
  }
  Text {
    id: valueText
    visible: root.value !== ""
    anchors.right: slot.left
    anchors.rightMargin: slot.width > 0 ? 16 : 0
    anchors.verticalCenter: parent.verticalCenter
    text: root.value
    textFormat: Text.PlainText
    color: root.enabled ? SgTheme.muted : SgTheme.disabled
    font.family: SgTheme.mono
    font.pixelSize: 12
  }
  Item {
    id: slot
    anchors.right: parent.right
    anchors.rightMargin: 16
    anchors.verticalCenter: parent.verticalCenter
    width: childrenRect.width
    height: childrenRect.height
  }
  Rectangle {
    visible: root.divider
    anchors.bottom: parent.bottom
    width: parent.width
    height: 1
    color: SgTheme.groupDivider
  }
}
