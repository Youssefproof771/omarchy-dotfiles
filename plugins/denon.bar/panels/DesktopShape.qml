pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

QtObject {
  id: root
  property var committed: ({version: 1, original: true, preset: "original", amount: 50, overrides: {}, baseline: {windows: 14, group: 10}})
  property var draft: null
  readonly property var values: draft || committed
  readonly property bool original: values.original === true
  readonly property real windowBaseline: Number(committed.baseline ? committed.baseline.windows : 14)
  function amount(category) {
    var overrides = values.overrides || {}
    var n = overrides[category] !== undefined ? overrides[category] : values.amount
    return Math.max(0, Math.min(100, Number(n) || 0))
  }
  function radius(category, before) {
    return original ? before : Math.max(0, before * amount(category) / 50)
  }
  function panel(before) { return radius("panels", before) }
  function control(before) { return radius("controls", before) }
  // A stock Style radius is already scaled: use the captured baseline for new shapes.
  readonly property real panelRadius: original ? windowBaseline : panel(windowBaseline)
  readonly property real controlRadius: original ? windowBaseline : control(windowBaseline)
  property bool configured: false
  property bool startup: true
  function syncStyle() {
    if (configured) Style.cornerRadius = Math.round(panelRadius)
  }
  onPanelRadiusChanged: syncStyle()
  property Connections styleConnection: Connections {
    target: Style
    function onCornerRadiusChanged() { if (Style.cornerRadius !== Math.round(root.panelRadius)) root.syncStyle() }
  }
  // Restore a committed shape once after a shell restart, never on an
  // unconfigured system. A preview is transient and must not trigger writes.
  property Process restoreCommitted: Process {
    command: ["/bin/sh", "-c", 'if [ -f "$1" ] && [ -f "$2" ]; then exec /usr/bin/python3 "$2" restore; fi',
              "shape-restore", settings.path, Quickshell.env("HOME") + "/.local/share/omarchy-shape/control.py"]
  }
  // Settings and Studio can both preview shapes. Only a saved change
  // replaces the draft, and the file wins over a late helper response.
  property bool adopting: false
  onCommittedChanged: if (!adopting) settings.reload()
  property FileView settings: FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/shape.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoadFailed: {
      root.configured = false
      root.startup = false
    }
    onLoaded: {
      try {
        var next = JSON.parse(text())
        if (next.version === 1 && isFinite(next.amount) && next.amount >= 0 && next.amount <= 100) {
          root.configured = true
          if (root.startup) root.restoreCommitted.running = true
          if (JSON.stringify(next) !== JSON.stringify(root.committed)) {
            root.adopting = true
            root.committed = next
            root.adopting = false
          }
          root.draft = null
        }
      } catch (e) {}
      root.startup = false
      root.syncStyle()
    }
  }
}
