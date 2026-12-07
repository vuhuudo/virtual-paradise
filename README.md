<div align="center">

```
██╗   ██╗██╗██████╗ ████████╗██╗   ██╗ █████╗ ██╗         ██████╗  █████╗ ██████╗  █████╗ ██████╗ ██╗███████╗███████╗
██║   ██║██║██╔══██╗╚══██╔══╝██║   ██║██╔══██║██║         ██╔══██╗██╔══██╗██╔══██╗██╔══██╗██╔══██╗██║██╔════╝██╔════╝
██║   ██║██║██████╔╝   ██║   ██║   ██║███████║██║         ██████╔╝███████║██████╔╝███████║██║  ██║██║█████╗  █████╗  
╚██╗ ██╔╝██║██╔══██╗   ██║   ██║   ██║██╔══██║██║         ██╔═══╝ ██╔══██║██╔══██║██╔══██║██║  ██║██║╚════██║██╔══╝  
 ╚████╔╝ ██║██║  ██║   ██║   ╚██████╔╝██║  ██║███████╗    ██║     ██║  ██║██║  ██║██║  ██║██████╔╝██║███████║███████╗
  ╚═══╝  ╚═╝╚═╝  ╚═╝   ╚═╝    ╚═════╝ ╚═╝  ╚═╝╚══════╝    ╚═╝     ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═════╝ ╚═╝╚══════╝╚══════╝
```

### 🌸 A neon cyberpunk rice for Omarchy

