import QtQuick

// Solid Glass checkbox: a 16px box, radius 5. Off is a dark well,
// on (or mixed, some of a group) is ink with a dark mark.
//   SgCheckbox { checked: showDate; text: "Show the date"; onToggled: (on) => ... }
Item {
  id: root
  property bool checked: false
  property bool mixed: false
  property string text: ""
  property bool autoToggle: true
  property string forceState: ""      // "", "hover", "focus" (showcase)
  signal toggled(bool checked)

  readonly property bool on: checked || mixed
  readonly property bool hovered: forceState === "hover" || mouse.containsMouse
  readonly property bool focused: forceState === "focus" || activeFocus
  implicitWidth: box.width + (text !== "" ? 10 + label.implicitWidth : 0)
  implicitHeight: 20
  activeFocusOnTab: enabled
  Keys.onSpacePressed: flip()

  function flip() {
    if (!enabled) return
    var next = mixed ? true : !checked
    if (autoToggle) { checked = next; mixed = false }
    toggled(next)
  }

  Rectangle {
    id: box
    width: 16
    height: 16
    radius: 5
    anchors.verticalCenter: parent.verticalCenter
    color: root.on ? (root.enabled ? SgTheme.ink : SgTheme.inkMuted) : (root.enabled ? SgTheme.well : SgTheme.wellOff)
    border.width: root.on ? 0 : 1
    border.color: !root.enabled ? SgTheme.wellOffRing : root.focused ? SgTheme.focus
      : root.hovered ? SgTheme.boxRingHover : SgTheme.boxRing
    SolidEdge {
      force: true
      edgeColor: "transparent"
      rimColor: root.on && root.enabled ? SgTheme.inkTop : "transparent"
    }
    SgIcon {
      visible: root.on
      anchors.centerIn: parent
      name: root.mixed ? "minus" : "check"
      size: 12
      stroke: 3.2
      color: root.enabled ? SgTheme.inkFg : SgTheme.inkMutedFg
    }
  }
  SgFocusRing { target: box; shown: root.on && root.focused && root.enabled }
  Text {
    id: label
    visible: root.text !== ""
    x: box.width + 10
    anchors.verticalCenter: parent.verticalCenter
    text: root.text
    textFormat: Text.PlainText
    color: !root.enabled ? SgTheme.disabled : root.on ? SgTheme.text : SgTheme.textSoft
    font.family: SgTheme.font
    font.pixelSize: 13
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    enabled: root.enabled
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.flip()
  }
}
