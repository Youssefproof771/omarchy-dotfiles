import QtQuick

// An inset settings group: rows in a radius-14 pane with a
// divider between them. Put SgGroupRow (or any items) inside; every row but
// the last gets its divider.
//   SgGroup { width: 452; SgGroupRow { title: "Solid Glass"; SgSwitch { checked: true } } }
Item {
  id: root
  default property alias rows: col.data
  implicitWidth: 452
  implicitHeight: col.implicitHeight + 2

  function relayout() {
    var shown = []
    for (var i = 0; i < col.children.length; i++)
      if (col.children[i].visible && col.children[i].divider !== undefined) shown.push(col.children[i])
    for (var j = 0; j < shown.length; j++) shown[j].divider = j < shown.length - 1
  }

  Rectangle {
    anchors.fill: parent
    radius: SgTheme.radiusPane
    color: SgTheme.group
    border.width: 1
    border.color: SgTheme.groupBorder
  }
  Column {
    id: col
    x: 1
    y: 1
    width: parent.width - 2
    onChildrenChanged: root.relayout()
    Component.onCompleted: root.relayout()
  }
}
