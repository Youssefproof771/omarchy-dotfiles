import QtQuick
import qs.Commons

// Solid Glass button. Five kinds, two heights:
//   kind "primary"      the ink: one per surface
//   kind "secondary"    clear glass, the default button
//   kind "ghost"        quiet, inside rows and bars
//   kind "destructive"  neutral glass body, red label
//   icon with no text   square icon-only button; give it a `tooltip`
// small: 28 tall instead of 34. Focus (keyboard) draws the ring; a click
// does not take focus. Return, Enter and Space press it.
Item {
  id: root
  property string text: ""
  property string kind: "secondary"
  property bool small: false
  property string icon: ""
  property string tooltip: ""
  property string tooltipShortcut: ""
  // Held-open look (a trigger whose menu is open), same as hover.
  property bool armed: false
  // Draw a state for the showcase: "", "hover", "pressed", "focus".
  property string forceState: ""
  signal clicked()

  readonly property bool iconOnly: text === "" && icon !== ""
  readonly property bool ink: kind === "primary"
  readonly property bool ghost: kind === "ghost"
  readonly property bool hovered: forceState === "hover" || mouse.containsMouse || armed
  readonly property bool pressed: forceState === "pressed" || mouse.pressed
  readonly property bool focused: forceState === "focus" || activeFocus
  readonly property int h: small ? 28 : 34
  readonly property int pad: small ? 10 : 14

  implicitHeight: h
  implicitWidth: iconOnly ? h : content.implicitWidth + pad * 2
  activeFocusOnTab: enabled
  Keys.onReturnPressed: if (enabled) clicked()
  Keys.onEnterPressed: if (enabled) clicked()
  Keys.onSpacePressed: if (enabled) clicked()

  readonly property color fillColor: {
    if (ink) return !enabled ? SgTheme.inkOff : pressed ? SgTheme.inkPress : hovered ? SgTheme.inkHover : SgTheme.ink
    if (ghost) return !enabled ? "transparent" : pressed ? SgTheme.ctlFill : (hovered && !focused) ? SgTheme.ghostHover : "transparent"
    return !enabled ? SgTheme.ctlOffFill : pressed ? SgTheme.ctlPressFill : focused ? SgTheme.ctlFill
      : hovered ? SgTheme.ctlHoverFill : SgTheme.ctlFill
  }
  readonly property color borderColor: {
    if (ink) return "transparent"
    if (!enabled) return ghost ? "transparent" : SgTheme.ctlOffBorder
    if (focused && !pressed) return SgTheme.focus
    if (ghost) return pressed ? SgTheme.ctlBorder : "transparent"
    return pressed ? SgTheme.ctlPressBorder : hovered ? SgTheme.ctlHoverBorder : SgTheme.ctlBorder
  }
  readonly property color topColor: {
    if (!enabled) return "transparent"
    if (ink) return pressed ? SgTheme.ctlPressShade : SgTheme.inkTop
    if (pressed) return ghost ? SgTheme.ctlTop : SgTheme.ctlPressShade
    if (ghost) return "transparent"
    return SgTheme.ctlTop
  }
  readonly property color labelColor: {
    if (!enabled) return SgTheme.disabled
    if (ink) return SgTheme.inkFg
    if (kind === "destructive") return pressed ? Qt.darker(SgTheme.danger, 1.14) : SgTheme.danger
    if (ghost) return (hovered || pressed || focused) ? SgTheme.text : SgTheme.textSoft
    return pressed ? SgTheme.textSoft : SgTheme.text
  }
  readonly property color iconColor: {
    if (!iconOnly) return labelColor
    if (!enabled) return SgTheme.disabled
    if (ink) return SgTheme.inkFg
    return (hovered || pressed || focused || !ghost) ? SgTheme.text : SgTheme.muted
  }

  // Ink focus: a page-coloured gap, then the ring.
  Rectangle {
    visible: root.ink && root.focused && root.enabled
    anchors.fill: body
    anchors.margins: -3
    radius: body.radius + 3
    color: "transparent"
    border.width: 1
    border.color: SgTheme.focus
  }
  Rectangle {
    visible: root.ink && root.focused && root.enabled
    anchors.fill: body
    anchors.margins: -2
    radius: body.radius + 2
    color: "transparent"
    border.width: 2
    border.color: SgTheme.page
  }

  Rectangle {
    id: body
    anchors.fill: parent
    radius: root.small ? SgTheme.radiusSmall : SgTheme.radius
    color: root.fillColor
    Behavior on color {
      enabled: SgTheme.pebble && !root.pressed
      ColorAnimation { duration: Style.duration(100) }
    }
    border.width: root.ink ? 0 : 1
    border.color: root.borderColor
    SolidEdge {
      force: true
      edgeColor: "transparent"
      rimColor: root.topColor
      underColor: root.ink && root.enabled && !root.pressed ? SgTheme.inkUnder : "transparent"
    }
  }

  Row {
    id: content
    anchors.centerIn: parent
    spacing: 8
    SgIcon {
      visible: root.icon !== ""
      anchors.verticalCenter: parent.verticalCenter
      name: root.icon
      size: root.iconOnly ? (root.small ? 15 : 16) : (root.small ? 14 : 16)
      stroke: root.small && root.iconOnly ? 2 : 1.8
      color: root.iconColor
    }
    Text {
      visible: root.text !== ""
      anchors.verticalCenter: parent.verticalCenter
      text: root.text
      textFormat: Text.PlainText
      color: root.labelColor
      font.family: SgTheme.font
      font.pixelSize: root.small ? 12 : 13
      font.weight: root.ink ? Font.DemiBold : Font.Medium
    }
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
    visible: root.tooltip !== "" && mouse.containsMouse && !mouse.pressed
    text: root.tooltip
    shortcut: root.tooltipShortcut
  }
}
