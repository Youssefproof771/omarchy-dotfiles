import QtQuick
import QtQuick.Controls

// Solid Glass tooltip. Declare inside the hovered item and bind
// `visible` to its hover; it opens 8px from the control after `delay`:
//   SgTooltip { visible: mouse.containsMouse; text: "New window"; shortcut: "Super N" }
// side: "below" (default, toolbar buttons), "right" (beside the rail),
// "above", "left".
ToolTip {
  id: root
  property string shortcut: ""
  property string subtitle: ""
  property string side: "below"
  readonly property Item host: parent

  delay: 500
  padding: 0
  margins: 4
  closePolicy: Popup.NoAutoClose
  background: null
  contentItem: SgTooltipBody {
    text: root.text
    shortcut: root.shortcut
    subtitle: root.subtitle
  }
  x: !host ? 0 : side === "right" ? host.width + 8 : side === "left" ? -implicitWidth - 8 : Math.round((host.width - implicitWidth) / 2)
  y: !host ? 0 : side === "below" ? host.height + 8 : side === "above" ? -implicitHeight - 8 : Math.round((host.height - implicitHeight) / 2)
}
