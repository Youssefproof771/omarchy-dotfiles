import QtQuick

// The body of a menu, drawn in place: 6px padding, 32px rows,
// 1px apart. SgMenu shows one as a popup; a dropdown's list is one too.
// Children are SgMenuItem and SgMenuSeparator. Up and Down move through the
// enabled items while it has focus, Return runs the armed one.
FocusScope {
  id: root
  readonly property bool isSgMenuPanel: true
  property int menuWidth: 264
  default property alias items: col.data
  property Item keyItem: null
  signal triggered(Item item)

  implicitWidth: menuWidth
  implicitHeight: col.implicitHeight + 12

  function itemTriggered(item) { triggered(item) }
  function enabledItems() {
    var out = []
    for (var i = 0; i < col.children.length; i++) {
      var c = col.children[i]
      if (c.isSgMenuItem && c.enabled && c.visible) out.push(c)
    }
    return out
  }
  function step(dir) {
    var list = enabledItems()
    if (list.length === 0) return
    var i = list.indexOf(keyItem)
    i = i < 0 ? (dir > 0 ? 0 : list.length - 1) : (i + dir + list.length) % list.length
    keyItem = list[i]
  }
  Keys.onDownPressed: step(1)
  Keys.onUpPressed: step(-1)
  Keys.onReturnPressed: if (keyItem) keyItem.trigger()
  Keys.onEnterPressed: if (keyItem) keyItem.trigger()

  SgOverlaySurface {
    anchors.fill: parent
    radius: SgTheme.radiusPane
  }
  Column {
    id: col
    x: 6
    y: 6
    width: parent.width - 12
    spacing: 1
  }
}
