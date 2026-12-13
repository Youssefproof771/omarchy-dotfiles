import "../denon.bar/panels" as Geometry
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "OsdModel.js" as OsdModel

Item {
  id: root

  property bool opened: false
  property string icon: ""
  property string message: ""
  property string iconKey: ""
  property int value: 0
  property int maxValue: 100
  property bool hasProgress: true
  property int duration: 1200

  readonly property bool mediaOsd: iconKey.indexOf("media") === 0 || iconKey.indexOf("player") === 0

  // Pebble uses the same frosted surface as the rail popups. Keep the
  // line-icon set and honour custom progress labels, including non-percent units.
  readonly property bool solid: Geometry.SolidGlass.on
  readonly property int pad: solid ? 18 : Style.space(10)
  readonly property int gap: solid ? 14 : Style.space(12)
  readonly property int tileSize: solid ? 17 : Style.space(32)
  readonly property int pillHeight: solid ? 48 : tileSize + pad * 2
  readonly property int valueWidth: solid ? 30 : Math.ceil(Math.max(valueMetrics.advanceWidth, messageWidth))
  readonly property int maxMessageWidth: solid ? (mediaOsd ? 325 : 220) : Style.space(mediaOsd ? 325 : 190)
  readonly property int percent: hasProgress ? Math.round(value * 100 / Math.max(1, maxValue)) : 0
  readonly property int messageWidth: Math.min(Math.ceil(messageMetrics.advanceWidth), maxMessageWidth)
  readonly property string lineIcon: OsdModel.lineIconFor(iconKey, percent)
  readonly property int meterWidth: solid ? 320 - pad * 2 - tileSize - gap * 2 - valueWidth : Style.space(150)
  readonly property int contentWidth: tileSize + (hasProgress
    ? gap * 2 + meterWidth + valueWidth
    : message === "" ? 0 : gap + messageWidth)

  function iconFor(name, percent) {
    return OsdModel.iconFor(name, percent)
  }

  function show(iconName, rawMessage, rawValue, rawMax, rawProgressText, rawDuration) {
    var next = OsdModel.stateForShow(iconName, rawMessage, rawValue, rawMax, rawProgressText, rawDuration)
    // Update before opening so a fresh OSD starts at its new value; only
    // subsequent updates while it remains open animate the progress bar.
    iconKey = next.iconKey
    maxValue = next.maxValue
    hasProgress = next.hasProgress
    value = next.value
    message = next.message
    icon = next.icon
    duration = next.duration
    opened = true
    if (duration > 0) hideTimer.restart()
    else hideTimer.stop()
  }

  function open(payloadJson) {
    try {
      var p = JSON.parse(payloadJson || "{}")
      show(p.icon || "", p.message || "", p.value === undefined ? "" : String(p.value), p.max === undefined ? "100" : String(p.max), p.progressText || "", p.duration === undefined ? "1200" : String(p.duration))
    } catch (e) {}
  }

  function close() { opened = false }

  Timer {
    id: hideTimer
    interval: root.duration
    onTriggered: root.opened = false
  }

  TextMetrics {
    id: messageMetrics
    font.family: Geometry.SgTheme.font
    font.weight: root.solid ? Font.Medium : Font.DemiBold
    font.pixelSize: root.solid ? 13 : Style.font.subtitle + 1
    text: root.message
  }

  TextMetrics {
    id: valueMetrics
    font: messageMetrics.font
    text: "100%"
  }

  TextMetrics {
    id: iconMetrics
    font.family: Style.font.family
    font.pixelSize: root.solid ? 16 : Style.font.iconLarge + 1
    text: root.icon
  }

  IpcHandler {
    target: "osd"
    function show(payloadJson: string): string {
      root.open(payloadJson)
      return "ok"
    }
    function close(): string { root.close(); return "ok" }
    function state(): string { return root.opened ? "open" : "closed" }
    function ping(): string { return "ok" }
  }

  PanelWindow {
    id: panel
    visible: root.opened || card.opacity > 0.01
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    WlrLayershell.namespace: "omarchy-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    // Visual-only surface: keep the layer-shell input region empty so the OSD
    // never blocks clicks to the desktop below it.
    mask: Region {}

    RectangularShadow {
      visible: !root.solid
      x: card.x; y: card.y + 6
      width: card.width; height: card.height
      radius: card.radius
      blur: 28
      spread: -4
      color: Qt.rgba(0, 0, 0, Commons.Color.background.hslLightness > 0.5 ? 0.14 : 0.34)
      opacity: card.opacity
      scale: card.scale
    }

    BorderSurface {
      id: card
      width: root.contentWidth + root.pad * 2 + borderLeft + borderRight + (root.solid ? 0 : Style.space(4))
      height: root.pillHeight + borderTop + borderBottom
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      anchors.bottomMargin: root.solid ? 56 : Style.space(67)
      color: root.solid ? "transparent" : Commons.Color.popups.background
      borderSpec: root.solid ? Border.none() : Border.surfaceSpec("popups", "border", Commons.Color.popups.border, 1)
      radius: Geometry.DesktopShape.control(height / 2)
      opacity: root.opened ? 1 : 0
      scale: root.opened ? 1 : 0.96
      Behavior on opacity { NumberAnimation { duration: Style.duration(160); easing.type: Easing.OutCubic } }
      Behavior on scale { NumberAnimation { duration: Style.duration(200); easing.type: Easing.OutCubic } }

      Geometry.SgOverlaySurface {
        visible: root.solid
        anchors.fill: parent
        radius: card.radius
      }

      Row {
        x: root.pad + card.borderLeft
        width: root.contentWidth
        height: parent.height
        spacing: root.gap

        Rectangle {
          width: root.tileSize
          height: width
          radius: width / 2
          anchors.verticalCenter: parent.verticalCenter
          color: root.solid ? "transparent" : Util.alpha(Commons.Color.accent, 0.18)
          Geometry.SgIcon {
            anchors.centerIn: parent
            visible: root.lineIcon !== ""
            path: root.lineIcon
            size: root.solid ? 17 : Style.space(18)
            color: root.solid ? Geometry.SgTheme.text : Commons.Color.accent
          }
          Text {
            anchors.centerIn: parent
            visible: root.lineIcon === ""
            textFormat: Text.PlainText
            text: root.icon
            font: iconMetrics.font
            color: root.solid ? Geometry.SgTheme.text : Commons.Color.accent
          }
        }

        Geometry.SgMeter {
          visible: root.solid && root.hasProgress
          width: root.meterWidth
          anchors.verticalCenter: parent.verticalCenter
          thickness: 6
          value: root.percent / 100
        }

        Rectangle {
          visible: !root.solid && root.hasProgress
          width: root.meterWidth
          height: Style.space(5)
          anchors.verticalCenter: parent.verticalCenter
          radius: Geometry.DesktopShape.control(height / 2)
          color: Util.alpha(Commons.Color.popups.text, 0.14)

          Rectangle {
            height: parent.height
            width: Math.max(height, parent.width * root.percent / 100)
            radius: parent.radius
            visible: root.value > 0
            color: Commons.Color.accent
            Behavior on width {
              enabled: root.opened
              NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic }
            }
          }
        }

        Text {
          visible: root.solid && root.hasProgress
          width: root.valueWidth
          anchors.verticalCenter: parent.verticalCenter
          horizontalAlignment: Text.AlignRight
          textFormat: Text.PlainText
          text: String(root.percent)
          font.family: Geometry.SgTheme.mono
          font.pixelSize: 12
          color: Geometry.SgTheme.text
        }

        Text {
          visible: (!root.hasProgress || !root.solid) && root.message !== ""
          width: root.hasProgress ? root.valueWidth : root.messageWidth
          horizontalAlignment: root.hasProgress ? Text.AlignRight : Text.AlignLeft
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: root.message
          font: messageMetrics.font
          color: root.solid ? Geometry.SgTheme.text : Commons.Color.popups.text
          elide: Text.ElideRight
          maximumLineCount: 1
        }
      }
    }
  }
}
