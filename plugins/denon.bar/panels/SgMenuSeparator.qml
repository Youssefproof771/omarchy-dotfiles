import QtQuick

// Splits groups in a menu: 4px of air, a hairline, 4px of air.
Item {
  width: parent ? parent.width : 100
  implicitHeight: 9
  height: 9
  Rectangle {
    y: 4
    width: parent.width
    height: 1
    color: SgTheme.menuSeparator
  }
}
