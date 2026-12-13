import QtQuick

// The keyboard focus ring around a solid (ink) control: a gap the colour of
// the page, then a 1px ring. Fills its parent's `target`.
Item {
  id: root
  property Item target: parent
  property real radius: target && target.radius !== undefined ? target.radius : 0
  property bool shown: false
  visible: shown
  x: target ? target.x : 0
  y: target ? target.y : 0
  width: target ? target.width : 0
  height: target ? target.height : 0
  Rectangle {
    anchors.fill: parent
    anchors.margins: -3
    radius: root.radius + 3
    color: "transparent"
    border.width: 1
    border.color: SgTheme.focus
  }
  Rectangle {
    anchors.fill: parent
    anchors.margins: -2
    radius: root.radius + 2
    color: "transparent"
    border.width: 2
    border.color: SgTheme.page
  }
}
