import QtQuick
import "../denon.bar/panels" as Kit

// The update status of Paper X7's header: a 6px dot and a 12px line.
// Hidden until a check has an answer (or one from the last day is kept).
Row {
  id: root
  property var about: null
  visible: !!root.about && root.about.statusText !== ""
  spacing: 7
  Kit.SgStatusDot {
    anchors.verticalCenter: parent.verticalCenter
    size: 6
    color: root.about ? root.about.statusColor : Kit.SgTheme.idle
  }
  Text {
    anchors.verticalCenter: parent.verticalCenter
    text: root.about ? root.about.statusText : ""
    textFormat: Text.PlainText
    color: Kit.SgTheme.muted
    font.family: Kit.SgTheme.font
    font.pixelSize: 12
  }
}
