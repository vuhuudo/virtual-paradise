import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// CPU temperature, and the Cooler Boost switch on click. Drawn like Omarchy's
// own widgets (the island around it is the chrome): accent while the fan is
// boosted, with the fan icon turning, warning from 70 °C, urgent and pulsing
// from 85 °C.
BarWidget {
  id: root
  moduleName: "__USER__.cputemp"

  property int temp: 0
  property bool coolerActive: false
  readonly property bool hot: temp >= 85
  readonly property bool warm: temp >= 70 && !hot

  // The thermal zone is resolved once; each tick is one cheap read of it.
  property string thermalPath: ""

  Component.onCompleted: zoneProbe.running = true

  Process {
    id: zoneProbe
    command: ["bash", "-c", "for z in /sys/class/thermal/thermal_zone*; do case $(cat $z/type 2>/dev/null) in *x86_pkg_temp*|*coretemp*|*k10temp*|*cpu*|*CPU*) [ -f $z/temp ] && { echo $z/temp; exit 0; } ;; esac; done; echo /sys/class/thermal/thermal_zone0/temp"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        root.thermalPath = text.trim()
        if (root.thermalPath !== "") tempProc.running = true
      }
    }
  }

  Process {
    id: tempProc
    command: ["cat", root.thermalPath]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var milli = parseInt(text.trim(), 10)
        if (milli > 0) root.temp = Math.round(milli / 1000)
      }
    }
  }

  Timer {
    interval: 1500
    running: root.thermalPath !== ""
    repeat: true
    onTriggered: if (!tempProc.running) tempProc.running = true
  }

  // The fan state is asked from the hardware every 30 s; a click asks again
  // right away, so the answer stays current without a fast poll.
  Process {
    id: coolerProc
    command: ["bash", "-c", "~/.local/bin/toggle_cooler_boost.sh state 2>/dev/null || echo off"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.coolerActive = text.trim() === "on"
    }
  }

  Timer {
    interval: 30000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!coolerProc.running) coolerProc.running = true
  }

  Timer {
    id: refreshSoon
    interval: 300
    onTriggered: if (!coolerProc.running) coolerProc.running = true
  }

  readonly property color tint: root.hot ? Commons.Color.urgent
    : root.warm ? Commons.Color.warning
    : root.coolerActive ? Commons.Color.accent
    : (root.bar ? root.bar.barForeground : Commons.Color.foreground)

  implicitWidth: content.implicitWidth + Style.space(16)
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: ""
    labelVisible: false
    hasVisualContent: true
    opacity: root.hot ? pulse.value : 1
    Accessible.name: "CPU temperature " + root.temp + " degrees"
    Accessible.role: Accessible.Button
    Accessible.description: "Toggle Cooler Boost"
    tooltipText: "CPU " + root.temp + "°C · Cooler Boost " + (root.coolerActive ? "on" : "off")
      + "\nClick: toggle Cooler Boost · Right-click: sensor details"

    onPressed: function(b) {
      if (!root.bar) return
      if (b === Qt.RightButton) {
        root.bar.run("notify-send -u normal ' Sensors' \"$(sensors 2>/dev/null)\"")
      } else {
        root.bar.run("bash -c ~/.local/bin/toggle_cooler_boost.sh")
        refreshSoon.restart()
      }
    }

    Row {
      id: content
      anchors.centerIn: parent
      spacing: 6

      // The fan as the rice drew it in 1.x: a fixed 16 px box with the glyph
      // centred in it, turning once every 700 ms while Cooler Boost is on.
      Item {
        anchors.verticalCenter: parent.verticalCenter
        width: 16
        height: 16

        Text {
          id: icon
          anchors.centerIn: parent
          text: root.hot ? "󰈸" : root.coolerActive ? "󰈐" : ""
          color: root.tint
          font.family: root.bar ? root.bar.fontFamily : Style.font.family
          font.pixelSize: Style.font.body + 1
          rotation: !root.hot && root.coolerActive ? fanRotation : 0

          property real fanRotation: 0

          NumberAnimation on fanRotation {
            running: !root.hot && root.coolerActive
            loops: Animation.Infinite
            from: 0
            to: 360
            duration: 700
          }

          Behavior on color { ColorAnimation { duration: 180 } }
        }
      }

      Text {
        id: label
        anchors.verticalCenter: parent.verticalCenter
        text: root.temp > 0 ? root.temp + "°C" : "--°C"
        color: root.tint
        font.family: root.bar ? root.bar.fontFamily : Style.font.family
        font.pixelSize: Style.font.body
        Behavior on color { ColorAnimation { duration: 180 } }
      }
    }
  }

  // Only runs while the CPU is hot, so an idle bar never ticks for it.
  QtObject {
    id: pulse
    property real value: 1
    property SequentialAnimation anim: SequentialAnimation {
      running: root.hot
      loops: Animation.Infinite
      onStopped: pulse.value = 1
      NumberAnimation { target: pulse; property: "value"; to: 0.45; duration: 700; easing.type: Easing.InOutQuad }
      NumberAnimation { target: pulse; property: "value"; to: 1.0; duration: 700; easing.type: Easing.InOutQuad }
    }
  }
}
