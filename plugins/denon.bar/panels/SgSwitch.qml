import QtQuick
import qs.Commons

// Solid Glass switch: 36 x 20. Off is a dark well, on is ink.
//   SgSwitch { checked: nightLight; text: "Night light"; onToggled: (on) => setNightLight(on) }
// With autoToggle (default) a click flips `checked` itself; set it false
// when `checked` is bound to outside state and the handler sets it.
Item {
  id: root
  property bool checked: false
  property string text: ""
  property bool autoToggle: true
  property string forceState: ""      // "", "hover", "focus" (showcase)
  signal toggled(bool checked)

  readonly property bool hovered: forceState === "hover" || mouse.containsMouse
  readonly property bool focused: forceState === "focus" || activeFocus
  implicitWidth: track.width + (text !== "" ? 12 + label.implicitWidth : 0)
  implicitHeight: 20
  activeFocusOnTab: enabled
  Keys.onSpacePressed: flip()
  Keys.onReturnPressed: flip()

  function flip() {
    if (!enabled) return
    var next = !checked
    if (autoToggle) checked = next
    toggled(next)
  }

  SgFocusRing { target: track; shown: root.focused && root.enabled }
  Rectangle {
    id: track
    Behavior on color { enabled: SgTheme.pebble; ColorAnimation { duration: Style.duration(135) } }
    width: 36
    height: 20
    radius: 10
    anchors.verticalCenter: parent.verticalCenter
    color: root.checked ? (root.enabled ? SgTheme.ink : SgTheme.inkMuted) : (root.enabled ? SgTheme.well : SgTheme.wellOff)
    border.width: root.checked ? 0 : 1
    border.color: !root.enabled ? SgTheme.wellOffRing : root.hovered ? SgTheme.wellRingHover : SgTheme.wellRing
    SolidEdge {
      force: true
      edgeColor: "transparent"
      rimColor: root.checked && root.enabled ? SgTheme.inkTop : "transparent"
    }
    Rectangle {
      width: 16
      height: 16
      radius: 8
      x: root.checked ? 18 : 2
      Behavior on x {
        enabled: SgTheme.pebble
        NumberAnimation { duration: Style.duration(155); easing.type: Easing.OutCubic }
      }
      y: 2
      color: root.checked ? (root.enabled ? SgTheme.inkFg : SgTheme.inkMutedFg)
        : !root.enabled ? SgTheme.knobOffDisabled : root.hovered ? SgTheme.knobOffHover : SgTheme.knobOff
    }
  }
  Text {
    id: label
    visible: root.text !== ""
    x: track.width + 12
    anchors.verticalCenter: parent.verticalCenter
    text: root.text
    textFormat: Text.PlainText
    color: root.enabled ? SgTheme.textSoft : SgTheme.disabled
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
