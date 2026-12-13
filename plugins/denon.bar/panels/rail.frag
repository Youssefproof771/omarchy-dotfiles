#version 440
// Pebble Shell on the move (RailSurface.qml).
//
// The bar keeps its shape: a snapshot of the real rail (strip + widgets,
// `source`) rides along the screen frame at full length, bending round a
// corner like a belt over a pulley. Under it a slippery film peeks out round
// its inner side and ends - a glossy liquid layer with a moving sheen and
// ripples - and can leave a thin wake behind it. The thin frame stays put.
//
// Positions along the track are perimeter px, clockwise from the top-left
// corner (top: x, right: W + y, bottom: W + H + (W - x), left: 2W + H + (H - y)).
//
// Rebuild: /usr/lib/qt6/bin/qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 -o rail.frag.qsb rail.frag
// Every uniform goes through a per-pixel zero (`dyn`) and nothing branches on
// a uniform: radeonsi otherwise compiles a shader variant per value seen.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  vec4 fill;        // shell surface colour (straight alpha)
  vec4 rimTop;      // hole lip colour at the top
  vec4 rimBottom;   // hole lip colour at the bottom
  vec4 filmColor;   // the slippery layer (straight alpha)
  vec2 px;          // surface size, px
  vec2 texO;        // snapshot mapping: tc = texO + s * texDS + a * texDA
  vec2 texDS;       //   s: 0..1 along the track, a: 0..1 from screen edge inward
  vec2 texDA;
  vec4 texBox;      // where the snapshot (the widget layer) sits in the bar window: x, y, w, h
  float frame;      // thin frame thickness, px
  float rail;       // rail thickness, px
  float radius;     // hole corner radius, px
  float center;     // bar centre on the track, px
  float halfLen;    // bar half length, px
  float srcHalf;    // snapshot half length, px
  float texAlpha;   // snapshot strength (fades out once the bar has landed)
  float filmReach;  // how far the film runs past each end, px
  float filmExtra;  // how far the film shows past the bar's inner side, px
  float wobble;     // film ripple amplitude, px
  float phase;      // ripple phase, radians
  float wave;       // ripple frequency, radians per px
  float sheen;      // film highlight strength 0..1
  float trailCenter;
  float trailHalf;
  float trailAmt;   // wake thickness past the frame, px
};

layout(binding = 1) uniform sampler2D source;

float W; float H; float P; float F; float R; float RA;
float C; float HL; float SH; float TXA; float FR; float FE; float WB; float PH; float WV; float SN;
float TC; float TH; float TA;
vec2 TO; vec2 TDS; vec2 TDA; vec4 TB;

float wrapd(float d) { return mod(d + 0.5 * P, P) - 0.5 * P; }
float win(float u, float c, float h, float s) {
  return 1.0 - smoothstep(h - s, h + s, abs(wrapd(u - c)));
}
// Thickness of the shell (frame + bar) at track position u.
float tBase(float u) { return F + (R - F) * win(u, C, HL, 0.75); }
// Thickness of the film's outer edge at u (never thinner than the shell).
float tFilm(float u) {
  float body = win(u, C, HL + FR, max(FR * 0.6, 1.0));
  float ripple = WB * sin(u * WV - PH) + 0.5 * WB * sin(u * WV * 2.3 + PH * 1.4);
  float wake = win(u, TC, TH, TH * 0.5 + 1.0) * TA;
  return tBase(u) + max(body * (FE + ripple), wake);
}
// Signed distance into the hole for a shell whose thickness per edge is
// given by the four values (> 0 inside the hole), corners rounded.
float holeSd(vec2 p, float tT, float tR, float tB, float tL) {
  vec2 inner = vec2(min(p.x - tL, (W - p.x) - tR), min(p.y - tT, (H - p.y) - tB));
  vec2 q = max(vec2(RA) - inner, vec2(0.0));
  // Preserve a positive distance inside the hole at radius zero.
  return min(inner.x, inner.y) >= RA ? min(inner.x, inner.y) : RA - length(q);
}
// The bar bent round a corner: v = pixel - inner corner point, pre/fol are
// unit directions toward the edge before and after the corner (track order).
vec2 bend(vec2 v, vec2 pre, vec2 fol, float cornerU) {
  vec2 w = vec2(dot(v, pre), dot(v, fol));
  float t = atan(max(w.y, 0.0), max(w.x, 1e-4)) / 1.5707963;
  return vec2(cornerU - R + 2.0 * R * t, 1.0 - length(w) / R);
}
float inBar(float u) { return 1.0 - step(HL, abs(wrapd(u - C))); }

