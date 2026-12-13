.pragma library

// denon.about: turns about-sample.sh's key=value lines into the rows of the
// About card (Paper page 9, X7). Pure functions, no Qt.

function parse(text) {
  var out = {}
  String(text || "").split("\n").forEach(function(line) {
    var i = line.indexOf("=")
    if (i > 0) out[line.slice(0, i)] = line.slice(i + 1).trim()
  })
  return out
}

function machine(s) {
  var host = s.host || ""
  var model = s.model || ""
  if (model && s.vendor && model.toLowerCase().indexOf(s.vendor.toLowerCase()) !== 0 && model.length < 18) model = s.vendor + " " + model
  var kind = s.chassis && /^(laptop|desktop|tablet|server|convertible|handset)$/.test(s.chassis) ? s.chassis : ""
  var tail = model ? (kind && kind !== "laptop" && kind !== "desktop" ? model + " " + kind : model) : (kind ? kind.charAt(0).toUpperCase() + kind.slice(1) : "")
  if (host && tail) return host + " · " + tail
  return host || tail || "This machine"
}

function processor(s) {
  var parts = []
  var cores = parseInt(s.cores, 10), threads = parseInt(s.threads, 10)
  if (cores > 0) parts.push(cores + "-core")
  if (threads > 0 && threads !== cores) parts.push(threads + " threads")
  var mhz = parseFloat(s.max_mhz)
  if (mhz > 0) parts.push((mhz / 1000).toFixed(1) + " GHz")
  return parts.length ? parts.join(", ") : (s.cpu_model || "")
}

// The model name without the maker's trademark noise, for Copy details.
function cpuName(s) {
  return String(s.cpu_model || "").replace(/\((R|TM)\)/g, "").replace(/ w\/ .*$/, "").replace(/\s+/g, " ").trim()
}

function memory(s) {
  var kb = parseInt(s.mem_kb, 10)
  if (!(kb > 0)) return ""
  var gib = kb / 1048576
  // MemTotal is what the kernel keeps after firmware and graphics take their
  // share, so round up to the size that was bought.
  var step = gib > 64 ? 16 : gib > 8 ? 4 : 1
  return Math.ceil(gib / step) * step + " GB"
}

function display(s) {
  var d = String(s.display || "").split("@")
  if (d.length < 2 || !d[0]) return ""
  var size = d[0].replace("x", " × ")
  var out = size + ", " + d[1] + " Hz"
  var scale = parseFloat(d[2])
  if (scale > 0 && scale !== 1) out += ", " + Math.round(scale * 100) + "%"
  var screens = parseInt(s.screens, 10)
  if (screens > 1) out += " · " + screens + " screens"
  return out
}

function kernel(s) {
  var k = String(s.kernel || "")
  if (!k) return ""
  var m = k.match(/^(\d+\.\d+(?:\.\d+)?)/)
  var v = m ? m[1] : k
  return "Linux " + v + (/-lts$/.test(k) ? " LTS" : "")
}

function uptime(s) {
  var sec = Math.floor(parseFloat(s.uptime) || 0)
  var d = Math.floor(sec / 86400), h = Math.floor((sec % 86400) / 3600), m = Math.floor((sec % 3600) / 60)
  function n(v, one, many) { return v + " " + (v === 1 ? one : many) }
  if (d > 0) return h > 0 ? n(d, "day", "days") + ", " + n(h, "hour", "hours") : n(d, "day", "days")
  if (h > 0) return m > 0 ? n(h, "hour", "hours") + ", " + n(m, "minute", "minutes") : n(h, "hour", "hours")
  return n(Math.max(1, m), "minute", "minutes")
}

function shell(s) {
  return "Omarchy shell on Hyprland" + (s.hyprland ? " " + s.hyprland.replace(/^v/, "") : "")
}

function theme(s, light) {
  var t = s.theme || ""
  if (!t) return ""
  return t + ", " + (light ? "light" : "dark")
}

function version(s) {
  var v = String(s.omarchy || "").replace(/-\d+$/, "")
  var line = v ? "Version " + v : "Version unknown"
  if (s.channel && s.channel !== "stable") line += " (" + s.channel + ")"
  return line
}

function rows(s, light) {
  return [
    { label: "Machine", value: machine(s) },
    { label: "Processor", value: processor(s) },
    { label: "Memory", value: memory(s) },
    { label: "Graphics", value: s.gpu || "" },
    { label: "Display", value: display(s) },
    { label: "Kernel", value: kernel(s), mono: true },
    { label: "Uptime", value: uptime(s), mono: true },
    { label: "Shell", value: shell(s) },
    { label: "Theme", value: theme(s, light) }
  ].filter(function(r) { return r.value !== "" })
}

// Copy details: the same rows as plain text, with the full processor name.
function details(s, light) {
  var lines = ["Omarchy " + version(s).replace(/^Version /, "")]
  rows(s, light).forEach(function(r) {
    var v = r.value
    if (r.label === "Processor" && cpuName(s)) v = cpuName(s) + " (" + v + ")"
    lines.push(r.label + ": " + v)
  })
  return lines.join("\n") + "\n"
}
