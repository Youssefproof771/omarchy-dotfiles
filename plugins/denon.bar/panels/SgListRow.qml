import QtQuick
import qs.Commons

// A list row with fixed lanes, so icons, values, dots and times
// line up down a list:
//   [icon 16 | letter tile 24] label ........ value  [dot 12] [meta 44] [chevron 12]
// compact: a nav row, 30 tall, radius 9 (icon, label, value). Otherwise a
// list row, 44 tall, radius 11. One armed row per list. Extra trailing
// items (a switch, a badge) go inside, before the chevron.
//   SgListRow { icon: "wifi"; label: "Wi-Fi"; value: "Connected"; compact: true; onClicked: ... }
Item {
  id: root
  property bool compact: false
  property string icon: ""
  property string letter: ""
  property string label: ""
  property string value: ""
  property string status: ""           // a SgStatusDot status; "" leaves the lane out
  property bool statusLane: status !== ""
  property string meta: ""
  property bool metaLane: meta !== ""
  property bool chevron: false
  property bool armed: false
  property bool hoverLook: false       // showcase
  default property alias trailing: extra.data
  signal clicked()

  readonly property bool hot: enabled && (mouse.containsMouse || hoverLook)
  readonly property bool lifted: enabled && (hot || armed)
  implicitWidth: 440
  implicitHeight: compact ? 30 : 44

  Rectangle {
    anchors.fill: parent
    radius: root.compact ? SgTheme.radiusSmall : SgTheme.radius
    Behavior on color { enabled: SgTheme.pebble; ColorAnimation { duration: Style.duration(100) } }
    color: root.armed && root.enabled ? SgTheme.ctlFill : root.hot ? SgTheme.ghostHover : "transparent"
    border.width: root.armed && root.enabled ? 1 : 0
    border.color: SgTheme.ctlBorder
    SolidEdge { force: true; shown: root.armed && root.enabled; edgeColor: "transparent"; rimColor: SgTheme.ctlTop }
  }
  Row {
    x: root.compact ? 8 : 10
    width: parent.width - x - (root.compact ? 6 : 12)
    height: parent.height
    spacing: root.compact ? 10 : 12
    Item {
      visible: root.icon !== "" || root.letter !== ""
      width: root.letter !== "" ? 24 : 16
      height: width
      anchors.verticalCenter: parent.verticalCenter
      SgIcon {
        visible: root.letter === ""
        anchors.centerIn: parent
        name: root.icon
        color: !root.enabled ? SgTheme.disabled : root.lifted ? SgTheme.text : SgTheme.muted
      }
      SgLetterTile {
        visible: root.letter !== ""
        letter: root.letter
        enabled: root.enabled
      }
    }
    Text {
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width - x - tail.width - (tail.width > 0 ? parent.spacing : 0)
      text: root.label
      textFormat: Text.PlainText
      elide: Text.ElideRight
      color: !root.enabled ? SgTheme.disabled : root.lifted ? SgTheme.text : SgTheme.textSoft
      font.family: SgTheme.font
      font.pixelSize: 13
      font.weight: Font.Medium
    }
    Row {
      id: tail
      anchors.verticalCenter: parent.verticalCenter
      spacing: root.compact ? 10 : 12
      Text {
        visible: root.value !== ""
        anchors.verticalCenter: parent.verticalCenter
        text: root.value
        textFormat: Text.PlainText
        color: !root.enabled ? SgTheme.disabled : root.lifted ? SgTheme.muted : SgTheme.faint
        font.family: SgTheme.font
        font.pixelSize: 12
      }
      Row {
        id: extra
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
      }
      Item {
        visible: root.statusLane
        width: 12
        height: 12
        anchors.verticalCenter: parent.verticalCenter
        SgStatusDot {
          anchors.centerIn: parent
          visible: root.status !== ""
          status: root.enabled ? root.status : "idle"
        }
      }
      Text {
        visible: root.metaLane
        width: 44
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: root.meta
        textFormat: Text.PlainText
        color: !root.enabled ? SgTheme.disabled : root.armed ? SgTheme.muted : SgTheme.faint
        font.family: SgTheme.mono
        font.pixelSize: 11
      }
      SgIcon {
        visible: root.chevron
        anchors.verticalCenter: parent.verticalCenter
        name: "chevron"
        size: 12
        stroke: 2.2
        color: !root.enabled ? SgTheme.disabled : root.lifted ? SgTheme.text : SgTheme.muted
      }
    }
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    z: -1
    enabled: root.enabled
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
