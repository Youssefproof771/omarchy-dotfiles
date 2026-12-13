function clamp(value, min, max) {
  return Math.max(min, Math.min(max, value))
}

// The widest glyph `iconFor` can return. The progress OSD sizes its icon
// column to it so the bar keeps its place as the icon changes.
var widestIcon = ""

function iconFor(name, percent) {
  var n = String(name || "").toLowerCase()
  if (n === "volume-muted" || n === "volume-mute" || n === "muted" || n === "mute") return ""
  if (n === "volume-low") return ""
  if (n === "volume-medium") return ""
  if (n === "volume-high" || n === "volume") return ""
  if (n === "microphone-muted" || n === "microphone-off" || n === "mic-muted" || n === "mic-off") return "󰍭"
  if (n === "microphone" || n === "mic") return "󰍬"
  if (n === "keyboard") return "󰌌"
  if (n === "brightness" || n === "display") return "󰍹"
  if (n === "touchpad") return "󰟸"
  if (n === "touch" || n === "touchscreen") return "󰝁"
  if (n === "reboot" || n === "restart") return "󰜉"
  if (n === "shutdown" || n === "power" || n === "poweroff") return "󰐥"
  if (n === "logout" || n === "sign-out" || n === "leave") return "󰍃"
  if (n === "media" || n === "player") return "󰝚"
  if (n === "media-source" || n === "player-source") return "󰝚"
  if (n === "media-play" || n === "player-play") return "󰐊"
  if (n === "media-pause" || n === "player-pause") return "󰏤"
  if (n === "media-next" || n === "player-next") return "󰒭"
  if (n === "media-previous" || n === "player-previous") return "󰒮"
  if (n.length > 0) return name
  if (percent <= 0) return ""
  if (percent <= 33) return ""
  if (percent <= 66) return ""
  return ""
}

// Paper H's 17px line icons (24 grid, the controls kit's SgIcons paths) for
// the keys Omarchy's own scripts send. "" falls back to the Nerd Font glyph.
var LINE_ICONS = {
  sound: "M4 9.5v5h3.5L12 18V6L7.5 9.5zM15.5 9a4.2 4.2 0 0 1 0 6M18.3 6.5a8 8 0 0 1 0 11",
  soundLow: "M4 9.5v5h3.5L12 18V6L7.5 9.5zM15.5 9a4.2 4.2 0 0 1 0 6",
  mute: "M4 9.5v5h3.5L12 18V6L7.5 9.5zM16 9.5l5 5M21 9.5l-5 5",
  microphone: "M12,3h0a3,3 0 0 1 3,3v5a3,3 0 0 1 -3,3h0a3,3 0 0 1 -3,-3v-5a3,3 0 0 1 3,-3zM5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21",
  microphoneOff: "M12,3h0a3,3 0 0 1 3,3v5a3,3 0 0 1 -3,3h0a3,3 0 0 1 -3,-3v-5a3,3 0 0 1 3,-3zM5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21M4 4l16 16",
  sun: "M8,12a4,4 0 1 0 8,0a4,4 0 1 0 -8,0M12 2v2M12 20v2M2 12h2M20 12h2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4",
  keyboard: "M5,6h14a3,3 0 0 1 3,3v6a3,3 0 0 1 -3,3h-14a3,3 0 0 1 -3,-3v-6a3,3 0 0 1 3,-3zM6 10h.01M10 10h.01M14 10h.01M18 10h.01M8 14h8",
  power: "M12 3v9M6.3 6.3a8 8 0 1 0 11.4 0",
  refresh: "M20 11a8 8 0 1 0-2.3 5.7M20 4v7h-7",
  music: "M9 18V6l10-2v12M9,18a2.5,2.5 0 1 1 -5,0a2.5,2.5 0 1 1 5,0M19,16a2.5,2.5 0 1 1 -5,0a2.5,2.5 0 1 1 5,0",
  play: "M8 5.5v13l10-6.5z",
  pause: "M8 5v14M16 5v14",
  skipBack: "M6 5v14M18 6l-9 6 9 6z",
  skipForward: "M18 5v14M6 6l9 6-9 6z"
}

function lineIconFor(name, percent) {
  var n = String(name || "").toLowerCase()
  var key = ""
  if (n === "volume-muted" || n === "volume-mute" || n === "muted" || n === "mute") key = "mute"
  else if (n === "volume-low") key = "soundLow"
  else if (n === "volume-medium" || n === "volume-high" || n === "volume") key = percent > 0 && percent <= 33 ? "soundLow" : percent === 0 && n === "volume" ? "mute" : "sound"
  else if (n === "microphone-muted" || n === "microphone-off" || n === "mic-muted" || n === "mic-off") key = "microphoneOff"
  else if (n === "microphone" || n === "mic") key = "microphone"
  else if (n === "keyboard") key = "keyboard"
  else if (n === "brightness" || n === "display") key = "sun"
  else if (n === "reboot" || n === "restart") key = "refresh"
  else if (n === "shutdown" || n === "power" || n === "poweroff") key = "power"
  else if (n === "media" || n === "player" || n === "media-source" || n === "player-source") key = "music"
  else if (n === "media-play" || n === "player-play") key = "play"
  else if (n === "media-pause" || n === "player-pause") key = "pause"
  else if (n === "media-next" || n === "player-next") key = "skipForward"
  else if (n === "media-previous" || n === "player-previous") key = "skipBack"
  return key ? LINE_ICONS[key] : ""
}

function stateForShow(iconName, rawMessage, rawValue, rawMax, rawProgressText, rawDuration) {
  var maxValue = Math.max(1, parseInt(rawMax || "100", 10))
  var parsedValue = parseInt(rawValue || "0", 10)
  var hasProgress = rawValue !== "" && !isNaN(parsedValue) && rawMessage === ""
  var value = hasProgress ? clamp(parsedValue, 0, maxValue) : 0
  var percent = hasProgress ? Math.round(value * 100 / maxValue) : -1
  var parsedDuration = parseInt(rawDuration || "1200", 10)

  return {
    iconKey: String(iconName || "").toLowerCase(),
    maxValue: maxValue,
    hasProgress: hasProgress,
    value: value,
    message: String(rawMessage || (hasProgress ? (rawProgressText || percent + "%") : "")),
    icon: iconFor(iconName, percent),
    duration: isNaN(parsedDuration) ? 1200 : Math.max(0, parsedDuration)
  }
}

if (typeof module !== "undefined") {
  module.exports = {
    widestIcon: widestIcon,
    iconFor: iconFor,
    lineIconFor: lineIconFor,
    stateForShow: stateForShow
  }
}
