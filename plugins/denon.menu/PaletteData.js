// Shared labels, search scoring and colour helpers for the command palette.
.pragma library

// Descriptions for top-level sections.
var rootDescriptions = {
  apps: "Launch an app or a web app",
  learn: "Keybindings, manuals and guides",
  style: "Theme, font, background and layout",
  appearance: "Theme, font, background and layout",
  trigger: "Capture, share, toggle and hardware actions",
  setup: "Audio, Wi-Fi, monitors, input and security",
  install: "Apps, editors, terminals, AI and services",
  remove: "Uninstall apps, themes and tools",
  update: "System, firmware, themes and time",
  about: "This machine and the Omarchy version",
  system: "Lock, suspend, restart and shut down"
}

// Default Omarchy shortcuts. Local overrides may differ.
// `routes` are menu routes a binding opens ({ menu = "<route>" }); they are
// resolved through the menu's aliases at run time. `ids` are rows whose own
// action has a binding.
var routeShortcuts = {
  root: "Super Space",
  system: "Super Esc",
  capture: "Super Ctrl C",
  toggle: "Super Ctrl O",
  hardware: "Super Ctrl H",
  background: "Super Ctrl Space",
  theme: "Super Shift Ctrl Space",
  share: "Super Ctrl S",
  "reminder-set": "Super Ctrl R"
}
var idShortcuts = {
  apps: "Super Alt Space",
  "learn.keybindings": "Super K",
  "learn.tmux-keybindings": "Super Alt K",
  "learn.herdr-keybindings": "Super Ctrl K"
}

// Page names and keywords come from denon.settings/pages.json.
var settingsIcons = {
  controls: "settings", appearance: "palette", windows: "app", theme: "palette",
  wallpaper: "photo", display: "monitor", motion: "bolt", rail: "sidebar", about: "info"
}

var sectionIcons = {
  apps: "grid", learn: "book", style: "palette", appearance: "palette", trigger: "bolt", setup: "settings",
  install: "download", remove: "trash", update: "refresh", about: "info", system: "power",
  paper: "file"
}

// Leaf rows get a line icon by what their id says they are; the section's
// icon is the fallback. Checked in order, first hit wins.
var keywordIcons = [
  ["keybind", "keyboard"], ["audio", "sound"], ["sound", "sound"], ["volume", "sound"],
  ["wifi", "wifi"], ["network", "wifi"], ["bluetooth", "bluetooth"],
  ["power-profile", "bolt"], ["powerprofile", "bolt"], ["battery", "battery"],
  ["monitor", "monitor"], ["display", "monitor"], ["screensaver", "monitor"],
  ["input", "keyboard"], ["typing", "keyboard"], ["touchpad", "keyboard"], ["keyboard", "keyboard"],
  ["dns", "browser"], ["web", "browser"], ["browser", "browser"], ["language", "browser"],
  ["security", "shield"], ["firewall", "shield"], ["fingerprint", "shield"], ["fido", "shield"], ["password", "lock"],
  ["config", "file"], ["lock", "lock"], ["theme", "palette"], ["font", "file"],
  ["background", "photo"], ["unlock", "lock"], ["capture", "camera"], ["screenshot", "camera"], ["screenrecord", "camera"],
  ["clipboard", "clipboard"], ["reminder", "clock"], ["timezone", "clock"], ["time", "clock"],
  ["calendar", "calendar"], ["dictation", "microphone"], ["microphone", "microphone"], ["transcode", "refresh"],
  ["share", "arrowRight"], ["update", "refresh"], ["remove", "trash"], ["uninstall", "trash"],
  ["install", "download"], ["package", "download"], ["terminal", "terminal"], ["tui", "terminal"],
  ["suspend", "moon"], ["hibernate", "moon"], ["shutdown", "power"], ["reboot", "power"], ["logout", "power"],
  ["ai", "agents"], ["folder", "folder"], ["file", "folder"], ["toggle", "settings"], ["about", "info"]
]

function iconFor(id) {
  var s = String(id || "")
  var top = s.split(".")[0]
  if (s.indexOf(".") < 0 && sectionIcons[s]) return sectionIcons[s]
  var leaf = s.slice(top.length + 1)
  for (var i = 0; i < keywordIcons.length; i++) {
    if (leaf.indexOf(keywordIcons[i][0]) >= 0) return keywordIcons[i][1]
  }
  return sectionIcons[top] || "dot"
}

