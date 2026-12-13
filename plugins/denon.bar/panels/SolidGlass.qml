pragma Singleton
import QtQuick

// Shared controls still reference these fallback colours and dimensions.
// Pebble always uses the active Omarchy theme through SgTheme. Nothing
// here changes the desktop accent or loads a separate material profile.
QtObject {
  readonly property bool on: false
  property bool light: false
  property real radius: 14
  property real controlRadius: 11
  // The face the interface is set in (Geist), empty when it is not installed.
  property string font: ""
  readonly property string family: on && font !== "" ? font : "Adwaita Sans"

  property color page: "#0d0d0d"
  property color foreground: "#fafafa"
  property color mutedFg: "#a4a4a4"
  // Thickness.
  property color panel: "#0bffffff"
  property color card: "#d11d1d1d"
  property color popover: "#f51b1b1b"
  property color sidebar: "#d6090909"
  property color window: "#1d1d1d"
  // Menus and dialogs.
  property color overlay: light ? "#f9fafc" : "#242424"
  // The finish.
  property color rim: "#29ffffff"
  property color inner: "#0affffff"
  property color edge: "#0fffffff"
  property color popoverEdge: "#0fffffff"
  property color shade: "#99000000"
  property color contact: "#1a000000"
  property color lift: "#38000000"
  // Clear glass, and the one state.
  property color control: "#12ffffff"
  property color controlRim: "#1cffffff"
  property color state: "#12ffffff"
  property color stateRim: "#1cffffff"
  property color stateEdge: "#0fffffff"
  property color stateArmed: "#1cffffff"
  property color hover: "#14ffffff"
  property color hoverFaint: "#0affffff"
  // Fields, grooves and knobs.
  property color field: "#0fffffff"
  property color fieldRim: "#26ffffff"
  property color fieldEdge: "#14ffffff"
  property color well: "#38000000"
  property color wellShade: "#61000000"
  property color wellRim: "#17ffffff"
  property color focusLine: "#66ffffff"
  property color knob: "#f5f5f5"
  property color knobShade: "#8c000000"
  property color border: "#1cffffff"
  // The ink: the one solid pane, for what asks to be pressed.
  property color primary: "#ebebeb"
  property color primaryFg: "#121212"
  property color primaryRim: "#ffffffff"
  property color primaryUnder: "#38000000"
  property color primaryEdge: "#42ffffff"
  // Colour is kept for what it means.
  property color brand: "#54d2a4"
  property color brandMuted: "#2654d2a4"
  property color accent: "#54d2a4"
  property color running: "#a4a4a4"
  property color done: "#449df0"
  property color success: "#4ac777"
  property color interrupted: "#f79c40"
  property color destructive: "#ff6467"
  property color link: "#73b6fa"
}
