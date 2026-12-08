import QtQuick
import QtQuick.Effects
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// One floating island behind a group of bar widgets: the theme's popup glass
// with the popup's gradient border (shell.toml [popups]), so the bar, its
// popups, the menus and the lock screen share one surface. The border turns
// with the window border (RimSpin); the glass and its halo do not, so the
// halo's shadow is rendered once instead of on every turn.
Item {
  id: island

  // The widget group this island sits behind. It must be a sibling, so its
  // x/y are in the island's own coordinate space.
  property Item target: null
  property bool vertical: false
  // Degrees added to the theme gradient's angle (RimSpin.islandAngle).
  property real angle: 0
  // Room between the island edge and the group, and between the island and
  // the bar edge across it.
  readonly property real pad: Style.space(6)
  readonly property real inset: Style.space(3)
  readonly property real span: target ? (vertical ? target.height : target.width) : 0
  readonly property real radius: Math.min(width, height) / 2

  visible: !!target && target.visible && span > 0
  x: vertical ? inset : (target ? target.x - pad : 0)
  y: vertical ? (target ? target.y - pad : 0) : inset
  width: vertical ? parent.width - 2 * inset : span + 2 * pad
  height: vertical ? span + 2 * pad : parent.height - 2 * inset

  // Commons.Color: inside a Rectangle a bare `Color` does not reach the singleton.
  readonly property var baseSpec: Border.surfaceSpec("popups", "border", Commons.Color.popups.border, 1)

  // The glass, with a soft accent halo. Static: the layer renders once.
  Rectangle {
    anchors.fill: parent
    radius: island.radius
    color: Commons.Color.popups.background
    layer.enabled: island.visible
    layer.effect: MultiEffect {
      shadowEnabled: true
      shadowColor: Commons.Color.accent
      shadowBlur: 0.6
      shadowOpacity: 0.35
    }
  }

  // The rim, turning.
  BorderSurface {
    anchors.fill: parent
    radius: island.radius
    color: "transparent"
    borderSpec: island.baseSpec && island.baseSpec.gradient && island.baseSpec.gradient.enabled
      ? ({
          color: island.baseSpec.color,
          widths: island.baseSpec.widths,
          gradient: {
            enabled: true,
            colors: island.baseSpec.gradient.colors,
            angle: ((island.baseSpec.gradient.angle || 0) + island.angle) % 360
          }
        })
      : island.baseSpec
  }
}
