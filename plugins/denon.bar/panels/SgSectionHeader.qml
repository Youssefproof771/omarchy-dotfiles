import QtQuick

// Section headers. Labels are sentence case, never uppercase.
//   kind "label"  12px medium over a group, with an optional action on the
//                 right ("Reset"); emits actionClicked
//   kind "page"   a page title, 26 semibold, with an optional subtitle
Item {
  id: root
  property string kind: "label"
  property string text: ""
  property string subtitle: ""
  property string action: ""
  signal actionClicked()
  readonly property bool page: kind === "page"
  implicitWidth: 300
  implicitHeight: page ? pageCol.implicitHeight : 16

  Item {
    visible: !root.page
    anchors.fill: parent
    anchors.leftMargin: 4
    anchors.rightMargin: 4
    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.text
      textFormat: Text.PlainText
      color: SgTheme.pebble ? SgTheme.textSoft : SgTheme.faint
      font.family: SgTheme.font
      font.pixelSize: 12
      font.weight: Font.Medium
    }
    Text {
      id: act
      visible: root.action !== ""
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      text: root.action
      textFormat: Text.PlainText
      color: actMouse.containsMouse ? SgTheme.text : SgTheme.pebble ? SgTheme.ink : SgTheme.muted
      font.family: SgTheme.font
      font.pixelSize: 12
      font.weight: Font.Medium
      MouseArea {
        id: actMouse
        anchors.fill: parent
        anchors.margins: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.actionClicked()
      }
    }
  }
  Column {
    id: pageCol
    visible: root.page
    width: parent.width
    spacing: 4
    Text {
      width: parent.width
      text: root.text
      textFormat: Text.PlainText
      color: SgTheme.text
      font.family: SgTheme.font
      font.pixelSize: 26
      font.weight: SgTheme.pebble ? Font.Light : Font.DemiBold
      font.letterSpacing: -0.52
    }
    Text {
      visible: root.subtitle !== ""
      width: parent.width
      text: root.subtitle
      textFormat: Text.PlainText
      wrapMode: Text.Wrap
      color: SgTheme.muted
      font.family: SgTheme.font
      font.pixelSize: 13
    }
  }
}
