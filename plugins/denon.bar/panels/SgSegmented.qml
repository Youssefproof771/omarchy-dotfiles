import QtQuick

// Solid Glass segmented group: a dark well holding segments; the
// chosen one is clear glass. 34 tall (small: 28). Items are strings or
// { text, icon } objects; an icon-only segment is 30 wide.
//   SgSegmented { model: ["Dark", "Light"]; currentIndex: 0; onActivated: (i) => ... }
// Left and right arrows move the choice while it has focus.
Item {
  id: root
  property var model: []
  property int currentIndex: 0
  property bool small: false
  property int segmentWidth: small ? 64 : 84
  property bool autoSelect: true
  property int hoverIndex: -1          // showcase: draw one segment hovered
  signal activated(int index)

  readonly property int h: small ? 28 : 34
  implicitHeight: h
  implicitWidth: segs.implicitWidth + 4
  activeFocusOnTab: enabled
  Keys.onLeftPressed: pick(Math.max(0, currentIndex - 1))
  Keys.onRightPressed: pick(Math.min(model.length - 1, currentIndex + 1))

  function pick(i) {
    if (!enabled || i === currentIndex) return
    if (autoSelect) currentIndex = i
    activated(i)
  }

  Rectangle {
    anchors.fill: parent
    radius: root.small ? SgTheme.radiusSmall : SgTheme.radius
    color: root.enabled ? SgTheme.well : SgTheme.wellOff
    border.width: 1
    border.color: !root.enabled ? SgTheme.wellOffRing : root.activeFocus ? SgTheme.focus : SgTheme.wellRing
  }
  Row {
    id: segs
    x: 2
    y: 2
    spacing: 2
    Repeater {
      model: root.model
      delegate: Item {
        id: seg
        required property var modelData
        required property int index
        readonly property string label: typeof modelData === "string" ? modelData : (modelData.text || "")
        readonly property string iconName: typeof modelData === "string" ? "" : (modelData.icon || "")
        readonly property bool chosen: index === root.currentIndex
        readonly property bool hot: (segMouse.containsMouse || root.hoverIndex === index) && !chosen && root.enabled
        width: label === "" && iconName !== "" ? 30 : root.segmentWidth
        height: root.h - 4
        Rectangle {
          anchors.fill: parent
          radius: Math.max(0, (root.small ? SgTheme.radiusSmall : SgTheme.radius) - 2)
          color: seg.chosen ? (root.enabled ? (SgTheme.pebble ? SgTheme.wash : SgTheme.ctlFill) : SgTheme.ctlOffFill) : seg.hot ? SgTheme.ghostHover : "transparent"
          border.width: seg.chosen ? 1 : 0
          border.color: root.enabled ? SgTheme.ctlBorder : SgTheme.ctlOffBorder
          SolidEdge {
            force: true
            shown: seg.chosen && root.enabled
            edgeColor: "transparent"
            rimColor: SgTheme.ctlTop
          }
        }
        Row {
          anchors.centerIn: parent
          spacing: 6
          SgIcon {
            visible: seg.iconName !== ""
            anchors.verticalCenter: parent.verticalCenter
            name: seg.iconName
            size: 14
            color: !root.enabled ? SgTheme.disabled : seg.chosen ? SgTheme.text : SgTheme.muted
          }
          Text {
            visible: seg.label !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: seg.label
            textFormat: Text.PlainText
            color: !root.enabled ? SgTheme.disabled : seg.chosen ? SgTheme.text : seg.hot ? SgTheme.textSoft : SgTheme.muted
            font.family: SgTheme.font
            font.pixelSize: root.small ? 12 : 13
            font.weight: Font.Medium
          }
        }
        MouseArea {
          id: segMouse
          anchors.fill: parent
          enabled: root.enabled
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: root.pick(seg.index)
        }
      }
    }
  }
}
