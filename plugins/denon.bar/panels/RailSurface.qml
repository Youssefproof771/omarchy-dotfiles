import QtQuick

// Draws a RailBody via rail.frag: the thin frame, the bar riding the track
// (a snapshot of the real bar, `textureItem`), and the slippery film under
// it. Fill with the shell's own surface colour so the moving bar and the
// resting shell are the same material.
ShaderEffect {
  id: surface
  property var body: null
  property Item textureItem: null
  property color fillColor: "black"
  property color filmTint: "white"
  property color rimTopColor: "transparent"
  property color rimBottomColor: "transparent"
  property real cornerRadius: 30
  // Where the snapshot sits inside its bar window (x, y, w, h as shares).
  property rect texRect: Qt.rect(0, 0, 1, 1)

  // A see-through 1 px texture for when there is no snapshot.
  Rectangle { id: blankRect; width: 1; height: 1; color: "transparent" }
  ShaderEffectSource { id: blank; sourceItem: blankRect; hideSource: true; width: 1; height: 1; visible: false }
  readonly property var map: body ? body.texMap(body.fromEdge) : ({ o: Qt.point(0, 0), ds: Qt.point(1, 0), da: Qt.point(0, 1) })

  property var source: textureItem ? textureItem : blank
  property color fill: fillColor
  property color rimTop: rimTopColor
  property color rimBottom: rimBottomColor
  // The film: the shell's surface lifted toward the tint, a touch glassier.
  property color filmColor: Qt.rgba(fillColor.r * 0.55 + filmTint.r * 0.45, fillColor.g * 0.55 + filmTint.g * 0.45,
                                    fillColor.b * 0.55 + filmTint.b * 0.45, Math.max(0.42, fillColor.a * 0.9))
  property size px: Qt.size(width, height)
  property point texO: map.o
  property point texDS: map.ds
  property point texDA: map.da
  property vector4d texBox: Qt.vector4d(texRect.x, texRect.y, texRect.width, texRect.height)
  property real frame: body ? body.frame : 10
  property real rail: body ? body.rail : 44
  property real radius: cornerRadius
  property real center: body ? body.center : 0
  property real halfLen: body ? body.halfLen : 0
  property real srcHalf: body ? body.srcHalf : 1
  property real texAlpha: textureItem && body ? body.texAlpha : 0
  property real filmReach: body ? body.filmReach : 0
  property real filmExtra: body ? body.filmExtra : 0
  property real wobble: body ? body.wobble : 0
  property real phase: body ? body.phase : 0
  property real wave: 6.2831853 / (90 * (body ? body.unit : 1))
  property real sheen: body ? 0.35 + 0.65 * body.settings.film : 0.5
  property real trailCenter: body ? body.trailCenter : 0
  property real trailHalf: body ? body.trailHalf : 0
  property real trailAmt: body ? body.trailAmount : 0
  blending: true
  fragmentShader: Qt.resolvedUrl("rail.frag.qsb")
}