void main() {
  float dyn = step(2.0, qt_TexCoord0.x);
  W = px.x + dyn; H = px.y + dyn; P = 2.0 * (W + H);
  F = frame + dyn; R = rail + dyn; RA = radius + dyn;
  C = center + dyn; HL = max(halfLen + dyn, 0.0); SH = max(srcHalf + dyn, 1.0); TXA = texAlpha + dyn;
  FR = filmReach + dyn; FE = filmExtra + dyn; WB = wobble + dyn; PH = phase + dyn; WV = wave + dyn; SN = sheen + dyn;
  TC = trailCenter + dyn; TH = max(trailHalf + dyn, 0.0); TA = trailAmt + dyn;
  TO = texO + vec2(dyn); TDS = texDS + vec2(dyn); TDA = texDA + vec2(dyn); TB = texBox + vec4(dyn);

  vec2 p = qt_TexCoord0 * vec2(W, H);
  float uT = p.x, uR = W + p.y, uB = W + H + (W - p.x), uL = 2.0 * W + H + (H - p.y);

  // ---- the shell (frame + bar body) and the film round it
  float sdBase = holeSd(p, tBase(uT), tBase(uR), tBase(uB), tBase(uL));
  float sdFilm = holeSd(p, tFilm(uT), tFilm(uR), tFilm(uB), tFilm(uL));
  float baseA = 1.0 - smoothstep(-0.6, 0.6, sdBase);
  float filmA = (1.0 - smoothstep(-0.6, 0.6, sdFilm)) * (1.0 - baseA);

  // ---- where the bar's snapshot goes: straight along an edge, bent in a
  // corner square when the bar wraps that corner.
  float aT = p.y / R, aR = (W - p.x) / R, aB = (H - p.y) / R, aL = p.x / R;
  float iT = inBar(uT) * (1.0 - step(1.0, aT));
  float iR = inBar(uR) * (1.0 - step(1.0, aR));
  float iB = inBar(uB) * (1.0 - step(1.0, aB));
  float iL = inBar(uL) * (1.0 - step(1.0, aL));
  float cTL = step(p.x, R) * step(p.y, R);
  float cTR = step(W - R, p.x) * step(p.y, R);
  float cBR = step(W - R, p.x) * step(H - R, p.y);
  float cBL = step(p.x, R) * step(H - R, p.y);
  float bTL = cTL * iT * iL, bTR = cTR * iT * iR, bBR = cBR * iR * iB, bBL = cBL * iB * iL;
  vec2 kTL = bend(p - vec2(R, R),         vec2(-1.0, 0.0), vec2(0.0, -1.0), 0.0);
  vec2 kTR = bend(p - vec2(W - R, R),     vec2(0.0, -1.0), vec2(1.0, 0.0),  W);
  vec2 kBR = bend(p - vec2(W - R, H - R), vec2(1.0, 0.0),  vec2(0.0, 1.0),  W + H);
  vec2 kBL = bend(p - vec2(R, H - R),     vec2(0.0, 1.0),  vec2(-1.0, 0.0), 2.0 * W + H);
  float wT = iT * (1.0 - bTL) * (1.0 - bTR);
  float wR = iR * (1.0 - bTR) * (1.0 - bBR);
  float wB = iB * (1.0 - bBR) * (1.0 - bBL);
  float wL = iL * (1.0 - bBL) * (1.0 - bTL);
  float gTL = bTL * step(0.0, kTL.y), gTR = bTR * step(0.0, kTR.y), gBR = bBR * step(0.0, kBR.y), gBL = bBL * step(0.0, kBL.y);
  float barW = clamp(wT + wR + wB + wL + gTL + gTR + gBR + gBL, 0.0, 1.0);
  float u = wT * uT + wR * uR + wB * uB + wL * uL + gTL * kTL.x + gTR * kTR.x + gBR * kBR.x + gBL * kBL.x;
  float a = wT * aT + wR * aR + wB * aB + wL * aL + gTL * kTL.y + gTR * kTR.y + gBR * kBR.y + gBL * kBL.y;
  float s = (wrapd(u - C) + SH) / (2.0 * SH);
  vec2 tw = TO + s * TDS + a * TDA;                 // position in the bar window, 0..1
  vec2 tc = (tw - TB.xy) / max(TB.zw, vec2(1e-4));  // position in the widget layer
  vec4 snap = texture(source, clamp(tc, vec2(0.0), vec2(1.0)));
  float inSrc = step(0.0, s) * step(s, 1.0) * step(0.0, tc.x) * step(tc.x, 1.0) * step(0.0, tc.y) * step(tc.y, 1.0);

  // ---- colours (premultiplied)
  // The rail's own fill, with the widgets laid over it (premultiplied).
  vec4 base = vec4(fill.rgb * fill.a, fill.a);
  base = base + snap * (TXA * inSrc * barW) * 1.0 - base * snap.a * (TXA * inSrc * barW);
  float lip = smoothstep(-2.1, -0.9, sdBase) * baseA * (1.0 - filmA);
  vec4 rim = mix(rimTop, rimBottom, clamp(p.y / max(H, 1.0), 0.0, 1.0));
  base.rgb = mix(base.rgb, rim.rgb * base.a, rim.a * lip);

  // The film: glossy, with a highlight on its inner lip that drifts along
  // the track as the ripples move.
  float glint = 0.55 + 0.45 * sin(PH * 0.6 + (p.x + p.y) * 0.012);
  float edge = smoothstep(-3.0, -0.6, sdFilm);
  vec3 filmRgb = mix(filmColor.rgb, vec3(1.0), SN * edge * glint * 0.75);
  float fa = filmColor.a * (0.55 + 0.45 * edge);
  vec4 film = vec4(filmRgb * fa, fa);

  fragColor = (base * baseA + film * filmA) * qt_Opacity;
}
