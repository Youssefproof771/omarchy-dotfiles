import QtQuick

// Solid Glass meter: the slider's track without the knob. 8px by
// default; 6 at the end of a nav row, 4 beside a number.
//   SgMeter { value: used / total; width: 300 }
Item {
  id: root
  property real value: 0             // 0..1
  property int thickness: 8
  property color fill: SgTheme.ink
  implicitWidth: 300
  implicitHeight: thickness
  readonly property real fraction: Math.max(0, Math.min(1, value))
  Rectangle {
    anchors.fill: parent
    radius: height / 2
    color: SgTheme.well
    border.width: 1
    border.color: SgTheme.wellRing
  }
  Rectangle {
    width: Math.round(root.fraction * parent.width)
    height: parent.height
    radius: height / 2
    visible: width > 0
    color: root.enabled ? root.fill : SgTheme.inkMuted
  }
}
