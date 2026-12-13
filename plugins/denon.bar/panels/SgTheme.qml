pragma Singleton
import QtQuick

import qs.Commons as Commons

// Newer surfaces remain available in both materials. Pebble follows the live
// Omarchy palette and Shape controls, even when no Solid Glass file is loaded.
QtObject {
  id: t
  readonly property bool pebble: !SolidGlass.on
  readonly property color accent: Commons.Color.accent
  readonly property color popup: Commons.Color.popups.background
  readonly property color wash: Qt.rgba(accent.r, accent.g, accent.b, light ? 0.12 : 0.16)
  readonly property color line: Qt.rgba(fg.r, fg.g, fg.b, 0.10)

  // Compute the contrasting label from the accent itself. A light desktop
  // can have either a dark blue or a pale yellow accent.
  readonly property real luminance: {
    var channels = [accent.r, accent.g, accent.b]
    for (var i = 0; i < 3; i++) {
      var c = channels[i]
      channels[i] = c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4)
    }
    return channels[0] * 0.2126 + channels[1] * 0.7152 + channels[2] * 0.0722
  }
  readonly property bool light: pebble ? page.hslLightness > 0.5 : SolidGlass.light
  readonly property color fg: pebble ? Commons.Color.foreground : SolidGlass.foreground
  readonly property color page: pebble ? Commons.Color.background : SolidGlass.page

  // ---- type -------------------------------------------------------------------
  readonly property string font: pebble ? SolidGlass.family : SolidGlass.font !== "" ? SolidGlass.font : "Geist"
  readonly property string mono: pebble ? Commons.Style.fontFamily : "Geist Mono"

  // ---- ink tones: white over dark, cool ink over light ------------------------
  // tone(a) = light ? rgba(#292e38, a) : rgba(#fff, a), spelled out per alpha.
  readonly property color _i: pebble ? fg : light ? "#292e38" : "#ffffff"

  // ---- text -------------------------------------------------------------------
  readonly property color text: fg                                       // #fafafa / #0d0d0d
  readonly property color textSoft: Qt.tint(page, Qt.rgba(fg.r, fg.g, fg.b, light ? 0.86 : 0.84)) // #d4d4d4 / #2b2b2b
  readonly property color muted: pebble ? Qt.tint(page, Qt.rgba(fg.r, fg.g, fg.b, light ? 0.90 : 0.80)) : SolidGlass.mutedFg
  readonly property color faint: pebble ? Qt.tint(page, Qt.rgba(fg.r, fg.g, fg.b, light ? 0.84 : 0.71)) : Qt.tint(page, Qt.rgba(fg.r, fg.g, fg.b, light ? 0.55 : 0.53))
  readonly property color disabled: Qt.tint(page, Qt.rgba(fg.r, fg.g, fg.b, light ? 0.35 : 0.41)) // #6e6e6e / #9a9a9a

  // ---- clear glass (secondary button, dropdown trigger, armed rows) -----------
  readonly property color ctlFill: pebble ? Qt.rgba(fg.r, fg.g, fg.b, 0.065) : SolidGlass.state
  readonly property color ctlBorder: pebble ? line : light ? SolidGlass.stateEdge : SolidGlass.stateRim
  readonly property color ctlTop: light ? SolidGlass.stateRim : SolidGlass.stateEdge
  readonly property color ctlHoverFill: pebble ? wash : Qt.rgba(_i.r, _i.g, _i.b, light ? 0.13 : 0.11)
  readonly property color ctlHoverBorder: pebble ? Qt.rgba(accent.r, accent.g, accent.b, 0.32) : light ? SolidGlass.stateEdge : SolidGlass.fieldRim
  readonly property color ctlPressFill: pebble ? Qt.rgba(accent.r, accent.g, accent.b, 0.24) : Qt.rgba(_i.r, _i.g, _i.b, light ? 0.05 : 0.04)
  readonly property color ctlPressBorder: pebble ? ctlHoverBorder : light ? SolidGlass.stateEdge : SolidGlass.wellRim
  readonly property color ctlPressShade: pebble ? "transparent" : light ? "#2e1f2d4c" : "#66000000"
  readonly property color ctlOffFill: Qt.rgba(_i.r, _i.g, _i.b, 0.03)
  readonly property color ctlOffBorder: Qt.rgba(_i.r, _i.g, _i.b, light ? 0.08 : 0.06)
  readonly property color ghostHover: pebble ? Qt.rgba(fg.r, fg.g, fg.b, 0.08) : SolidGlass.hoverFaint
  readonly property color focus: pebble ? Qt.rgba(accent.r, accent.g, accent.b, 0.78) : SolidGlass.focusLine

  // ---- ink (primary) ------------------------------------------------------------
  readonly property color ink: pebble ? accent : SolidGlass.primary
  readonly property color inkFg: pebble ? (luminance > 0.179 ? "#000000" : "#ffffff") : SolidGlass.primaryFg
  readonly property color inkTop: SolidGlass.primaryRim
  readonly property color inkUnder: SolidGlass.primaryUnder
  readonly property color inkHover: pebble ? Qt.tint(ink, Qt.rgba(1 - inkFg.r, 1 - inkFg.g, 1 - inkFg.b, 0.12)) : light ? "#000000" : "#ffffff"
  readonly property color inkPress: pebble ? Qt.tint(ink, Qt.rgba(1 - inkFg.r, 1 - inkFg.g, 1 - inkFg.b, 0.22)) : light ? "#333333" : "#cfcfcf"
  readonly property color inkOff: Qt.rgba(_i.r, _i.g, _i.b, light ? 0.13 : 0.10)
  // On, but disabled: a grey body, its mark the colour of the page.
  readonly property color inkMuted: pebble ? Qt.tint(page, Qt.rgba(accent.r, accent.g, accent.b, 0.32)) : light ? "#b9bcc4" : "#5c5c5c"
  readonly property color inkMutedFg: pebble ? page : light ? "#f4f5f7" : "#1d1d1d"

  // ---- wells: off switches, boxes, radios, tracks, segmented groups -----------
  readonly property color well: pebble ? Qt.rgba(fg.r, fg.g, fg.b, 0.09) : light ? "#1a1f2d4c" : SolidGlass.wellShade
  readonly property color wellRing: pebble ? line : light ? Qt.rgba(_i.r, _i.g, _i.b, 0.10) : SolidGlass.wellRim
  readonly property color wellRingHover: Qt.rgba(_i.r, _i.g, _i.b, light ? 0.16 : 0.18)
  readonly property color boxRing: Qt.rgba(_i.r, _i.g, _i.b, 0.16)        // checkbox / radio at rest
  readonly property color boxRingHover: Qt.rgba(_i.r, _i.g, _i.b, 0.28)
  readonly property color wellOff: light ? "#0d1f2d4c" : "#33000000"
  readonly property color wellOffRing: Qt.rgba(_i.r, _i.g, _i.b, light ? 0.10 : 0.06)
  readonly property color knobOff: pebble ? muted : light ? "#ffffff" : SolidGlass.mutedFg
  readonly property color knobOffHover: light ? "#ffffff" : textSoft
  readonly property color knobOffDisabled: light ? "#f4f5f7" : "#4a4a4a"
  readonly property color knob: pebble ? fg : SolidGlass.knob
  readonly property color knobShade: light ? "#4d1f2d4c" : SolidGlass.knobShade
  readonly property color dragHalo: Qt.rgba(_i.r, _i.g, _i.b, 0.12)

  // ---- fields -------------------------------------------------------------------
  readonly property color field: pebble ? Qt.rgba(fg.r, fg.g, fg.b, 0.055) : SolidGlass.field
  readonly property color fieldBorder: Qt.rgba(_i.r, _i.g, _i.b, light ? 0.14 : 0.10)
  readonly property color fieldOff: Qt.rgba(_i.r, _i.g, _i.b, 0.03)
  readonly property color fieldOffBorder: Qt.rgba(_i.r, _i.g, _i.b, light ? 0.08 : 0.06)
  readonly property color error: pebble ? Commons.Color.urgent : SolidGlass.destructive
  readonly property color errorBorder: Qt.rgba(error.r, error.g, error.b, 0.65)
  readonly property color keyBorder: pebble ? line : light ? SolidGlass.stateEdge : SolidGlass.stateRim

  // ---- what floats: menus, dialogs ----------------------------------------------
  readonly property color overlay: pebble ? Qt.rgba(popup.r, popup.g, popup.b, Math.max(0.88, popup.a)) : SolidGlass.overlay
  readonly property color overlayBorder: pebble ? Commons.Color.popups.border : light ? SolidGlass.border : "#24ffffff"
  readonly property color overlayTop: light ? "#ffffff" : "#1fffffff"
  readonly property color overlayShadow: pebble ? (light ? "#24101626" : "#6b000000") : light ? "#3d1f2d4c" : "#a6000000"
  readonly property color overlayContact: light ? "#0f1b2130" : "#4d000000"
  readonly property color menuSeparator: Qt.rgba(_i.r, _i.g, _i.b, 0.08)
  // Solid Glass keeps dark tooltips on both light and dark desktops.
  readonly property color tipFill: pebble ? Commons.Color.tooltip.background : light ? "#161616" : "#2e2e2e"
  readonly property color tipBorder: pebble ? Commons.Color.tooltip.border : "#24ffffff"
  readonly property color tipTop: "#1affffff"
  readonly property color tipText: pebble ? Commons.Color.tooltip.text : "#fafafa"
  readonly property color tipMuted: pebble ? muted : "#a4a4a4"
  readonly property color tipShadow: light ? "#3d1f2d4c" : "#8c000000"

  // ---- panes and groups ---------------------------------------------------------
  readonly property color pane: pebble ? Qt.rgba(popup.r, popup.g, popup.b, Math.max(0.90, popup.a)) : SolidGlass.window
  readonly property color paneBorder: pebble ? line : light ? SolidGlass.border : "#21ffffff"
  readonly property color paneTop: light ? "#ffffff" : "#1affffff"
  readonly property color group: pebble ? Qt.rgba(fg.r, fg.g, fg.b, light ? 0.045 : 0.04) : light ? SolidGlass.control : SolidGlass.hoverFaint
  readonly property color groupBorder: pebble ? Qt.rgba(fg.r, fg.g, fg.b, 0.055) : light ? SolidGlass.stateEdge : SolidGlass.wellRim
  readonly property color groupDivider: Qt.rgba(_i.r, _i.g, _i.b, light ? 0.09 : 0.07)
  readonly property color hairline: Qt.rgba(_i.r, _i.g, _i.b, 0.08)
  readonly property color rowDivider: Qt.rgba(_i.r, _i.g, _i.b, 0.07)
  readonly property color vDivider: Qt.rgba(_i.r, _i.g, _i.b, 0.10)
  readonly property color tile: pebble ? wash : light ? "#ffffff" : "#2b2b2b"
  readonly property color tileBorder: pebble ? line : light ? SolidGlass.border : "#24ffffff"
  readonly property color tileOff: pebble ? ctlFill : light ? "#f4f5f7" : "#222222"
  readonly property color tileOffBorder: Qt.rgba(_i.r, _i.g, _i.b, 0.08)

  // ---- colour only for meaning ----------------------------------------------------
  readonly property color working: pebble ? accent : SolidGlass.brand
  readonly property color done: pebble ? accent : SolidGlass.done
  readonly property color success: SolidGlass.success
  readonly property color waiting: SolidGlass.interrupted
  readonly property color danger: pebble ? Commons.Color.urgent : SolidGlass.destructive
  readonly property color idle: disabled

  // ---- sizes ----------------------------------------------------------------------
  readonly property int controlHeight: 34
  readonly property int controlHeightSmall: 28
  readonly property int fieldHeight: 38
  readonly property int fieldHeightSmall: 30
  readonly property int radius: pebble ? Math.round(DesktopShape.control(11)) : 11
  readonly property int radiusSmall: pebble ? Math.round(DesktopShape.control(9)) : 9
  readonly property int radiusPane: pebble ? Math.round(DesktopShape.panel(14)) : 14
  readonly property int radiusDialog: pebble ? Math.round(DesktopShape.panel(20)) : 20
  readonly property int menuRow: 32
}
