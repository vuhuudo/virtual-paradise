import QtQuick
import Quickshell.Hyprland
import qs.Commons as Commons

// Turns the theme gradient at the window border's pace (hypr/looknfeel.lua:
// `borderangle`, one linear turn every three seconds).
//
// Two levels, because they cost very differently:
//  - the bar islands always turn, each rotating its own border from `angle`
//    (about 3% of a core for the bar at ~30 Hz);
//  - every other shell surface - the Omarchy menu, the app grid, emoji and
//    clipboard pickers, polkit, bar popups, the lock screen - reads its border
//    from Color.shellValues, so while one of them is open the angle of every
//    gradient value there turns as well. Rewriting shellValues re-evaluates
//    every colour binding in the shell, so it only runs while it shows.
Item {
  id: spin

  // Set by the bar: one of its popups is open, or the session is locked.
  property bool popupOpen: false
  property bool locked: false

  readonly property int period: 3000
  readonly property int step: 33
  property real turn: 0
  // The angle the islands add to their own border: none while shellValues
  // already carries the turn.
  readonly property real islandAngle: shellSpinning ? 0 : turn

  // Layer surfaces (Hyprland namespaces) that draw the theme's menu border.
  readonly property var spinLayers: ["omarchy-menu", "omarchy-dock-apps", "omarchy-emojis",
    "omarchy-clipboard", "omarchy-image-selector", "omarchy-reminders", "omarchy-polkit",
    "omarchy-keyboard-panel"]
  property var openLayers: ({})
  readonly property bool layerOpen: Object.keys(openLayers).length > 0
  readonly property bool shellSpinning: layerOpen || popupOpen || locked

  // The values as Omarchy last loaded them, and the copy written here: when
  // they differ, Omarchy reloaded shell.toml (a theme switch) and its values
  // become the new base.
  property var base: null
  property var written: null
  readonly property var anglePattern: /(-?\d+(?:\.\d+)?)deg\s*$/

  function rotated(values) {
    var next = {}
    for (var key in values) {
      var value = values[key]
      var m = typeof value === "string" ? value.match(spin.anglePattern) : null
      next[key] = m ? value.slice(0, m.index) + ((Number(m[1]) + spin.turn) % 360).toFixed(1) + "deg" : value
    }
    return next
  }

  // False once Omarchy refuses the write (a later release could make
  // shellValues read-only or move it): the islands keep turning, the other
  // surfaces stay still, and the log gets one line instead of thirty a second.
  property bool canSpinShell: true

  function spinShell() {
    var current = Commons.Color.shellValues
    if (!current || typeof current !== "object") return
    if (current !== spin.written) spin.base = current
    spin.written = spin.rotated(spin.base)
    try {
      Commons.Color.shellValues = spin.written
    } catch (e) {
      spin.canSpinShell = false
      console.warn("Paradise bar: cannot turn the shell surfaces on this Omarchy: " + e)
    }
  }

  function restore() {
    if (spin.base && Commons.Color.shellValues === spin.written)
      Commons.Color.shellValues = spin.base
    spin.written = null
  }

  onShellSpinningChanged: if (!shellSpinning) restore()

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event.name !== "openlayer" && event.name !== "closelayer") return
      var ns = String(event.data)
      if (spin.spinLayers.indexOf(ns) === -1) return
      var next = {}
      for (var k in spin.openLayers) next[k] = true
      if (event.name === "openlayer") next[ns] = true
      else delete next[ns]
      spin.openLayers = next
    }
  }

  Timer {
    interval: spin.step
    repeat: true
    running: true
    onTriggered: {
      spin.turn = (spin.turn + 360 * spin.step / spin.period) % 360
      if (spin.shellSpinning && spin.canSpinShell) spin.spinShell()
    }
  }

  Component.onDestruction: restore()
}
