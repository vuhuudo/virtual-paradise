-- ==============================================================================
--  Virtual☆Paradise — Toolkit Environment & Display Handover
-- ==============================================================================
--
--  This file deliberately contains NO per-monitor rules, and the installer
--  only copies it to a machine that has no monitors.lua yet (an existing one
--  just gets the toolkit variables appended).
--
--  Omarchy 4.6 owns the display layout: its Display panel (Tools > Displays
--  on the Virtual☆Paradise bar) sets the scale, resolution, refresh rate,
--  rotation and arrangement per monitor and saves them in
--  ~/.local/state/omarchy/monitors/settings. `omarchy hyprland monitor ...`
--  does the same from a terminal. Static rules here would fight it: an older
--  release pinned eDP-1/HDMI-A-1/DP-1/DP-2 to scale 1.0, which kept HiDPI
--  panels unreadable.
--
--  The one rule below only says "no special handling": any output without a
--  saved choice gets its preferred mode and the automatic scale.
-- ==============================================================================

-- 1. TOOLKIT & WAYLAND ENVIRONMENT VARIABLES
--------------------------------------------------------------------------------
-- GDK_SCALE / QT_AUTO_SCREEN_SCALE_FACTOR are deliberately NOT pinned to 1.
-- Forcing them overrides Hyprland's per-monitor scale, which makes everything
-- tiny on HiDPI panels. Let the compositor decide.
hl.env("SHELL", "/usr/bin/zsh")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto") -- Crisp native Wayland for Electron apps (VS Code, Discord, Obsidian, Chrome)
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")

-- 2. GENERIC OUTPUT FALLBACK
--------------------------------------------------------------------------------
-- No output is named, so this never pins a display to a port or a scale.
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = "auto",
})

-- 3. XWAYLAND SCALING
--------------------------------------------------------------------------------
-- force_zero_scaling pins Xwayland windows to scale 1 on scaled displays, which
-- is the opposite of the "prevent blurry X11 apps" claim: it makes X11 apps
-- render at 1x and upscale. Blur is controlled separately by
-- `xwayland.use_nearest_neighbor` (crisper) versus fractional scaling.
hl.config({
  xwayland = {
    force_zero_scaling = false,
  },
})
