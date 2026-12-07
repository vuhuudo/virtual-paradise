import QtQuick
import qs.Commons

// One spark with a short trail lapping the whole bar.
//
// The rim gradient rotates per island, but the scanner is a single light that
// travels the outer contour of the whole bar - the top edges, around the
// right cap, the bottom edges, around the left cap - so the three islands
// read as one circuit instead of three little ones.
//
// The spark is a handful of small rectangles moved along the contour. It was
// a bar-wide Canvas repainted 60 times a second for those few dots; moving
// items costs the scene graph a transform each instead of a full raster.
Item {
  id: root

  // Each entry is { x, width } in this item's coordinate space. The spark's
  // loop is the rounded-rect spanning from the first island's left edge to
  // the last island's right edge, at the islands' shared height.
  property var runs: []
  property real barHeight: 30
  property real radius: 15
  // Pixels per second. Constant in screen space: a wider bar does not speed
  // the spark up. Slow enough that a 30 Hz step stays near the trail spacing.
  property real sparkSpeed: 120
  property color color: Color.accent
  // Not `enabled`: that shadows Item.enabled, which is a different concept.
  property bool lightEnabled: true

  // Pixels travelled along the loop.
  property real sparkOffset: 0

  // The bar's shared ambient clock.
  property int clockTick: 0
  property real tickSeconds: 0.033

  readonly property bool active: lightEnabled && loop.total > 0 && width > 0 && height > 0

  visible: active

  onClockTickChanged: {
    if (active)
      sparkOffset = (sparkOffset + sparkSpeed * tickSeconds) % loop.total
  }

  // The rounded-rect the spark walks. Recomputed only when an island moves.
  readonly property var loop: {
    var minX = Number.POSITIVE_INFINITY
    var maxX = Number.NEGATIVE_INFINITY
    for (var i = 0; i < runs.length; i++) {
      var x0 = Number(runs[i].x || 0)
      var w0 = Number(runs[i].width || 0)
      if (!isFinite(x0) || !isFinite(w0)) continue
      minX = Math.min(minX, x0)
      maxX = Math.max(maxX, x0 + w0)
    }
    if (!isFinite(minX) || !isFinite(maxX)) return { total: 0 }
    var w = maxX - minX
    var h = Math.max(4, barHeight)
    var r = Math.min(radius, w / 2, h / 2)
    var sx = Math.max(0, w - 2 * r)
    var sy = Math.max(0, h - 2 * r)
    var arc = Math.PI * r / 2
    return { x: minX, y: (height - h) / 2, w: w, h: h, r: r, sx: sx, sy: sy,
      arc: arc, total: 2 * sx + 2 * sy + 4 * arc }
  }

  // Walks the rounded-rect perimeter clockwise from the top-left corner arc.
  function rimPoint(s) {
    var L = loop
    if (!(L.total > 0)) return { x: 0, y: 0 }
    s = s % L.total
    if (s < 0) s += L.total
    var x = L.x, y = L.y, w = L.w, h = L.h, r = L.r
    if (s < L.sx) return { x: x + r + s, y: y }
    s -= L.sx
    if (s < L.arc) {
      var a1 = -Math.PI / 2 + s / r
      return { x: x + w - r + r * Math.cos(a1), y: y + r + r * Math.sin(a1) }
    }
    s -= L.arc
    if (s < L.sy) return { x: x + w, y: y + r + s }
    s -= L.sy
    if (s < L.arc) {
      var a2 = s / r
      return { x: x + w - r + r * Math.cos(a2), y: y + h - r + r * Math.sin(a2) }
    }
    s -= L.arc
    if (s < L.sx) return { x: x + w - r - s, y: y + h }
    s -= L.sx
    if (s < L.arc) {
      var a3 = Math.PI / 2 + s / r
      return { x: x + r + r * Math.cos(a3), y: y + h - r + r * Math.sin(a3) }
    }
    s -= L.arc
    if (s < L.sy) return { x: x, y: y + h - r - s }
    s -= L.sy
    var a4 = Math.PI + s / r
    return { x: x + r + r * Math.cos(a4), y: y + r + r * Math.sin(a4) }
  }

  readonly property var head: rimPoint(sparkOffset)

  // Head bloom, then the trail, then the white core on top.
  Rectangle {
    x: root.head.x - 6
    y: root.head.y - 6
    width: 12
    height: 12
    radius: 6
    antialiasing: true
    color: root.color
    opacity: 0.22
  }

  Repeater {
    model: 11

    Rectangle {
      required property int index
      // 11 (oldest, faintest) down to 1, four pixels apart.
      readonly property int k: 11 - index
      readonly property var p: root.rimPoint(root.sparkOffset - k * 4)

      x: p.x - 1.3
      y: p.y - 1.3
      width: 2.6
      height: 2.6
      radius: 1.3
      antialiasing: true
      color: root.color
      opacity: 0.30 * (1 - k / 12)
    }
  }

  Rectangle {
    x: root.head.x - 2
    y: root.head.y - 2
    width: 4
    height: 4
    radius: 2
    antialiasing: true
    color: "#ffffff"
    opacity: 0.95
  }
}
