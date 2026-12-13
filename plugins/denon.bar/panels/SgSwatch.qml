import QtQuick

// A round colour swatch. The chosen one wears a ring in
// the text colour, 2px out from the dot (box-shadow 0 0 0 2px page,
// 0 0 0 3.5px text). Colour here is the choice itself, so it is allowed.
//   Row { spacing: 8; SgSwatch { color: "#83c1a0"; checked: true; tooltip: "Sage" } }
// Return, Enter and Space pick it while focused; focus draws the ring faintly.
Item {
  id: root
  property color color: SgTheme.ink
  property bool checked: false
  property int size: 22
  property string tooltip: ""
  signal clicked()

  implicitWidth: size
  implicitHeight: size
  activeFocusOnTab: enabled
  Keys.onReturnPressed: if (enabled) clicked()
  Keys.onEnterPressed: if (enabled) clicked()
  Keys.onSpacePressed: if (enabled) clicked()
  Accessible.role: Accessible.RadioButton
  Accessible.name: tooltip
  Accessible.checked: checked

  Rectangle {
    visible: root.checked || root.activeFocus || mouse.containsMouse
    anchors.centerIn: parent
    width: root.size + 7
    height: width
    radius: width / 2
    color: "transparent"
    border.width: 1.5
    border.color: root.checked ? SgTheme.text : root.activeFocus ? SgTheme.focus : SgTheme.ctlHoverBorder
  }
  Rectangle {
    anchors.fill: parent
    radius: width / 2
    color: root.color
    opacity: root.enabled ? 1 : 0.35
    border.width: 1
    border.color: SgTheme.hairline
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    anchors.margins: -3
    enabled: root.enabled
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
  SgTooltip {
    text: root.tooltip
    visible: root.tooltip !== "" && mouse.containsMouse
  }
}
