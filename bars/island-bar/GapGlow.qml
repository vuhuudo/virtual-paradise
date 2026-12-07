import QtQuick
import qs.Commons

// A light stream crossing the gaps between islands.
//
// The comets are a fixed row travelling across the whole bar in absolute
// coordinates; each gap is a clipped window onto that row. An island that
// resizes when the window focus changes can never move a comet or change its
// speed, it only changes how much of the stream shows through.
//
// Everything here is plain items. It was a bar-wide Canvas repainted 60 times
// a second; now each gap moves one row of comets by its `x`, so a tick is two
// property writes and the scene graph does the rest.
Item {
  id: root

  // Each entry is { x, width } in this item's coordinate space, ordered left
  // to right. Only the spans between consecutive entries are painted.
  property var runs: []
  property color accent: Color.accent
  // Not `enabled`: that shadows Item.enabled, which is a different concept.
  property bool glowEnabled: true
  property real fade: 0.0

  // Spacing is wide so the gaps read as air with an occasional spark, not a
  // conveyor belt.
  readonly property real cometSpacing: 260
  readonly property real cometSpeed: 40
  // Pixels of stream travel, advanced by a fixed step per tick so a stalled
  // event loop slows the stream down instead of teleporting it forward.
  property real cometOffset: 0

  // The bar's shared ambient clock.
  property int clockTick: 0
  property real tickSeconds: 0.033

  // The spans between consecutive islands that are wide enough to show.
  readonly property var gaps: {
    var out = []
    for (var i = 0; i + 1 < runs.length; i++) {
      var x1 = Number(runs[i].x || 0) + Number(runs[i].width || 0)
      var x2 = Number(runs[i + 1].x || 0)
      if (isFinite(x1) && isFinite(x2) && x2 - x1 >= 12)
        out.push({ x: x1, width: x2 - x1 })
    }
    return out
  }

  readonly property bool active: glowEnabled && gaps.length > 0 && width > 0 && height > 0

  visible: active
  opacity: fade

  Behavior on opacity { NumberAnimation { duration: 260; easing.type: Easing.InOutQuad } }

  onActiveChanged: fade = active ? 1.0 : 0.0
  onClockTickChanged: {
    if (active)
      cometOffset = (cometOffset + cometSpeed * tickSeconds) % cometSpacing
  }

  function tint(alpha) {
    return Qt.rgba(accent.r, accent.g, accent.b, alpha)
  }

  // One delegate per gap. The model is a count, not the array, so a resizing
  // island moves a gap instead of rebuilding it.
  Repeater {
    model: root.gaps.length

    Item {
      id: gap

      required property int index
      readonly property var span: root.gaps[index] || { x: 0, width: 0 }
      readonly property real cy: height / 2

      x: span.x
      width: span.width
      height: root.height
      clip: true

      // Soft horizontal band through the gap: a lit seam, not a neon tube.
      Rectangle {
        y: gap.cy - 9
        width: parent.width
        height: 18
        gradient: Gradient {
          GradientStop { position: 0.0; color: root.tint(0) }
          GradientStop { position: 0.5; color: root.tint(0.09) }
          GradientStop { position: 1.0; color: root.tint(0) }
        }
      }

      // Rail that fades into both islands, so it has no hard endpoints to
      // fight the rounded rims.
      Rectangle {
        y: gap.cy - 0.5
        width: parent.width
        height: 1
        gradient: Gradient {
          orientation: Gradient.Horizontal
          GradientStop { position: 0.00; color: root.tint(0) }
          GradientStop { position: 0.22; color: root.tint(0.26) }
          GradientStop { position: 0.50; color: root.tint(0.38) }
          GradientStop { position: 0.78; color: root.tint(0.26) }
          GradientStop { position: 1.00; color: root.tint(0) }
        }
      }

      // The global stream, shifted into this gap's coordinates.
      Item {
        x: root.cometOffset - root.cometSpacing - gap.x
        y: gap.cy

        Repeater {
          model: Math.ceil(root.width / root.cometSpacing) + 2

          // Comet head at x = 0: a 34 px tail, a bloom and a white core.
          Item {
            required property int index

            x: index * root.cometSpacing

            Rectangle {
              x: -34
              y: -1.5
              width: 40
              height: 3
              gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.00; color: root.tint(0) }
                GradientStop { position: 0.55; color: root.tint(0.22) }
                GradientStop { position: 0.90; color: root.tint(0.72) }
                GradientStop { position: 1.00; color: root.tint(0.85) }
              }
            }
            Rectangle {
              x: -6.5
              y: -6.5
              width: 13
              height: 13
              radius: 6.5
              antialiasing: true
              color: root.accent
              opacity: 0.22
            }
            Rectangle {
              x: -1.7
              y: -1.7
              width: 3.4
              height: 3.4
              radius: 1.7
              antialiasing: true
              color: "#ffffff"
              opacity: 0.92
            }
          }
        }
      }
    }
  }
}
