import QtQuick

// Solid Glass radio: a 16px circle; chosen is ink with a 6px dot.
// The group is the caller's: bind `checked` and handle `clicked`.
//   SgRadio { text: "Suspend"; checked: lid === "suspend"; onClicked: lid = "suspend" }
Item {
  id: root
  property bool checked: false
  property string text: ""
  property string forceState: ""      // "", "hover", "focus" (showcase)
  signal clicked()

  readonly property bool hovered: forceState === "hover" || mouse.containsMouse
  readonly property bool focused: forceState === "focus" || activeFocus
  implicitWidth: dot.width + (text !== "" ? 10 + label.implicitWidth : 0)
  implicitHeight: 20
  activeFocusOnTab: enabled
  Keys.onSpacePressed: if (enabled) clicked()

  Rectangle {
    id: dot
    width: 16
    height: 16
    radius: 8
    anchors.verticalCenter: parent.verticalCenter
    color: root.checked ? (root.enabled ? SgTheme.ink : SgTheme.inkMuted) : (root.enabled ? SgTheme.well : SgTheme.wellOff)
    border.width: root.checked ? 0 : 1
    border.color: !root.enabled ? SgTheme.wellOffRing : root.focused ? SgTheme.focus
      : root.hovered ? SgTheme.boxRingHover : SgTheme.boxRing
    SolidEdge {
      force: true
      edgeColor: "transparent"
      rimColor: root.checked && root.enabled ? SgTheme.inkTop : "transparent"
    }
    Rectangle {
      visible: root.checked
      anchors.centerIn: parent
      width: 6
      height: 6
      radius: 3
      color: root.enabled ? SgTheme.inkFg : SgTheme.inkMutedFg
    }
  }
  SgFocusRing { target: dot; shown: root.checked && root.focused && root.enabled }
  Text {
    id: label
    visible: root.text !== ""
    x: dot.width + 10
    anchors.verticalCenter: parent.verticalCenter
    text: root.text
    textFormat: Text.PlainText
    color: !root.enabled ? SgTheme.disabled : (root.checked || root.hovered) ? SgTheme.text : SgTheme.textSoft
    font.family: SgTheme.font
    font.pixelSize: 13
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    enabled: root.enabled
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
