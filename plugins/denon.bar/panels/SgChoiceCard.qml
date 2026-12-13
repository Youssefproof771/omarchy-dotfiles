import QtQuick

// A choice drawn as a picture: a framed preview over a
// label, the chosen card in the one state with a strong rim and a check.
// The preview is the caller's: put it inside (it fills a 92-tall slot,
// radius 9, clipped). Cards in a row share the width; one is checked.
//   SgChoiceCard { text: "Dark"; checked: mode === "dark"; onClicked: setMode("dark")
//                  Rectangle { anchors.fill: parent; color: "#0d0d0d" } }
// Return, Enter and Space pick it while focused.
Item {
  id: root
  property bool checked: false
  property string text: ""
  property int previewHeight: 92
  property string tooltip: ""
  default property alias preview: slot.data
  signal clicked()

  readonly property bool hovered: mouse.containsMouse
  implicitWidth: 218
  implicitHeight: 10 + previewHeight + 10 + 18 + 10
  activeFocusOnTab: enabled
  Keys.onReturnPressed: if (enabled) clicked()
  Keys.onEnterPressed: if (enabled) clicked()
  Keys.onSpacePressed: if (enabled) clicked()
  Accessible.role: Accessible.RadioButton
  Accessible.name: text
  Accessible.checked: checked

  Rectangle {
    id: frame
    anchors.fill: parent
    radius: SgTheme.radiusPane
    color: root.checked && root.enabled ? SgTheme.ctlFill : root.hovered && root.enabled ? SgTheme.ghostHover : "transparent"
    border.width: 1
    border.color: !root.enabled ? SgTheme.ctlOffBorder
      : root.checked || root.activeFocus ? SgTheme.focus
      : root.hovered ? SgTheme.ctlHoverBorder : SgTheme.ctlBorder
    SolidEdge { force: true; shown: root.checked && root.enabled; edgeColor: "transparent"; rimColor: SgTheme.ctlTop }
  }
  Item {
    id: slot
    x: 10
    y: 10
    width: parent.width - 20
    height: root.previewHeight
    clip: true
    opacity: root.enabled ? 1 : 0.45
  }
  Text {
    x: 12
    y: slot.y + slot.height + 10
    width: parent.width - 24 - (check.visible ? check.width + 6 : 0)
    text: root.text
    textFormat: Text.PlainText
    elide: Text.ElideRight
    color: !root.enabled ? SgTheme.disabled : root.checked ? SgTheme.text : SgTheme.textSoft
    font.family: SgTheme.font
    font.pixelSize: 13
    font.weight: Font.Medium
  }
  SgIcon {
    id: check
    visible: root.checked
    anchors.right: parent.right
    anchors.rightMargin: 12
    y: slot.y + slot.height + 12
    name: "check"
    size: 14
    stroke: 2.2
    color: root.enabled ? SgTheme.text : SgTheme.disabled
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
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
