.pragma library
// Rail motion presets for the Pebble Shell (denon.shell). Shared by the bar
// (the drag itself) and Studio's Rail page. Settings live in
// ~/.config/omarchy/rail-motion.json: { preset, speed, flow, film, trail }.
// The bar itself never changes shape; it slides round the screen frame on a
// slippery film.
//   speed  how quickly the bar keeps up with your pointer
//   flow   grip: 0 = slick (slides past and springs back), 1 = grippy (glides in, stops softly)
//   film   how much of the slippery layer shows round the bar, with ripples and sheen
//   trail  a thin wake of film the bar leaves behind it

var order = ["glide", "liquid", "ice", "snail", "snap"]

var presets = {
  glide:  { label: "Glide",  sub: "Smooth, a light sheen underneath",      speed: 0.55, flow: 0.80, film: 0.35, trail: 0.10 },
  liquid: { label: "Liquid", sub: "Rides a watery film that ripples",      speed: 0.46, flow: 0.50, film: 0.80, trail: 0.35 },
  ice:    { label: "Ice",    sub: "Quick and slick, slides past and settles", speed: 0.75, flow: 0.18, film: 0.30, trail: 0.00 },
  snail:  { label: "Snail",  sub: "Slow and steady, leaves a glossy trail", speed: 0.16, flow: 0.95, film: 0.65, trail: 0.90 },
  snap:   { label: "Snap",   sub: "Instant, no animation",                 speed: 1.00, flow: 1.00, film: 0.00, trail: 0.00 }
}

var keys = ["speed", "flow", "film", "trail"]

function clamp01(v, d) { var n = Number(v); return isNaN(n) ? d : Math.max(0, Math.min(1, n)) }

// Saved file -> full settings (missing values come from the preset).
function resolve(saved) {
  var s = saved || {}
  var id = presets[s.preset] ? s.preset : (s.preset === "custom" ? "custom" : "liquid")
  var base = presets[id] || presets.liquid
  var out = { preset: id }
  for (var i = 0; i < keys.length; i++) out[keys[i]] = clamp01(s[keys[i]], base[keys[i]])
  return out
}

function forPreset(id) {
  var p = presets[id] || presets.liquid
  var out = { preset: presets[id] ? id : "liquid" }
  for (var i = 0; i < keys.length; i++) out[keys[i]] = p[keys[i]]
  return out
}

// Settings -> spring constants.
function stiffness(s) { return 8 + Math.pow(s.speed, 2) * 230 }
function dampingRatio(s) { return 0.22 + s.flow * 1.05 }
// Top speed, px/s on the real screen: Snail ~580, Liquid ~1450, Ice ~2700.
function maxSpeed(s) { return 350 + Math.pow(s.speed, 1.5) * 3600 }
