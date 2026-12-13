import QtQuick

// Solid Glass search and filter field: the search icon in a fixed
// 16px slot, a match count and an `esc` key while it is in use. Esc clears
// the text, then leaves the field. `emptyText` shows under it when set.
//   SgSearchField { placeholderText: "Filter settings"; count: hits.length; onTextChanged: filter(text) }
SgTextField {
  id: root
  property int count: -1               // shown while there is text and count >= 0
  property string emptyText: ""
  icon: "search"
  escClears: true
  hint: emptyText
  readonly property bool inUse: focused || text !== ""

  Text {
    visible: root.count >= 0 && root.text !== ""
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    text: root.count
    textFormat: Text.PlainText
    color: SgTheme.faint
    font.family: SgTheme.mono
    font.pixelSize: 11
  }
  SgBadge {
    visible: root.inUse && root.enabled
    kind: "key"
    text: "esc"
  }
}
