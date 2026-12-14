import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Vitals: CPU, GPU, memory and disk in a card under one bar button. The probe
// (vitals.sh) runs only while the card is open, every two seconds, so a closed
// card costs nothing.
BarWidget {
  id: root
  moduleName: "__USER__.vitals"

  property bool popupOpen: false
  function close() { popupOpen = false }

  // The last sample vitals.sh printed: cpu is -1 until one arrives, the rest
  // are empty. mem and disk are [used, total] bytes; gpu is [busy %, used MiB,
  // total MiB, °C], ["asleep"], or empty when there is no NVIDIA GPU.
  property real cpu: -1
  property var mem: []
  property var disk: []
  property var gpu: []

  readonly property string probePath: decodeURIComponent(Qt.resolvedUrl("vitals.sh").toString().replace(/^file:\/\//, ""))

  function parse(text) {
    var next = { cpu: -1, mem: [], disk: [], gpu: [] }
    String(text).split("\n").forEach(function(line) {
      var f = line.trim().split(/\s+/)
      var n = f.slice(1).map(Number)
      if (f[0] === "cpu" && n.length === 1 && isFinite(n[0])) next.cpu = n[0]
      else if ((f[0] === "mem" || f[0] === "disk") && n.length === 2 && n.every(isFinite)) next[f[0]] = n
      else if (f[0] === "gpu") next.gpu = f[1] === "asleep" ? ["asleep"] : n.map(function(v) { return isFinite(v) ? v : 0 })
    })
    root.cpu = next.cpu
    root.mem = next.mem
    root.disk = next.disk
    root.gpu = next.gpu
  }

  function gib(bytes) { return Commons.I18n.formatNumber(bytes / 1073741824, 1) }
  function pair(p) { return p.length === 2 ? strings.t("gib").arg(gib(p[0])).arg(gib(p[1])) : strings.t("pending") }
  function share(p) { return p.length === 2 && p[1] > 0 ? p[0] / p[1] : 0 }

  // One row per meter; the GPU row hides when there is no GPU to ask.
  readonly property var rows: [
    { label: strings.t("cpu"), shown: true,
      value: root.cpu < 0 ? strings.t("pending") : strings.t("percent").arg(Commons.I18n.formatNumber(root.cpu, 0)),
      fraction: Math.max(0, root.cpu) / 100 },
    { label: strings.t("gpu"), shown: root.gpu.length > 0,
      value: root.gpu[0] === "asleep" ? strings.t("asleep")
        : root.gpu.length === 4 ? strings.t("gpuValue").arg(Commons.I18n.formatNumber(root.gpu[0], 0))
            .arg(Commons.I18n.formatNumber(root.gpu[1] / 1024, 1)).arg(Commons.I18n.formatNumber(root.gpu[2] / 1024, 1))
            .arg(Commons.I18n.formatNumber(root.gpu[3], 0))
        : strings.t("pending"),
      fraction: root.gpu.length === 4 ? root.gpu[0] / 100 : 0 },
    { label: strings.t("memory"), shown: true, value: root.pair(root.mem), fraction: root.share(root.mem) },
    { label: strings.t("disk"), shown: true, value: root.pair(root.disk), fraction: root.share(root.disk) }
  ]

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Process {
    id: probe
    command: ["bash", root.probePath]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.parse(text)
    }
  }

  Timer {
    interval: 2000
    running: root.popupOpen
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!probe.running) probe.running = true
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰗶"
    tooltipText: root.popupOpen ? "" : strings.t("tooltip")
    Accessible.name: strings.t("title")
    Accessible.role: Accessible.Button
    onPressed: function(mouseButton) { root.popupOpen = !root.popupOpen }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(280))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(10)

      Text {
        textFormat: Text.PlainText
        text: strings.t("title")
        color: root.bar ? root.bar.foreground : Commons.Color.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      Repeater {
        // A fixed count, not the rows themselves: the meters stay put and
        // their fill glides when a sample arrives instead of being rebuilt.
        model: 4

        Column {
          id: meter
          required property int index
          readonly property var row: root.rows[index]
          readonly property real fill: Math.max(0, Math.min(1, row.fraction))
          visible: row.shown
          width: column.width
          spacing: Style.space(4)

          Item {
            width: parent.width
            height: Math.max(name.implicitHeight, amount.implicitHeight)

            Text {
              id: name
              textFormat: Text.PlainText
              text: meter.row.label
              color: root.bar ? root.bar.foreground : Commons.Color.foreground
              font.family: Style.font.family
              font.pixelSize: Style.font.body
            }

            Text {
              id: amount
              anchors.right: parent.right
              textFormat: Text.PlainText
              text: meter.row.value
              color: Qt.darker(root.bar ? root.bar.foreground : Commons.Color.foreground, 1.3)
              font.family: Style.font.family
              font.pixelSize: Style.font.bodySmall
            }
          }

          Rectangle {
            width: parent.width
            height: Style.space(4)
            radius: height / 2
            color: Qt.alpha(root.bar ? root.bar.foreground : Commons.Color.foreground, 0.12)

            Rectangle {
              width: parent.width * meter.fill
              height: parent.height
              radius: parent.radius
              color: meter.fill >= 0.9 ? Commons.Color.urgent
                : meter.fill >= 0.75 ? Commons.Color.warning
                : Commons.Color.accent
              Behavior on width { NumberAnimation { duration: Style.duration(180); easing.type: Easing.OutCubic } }
            }
          }
        }
      }
    }
  }
}
