import QtQuick
import qs.Commons as Commons
import "../denon.bar/panels" as Kit

// Shared heading and optional breadcrumb trail.
Column {
  id: root
  property string title: ""
  property string subtitle: ""
  property var trail: []               // crumbs before the title, oldest first
  signal crumbClicked(int index)

  width: parent ? parent.width : 680
  spacing: 6

  Item {
    width: parent.width
    height: Kit.SgTheme.pebble ? 40 : 32
    Row {
      visible: root.trail.length > 0
      y: -30
      spacing: 6
      Repeater {
        model: root.trail
        Row {
          required property var modelData
          required property int index
          spacing: 6
          Text {
            id: crumb
            anchors.verticalCenter: parent.verticalCenter
            activeFocusOnTab: Kit.SgTheme.pebble && visible
            Accessible.role: Accessible.Link
            Accessible.name: text
            Accessible.onPressAction: root.crumbClicked(index)
            Keys.onReturnPressed: root.crumbClicked(index)
            Keys.onEnterPressed: root.crumbClicked(index)
            Keys.onSpacePressed: root.crumbClicked(index)
            text: modelData
            textFormat: Text.PlainText
            color: activeFocus || crumbMouse.containsMouse ? Kit.SgTheme.text : Kit.SgTheme.pebble ? Kit.SgTheme.ink : Kit.SgTheme.faint
            font.family: Kit.SgTheme.font
            font.pixelSize: 12
            font.weight: Font.Medium
            Rectangle {
              anchors.left: parent.left
              y: parent.height + 1
              height: 1
              width: crumb.activeFocus || crumbMouse.containsMouse ? crumb.width : 0
              color: Kit.SgTheme.ink
              visible: Kit.SgTheme.pebble
              Behavior on width { NumberAnimation { duration: Commons.Style.duration(120); easing.type: Easing.OutCubic } }
            }
            MouseArea {
              id: crumbMouse
              anchors.fill: parent
              anchors.margins: -3
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: root.crumbClicked(index)
            }
          }
          Kit.SgIcon { anchors.verticalCenter: parent.verticalCenter; name: "chevron"; size: 10; stroke: 2.2; color: Kit.SgTheme.faint }
        }
      }
      Text {
        text: root.title
        textFormat: Text.PlainText
        color: Kit.SgTheme.text
        font.family: Kit.SgTheme.font
        font.pixelSize: 12
        font.weight: Font.Medium
      }
    }
    Text {
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width
      text: root.title
      textFormat: Text.PlainText
      elide: Text.ElideRight
      color: Kit.SgTheme.text
      font.family: Kit.SgTheme.font
      font.pixelSize: Kit.SgTheme.pebble ? 33 : 26
      font.weight: Kit.SgTheme.pebble ? Font.Light : Font.DemiBold
      font.letterSpacing: -0.52
    }
  }
  Text {
    visible: root.subtitle !== ""
    width: parent.width
    text: root.subtitle
    textFormat: Text.PlainText
    wrapMode: Text.Wrap
    lineHeight: 20
    lineHeightMode: Text.FixedHeight
    color: Kit.SgTheme.muted
    font.family: Kit.SgTheme.font
    font.pixelSize: 14
  }
}
