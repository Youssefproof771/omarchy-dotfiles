import QtQuick

// Solid Glass text field: one field body in two heights, 38 for
// dialogs and forms, 30 (small) inside rows and toolbars. Focus is a
// brighter rim, never a glow. Optional label above, hint below; an error
// replaces the hint with a red line and reddens the rim.
//   SgTextField { label: "Machine name"; placeholderText: "Name this computer"; onAccepted: save(text) }
// Leading `icon` sits in a fixed 16px slot; extra trailing items go in
// `trailing` (a Row at the right end of the field).
Item {
  id: root
  property alias text: input.text
  property alias input: input
  property alias echoMode: input.echoMode
  property alias readOnly: input.readOnly
  property alias validator: input.validator
  property alias maximumLength: input.maximumLength
  property string placeholderText: ""
  property string label: ""
  property string hint: ""
  property string error: ""
  property string icon: ""
  property bool small: false
  property bool mono: false
  property string forceState: ""      // "", "focus" (showcase)
  // Esc clears the text, then leaves the field (search fields).
  property bool escClears: false
  default property alias trailing: trail.data
  signal accepted()
  signal textEdited()

  readonly property bool focused: forceState === "focus" || input.activeFocus
  readonly property int h: small ? 30 : 38
  readonly property int padL: small ? 10 : 12
  implicitWidth: 248
  implicitHeight: col.implicitHeight

  function clear() { input.clear() }
  function focusField() { input.forceActiveFocus() }

  Column {
    id: col
    width: parent.width
    spacing: 6
    Text {
      visible: root.label !== ""
      text: root.label
      textFormat: Text.PlainText
      color: root.enabled ? SgTheme.textSoft : SgTheme.disabled
      font.family: SgTheme.font
      font.pixelSize: 13
      font.weight: Font.Medium
    }
    Rectangle {
      id: box
      width: parent.width
      height: root.h
      radius: root.small ? SgTheme.radiusSmall : SgTheme.radius
      color: root.enabled ? SgTheme.field : SgTheme.fieldOff
      border.width: 1
      border.color: !root.enabled ? SgTheme.fieldOffBorder : root.error !== "" ? SgTheme.errorBorder
        : root.focused ? SgTheme.focus : SgTheme.fieldBorder

      SgIcon {
        id: lead
        visible: root.icon !== ""
        x: root.padL
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: root.small ? 14 : 16
        color: !root.enabled ? SgTheme.disabled : (root.focused || input.text !== "") ? SgTheme.text : SgTheme.muted
      }
      TextInput {
        id: input
        x: lead.visible ? lead.x + lead.width + 10 : root.padL
        width: trail.x - x - 8
        anchors.verticalCenter: parent.verticalCenter
        enabled: root.enabled
        clip: true
        color: root.enabled ? SgTheme.text : SgTheme.disabled
        selectionColor: SgTheme.ctlHoverFill
        selectedTextColor: SgTheme.text
        font.family: root.mono ? SgTheme.mono : SgTheme.font
        font.pixelSize: 13
        selectByMouse: true
        activeFocusOnTab: true
        cursorDelegate: Rectangle {
          width: 1.5
          height: 16
          color: SgTheme.text
          visible: input.activeFocus
        }
        Keys.onEscapePressed: (e) => {
          if (!root.escClears) { e.accepted = false; return }
          if (input.text !== "") input.clear()
          else input.focus = false
        }
        onAccepted: root.accepted()
        onTextEdited: root.textEdited()
        Text {
          anchors.verticalCenter: parent.verticalCenter
          visible: input.text === "" && input.preeditText === ""
          text: root.placeholderText
          textFormat: Text.PlainText
          color: root.enabled ? SgTheme.faint : SgTheme.disabled
          font: input.font
          elide: Text.ElideRight
          width: parent.width
        }
        // Showcase: a static caret where the field draws as focused.
        Rectangle {
          visible: root.forceState === "focus" && !input.activeFocus
          x: input.text === "" ? 0 : input.contentWidth + 1
          anchors.verticalCenter: parent.verticalCenter
          width: 1.5
          height: 16
          color: SgTheme.text
        }
      }
      Row {
        id: trail
        anchors.right: parent.right
        anchors.rightMargin: childrenRect.width > 0 ? 8 : root.padL
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
      }
      MouseArea {
        anchors.fill: parent
        z: -1
        enabled: root.enabled
        cursorShape: Qt.IBeamCursor
        onPressed: (m) => { input.forceActiveFocus(); m.accepted = false }
      }
    }
    Row {
      visible: root.error !== "" || root.hint !== ""
      spacing: 6
      Rectangle {
        visible: root.error !== ""
        width: 6
        height: 6
        radius: 3
        anchors.verticalCenter: parent.verticalCenter
        color: SgTheme.danger
      }
      Text {
        text: root.error !== "" ? root.error : root.hint
        textFormat: Text.PlainText
        color: root.error !== "" ? SgTheme.danger : SgTheme.faint
        font.family: SgTheme.font
        font.pixelSize: 12
      }
    }
  }
}
