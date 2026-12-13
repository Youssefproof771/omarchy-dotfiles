import QtQuick

// The header of a quick card: a 17px medium
// title on the left, a mono meta line on the right ("On battery", "Week 47",
// "54°C"), an optional status dot before the meta, and trailing controls
// after it (a switch, a back button goes in `leading`).
//   SgCardHeader { title: "Wi-Fi"; meta: "On"; SgSwitch { ... } }
Item {
  id: root
  property string title: ""
  property string meta: ""
  property string status: ""           // SgStatusDot status before the meta; "" hides it
  property color metaColor: SgTheme.muted
  default property alias trailing: tail.data
  property alias leading: lead.data
  implicitWidth: 300
  implicitHeight: SgTheme.pebble ? 26 : 22

  Row {
    id: lead
    anchors.verticalCenter: parent.verticalCenter
    spacing: 8
  }
  Text {
    id: titleText
    x: lead.width > 0 ? lead.width + 8 : 0
    anchors.verticalCenter: parent.verticalCenter
    width: Math.max(0, right.x - x - 8)
    text: root.title
    textFormat: Text.PlainText
    elide: Text.ElideRight
    color: SgTheme.text
    font.family: SgTheme.font
    font.pixelSize: SgTheme.pebble ? 20 : 17
    font.weight: SgTheme.pebble ? Font.Light : Font.Medium
    font.letterSpacing: -0.17
  }
  Row {
    id: right
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    spacing: 8
    Row {
      visible: root.meta !== ""
      anchors.verticalCenter: parent.verticalCenter
      spacing: 6
      SgStatusDot {
        visible: root.status !== ""
        anchors.verticalCenter: parent.verticalCenter
        status: root.status !== "" ? root.status : "idle"
      }
      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.meta
        textFormat: Text.PlainText
        color: root.metaColor
        font.family: SgTheme.mono
        font.pixelSize: 12
      }
    }
    Row {
      id: tail
      anchors.verticalCenter: parent.verticalCenter
      spacing: 8
    }
  }
}
