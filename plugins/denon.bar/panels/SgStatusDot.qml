import QtQuick

// A status dot: the only colour in the shell. 6px, 7 in headers.
//   status: "working" (an agent or task is running), "done" (finished, not
//   looked at yet), "success", "waiting" (needs you, or a warning), "error",
//   "idle". Or set `color` directly.
Rectangle {
  id: root
  property string status: "idle"
  property int size: 6
  width: size
  height: size
  radius: size / 2
  color: status === "working" ? SgTheme.working : status === "done" ? SgTheme.done
    : status === "success" ? SgTheme.success : status === "waiting" ? SgTheme.waiting
    : status === "error" ? SgTheme.danger : SgTheme.idle
}