// Window classes → a line icon and a readable app name.
var terminalClasses = /alacritty|kitty|ghostty|foot|wezterm|terminal|konsole|herdr/i
var browserClasses = /chrom|firefox|zen|brave|helium|browser|vivaldi|librewolf|qutebrowser|epiphany/i

function windowIcon(cls) {
  var c = String(cls || "")
  if (terminalClasses.test(c)) return "prompt"
  if (browserClasses.test(c)) return "browser"
  return "app"
}

function prettyClass(cls) {
  var c = String(cls || "")
  if (!c) return "Window"
  if (terminalClasses.test(c)) return "Terminal"
  var parts = c.split(".")
  var last = parts[parts.length - 1] || c
  last = last.replace(/[-_]+/g, " ")
  return last.charAt(0).toUpperCase() + last.slice(1)
}

// omarchy-theme-list's naming: capitalise each word, hyphens to spaces.
function themeName(slug) {
  return String(slug || "").replace(/(^|-)([a-z])/g, function(m, a, b) { return a + b.toUpperCase() }).replace(/-/g, " ")
}

// A theme's colors.toml as { key: "#hex" }. Only `key = "value"` lines.
function parseColors(text) {
  var out = {}
  var lines = String(text || "").split("\n")
  for (var i = 0; i < lines.length; i++) {
    var m = lines[i].match(/^\s*([A-Za-z0-9_]+)\s*=\s*"([^"]*)"/)
    if (m) out[m[1]] = m[2]
  }
  return out
}

function pick(colors, keys, fallback) {
  for (var i = 0; i < keys.length; i++) {
    var v = colors[keys[i]]
    if (v && /^#[0-9a-fA-F]{6,8}$/.test(v)) return v
  }
  return fallback
}

// Theme preview swatches from background to accents.
function themeSwatches(colors) {
  var bg = pick(colors, ["background", "color0"], "#1d1d1d")
  return [
    pick(colors, ["darker_background", "dark_background", "color0"], bg),
    bg,
    pick(colors, ["lighter_background", "selection", "color8"], bg),
    pick(colors, ["bright_foreground", "foreground", "color15", "color7"], "#e0e0e0"),
    pick(colors, ["blue", "color4"], "#7aa2f7"),
    pick(colors, ["magenta", "color5"], "#bb9af7"),
    pick(colors, ["green", "color2"], "#9ece6a"),
    pick(colors, ["yellow", "color3"], "#e0af68"),
    pick(colors, ["red", "color1"], "#f7768e")
  ]
}

function lightness(hex) {
  var h = String(hex || "").replace("#", "")
  if (h.length === 8) h = h.slice(2)
  if (h.length < 6) return 0
  var r = parseInt(h.slice(0, 2), 16) / 255, g = parseInt(h.slice(2, 4), 16) / 255, b = parseInt(h.slice(4, 6), 16) / 255
  return (Math.max(r, g, b) + Math.min(r, g, b)) / 2
}

var ligatureFonts = /fira ?code|jetbrains|cascadia|caskaydia|iosevka|victor|monaspace|hasklig/i

// Words in `query` must each start a word of `text` (or appear inside it
// once the query is three letters or more).
function textMatches(query, text) {
  var q = String(query || "").toLowerCase().trim()
  if (!q) return true
  var t = String(text || "").toLowerCase()
  var words = q.split(/\s+/)
  for (var i = 0; i < words.length; i++) {
    var w = words[i]
    if (!w) continue
    var at = t.indexOf(w)
    if (at < 0) return false
    if (w.length < 3) {
      var ok = false
      var re = new RegExp("(^|[^a-z0-9])" + w.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"))
      if (re.test(t)) ok = true
      if (!ok) return false
    }
  }
  return true
}

// Lower is better: a label that starts with the query, then a word start,
// then anywhere.
function textScore(query, label) {
  var q = String(query || "").toLowerCase().trim()
  var l = String(label || "").toLowerCase()
  if (!q) return 0
  if (l === q) return 0
  if (l.indexOf(q) === 0) return 1
  if (new RegExp("(^|\\s)" + q.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")).test(l)) return 2
  if (l.indexOf(q) >= 0) return 3
  return 4
}
