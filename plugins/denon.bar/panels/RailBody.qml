import QtQuick
import "RailPresets.js" as Presets

// The moving bar's physics (Pebble Shell). Positions are perimeter
// coordinates: px measured clockwise round the screen from its top-left
// corner, so the bar can slide along one edge and round a corner onto the
// next like a car on a track. The bar keeps its full length the whole way;
// only the slippery film under it reacts to the motion. Springs are
// integrated per real frame so their velocity is known (it drives the film).
//
// lift(edge)   pick the bar up off its edge (its length comes along)
// grab(u)      remember where on the bar the pointer took hold
// follow(u)    keep that grab point under the pointer
// land(edge)   slide to that edge's centre, then settle into its length
// trip(edge)   preview: one lap round the screen, back to the same edge
// landed(edge) fires once the bar is at rest and settled.
Item {
  id: body
  visible: false

  property real screenW: 1
  property real screenH: 1
  property real frame: 10
  property real rail: 44
  property var settings: Presets.forPreset("liquid")
  // Pixel scale of the effects (1 on the real screen; Studio's miniature
  // preview uses ~0.12 so the film and thresholds shrink with it).
  property real unit: 1
  readonly property real perimeter: 2 * (screenW + screenH)

  property bool active: false
  property string mode: ""          // drag · land · settle · trip · rest
  property string fromEdge: ""
  property real center: 0
  property real velocity: 0
  property real halfLen: 0
  property real halfVel: 0
  property real srcHalf: 0          // the snapshot's half length (its source edge)
  property real texAlpha: 1         // snapshot strength; fades as it settles on a new edge
  property real grabOffset: 0
  property real trailCenter: 0
  property real trailVel: 0
  property real trailLevel: 0
  property real wobble: 0
  property real phase: 0
  property real jiggle: 0
  property real filmExtra: 0
  property real filmReach: 0

  property real target: 0
  property real halfTarget: 0
  property string landEdge: ""
  property real tripEnd: 0
  signal landed(string edge)

  readonly property real k: Presets.stiffness(settings)
  readonly property real zeta: Presets.dampingRatio(settings)
  // Top travel speed: the bar glides at a steady pace on long trips and the
  // spring only shapes the start and the arrival.
  readonly property real maxSpeed: Presets.maxSpeed(settings) * unit
  readonly property real trailAmount: settings.trail * rail * 0.3 * trailLevel
  readonly property real trailHalf: halfLen * (0.35 + 0.5 * settings.trail)

  function edgeLen(e) { return e === "top" || e === "bottom" ? screenW : screenH }
  function edgeCenter(e) {
    if (e === "top") return screenW / 2
    if (e === "right") return screenW + screenH / 2
    if (e === "bottom") return screenW + screenH + screenW / 2
    return 2 * screenW + screenH + screenH / 2
  }
  function wrapDelta(d) { var P = perimeter; return ((d + P / 2) % P + P) % P - P / 2 }
  // A screen point, projected onto the given edge, as a perimeter coordinate.
  function pointU(x, y, e) {
    var cx = Math.max(0, Math.min(screenW, x)), cy = Math.max(0, Math.min(screenH, y))
    if (e === "top") return cx
    if (e === "right") return screenW + cy
    if (e === "bottom") return screenW + screenH + (screenW - cx)
    return 2 * screenW + screenH + (screenH - cy)
  }
  // Perimeter coordinate -> the screen-edge point and which edge it is on.
  function uPoint(u) {
    var P = perimeter, W = screenW, H = screenH
    u = ((u % P) + P) % P
    if (u < W) return { x: u, y: 0, edge: "top" }
    if (u < W + H) return { x: W, y: u - W, edge: "right" }
    if (u < 2 * W + H) return { x: W - (u - W - H), y: H, edge: "bottom" }
    return { x: 0, y: H - (u - 2 * W - H), edge: "left" }
  }
  // How the snapshot of a bar on `edge` maps onto the track: texture
  // coordinate = o + s * ds + a * da (s along the track, a from the edge in).
  function texMap(edge) {
    if (edge === "top") return { o: Qt.point(0, 0), ds: Qt.point(1, 0), da: Qt.point(0, 1) }
    if (edge === "right") return { o: Qt.point(1, 0), ds: Qt.point(0, 1), da: Qt.point(-1, 0) }
    if (edge === "bottom") return { o: Qt.point(1, 1), ds: Qt.point(-1, 0), da: Qt.point(0, -1) }
    return { o: Qt.point(0, 1), ds: Qt.point(0, -1), da: Qt.point(1, 0) }
  }

  function lift(edge) {
    fromEdge = edge
    center = edgeCenter(edge); velocity = 0
    trailCenter = center; trailVel = 0; trailLevel = 0
    halfLen = edgeLen(edge) / 2; halfVel = 0; halfTarget = halfLen
    srcHalf = halfLen
    texAlpha = 1
    grabOffset = 0
    target = center
    jiggle = settings.film * 2
    phase = 0; wobble = 0; filmExtra = 0; filmReach = 0
    landEdge = edge
    mode = "drag"
    active = true
  }
  function grab(u) { grabOffset = wrapDelta(u - center) }
  function follow(u) { if (mode === "drag") target = center + wrapDelta(u - grabOffset - center) }
  function land(edge) {
    landEdge = edge
    target = center + wrapDelta(edgeCenter(edge) - center)
    jiggle = Math.max(jiggle, settings.film * 3)
    mode = "land"
  }
  function trip(edge) {
    lift(edge)
    tripEnd = center + perimeter
    target = tripEnd
    mode = "trip"
  }
  function stop() { active = false; mode = "" }

  function step(dt) {
    var n = Math.max(1, Math.ceil(dt / 0.004)), h = dt / n
    var d = 2 * zeta * Math.sqrt(k)
    var k2 = k * 0.12, d2 = 2 * Math.sqrt(k2) * 1.05
    var kh = 90, dh = 2 * Math.sqrt(kh)
    for (var i = 0; i < n; i++) {
      velocity += (k * (target - center) - d * velocity) * h
      velocity = Math.max(-maxSpeed, Math.min(maxSpeed, velocity))
      center += velocity * h
      trailVel += (k2 * (center - trailCenter) - d2 * trailVel) * h
      trailCenter += trailVel * h
      halfVel += (kh * (halfTarget - halfLen) - dh * halfVel) * h
      halfLen += halfVel * h
    }
    var moving = mode === "drag" || mode === "trip" || mode === "land"
    trailLevel += ((moving ? 1 : 0) - trailLevel) * (1 - Math.exp(-dt * (moving ? 3 : 5)))
    var speedN = Math.min(1, Math.abs(velocity) / (900 * unit))
    var f = settings.film
    jiggle *= Math.exp(-dt * 3)
    // The film: a sliver under a lifted bar, more of it (and livelier) the
    // faster the bar moves; it gathers at the ends like a bow wave.
    var lift01 = mode === "settle" || mode === "rest" ? 0 : 1
    filmExtra += ((f * (2 + 5 * speedN) * lift01) * unit - filmExtra) * (1 - Math.exp(-dt * 8))
    filmReach += ((f * (10 + 40 * speedN) * lift01) * unit - filmReach) * (1 - Math.exp(-dt * 6))
    wobble = (f * 2.5 * speedN + jiggle) * unit
    phase += dt * (3 + Math.abs(velocity) / (60 * unit))

    if (mode === "trip" && Math.abs(tripEnd - center) < edgeLen(landEdge) * 0.6) { mode = "land"; target = tripEnd }
    var eps = 0.6 * Math.max(0.25, unit), veps = 6 * Math.max(0.25, unit)
    if (mode === "land" && Math.abs(target - center) < eps && Math.abs(velocity) < veps) {
      center = target; velocity = 0
      mode = "settle"
      // On a new edge the bar grows or shrinks to that edge's length while
      // its snapshot fades: the real bar then lays itself out there.
      halfTarget = edgeLen(landEdge) / 2
    }
    if (mode === "settle") {
      var fresh = landEdge !== fromEdge
      if (fresh) texAlpha += (0 - texAlpha) * (1 - Math.exp(-dt * 10))
      var done = Math.abs(halfTarget - halfLen) < eps && Math.abs(halfVel) < veps
        && (!fresh || texAlpha < 0.03) && filmReach < 0.5 * Math.max(0.25, unit) && trailLevel < 0.05
      if (done) {
        halfLen = halfTarget; wobble = 0; jiggle = 0; trailLevel = 0
        mode = "rest"
        landed(landEdge)
      }
    }
  }
  FrameAnimation {
    running: body.active && body.mode !== "rest"
    onTriggered: body.step(Math.min(frameTime > 0 ? frameTime : 1 / 60, 1 / 30))
  }
}