[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=flat-square&logo=arch-linux&logoColor=white)](https://archlinux.org)
[![Omarchy 4.6+](https://img.shields.io/badge/Omarchy-4.6%2B-8A2BE2?style=flat-square)](https://omarchy.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-Wayland-00ffee?style=flat-square)](https://hyprland.org)
[![Tests](https://img.shields.io/badge/tests-589%20passed-00ff44?style=flat-square)](tests/)
[![License](https://img.shields.io/badge/license-MIT-fff033?style=flat-square)](LICENSE)
[![Version](https://img.shields.io/badge/version-2.0.0-ff00ff?style=flat-square)](VERSION)

*A complete desktop experience: floating island bar, animated wallpapers, a greetd login splash in the theme palette, and every widget restyled in Miku cyan.*

**English** • [Tiếng Việt](README.vi.md)

<br/>

**[Features](#-features)** • **[Screenshots](#-screenshots)** • **[Install](#-install)** • **[Configuration](#-configuration)** • **[Uninstall](#-uninstall)**

</div>

---

## ✨ Features

### 🏝️ Floating Island Bar

Three floating glass pills over a faint hex underlay, a sparse comet stream in the gaps, a scanner spark orbiting the bar's rim, and a lit hover pill on every widget - all riding the same rotating gradient as the window borders. Built as a first-party Quickshell plugin so `serviceFor()` works correctly — third-party bars get a scoped shell where services resolve to null.

- **Left island**: quick menu, Japanese workspace numerals, active window
- **Center island**: waveform visualizer, weather, clock, vitals (CPU/GPU/RAM/disk/net), CPU temperature, microphone, indicator dots
- **Right island**: system tray, network, audio, power, updates, tools
- **Ambient overlays**: the screen edges flash cyan on a workspace change and magenta when a notification arrives

The gap stream, the rim scanner and the hover chrome are opt-out in `~/.config/omarchy/shell.json`; see [Bar Effects](#bar-effects).

The theme keeps its effects without a second Quickshell: the window-close burst
is an overlay plugin inside the main shell, the lock preview loads on demand,
and the terminal hex grid exists only inside the cursor spotlight's small
canvas, so no terminal decodes a background texture at all. See
[Memory](#memory) for the details.

### 🎬 Live Wallpaper

One live wallpaper: `Miku_hatsune.mp4`, shipped at its original 2560×1438,
60 fps encode. Omarchy 4.6 plays it with its own background engine; the rice
adds no second decoder, playlist or rotation.

### 🎨 Complete Theme Coverage

Every surface follows the same neon pastel palette:

- **Hyprland**: cyberSpring animations, frosted glass blur (windows *and* the shell's bar/menu/popup layers), rotating multi-stop gradient borders and shadows
- **Terminal**: Ghostty, Alacritty, Foot, Kitty all themed identically, with a hex grid the pointer lights up in a hazy pool of light (the terminal stays plain glass at rest), plus matching Yazi, Bat and tmux themes
- **GTK**: CSS overrides for Nautilus, dialogs, and Libadwaita apps, with the Tela circle icon set
- **Boot/login**: Omarchy 4.6's greetd login screen, boot splash and shutdown cover in the Miku palette
- **Editors**: Micro, VS Code, Neovim, Helix, btop all follow the palette; apps the theme does not ship a file for (Chromium, the keyboard backlight, fcitx5, Qt) get Omarchy's generated colors from the same `colors.toml`

### 🎭 Theme Menu

`SUPER + CTRL + T` opens Omarchy's theme menu (the same menu as
`SUPER + SHIFT + CTRL + SPACE`), where Virtual☆Paradise can be selected
alongside any other installed theme. Switching themes does not require a
restart.

The Omarchy menu (`SUPER + SPACE`) gains a **Virtual☆Paradise** submenu: the
rice layout, the Matrix rain, Cooler Boost, screen casting, and log out / reboot / shut down behind the glitch
curtain. The rows live between two marker comments in
`~/.config/omarchy/extensions/omarchy-menu.jsonc` - the one menu file Omarchy
reads - so everything else in that file stays yours.

The repository also ships `theme-switcher.sh` for changing the Virtual☆Paradise
palette from a terminal (`theme-switcher.sh list` shows the variants,
`theme-switcher.sh reset` restores the original palette). These are **accent
variants**: they recolor the theme chrome, terminals, GTK, bar widgets and the
greetd login splash, but the wallpaper art stays cyberpunk until you use the
artwork controls. Switching from the settings panel also restarts the shell
so the QML surfaces pick up the new accent immediately. `theme-switcher.sh
wallpaper` derives the accent and its two companions from the current
background image instead of a fixed variant.
It is a terminal tool, not bound to a key. One opt-in timer is installed but
left disabled: `paradise-variant-by-time.timer` switches to default in the
morning and tokyo-night in the evening. Enable it with
`systemctl --user enable --now paradise-variant-by-time.timer`.

### ✨ Visual Effects

The rotating gradient border, window shadow and glow ship enabled by default:
`borderangle`, `shadowangle` and `glowangle` in `hypr/looknfeel.lua` spin the
theme's cyan/green/pink ramp around every window edge and its spill. The
shell's own surfaces - bar, menu, popups, notifications, OSD and the lock
screen's password field - are frosted or rimmed by the same ramp, so their
translucent fills show the wallpaper as soft light instead of flat colour.
The scripts below are optional extras on top of that:

- **Rainbow Borders** — `effects.sh rainbow`
- **Glow Effect** — `effects.sh glow`
- **Toggle Blur** — `effects.sh toggle-blur`
- **Window Shake** — `effects.sh shake`
- **Screensaver modes** — `screensaver.sh matrix|starfield|miku`

The theme also has a voice: `vp-sound.sh` plays five short synth blips on
login, lock, unlock, an error shake and a notification. One flag file mutes
them all (`touch ~/.local/state/virtual-paradise/sound-off`).

They run in the foreground or background as you choose; the theme does not bind
them to keys of their own. Every effect writes its setting through
`hyprctl eval`, because Hyprland 0.5x loads a Lua config and the legacy
`hyprctl keyword` subcommand is silently ignored there.

### 🔧 Smart Installer

Idempotent, XDG-compliant, and respects your existing config:

- Backs up files before overwriting, and prunes old backups
- Detects hardware and installs vendor-specific fan control (MSI, ASUS, Acer, Lenovo, ...)
- Supports `--user-only` for sudo-free installs (an installed island bar is kept as it is)
- Supports `--no-boot` to skip the login splash setup, `--boot-only` to refresh only that
- Preserves a customised `shell.json` unless `--force-shell-layout` is passed, and a `~/.zshrc` you edited since the last install
- A `sudo` run hands back ownership of only the files it wrote
- Cleans up after older releases: retired plugins, scripts and the Omarchy 4.5 SDDM/Plymouth themes of Virtual☆Paradise 1.x

### 🛡️ Override Layer

Third-party plugins are patched in-place to follow the theme palette. The override layer:

- Records every file it touches in a state file
- Reverts cleanly with `git checkout`, a pristine backup for non-git plugins, or deletion
- Reapplies after every plugin update
- Resolves versioned `runtime/<hash>/` paths from `manifest.json`
- Leaves the theme automatically when you switch away, restoring the stock plugins

A user-owned post-update hook verifies the island bar, repairs it from a
user-owned copy when possible, re-applies overrides and the bar layout, and
checks the theme timers. If repair is impossible, Omarchy's built-in
`activeBarId` fallback uses the stock bar instead of leaving you with none.

This means your theme survives `omarchy update` and `omarchy plugin update`
without manual intervention.

---

## 📸 Screenshots

> **Coming soon.** The previous screenshot showed a live session and was removed from the repository to reduce size. New screenshots will showcase the floating island bar, the live wallpaper, and terminal rice layout.

---

## 📦 Install

### Requirements

- **Omarchy 4.6 or newer** (Arch Linux, Hyprland with the Lua config, greetd).
  Virtual☆Paradise 1.11.x is the last release for Omarchy 4.5.
- **Sudo** for the first-party island bar (it lives in Omarchy's bundled
  plugin directory), the login splash colors and the hardware drivers.
  `--user-only` installs everything else.

Optional:
- **NVIDIA GPU** (for nvidia-smi in the Vitals widget)
- An AUR helper (`yay` or `paru`) for `gnome-network-displays`, `voxtype-bin`
  and the laptop fan drivers

### Quick Install

```bash
git clone https://github.com/vuhuudo/virtual-paradise.git
cd virtual-paradise
./install.sh
```

The installer will:
1. Detect your hardware and install the packages and fan control it needs
2. Set Ghostty and Nautilus as the default terminal and file manager
3. Install the theme's plugins and the external ones (Wavebar, Vitals, Audio Control, ...), patched to the palette
4. Install the floating island bar as a first-party plugin, the bar layout and the Virtual☆Paradise menu
5. Apply the Hyprland look'n'feel, input, keybindings, autostart and window rules
6. Install the helper scripts, the self-contained uninstaller and the plugin updater
7. Theme Cava, btop, fastfetch, Micro, Yazi, Bat, tmux, GTK and Qt
8. Install the Omarchy theme, the wallpapers, the theme hooks and the systemd timers
9. Publish the greetd login/boot splash colors (if sudo is available)
10. Configure zsh
11. Install Claude Code and a small agent skill set (see [Claude Code & Agent Skills](#claude-code--agent-skills)), then activate the theme and restart the shell

### Install Modes

| Command | Description |
|---------|-------------|
| `./install.sh` | Full install, including the login splash colors (requires sudo) |
| `./install.sh --user-only` | Install nothing outside your home directory, no sudo needed |
| `./install.sh --no-boot` | Skip the login splash setup even with sudo |
| `./install.sh --boot-only` | Only refresh the greetd login/boot splash colors (requires sudo; `--sddm-only` is the old name) |
| `./install.sh --no-autologin` | Show the greetd login screen instead of logging in automatically |
| `./install.sh --force-shell-layout` | Replace a customised `shell.json` with the theme layout |
| `./install.sh --no-agent` | Skip Claude Code and the agent skills |
| `./install.sh --agent-only` | Only install or refresh Claude Code and the agent skills |
| `./install.sh --hook` | Re-apply overrides and the bar layout (for scripts) |
| `./install.sh diagnose` | Print a read-only support report |

The installer is **idempotent**: run it as many times as you want. It will only update what changed.

### What Gets Installed

| Component | Location | Description |
|-----------|----------|-------------|
| Theme | `~/.config/omarchy/themes/virtual-paradise/` | `colors.toml`, shell, terminal, editor and btop styles, GTK/Yazi/Bat/tmux sources |
| Wallpapers | `~/.config/omarchy/backgrounds/virtual-paradise/` | Live videos and stills (kept out of the theme directory, see [Speed](#speed)) |
| Bar | `/usr/share/omarchy/shell/plugins/<user>.island-bar/` | Floating island bar (first-party; repair copy in `~/.local/share/virtual-paradise/island-bar/`) |
| Plugins | `~/.config/omarchy/plugins/` | The theme's widgets and overlays plus the external plugins |
| Menu | `~/.config/omarchy/extensions/omarchy-menu.jsonc` | The Virtual☆Paradise submenu, between marker comments |
| Hyprland | `~/.config/hypr/` | Animations, window rules, keybindings, autostart lines |
| Terminal | `~/.config/ghostty/`, `~/.config/alacritty/`, etc. | Terminal themes plus the hex spotlight |
| Tool themes | `~/.config/yazi/`, `~/.config/bat/themes/`, `~/.config/tmux/` | Yazi, Bat and tmux palettes (restored on uninstall) |
| Login/boot splash | `/var/lib/omarchy/login/colors` | `splash_*` roles from `colors.toml`, published by `omarchy-theme-set-splash` (if sudo) |
| Hooks | `~/.config/omarchy/hooks/{theme-set,post-update}.d/` | Plugin lifecycle on theme switches, bar repair after `omarchy update` |
| Systemd | `~/.config/systemd/user/` | Plugin update check, audio watchdog, opt-in wallpaper/variant timers |
| Claude Code | `claude-code` package, `~/.claude/` | Plugins, the Qt QML skills and agent, the `qt-docs` MCP server, Agent Reach |

---

## ⚙️ Configuration

### Keybindings

| Shortcut | Action |
|----------|--------|
| `SUPER + ALT + Q` | Launch rice layout (fastfetch, btop, momoisay, Cava, Matrix) |
| `SUPER + ALT + C` | Toggle cooler boost (laptop fan) |
| `SUPER + SHIFT + K` | Cast screen (wireless display) |
| `SUPER + Q` / `SUPER + W` | Close the window with the red glitch death |
| `SUPER + SHIFT + R` | Reload Hyprland config |
| `SUPER + R` | Resize mode (H/J/K/L or arrows, ESC/RETURN to exit) |
| `SUPER + BACKSLASH` | Omarchy screensaver |
| `SUPER + SPACE` | Omarchy menu, with the Virtual☆Paradise submenu |

Omarchy's own bindings are used as-is, with one deliberate exception:
`SUPER + Q` / `SUPER + W` keep Omarchy's close mapping but run the theme's red
glitch death (`o.rebind`, Omarchy 4.6's way to replace a default).
`SUPER + CTRL + T` opens the theme menu, `SUPER + SHIFT + F` is the file
manager, `SUPER + SHIFT + B` the browser, `SUPER + CTRL + L` locks the system,
`SUPER + CTRL + E` opens the emoji picker, and `SUPER + CTRL + SPACE` / `W`
opens the background switcher. `SUPER + RETURN` opens the terminal, `SUPER + K`
lists keybindings, `SUPER + F` is fullscreen, and so on.

The theme only adds bindings on free chords, because Hyprland runs *every* bind
for a chord — a duplicate performs both actions. `tools/check-bindings.py`
checks that against the installed Omarchy defaults (or a 4.6 fixture in CI).
See [KEYBINDINGS.md](KEYBINDINGS.md) for the full list.

### The Login Screen and the Boot Splash

Omarchy 4.6 hands the login screen to **greetd** and draws its own splash: the
Omarchy wordmark, the password panel, the boot splash and the shutdown cover.
A theme cannot replace that artwork, so Virtual☆Paradise supplies the palette.
`theme/colors.toml` sets `splash_background`, `splash_foreground`,
`splash_accent` and `splash_error`; `omarchy theme set` publishes them to
`/var/lib/omarchy/login/colors` (and the boot credential) through
`omarchy-theme-set-splash`. The panel is deep void black with a Miku cyan
wordmark, caret and progress line, and the shutdown icon uses the same accent.
No initramfs rebuild is needed to recolor it, and every palette variant
recolors it too. The installer verifies the published colors after it
activates the theme.

Virtual☆Paradise 1.x installed its own SDDM greeter and Plymouth splash on
Omarchy 4.5. Those are gone in 2.0; the installer and the uninstaller remove
what 1.x left behind (`lib/legacy-boot.sh`), guarded by the markers it wrote.

Inside the session, the theme keeps its own glitch curtain: a short **session
splash** covers the gap between the greeter and the first frame of the
desktop, and the same curtain is available on the way out:

```bash
transition.sh logout      # curtain, then the greetd login screen
transition.sh reboot      # curtain, then reboot
transition.sh shutdown    # curtain, then power off
```

The three actions are also in the Omarchy menu under Virtual☆Paradise.

**Autologin.** Omarchy 4.6 keeps the login choice in `/etc/greetd/config.toml`;
manage it with `omarchy system login <user> [--autologin|--no-autologin]`. The
installer's `--no-autologin` calls `omarchy system login --no-autologin`.

### Text Size & Display Layout

The theme deliberately leaves both to you and to the tools that do them well:

- **Font size** is never set by the theme. Ghostty applies a `config-file`
  include *after* the file that pulls it in, so a size in the theme's config
  would override your own — that is how a fresh install turned 9pt text into
  12pt text. Change the size in your terminal's own config
  (`~/.config/ghostty/config`, `~/.config/foot/foot.ini`, …) or with
  `omarchy display text size <9-20>`.
- **Monitor layout** belongs to Omarchy 4.6's Display panel (**Tools >
  Displays** on the island bar): scale, resolution, refresh rate, rotation and
  arrangement per monitor, saved in `~/.local/state/omarchy/monitors/settings`.
  `omarchy hyprland monitor ...` does the same from a terminal. The theme only
  ships the Wayland toolkit environment variables, so the scale follows the
  panel instead of being pinned to 1.

### Claude Code & Agent Skills

The installer also sets up the coding agent the rice is developed with, so a
reinstalled or new machine gets the same setup. Claude Code comes from
Omarchy's curated package (`omarchy install ai cli claude`, no password at the
machine); everything else goes into the signed-in account's Claude config
(Omarchy's account dispatcher decides which).

Every skill's description is loaded into every session, so the set is kept
small - about 1.5k tokens in total:

| Skill | What it does | Per session |
|-------|--------------|-------------|
| [Ponytail](https://github.com/DietrichGebert/ponytail) | Smallest change that solves the task; `/ponytail-review`, `/ponytail-audit` | ~640 |
| [insecure-defaults](https://github.com/trailofbits/skills) | `/insecure-defaults:audit` for fail-open configs, default credentials, weak crypto | ~120 |
| [sharp-edges](https://github.com/trailofbits/skills) | Footgun and misuse-resistance review of APIs and configs | ~230 |
| [qt-qml, qt-qml-review, qt-qml-profiler](https://doc.qt.io/agentictools/skills/index.html) | QML best practices, review (with its read-only agent) and profiling | ~340 |
| `qt-docs` MCP | Qt 6 API lookups; its tools load only when used | - |
| [Agent Reach](https://github.com/Panniantong/Agent-Reach) | Read GitHub, YouTube, Bilibili, V2EX and the web from the agent (no logins) | ~200 |

Qt's own plugin carries 14 skills (Figma, C++, Widgets, CMake...) for about
2.8k tokens a session, and Claude Code cannot switch off single plugin skills,
so the three QML skills are taken on their own from a pinned commit. A
directory you made under the same name in `~/.claude/skills` is never
replaced. Superpowers, static-analysis and second-opinion are removed on
install: the first injects ~800 tokens into every session through a hook, the
others need tools this setup does not ship (semgrep/CodeQL, Codex).

The list lives in `lib/step-agent.sh` (`VP_CLAUDE_PLUGINS`, `VP_QT_SKILLS`).
Change it there and run `./install.sh --agent-only`. The uninstaller leaves
Claude Code and its skills alone; they are yours to keep (`claude plugin
uninstall <id>`, `agent-reach uninstall`).

### Speed

The theme is tuned so that logging in and switching themes stay snappy:

| What | Where it lives | Why it is fast |
|------|-----------------|----------------|
| Wallpaper (~63 MB of video) | `~/.config/omarchy/backgrounds/virtual-paradise/` | Omarchy stages the whole theme on every switch, so the videos stay out of the theme directory |
| Wallpaper previews | still images only | ImageMagick picks the bar's text colour from the wallpaper — an animated GIF meant 250 frames per switch |
| Terminal banner | `~/.cache/virtual-paradise/banner.txt` | Rendered once per theme, printed from the shell instead of starting Python |
| Plugin state | read once per theme change | Only the plugins whose state actually differs are touched |
| `shell.json`, menu file | rewritten only on change | Every write makes the shell reload its configuration |

### Changing Colors

Edit `theme/colors.toml` to adjust the palette and re-run the installer, or use
the [Settings Panel](#settings-panel) for live edits. Check a palette the way
Omarchy does before shipping it:

```bash
omarchy agent look theme ~/.config/omarchy/themes/virtual-paradise
```

It renders a sample desktop and lists contrast problems. (Its "no
backgrounds" note is expected: the wallpaper lives outside the theme
directory.)

Key colors:
- `accent` — Miku cyan (`#00ffee`)
- `background` — Deep purple (`#0c0914`)
- `foreground` — Soft white (`#eafbfa`)
- `selection` — Deep cyan tint (`#085355`), 30% accent over the background, so text on it stays readable
- `dark_foreground` — Dim lavender (`#7a62a8`) for comments and metadata
- `red` — Neon magenta (`#ff00ff`)
- `green` — Hacker green (`#00ff44`)
- `yellow` — Cyber yellow (`#fff033`)

### Adding Wallpapers

The theme ships one wallpaper. Your own MP4s or stills go in
`~/.config/omarchy/backgrounds/virtual-paradise/`; Omarchy's background picker
finds them, and a reinstall keeps them.

To convert a GIF to MP4 (much smaller, and Omarchy's engine plays it natively):
```bash
ffmpeg -i input.gif -vf "scale=trunc(iw/2)*2:trunc(ih/2)*2" -c:v libx264 -preset slow -crf 23 output.mp4
```

### Updating Plugins

The theme includes a systemd timer that checks for plugin updates daily. To update manually:

```bash
paradise-plugin-update --apply  # Revert, update, reapply, pin
```

The `paradise-plugin-update` wrapper:
1. Reverts all theme overrides
2. Runs `omarchy plugin update`
3. Reapplies overrides from the theme
4. Records the new state

This ensures your theme survives upstream changes.

`paradise-plugin-update --verify` compares every plugin checkout with the
recorded revision and exits non-zero on drift, so a timer or CI job can catch a
plugin that moved without a recorded review.

### Diagnostics

When something is wrong, the built-in report collects the system, repository,
XDG paths, theme and plugin state, boot time and recent shell errors. It is
read-only, needs no sudo, and never changes your configuration:

```bash
./install.sh diagnose             # print the report
./install.sh diagnose --output ~/vp-report.txt
./install.sh diagnose --upload    # review, then upload to 0x0.st
```

### Bar Effects

The gap stream/rim scanner is **on by default**, the hover chrome is **off by
default**, and reduced motion is **opt-in**. Add the keys under `bar` in
`~/.config/omarchy/shell.json`; the installer and theme hooks preserve a file
you have edited.

```json
{
  "bar": {
    "gapEffects": true,
    "hoverGlow": true,
    "reducedMotion": true
  }
}
```

`gapEffects` controls the comet stream that crosses the gaps, freezes the hex
underlay's drift and stops the scanner spark that laps the bar's outer rim.
`hoverGlow` controls the lit hover pill: the rotating ramp rim, the hex
shimmer, the ramp-sampled bloom and the scale pop. It is opt-in; set it to
`true` to bring the halo back. Setting `gapEffects` to `false` also turns off
the hover chrome, so the bar can be made completely still with one key.

`reducedMotion` keeps the same colours and chrome but stops cosmetic travel:
the rim spin, the hex drift, the gap comets and the rim spark stand still, and
the hover pulse and pop are skipped. All of that ambient motion runs on one
30 Hz clock in the bar (it ran at the display rate before), and a hidden bar
does not tick at all. `VP_REDUCED_MOTION=1` in the shell's environment does
the same when a key cannot be added.

The shipped layout keeps the islands balanced: indicators only take space
while one is active, the active-window label is capped at 180px, and the right
island carries the five essentials (tray, network, audio, power, updates) plus
the Tools button. Clicking the clock opens the calendar; the world clock sits
in the same dropdown - one zone per city, probed with its own TZ so DST follows
the system - and the cities come from `worldZones` on the clock entry
(defaults: Tokyo, London, New York).

The Tools dropdown is the home of the specialized plugins: X-Ray,
OmaProton VPN, webcam controls, Omarchy's Display panel, projector cast and
Bluetooth audio. Voice dictation stays on the centre bar's Dictation indicator (and
`ALT + SPACE`). The plugin widgets stay enabled and mounted with
`"hidden": true`, so
their services keep running and their panels open from the bar when selected;
the hidden entries take no space in the row. Move one back into the visible
row by removing `"hidden": true` from its entry in `shell.json` (or via
`omarchy bar put`).

### Settings Panel

Open **Tools** on the bar and press the gear to switch the dropdown to settings.
The panel writes every change through `vp-setting.sh` (flock + same-directory
atomic replace) to `~/.config/omarchy/shell.json`, and the shell reloads it
live:

- **Custom theme**: eight roles — Accent, Secondary, Tertiary, Warm, Pink,
  Urgent, Background and Text. Pick a role box, then click a swatch on the
  color board (or type a hex if you know one). Every click applies live: the
  panel writes `palette.json` through `vp-palette.sh` and the bar recolors as
  soon as the file watcher fires, with no Apply button and no shell restart.
  **Undo / Redo / Reset** cover the current session (`Ctrl+Z` and
  `Ctrl+Shift+Z` work too), the board shows a WCAG contrast warning for
  Text/Background, and Tab + arrows + Enter drive the board without a mouse.
  Theme text files are updated during editing, but the shell-wide refresh is
  deferred until the panel closes so Undo/Redo stays available.
  A **seed** field and Analogous/Complement/Triad buttons generate the
  companion roles, **From wallpaper** derives them from the current background
  (video frame or image), **From image** accepts any image/video path, **BG /
  Text** derives readable neutrals, the preview
  card shows the palette on a bar/terminal sample, a Normal/Deutan/Protan
  switch previews the eight roles for color-vision deficiencies, and **Fix
  contrast** repairs a low Text/Background pair. When **Live
  terminal palette** is on, running terminals are refreshed with OSC 4/10/11/12
  as you pick colors, and Cava reloads its gradient from the active palette.
- **Saved themes**: name the current palette and press **Save**, then click a
  saved name to load it or **×** to delete it. **Import** accepts a portable
  theme JSON path; **Export** writes the live palette directly to a path and
  **Copy JSON** puts it on the clipboard. Themes
  live under `~/.local/state/virtual-paradise/themes/`; the CLI equivalent is
  `vp-theme.sh save|list|load|export|import|delete`.
- **Palettes**: Default (the old Cyberpunk and Neon palettes blended 50/50),
  Catppuccin, Tokyo Night, Gruvbox, Nord, Everforest, Kanagawa, Rosé Pine,
  Hackerman, Dracula, Mono. Each palette recolors
  the chrome, terminals, GTK, bar widgets and the greetd login splash; the
  wallpaper stays cyberpunk until you use Tint wallpaper.
- **Artwork**: build a duotone still from the current wallpaper (a video
  frame or an image, falling back to `Glitch.jpg`) using the live
  Background/Accent (**Tint wallpaper**), or restore the wallpaper that was
  active before. The greetd login and boot splash follow the palette on their
  own and have no artwork to tint. Requires ImageMagick, which the installer
  adds.
- **Actions**: UI sound toggle, live terminal/Cava
  palette toggle, diagnose, verify pins, repair bar, logs.
- **Weather**: automatic location consent, with the same privacy default as the
  weather panel.
- **System**: run `diagnose`, verify pinned plugins, repair the island bar from
  the post-update hook, and follow the user journal.

The panel is also reachable from scripts:

```bash
omarchy-shell doe.tools settings
omarchy-shell doe.tools close

# Scriptable toggles (open settings first for the verify action)
omarchy-shell doe.tools setBar gapEffects false
omarchy-shell doe.tools verify

# The same write path, without the panel
vp-setting.sh get bar.gapEffects
vp-setting.sh set weather.autoLocation true

# Live custom palette: accent secondary tertiary warm pink hot background text
vp-palette.sh 00ffee ff00ff 00ff44 fff033 ff5cea ff002a 0c0914 eafbfa

# Custom theme history and portable themes
omarchy-shell doe.tools setRole accent "#b114ff"
omarchy-shell doe.tools fromWallpaper
omarchy-shell doe.tools fromImage /path/to/art.jpg
omarchy-shell doe.tools undoTheme
omarchy-shell doe.tools redoTheme
omarchy-shell doe.tools resetTheme
vp-theme.sh save "Night Shift"
vp-theme.sh list
vp-theme.sh load night-shift
vp-theme.sh export night-shift ~/night-shift.json
vp-theme.sh export-current ~/current-palette.json
vp-theme.sh import ~/night-shift.json "Night Shift Copy"
```

### Live theme updates

| Consumer | When it updates |
| --- | --- |
| Bar widgets, chrome, shell popups | Immediately, through the `palette.json` watcher |
| Running terminals | Immediately, via OSC 4/10/11/12 |
| Cava | After the debounced theme pass reloads its gradient |
| GTK apps | Theme files update live; most apps pick them up on next launch |
| VS Code / Chromium | Theme files update live; reload the window or app |
| btop / fastfetch | Re-read their theme file on next launch |

The greetd login/boot splash follows `colors.toml` whenever Omarchy applies
the theme; `./install.sh --boot-only` republishes it on demand.

### Weather Location

The weather panel never guesses your location on its own. With no city set, it
shows a one-time choice instead of a forecast:

- **Use my location** lets wttr.in approximate the location from the request
  IP and remembers the choice as `"autoLocation": true` on the weather entry.
- **Set city** opens the search field and stores the name plus coordinates;
  that request carries coordinates, not a guess, so it works without the
  consent.

Both paths stay in the same panel and the bar shows `—` until one is chosen.
A city you set always wins over auto-detection.

### Accessibility

The six theme bar widgets expose a screen-reader name, role and description
(clock, weather, CPU temperature, microphone, menu, tools), and the panels
name their fields and buttons. `reducedMotion` above removes cosmetic travel
without removing the effects.

### Memory

Every effect is still here; the memory cost was moved off the always-resident
path instead:

- The window-close burst lives in a `doe.window-death` overlay inside the main
  shell. It used to be a second `quickshell` process kept warm (~180 MB PSS).
- The lock screen preview and its Sleeping Miku GIF are created only while the
  lock or preview is visible.
- The terminal ships no background image: the hex grid exists only inside the
  cursor spotlight, whose lattice is painted once into an offscreen canvas and
  blitted per frame (~0.3ms), so a terminal decodes nothing and the spotlight
  costs a texture blit per cursor frame.
- The pointer feed is shared: `vp_cursor_track.py` and `vp_window_track.py`
  are one server each per session (an exclusive lock in `$XDG_RUNTIME_DIR`
  decides which copy serves; the others exit at once). The cursor feed also
  idles down to a slow poll after ~2s of stillness and snaps back the
  instant the pointer moves.
- The edge flash only maps its fullscreen layer
  surface while it is actually visible; between flashes it holds no buffer
  at all.
- The CPU-temperature widget resolves its thermal zone once and reads one
  file per tick, and asks the fan detector every 30s instead of every 1.5s,
  so the bar no longer spawns a sensor sweep and a vendor probe four times a
  second.
- The transition curtains poll at 120ms instead of 30ms. The curtain holds
  for its minimum-visible floor regardless, so this is invisible; it removes
  hundreds of short-lived process spawns at login.
- The clock's calendar popup is built the first time it is asked for; a
  session that never opens it never pays for the month grid.
- The wallpaper rides Omarchy's own background engine (it renders video
  itself since 4.5) instead of a second `mpvpaper` decoder - the two engines
  together held ~360 MB of RSS for the same frames.
- The third-party notification bell is retired. Omarchy's own service
  (grouped stacks, inline actions, DND, history, keybinds) owns notifications
  now; the old watcher leaked one `inotifywait` process per shell reload - 121
  orphans holding ~285 MB of RSS before the cleanup.
- The theme's overlay plugins are disabled when the theme is left and removed
  on uninstall, so they do not linger in another theme.

On the development machine the theme's resident PSS dropped from ~836 MB to
~490 MB at login, settling around ~450 MB once the caches warm, with the same
bar, effects, terminals and lock screen. The two shared Python servers (the
cursor feed and the window feed) add ~9 MB together. Check the live number
with:

```bash
ps -o pid,rss,args -C quickshell
```

### Disabling Components

**Disable plugin update timer:**
```bash
systemctl --user stop paradise-plugin-check.timer
systemctl --user disable paradise-plugin-check.timer
```

**Enable or disable the day-night variant:**
```bash
systemctl --user enable --now paradise-variant-by-time.timer
systemctl --user disable --now paradise-variant-by-time.timer
```

**Disable audio watchdog:**
```bash
systemctl --user stop paradise-audio-watchdog.timer
systemctl --user disable paradise-audio-watchdog.timer
```

---

## 🗑️ Uninstall

```bash
./uninstall.sh
```

The uninstaller will:
1. Switch to a stock Omarchy theme (which also recolors the greetd splash)
2. Remove all Virtual☆Paradise files, plugins, hooks and its menu rows (wallpapers you added to `~/.config/omarchy/backgrounds/virtual-paradise/` stay)
3. Restore backups of your original configs
4. Remove the SDDM/Plymouth themes an older 1.x release left behind (if sudo is available)
5. Disable the systemd timers
6. Leave a snapshot in `~/.local/state/virtual-paradise/uninstall-backup-<timestamp>/`

The installer also places a self-contained copy at
`~/.local/bin/uninstall-virtual-paradise`. It runs the libs and payload
mirrored under `$XDG_DATA_HOME/virtual-paradise`, so it can restore the shell
config and clean up the legacy login themes even after the repository is gone.
A custom `shell.json` is preserved instead of being replaced by a guessed
default.

### Uninstall Flags

| Flag | Description |
|------|-------------|
| `--keep-backups` | Keep `shell-default.json` and the snapshot dir |
| `--purge-defaults` | Also delete `shell-default.json` (irreversible) |

---

## 🔧 Development

### Running Tests

The test suite has thirty-two test cases and 589 assertions; optional
tools (`shellcheck`, `qmllint`, `luac`, `hyprctl`) enable extra checks when
present, so the exact count varies between machines (589 with all of
them on an Omarchy 4.6 machine). It runs in a sandbox HOME with shims for
every command that could reach the live session, and never touches your real
system.

```bash
./tests/run.sh          # Run all tests
./tests/run.sh tc1 tc12 # Run specific test cases
./tools/ui-smoke.sh --screenshots /tmp/vp-ui  # live settings UI smoke
./tools/ui-smoke.sh --baseline-auto /tmp/vp-ui-baseline --crop '1490,50 420x880'
```

Test cases:
- **TC-1**: Static analysis (shellcheck, bash -n, Lua/Python/JSON/TOML validation, qmllint)
- **TC-2**: Override layer (entry point resolution, state tracking, idempotent patches)
- **TC-3**: Installer idempotency (no drift on repeated runs, an edited `~/.zshrc` survives)
- **TC-4**: Uninstaller (restores backups, removes its files, keeps your own wallpapers)
- **TC-5**: XDG compliance (respects `XDG_CONFIG_HOME`)
- **TC-6**: shell-default.json (never fakes pristine snapshot)
- **TC-7**: User config restoration (zshrc, ghostty, fcitx5, micro)
- **TC-8**: Theme-set hook (both directions, plugin state)
- **TC-9**: One wallpaper (original encode, no switcher left behind)
- **TC-10**: Omarchy menu rows (marker block, 4.6 JSONC parsing, user rows kept, uninstall)
- **TC-11**: Legacy login/boot cleanup (1.x SDDM/Plymouth leftovers removed, foreign files kept)
- **TC-12**: Theme variants (every palette-carrying file stays in sync, no chained colour replacement, readable selection, reset)
- **TC-13**: Responsive typography and display layout (no pinned font size, no monitor rules)
- **TC-14**: Omarchy environment (the installer works with a reset environment)
- **TC-15**: Hyprland config permissions (the compositor can read every file)
- **TC-16**: Boot and login performance (no wallpapers in the theme, cached banner)
- **TC-17**: Shell layout ownership (custom `shell.json` survives a round-trip)
- **TC-18**: Post-update repair hook (bar repair, host fallback, no layout rewrite)
- **TC-19**: Stability guards (no tray patch, unit conditions, plugin fallback, audio watchdog spares a live daemon)
- **TC-20**: Hover glow (effect ships, follows the toggle, hides while dragging)
- **TC-21**: Island chrome and gap effects (hex underlay, glass fill, comet stream)
- **TC-22**: Rotating gradient chrome (bar rim, bloom and menu border share one spin)
- **TC-23**: Hover chrome (rotating rim, ramp bloom, hex shimmer, lazy loader)
- **TC-24**: Bar border chrome (scanner spark, inner hairline, ramp aura, no spacer)
- **TC-25**: Terminal hex spotlight (plain glass, cached lattice blit, grid anchoring)
- **TC-26**: Cooler Boost state (hardware read, file fallback, stale-state toggle)
- **TC-27**: Shared cursor server (one process for both overlays, lock-guarded start)
- **TC-28**: Fork drift, upstream parity (indicators, WallClock, titlebar colour, retired bell) and the documented tree
- **TC-29**: Motion, privacy and accessibility (shared frame clock, reduced motion, weather consent, screen-reader labels)
- **TC-30**: Settings panel and UI sound (bar options, weather consent, diagnose/verify/repair/logs, `vp-sound.sh toggle`)
- **TC-31**: Omarchy 4.6 greetd splash (theme `splash_*` roles, color publish/verify, `--boot-only`/`--no-autologin`)
- **TC-32**: Claude Code and the agent skills (retired plugins removed, only missing ones installed, QML skills from a pinned commit, user skills kept, `--agent-only`)

### Project Structure

```
virtual-paradise/
├── assets/               # Glitch still, session splash and scanlines
├── backgrounds/          # The live wallpaper (Miku_hatsune.mp4)
├── bars/
│   └── island-bar/       # Floating island bar (first-party plugin)
├── bin/                  # Helper scripts (rice layout, transitions, palette tools)
├── cava/                 # Cava visualizer config
├── config/
│   ├── bat/              # Bat syntax theme (VirtualParadise.tmTheme)
│   ├── editor/           # Neovim, Helix and gum styles
│   ├── qt6ct/            # Optional qt6ct colour scheme
│   ├── terminal/         # Ghostty, Alacritty, Foot, Kitty configs
│   ├── tmux/             # tmux status bar palette
│   └── yazi/             # Yazi file manager palette
├── fastfetch/            # Fastfetch config and anime logo
├── hypr/                 # Hyprland config (animations, keybindings, rules)
├── lib/
│   ├── file-ops.sh            # Mode/owner-preserving file replacement
│   ├── install-helpers.sh     # Logging, privilege, sync and backup helpers
│   ├── legacy-boot.sh         # Cleanup of the 1.x SDDM/Plymouth themes
│   ├── lock.sh                # Session-wide lock shared by the writers
│   ├── omarchy-env.sh         # OMARCHY_PATH, session variables, 4.6 detection
│   ├── omarchy-menu.sh        # Virtual☆Paradise rows in omarchy-menu.jsonc
│   ├── plugin-overrides.sh    # Override layer implementation
│   ├── post-update-hook.sh    # Bar repair and override re-apply after updates
│   ├── shell-layout.sh        # Three-way shell.json ownership, Tools widgets
│   ├── step-agent.sh          # Claude Code, plugins, Qt QML skills, Agent Reach
│   ├── step-boot.sh           # Greetd splash colors and --no-autologin
│   ├── step-plugins.sh        # Plugin sync, external plugins, plugin set
│   ├── step-shell.sh          # Window rules, fcitx5 and shell rc step
│   ├── system.sh              # Hardware detection and packages
│   └── theme-set-hook.sh      # Theme-set hook
├── micro/                # Micro editor theme
├── overrides/            # Plugin overrides (QML patches)
├── plugins/              # Theme plugins (widgets, panels, overlays, services)
├── shell/                # shell.json template, Omarchy menu rows, zshrc
├── sounds/               # Login/lock/unlock/notify/error blips
├── systemd/              # Systemd unit files
├── tests/                # Test suite
├── theme/                # colors.toml, shell.toml, btop, VS Code
├── tools/
│   ├── check-bindings.py        # Duplicate/shadowed binding check
│   ├── check-upstream-drift.py  # Fork-vs-upstream hash check
│   ├── shrink-history.sh        # Git history cleanup
│   └── ui-smoke.sh / ui-diff.sh # Live settings UI smoke and pixel diff
├── install.sh            # Installer
├── uninstall.sh          # Uninstaller
├── VERSION               # Semantic version (2.0.0)
├── ROADMAP.md            # Phase status and next-phase plan
└── README.md             # This file
```

### Roadmap

[ROADMAP.md](ROADMAP.md) records what Phase 1 shipped, the audit fixes made
after it, the known limits, and the Phase 2 plan (editor UX, portable themes,
deeper live theming, artwork palettes and release criteria).

### Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines. Quick summary:

- Follow conventional commits (`feat:`, `fix:`, `refactor:`, etc.)
- Run `./tests/run.sh` before committing
- Run `shellcheck` on all shell scripts
- Test on a clean Omarchy install before PR

### Reducing Repository Size

The working tree is ~65 MB, almost all of it the live wallpaper, and the git
history is larger because it still carries assets removed since (the other
wallpapers, the GIFs, the Plymouth frames). To shrink a clone:

```bash
# Rewrite git history to remove old blobs (requires force-push)
./tools/shrink-history.sh --dry-run
./tools/shrink-history.sh --apply
```

**Warning**: `shrink-history.sh` rewrites history. Coordinate with collaborators before force-pushing.

---

## 📄 License

MIT License. See [LICENSE](LICENSE) for details.

---

## 🙏 Credits

- **Omarchy** — The Hyprland rice framework
- **Hyprland** — Wayland compositor
- **Quickshell** — Status bar and widgets
- **Cava** — Audio visualizer
- **btop** — Resource monitor
- **Fastfetch** — System info

Special thanks to the Omarchy community and r/unixporn for inspiration.

---

<div align="center">

**Made with 💜 for the Omarchy community**

[Report Bug](https://github.com/vuhuudo/virtual-paradise/issues) • [Request Feature](https://github.com/vuhuudo/virtual-paradise/issues) • [Discussions](https://github.com/vuhuudo/virtual-paradise/discussions)

</div>
