import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Cava on the bar. `cava -p ~/.config/cava/config_bar` streams one line per
// frame: twelve heights from 0 to 16, `;`-separated. Each bar takes its colour
// from the theme gradient (`gradient` in the active colors.toml), left to
// right. Cava stops sending after two silent seconds (sleep_timer), so a quiet
// desktop does not redraw the widget at all; the bars rest as dots.
BarWidget {
  id: root
  moduleName: "__USER__.cava"

  readonly property int bars: 12
  readonly property int range: 16
  property var levels: []

  readonly property real barWidth: Style.spaceReal(3)
  readonly property real gap: Style.spaceReal(2)
  readonly property real maxHeight: Math.max(4, (root.bar ? root.bar.barSize : Style.bar.sizeHorizontal) * 0.5)

  // The theme gradient, read from the active theme. Any other theme falls
  // back to its accent.
  property var stops: []
  readonly property string colorsPath: (Quickshell.env("HOME") || "") + "/.local/state/omarchy/current/theme/colors.toml"

  function parseStops(text) {
    var m = String(text).match(/^\s*gradient\s*=\s*"([^"]+)"/m)
    var found = m ? m[1].match(/#?[0-9a-fA-F]{6}/g) : null
    root.stops = found ? found.map(function(h) { return h.charAt(0) === "#" ? h : "#" + h }) : []
  }

  // The gradient colour at 0..1 over evenly spaced stops.
  function colorAt(t) {
    if (root.stops.length === 0) return Commons.Color.accent
    if (root.stops.length === 1) return root.stops[0]
    var pos = Math.max(0, Math.min(1, t)) * (root.stops.length - 1)
    var i = Math.min(Math.floor(pos), root.stops.length - 2)
    var a = Qt.color(root.stops[i]), b = Qt.color(root.stops[i + 1]), f = pos - i
    return Qt.rgba(a.r + (b.r - a.r) * f, a.g + (b.g - a.g) * f, a.b + (b.b - a.b) * f, 1)
  }

  FileView {
    path: root.colorsPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.parseStops(text())
    onLoadFailed: root.stops = []
  }

  Process {
    id: cava
    running: true
    command: ["cava", "-p", (Quickshell.env("HOME") || "") + "/.config/cava/config_bar"]
    stdout: SplitParser {
      onRead: function(line) {
        var next = []
        var parts = line.split(";")
        for (var i = 0; i < root.bars; i++) next.push(Math.min(root.range, Number(parts[i]) || 0))
        root.levels = next
      }
    }
    // Cava ends when PipeWire restarts or the config is missing; try again a
    // little later instead of spinning.
    onExited: {
      root.levels = []
      restart.restart()
    }
  }

  Timer {
    id: restart
    interval: 5000
    onTriggered: cava.running = true
  }

  implicitWidth: root.bars * root.barWidth + (root.bars - 1) * root.gap + Style.space(12)
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: ""
    labelVisible: false
    hasVisualContent: true
    pressable: false
    Accessible.name: "Audio visualizer"
    Accessible.role: Accessible.Graphic
    tooltipText: "Cava"

    Row {
      anchors.centerIn: parent
      spacing: root.gap

      Repeater {
        model: root.bars

        Rectangle {
          required property int index
          readonly property real level: index < root.levels.length ? root.levels[index] / root.range : 0
          anchors.verticalCenter: parent.verticalCenter
          width: root.barWidth
          height: Math.max(root.barWidth, level * root.maxHeight)
          radius: width / 2
          color: root.colorAt(root.bars > 1 ? index / (root.bars - 1) : 0)
          opacity: level > 0 ? 1 : 0.45
        }
      }
    }
  }
}
