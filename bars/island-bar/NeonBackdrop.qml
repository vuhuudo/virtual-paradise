import QtQuick
import qs.Commons

// Faint hex circuitry behind the islands.
//
// This is an underlay, not a surface. The islands are opaque and cover it, so
// only the gaps between them reveal the pattern. That keeps the gaps alive
// without painting a second plate - and a second outline - around the whole
// bar. There is deliberately no fill and no border here: the island rims are
// the only chrome.
Item {
  id: root

  property color accent: Color.accent
  property real cell: Style.space(7)
  property bool animated: true
  // Low enough that the pattern reads as circuitry under glass rather than a
  // texture competing with the widgets.
  property real patternOpacity: 0.11

  // Horizontal drift, in pixels per second. Slower than the gap comet so the
  // two motions do not fight for attention.
  readonly property real driftPerSecond: 5

  // Column spacing. The drift must wrap on exactly this, or the pattern jumps
  // once per loop: a hex row repeats every column, not every cell.
  readonly property real hexWidth: Math.sqrt(3) * Math.max(4, cell)

  property real phase: 0

  // The bar's shared ambient clock. The drift wraps on one column, so the
  // loop point is invisible.
  property int clockTick: 0
  property real tickSeconds: 0.033
  onClockTickChanged: {
    if (root.animated && root.visible)
      root.phase = (root.phase + root.driftPerSecond * root.tickSeconds) % root.hexWidth
  }

  clip: true

  // The lattice is painted once (a full repaint is ~15 ms, one path per hex)
  // and then only moved. Moving the texture is free on the GPU; the old
  // version re-blitted it through a second canvas on every display frame.
  Canvas {
    id: lattice

    property color accent: root.accent
    property real cell: Math.max(4, root.cell)

    x: -root.phase
    width: Math.ceil(root.width + root.hexWidth) + 4
    height: Math.ceil(root.height + 3 * cell) + 4
    opacity: root.patternOpacity
    renderStrategy: Canvas.Threaded

    onPaint: {
      var ctx = getContext("2d")
      ctx.clearRect(0, 0, width, height)
      if (width <= 0 || height <= 0) return

      var a = accent
      var stroke = "rgba(" + Math.round(a.r * 255) + "," + Math.round(a.g * 255)
        + "," + Math.round(a.b * 255) + ",1)"
      ctx.strokeStyle = stroke
      ctx.lineWidth = 1
      ctx.lineJoin = "round"

      // Pointy-top hexagons. Cols are spaced by the hex width, rows by 3/4 of
      // the hex height, and every other column is offset by half a row so the
      // cells interlock. The drift is applied by the blit, not here.
      var s = Math.max(4, cell)
      var hexW = Math.sqrt(3) * s
      var rowStep = 1.5 * s
      var cols = Math.ceil(width / hexW) + 2
      var rows = Math.ceil(height / rowStep) + 1

      ctx.beginPath()
      for (var col = -1; col < cols; col++) {
        for (var row = -1; row < rows; row++) {
          var cx = col * hexW + (row % 2 ? hexW / 2 : 0)
          var cy = row * rowStep + s
          for (var i = 0; i < 6; i++) {
            var angle = Math.PI / 180 * (60 * i - 30)
            var px = cx + s * Math.cos(angle)
            var py = cy + s * Math.sin(angle)
            if (i === 0) ctx.moveTo(px, py)
            else ctx.lineTo(px, py)
          }
          ctx.closePath()
        }
      }
      ctx.stroke()
    }

    onAccentChanged: requestPaint()
    onCellChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    Component.onCompleted: requestPaint()
  }
}
