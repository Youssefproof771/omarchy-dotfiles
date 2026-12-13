import QtQuick

// A menu row: 32 tall, radius 9; lanes are a 16px icon slot, the
// label, then a shortcut (mono), a hint, a check or a submenu chevron.
//   SgMenuItem { icon: "newWindow"; text: "New window"; shortcut: "Super N"; onTriggered: ... }
// iconSlot keeps the 16px slot empty for alignment when there is no icon.
// `selected` is a dropdown's chosen item: clear glass with a check.
Item {
  id: root
  readonly property bool isSgMenuItem: true
  property string text: ""
  property string icon: ""
  property bool iconSlot: icon !== "" || checkLeading
  property bool checkLeading: false    // a leading check (a toggled menu item)
  property string shortcut: ""
  property string hint: ""
  property bool checked: false         // trailing check
  property bool selected: false
  property bool submenu: false
  property bool destructive: false
  property bool armed: false           // submenu open, or showcase
  property bool hoverLook: false       // showcase
  signal triggered()

  readonly property Item panel: {
    var p = parent
    while (p && !p.isSgMenuPanel) p = p.parent
    return p
  }
  readonly property bool hot: enabled && (mouse.containsMouse || hoverLook || (panel && panel.keyItem === root))
  readonly property bool lit: enabled && (armed || selected)
  readonly property color ink: !enabled ? SgTheme.disabled : destructive ? SgTheme.danger
    : (hot || lit) ? SgTheme.text : SgTheme.textSoft

  width: parent ? parent.width : 252
  implicitHeight: 32
  height: 32

  function trigger() {
    if (!enabled) return
    triggered()
    if (panel) panel.itemTriggered(root)
  }

  Rectangle {
    anchors.fill: parent
    radius: SgTheme.radiusSmall
    color: root.lit ? SgTheme.ctlFill : root.hot ? SgTheme.ghostHover : "transparent"
    border.width: root.lit ? 1 : 0
    border.color: SgTheme.ctlBorder
    SolidEdge { force: true; shown: root.lit; edgeColor: "transparent"; rimColor: SgTheme.ctlTop }
  }
  Row {
    x: 10
    width: parent.width - 20
    height: parent.height
    spacing: 10
    Item {
      visible: root.iconSlot
      width: 16
      height: 16
      anchors.verticalCenter: parent.verticalCenter
      SgIcon {
        anchors.centerIn: parent
        name: root.checkLeading ? (root.checked ? "check" : "") : root.icon
        size: root.checkLeading ? 14 : 16
        stroke: root.checkLeading ? 2.2 : 1.8
        color: !root.enabled ? SgTheme.disabled : root.destructive ? SgTheme.danger
          : (root.checkLeading || root.hot || root.lit) ? SgTheme.text : SgTheme.muted
      }
    }
    Text {
      id: label
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width - x - trail.width - (trail.width > 0 ? 10 : 0)
      text: root.text
      textFormat: Text.PlainText
      elide: Text.ElideRight
      color: root.ink
      font.family: SgTheme.font
      font.pixelSize: 13
      font.weight: Font.Medium
    }
    Row {
      id: trail
      anchors.verticalCenter: parent.verticalCenter
      spacing: 8
      Text {
        visible: root.hint !== ""
        anchors.verticalCenter: parent.verticalCenter
        text: root.hint
        textFormat: Text.PlainText
        color: root.enabled ? SgTheme.faint : SgTheme.disabled
        font.family: SgTheme.font
        font.pixelSize: 12
      }
      Text {
        visible: root.shortcut !== ""
        anchors.verticalCenter: parent.verticalCenter
        text: root.shortcut
        textFormat: Text.PlainText
        color: root.enabled ? SgTheme.faint : SgTheme.disabled
        font.family: SgTheme.mono
        font.pixelSize: 11
      }
      SgIcon {
        visible: (root.checked && !root.checkLeading) || root.submenu
        anchors.verticalCenter: parent.verticalCenter
        name: root.submenu ? "chevron" : "check"
        size: root.submenu ? 12 : 14
        stroke: 2.2
        color: root.enabled ? SgTheme.text : SgTheme.disabled
      }
    }
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    enabled: root.enabled
    hoverEnabled: true
    onClicked: root.trigger()
  }
}
