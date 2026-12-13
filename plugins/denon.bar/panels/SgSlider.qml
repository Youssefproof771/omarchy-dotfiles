import QtQuick
import QtQuick.Effects

// Solid Glass slider: an 8px well, an ink fill and an 18px knob,
// with an optional icon before it and the value after it (mono, 36 wide).
//   SgSlider { icon: "sound"; value: volume; onMoved: (v) => setVolume(v) }
// `value` runs from `from` to `to`; `stepSize` 0 is continuous. Arrows step
// it while focused (stepSize, or a hundredth).
Item {
  id: root
  property real value: 0
  property real from: 0
  property real to: 1
  property real stepSize: 0
  property string icon: ""
  property bool showValue: true
  property string valueText: Math.round(fraction * 100) + "%"
  property string forceState: ""      // "", "dragging", "focus" (showcase)
  signal moved(real value)

  readonly property real fraction: to > from ? Math.max(0, Math.min(1, (value - from) / (to - from))) : 0
  readonly property bool dragging: forceState === "dragging" || drag.pressed
  readonly property bool focused: forceState === "focus" || activeFocus
  implicitWidth: 300
  implicitHeight: 20
  activeFocusOnTab: enabled
  Keys.onLeftPressed: nudge(-1)
  Keys.onRightPressed: nudge(1)

  function setFrom(px) {
    var f = Math.max(0, Math.min(1, px / track.width))
    var v = from + f * (to - from)
    if (stepSize > 0) v = from + Math.round((v - from) / stepSize) * stepSize
    v = Math.max(from, Math.min(to, v))
    if (v !== value) { value = v; moved(v) }
  }
  function nudge(dir) {
    if (!enabled) return
    var s = stepSize > 0 ? stepSize : (to - from) / 100
    var v = Math.max(from, Math.min(to, value + dir * s))
    if (v !== value) { value = v; moved(v) }
  }

  SgIcon {
    id: lead
    visible: root.icon !== ""
    anchors.verticalCenter: parent.verticalCenter
    name: root.icon
    size: 16
    color: !root.enabled ? SgTheme.disabled : root.dragging ? SgTheme.text : SgTheme.muted
  }
  Item {
    id: track
    x: lead.visible ? lead.width + 12 : 0
    width: parent.width - x - (valueLabel.visible ? valueLabel.width + 12 : 0)
    height: parent.height
    Rectangle {
      id: well
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width
      height: 8
      radius: 4
      color: root.enabled ? SgTheme.well : SgTheme.wellOff
      border.width: 1
      border.color: root.enabled ? SgTheme.wellRing : SgTheme.wellOffRing
    }
    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      width: Math.round(root.fraction * parent.width)
      height: 8
      radius: 4
      visible: width > 0
      color: !root.enabled ? SgTheme.inkMuted : root.dragging ? SgTheme.inkHover : SgTheme.ink
    }
    Item {
      id: knobHolder
      width: 18
      height: 18
      x: Math.round(root.fraction * parent.width) - 9
      anchors.verticalCenter: parent.verticalCenter
      Rectangle {
        visible: root.dragging && root.enabled
        anchors.fill: parent
        anchors.margins: -5
        radius: 14
        color: SgTheme.dragHalo
      }
      RectangularShadow {
        visible: root.enabled
        anchors.fill: knob
        radius: 9
        offset.y: 2
        blur: 5
        color: SgTheme.knobShade
      }
      Rectangle {
        id: knob
        anchors.fill: parent
        radius: 9
        color: !root.enabled ? SgTheme.inkMuted : root.dragging ? "#ffffff" : SgTheme.knob
      }
      SgFocusRing { target: knob; radius: 9; shown: root.focused && root.enabled && !root.dragging }
    }
    MouseArea {
      id: drag
      anchors.fill: parent
      anchors.leftMargin: -9
      anchors.rightMargin: -9
      enabled: root.enabled
      cursorShape: Qt.PointingHandCursor
      preventStealing: true
      onPressed: (m) => root.setFrom(m.x - 9)
      onPositionChanged: (m) => { if (pressed) root.setFrom(m.x - 9) }
    }
  }
  Text {
    id: valueLabel
    visible: root.showValue
    width: 36
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    horizontalAlignment: Text.AlignRight
    text: root.valueText
    textFormat: Text.PlainText
    color: !root.enabled ? SgTheme.disabled : root.dragging ? SgTheme.text : SgTheme.muted
    font.family: SgTheme.mono
    font.pixelSize: 12
  }
}
