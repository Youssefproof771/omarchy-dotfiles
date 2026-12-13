import QtQuick
import QtQuick.Controls

// A Solid Glass menu as a popup. Put SgMenuItem and
// SgMenuSeparator inside; open it with popup(x, y) relative to its parent,
// or open() after setting x/y. Picking an item closes it; Esc or a click
// outside does too.
//   SgMenu { id: menu; SgMenuItem { text: "Float"; shortcut: "Super T"; onTriggered: float() } }
//   SgButton { icon: "plus"; onClicked: menu.popup(0, height + 6) }
Popup {
  id: root
  property int menuWidth: 264
  default property alias items: panel.items
  padding: 0
  margins: 8
  focus: true
  closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
  background: null
  contentItem: SgMenuPanel {
    id: panel
    menuWidth: root.menuWidth
    focus: true
    onTriggered: root.close()
  }
  onOpened: { panel.keyItem = null; panel.forceActiveFocus() }

  function popup(px, py) {
    x = px
    y = py
    open()
  }
}
