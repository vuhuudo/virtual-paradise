import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// The Paradise theme studio on the bar: palette editor, variants, saved
// themes and wallpaper artwork (Panel.qml, loaded on first use).
BarWidget {
  id: root
  moduleName: "__USER__.tools"

  property bool openRequested: false

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
  }

  // The panel is loaded on first use; a call that arrives before it is ready
  // opens it once it is.
  function withPanel(fn) {
    if (panelLoader.item) {
      fn(panelLoader.item)
      return
    }
    openRequested = true
    panelLoader.active = true
  }

  function open() { withPanel(function(p) { p.open() }) }
  function close() { if (panelLoader.item) panelLoader.item.close() }
  function togglePanel() { withPanel(function(p) { p.toggle() }) }

  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false

  implicitWidth: 30
  implicitHeight: button.implicitHeight

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  Loader {
    id: panelLoader

    active: false
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
      if (root.openRequested) {
        root.openRequested = false
        panelLoader.item.open()
      }
    }
  }

  // Scriptable counterparts of the panel controls.
  IpcHandler {
    target: "__USER__.tools"

    function toggle(): void { root.togglePanel() }
    function open(): void { root.open() }
    function close(): void { root.close() }
    function applyTheme(): void { if (panelLoader.item) panelLoader.item.applyCustomTheme() }
    function undoTheme(): void { if (panelLoader.item) panelLoader.item.undoPalette() }
    function redoTheme(): void { if (panelLoader.item) panelLoader.item.redoPalette() }
    function resetTheme(): void { if (panelLoader.item) panelLoader.item.resetPalette() }
    function fixContrast(): void { if (panelLoader.item) panelLoader.item.fixContrast() }
    function setRole(role: string, hex: string): void { if (panelLoader.item) panelLoader.item.setRoleFromIpc(role, hex) }
    function generateTheme(mode: string): void {
      if (!panelLoader.item) return
      if (mode === "analogous" || mode === "complement" || mode === "triad")
        panelLoader.item.generateHarmony(mode)
    }
    function deriveNeutrals(): void { if (panelLoader.item) panelLoader.item.deriveNeutrals() }
    function fromWallpaper(): void { if (panelLoader.item) panelLoader.item.themeFromWallpaper() }
    function resetView(): void { if (panelLoader.item) panelLoader.item.resetSettingsScroll() }
    function fromImage(path: string): void {
      if (!panelLoader.item) return
      panelLoader.item.themeImagePath = path
      panelLoader.item.themeFromImage()
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: ""
    labelVisible: false
    hasVisualContent: true
    horizontalMargin: 2
    verticalPadding: 2
    Accessible.name: "Paradise Tools"
    Accessible.role: Accessible.Button
    Accessible.description: "Palette, variants, saved themes and wallpaper artwork"
    tooltipText: "Paradise Tools\nPalette, variants, saved themes, artwork"
    onPressed: function(b) { if (root.bar) root.togglePanel() }

    Text {
      anchors.centerIn: parent
      text: "󰏘"
      color: root.opened || button.tooltipHovered ? Commons.Color.foreground : Commons.Color.accent
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.iconLarge
      Behavior on color { ColorAnimation { duration: 120 } }
    }
  }
}
