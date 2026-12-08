import QtQuick
import QtQuick.Effects
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// One floating island behind a group of bar widgets. It is drawn as the
// theme's popup glass with the popup's neon gradient border (shell.toml
// [popups]), so the bar, its popups, the menus and the lock screen share one
// surface. Static on purpose: the island never repaints on its own.
BorderSurface {
  id: island

  // The widget group this island sits behind. It must be a sibling, so its
  // x/y are in the island's own coordinate space.
  property Item target: null
  property bool vertical: false
  // Room between the island edge and the group, and between the island and
  // the bar edge across it.
  readonly property real pad: Style.space(6)
  readonly property real inset: Style.space(3)
  readonly property real span: target ? (vertical ? target.height : target.width) : 0

  visible: !!target && target.visible && span > 0
  x: vertical ? inset : (target ? target.x - pad : 0)
  y: vertical ? (target ? target.y - pad : 0) : inset
  width: vertical ? parent.width - 2 * inset : span + 2 * pad
  height: vertical ? span + 2 * pad : parent.height - 2 * inset
  radius: Math.min(width, height) / 2

  // Commons.Color: inside a Rectangle a bare `Color` does not reach the singleton.
  color: Commons.Color.popups.background
  borderSpec: Border.surfaceSpec("popups", "border", Commons.Color.popups.border, 1)

  // A soft accent halo. The island is a sibling of the widgets, so a ticking
  // clock never re-renders this layer; only a resize does.
  layer.enabled: visible
  layer.effect: MultiEffect {
    shadowEnabled: true
    shadowColor: Commons.Color.accent
    shadowBlur: 0.6
    shadowOpacity: 0.35
  }
}
