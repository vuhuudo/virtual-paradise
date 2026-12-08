<div align="center">

```
██╗   ██╗██╗██████╗ ████████╗██╗   ██╗ █████╗ ██╗         ██████╗  █████╗ ██████╗  █████╗ ██████╗ ██╗███████╗███████╗
██║   ██║██║██╔══██╗╚══██╔══╝██║   ██║██╔══██║██║         ██╔══██╗██╔══██╗██╔══██╗██╔══██╗██╔══██╗██║██╔════╝██╔════╝
██║   ██║██║██████╔╝   ██║   ██║   ██║███████║██║         ██████╔╝███████║██████╔╝███████║██║  ██║██║█████╗  █████╗  
╚██╗ ██╔╝██║██╔══██╗   ██║   ██║   ██║██╔══██║██║         ██╔═══╝ ██╔══██║██╔══██║██╔══██║██║  ██║██║╚════██║██╔══╝  
 ╚████╔╝ ██║██║  ██║   ██║   ╚██████╔╝██║  ██║███████╗    ██║     ██║  ██║██║  ██║██║  ██║██████╔╝██║███████║███████╗
  ╚═══╝  ╚═╝╚═╝  ╚═╝   ╚═╝    ╚═════╝ ╚═╝  ╚═╝╚══════╝    ╚═╝     ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═════╝ ╚═╝╚══════╝╚══════╝
```

### 🌸 A neon Miku rice for Omarchy

[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=flat-square&logo=arch-linux&logoColor=white)](https://archlinux.org)
[![Omarchy 4.6+](https://img.shields.io/badge/Omarchy-4.6%2B-8A2BE2?style=flat-square)](https://omarchy.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-Wayland-00ffee?style=flat-square)](https://hyprland.org)
[![Tests](https://img.shields.io/badge/tests-471%20passed-00ff44?style=flat-square)](tests/)
[![License](https://img.shields.io/badge/license-MIT-fff033?style=flat-square)](LICENSE)
[![Version](https://img.shields.io/badge/version-3.0.0-ff00ff?style=flat-square)](VERSION)

*Omarchy's own desktop in Miku neon: a bar of three floating islands, a live
Miku wallpaper, a greetd login splash in the theme palette, and the same glass
and gradient rim on every surface.*

**English** • [Tiếng Việt](README.vi.md)

**[Features](#-features)** • **[Install](#-install)** • **[Configuration](#-configuration)** • **[Uninstall](#-uninstall)** • **[Development](#-development)**

</div>

---

## ✨ Features

### 🏝️ The Paradise bar

Omarchy 4.6's own bar, drawn as three floating islands. Each island is the
theme's popup surface from `theme/shell.toml` - dark glass with the theme
gradient as its rim - so the bar, its popups, the menus,
notifications and the lock screen are one look.

The rims turn with the window border - one linear turn every three seconds -
and so does every shell surface while it is open: the Omarchy menu
(`SUPER + SPACE`), the app grid (`SUPER + ALT + SPACE`), the emoji and
clipboard pickers, polkit, the bar's popups and the lock screen. Those
surfaces draw their border from Omarchy's shared `Color.shellValues`, so
`RimSpin.qml` turns the gradient angle there instead of copying the surfaces;
it only does so while one is open, because that rewrite re-evaluates every
colour binding in the shell. The islands' own turn costs about 3% of one core;
their glass and halo stay static, so the halo renders once.

- **Left**: Omarchy menu, workspaces, the active window
- **Centre**: Cava, media, weather, clock, CPU temperature (click for Cooler
  Boost; the fan icon turns while it is on), indicators, Omarchy update
- **Right**: tray, keyboard layout, microphone, Bluetooth, audio, network,
  power, and **Paradise Tools**

Every widget except Cava, the CPU temperature and Tools is Omarchy's own, so it
follows Omarchy's updates. Cava draws twelve bars in the theme gradient from
`~/.config/cava/config_bar` and sleeps after two silent seconds. The bar is a user plugin
(`~/.config/omarchy/plugins/<user>.paradise-bar`): no sudo, and nothing in
Omarchy's package directories. It is `plugins/bar/Bar.qml` from Omarchy with
three `Island { ... }` lines marked `VP:`; `tools/check-upstream-drift.py`
reports when Omarchy changes the original.

### 🎬 Live wallpaper

`Miku_hatsune.mp4` at its original 2560×1438, 60 fps encode, played by
Omarchy's own background engine.

### 🎨 Every surface in one palette

**The gradient** runs **cyan → green → pink → magenta**. Each pair is bridged
by its OKLCH midpoint - aqua `#14febc`, apricot `#ffa85e`, orchid `#ff43f3` -
because OKLCH keeps lightness and chroma even, while a plain RGB blend of green
and pink (170° apart in hue) passes through grey. Hyprland and Omarchy's shell
take ten evenly spaced stops, so the four main colours get ~17-22% each and
every bridge ~11%. It is declared once (`gradient` in `theme/colors.toml`) and
drawn by window borders and glow, the bar islands, popups, menus, the lock
screen, Cava, the fastfetch logo, the Matrix rain and the banner; every palette in Paradise Tools
gets bridges computed from its own colours (`bin/vp_gradient.py`).

- **Hyprland**: spring animations, frosted blur on windows and shell layers, the
  gradient rotating around every window border and its glow
- **Omarchy shell**: bar, popups, menus, launcher, notifications, polkit and the
  lock screen through `theme/shell.toml`
- **Terminals**: Ghostty, Alacritty, Foot and Kitty, with a hex grid the
  pointer lights up while a terminal has focus; Yazi, Bat and tmux to match
- **GTK** (Nautilus, Libadwaita) with the Tela circle icons; **Micro, VS Code,
  Neovim, Helix, btop, Cava, fastfetch**; everything else gets Omarchy's
  generated colours from the same `colors.toml`
- **Login and boot**: Omarchy's greetd login screen, boot splash and shutdown
  cover in the theme colours

### ✨ Effects

- **Window death**: `SUPER + Q` / `SUPER + W` close the window in a glitch burst
- **Error shake**: a failed terminal command flashes the window border red
- **Edge glow**: the screen edges flash cyan on a workspace change and magenta
  on a notification
- **Hex spotlight**: the terminal's hex grid, lit around the pointer
- **Glitch curtain** on login, log out, reboot and shut down
- **UI sounds**: short blips on login, lock, unlock, error and notification
  (`touch ~/.local/state/virtual-paradise/sound-off` mutes them)
- On demand: `effects.sh rainbow|glow|toggle-blur|shake`,
  `screensaver.sh matrix|starfield|miku`, the rice layout (`SUPER + ALT + Q`)

### 🎛️ Paradise Tools

The palette button at the right end of the bar opens the theme studio:

- **Custom theme**: eight roles (Accent, Secondary, Tertiary, Warm, Pink,
  Urgent, Background, Text), a colour board, typed hex, **Undo / Redo /
  Reset** (`Ctrl+Z`, `Ctrl+Shift+Z`), a contrast warning with **Fix contrast**,
  harmonies from a seed (Analogous, Complement, Triad), **From wallpaper**,
  **From image**, and a Normal/Deutan/Protan preview. Running terminals recolour
  live (OSC 4/10/11/12); the shell picks the palette up when the panel closes.
- **Palettes**: Default, Catppuccin, Tokyo Night, Gruvbox, Nord, Everforest,
  Kanagawa, Rosé Pine, Hackerman, Dracula, Mono
- **Saved themes**: save, load, delete, import, export, copy as JSON
- **Artwork**: tint the wallpaper with the live palette, or restore it
- **System**: UI sound, live terminal palette, diagnose, logs

The same from a terminal:

```bash
theme-switcher.sh list | default | catppuccin | custom 5e8eed | wallpaper | reset
vp-theme.sh save "Night Shift" | list | load night-shift | export night-shift ~/n.json | import ~/n.json
omarchy-shell <user>.tools open | setRole accent "#b114ff" | generateTheme triad | undoTheme | applyTheme
```

`paradise-variant-by-time.timer` (installed, disabled) switches to Default in
the morning and Tokyo Night in the evening:
`systemctl --user enable --now paradise-variant-by-time.timer`.

---

## 📦 Install

### Requirements

- **Omarchy 4.6 or newer** (Arch Linux, Hyprland with the Lua config, greetd).
  1.11.x is the last release for Omarchy 4.5.
- **sudo** for packages, the laptop fan drivers and the login splash colours.
  `--user-only` installs everything else.
- Optional: an AUR helper (`yay` or `paru`) for `voxtype-bin` and the fan
  drivers.

Nothing is cloned from another plugin repository: the bar widgets are
Omarchy's, and the theme's own plugins ship in this repository.

### Quick install

```bash
git clone https://github.com/vuhuudo/virtual-paradise.git
cd virtual-paradise
./install.sh
```

The installer:
1. Installs the packages and the fan control the hardware needs, and sets
   Ghostty and Nautilus as the default terminal and file manager
2. Creates the target directories
3. Installs the theme's plugins: the Paradise bar, Tools, CPU temperature and
   the three overlays (and retires what 2.x installed, see below)
4. Writes the bar layout and the Virtual☆Paradise rows of the Omarchy menu
5. Applies the Hyprland look'n'feel, input, keybindings, autostart lines and
   window rules
6. Installs the helper scripts and a self-contained uninstaller
7. Themes Cava, btop, fastfetch, Micro and Qt
8. Installs the Omarchy theme, the wallpaper, the theme hook and the opt-in timer
9. Publishes the greetd login/boot splash colours (with sudo)
10. Configures zsh
11. Installs Claude Code and a small agent skill set, then activates the theme

It is **idempotent**: run it as often as you like.

### Upgrading from 2.x

Run `./install.sh`. It removes exactly what 2.x installed - its eleven external
plugins, the ten forked widgets, the override layer, the plugin updater, the
audio watchdog and the post-update hook - and re-enables the stock plugins 2.x
switched off (Omarchy's lock screen among them). A plugin you added yourself,
or a stock plugin you disabled, stays as it is. The 2.x bar in
`/usr/share/omarchy/shell/plugins/<user>.island-bar` is removed with sudo; with
`--user-only` it is left unused and the installer prints the command. A 1.x
machine should install 2.x first.

### Install modes

| Command | Description |
|---------|-------------|
| `./install.sh` | Full install (sudo for packages and the login splash) |
| `./install.sh --user-only` | Nothing outside your home directory, no sudo |
| `./install.sh --no-boot` | Skip the login splash colours |
| `./install.sh --boot-only` | Only republish the login splash colours |
| `./install.sh --no-autologin` | Show the greetd login screen instead of autologin |
| `./install.sh --force-shell-layout` | Replace a customised `shell.json` with the theme layout |
| `./install.sh --no-agent` / `--agent-only` | Skip / only install Claude Code and the skills |
| `./install.sh diagnose` | Print a read-only support report |

### What gets installed

| Component | Location |
|-----------|----------|
| Theme | `~/.config/omarchy/themes/virtual-paradise/` |
| Wallpaper | `~/.config/omarchy/backgrounds/virtual-paradise/` (kept out of the theme so switching stays fast) |
| Plugins | `~/.config/omarchy/plugins/<user>.{paradise-bar,cava,tools,cputemp,edge-glow,hex-spotlight,window-death}` |
| Bar layout | `~/.config/omarchy/shell.json` (see [Your shell.json](#your-shelljson)) |
| Menu rows | `~/.config/omarchy/extensions/omarchy-menu.jsonc`, between marker comments |
| Hyprland | `~/.config/hypr/` (look'n'feel, input, bindings; lines added to autostart and hyprland.lua) |
| Tool themes | Yazi, Bat, tmux, GTK, fastfetch - set by the theme hook, restored when you leave the theme |
| Theme hook | `~/.config/omarchy/hooks/theme-set.d/virtual-paradise.sh` |
| Timer | `~/.config/systemd/user/paradise-variant-by-time.{service,timer}` (disabled) |
| Login splash | `/var/lib/omarchy/login/colors`, through `omarchy-theme-set-splash` |
| Claude Code | the `claude-code` package and your Claude config |

---

## ⚙️ Configuration

### Keybindings

| Shortcut | Action |
|----------|--------|
| `SUPER + ALT + Q` | Rice layout (fastfetch, btop, momoisay, Cava, Matrix) |
| `SUPER + ALT + C` | Cooler Boost (laptop fan) |
| `SUPER + Q` / `SUPER + W` | Close the window with the glitch death |
| `SUPER + R` | Resize mode (H/J/K/L or arrows, ESC/RETURN to leave) |
| `SUPER + SHIFT + R` | Reload Hyprland |
| `SUPER + BACKSLASH` | Omarchy screensaver |
| `SUPER + SPACE` | Omarchy menu, with the Virtual☆Paradise submenu |

Everything else is Omarchy's. The theme only binds free chords - Hyprland runs
every bind for a chord, so a duplicate would do both - and takes over the close
pair with `o.rebind`. `tools/check-bindings.py` checks this against the
installed Omarchy defaults. Full list: [KEYBINDINGS.md](KEYBINDINGS.md).

### Your shell.json

The theme writes the bar layout only while `shell.json` is still a layout it
owns: missing, Omarchy's default, or the last layout the theme applied (a 2.x
layout counts too). Once you edit the bar, the installer and the theme hook
keep your layout; `./install.sh --force-shell-layout` replaces it. Either way
the theme adds its three overlays to `plugins` while it is active and takes
them out when you switch themes.

### The login screen and the boot splash

Omarchy 4.6 draws the greetd login screen, the boot splash and the shutdown
cover itself. The theme supplies their colours through the `splash_*` keys of
`theme/colors.toml`, which `omarchy theme set` publishes to
`/var/lib/omarchy/login/colors`; every palette recolours them too. Inside the
session the theme keeps its glitch curtain:

```bash
transition.sh logout | reboot | shutdown
```

Autologin is Omarchy's: `omarchy system login <user> --autologin|--no-autologin`.

### Text size and monitors

The theme sets neither. Font sizes stay in your terminal's own config or
`omarchy display text size <9-20>`, and the monitor layout belongs to Omarchy's
Display panel and `omarchy hyprland monitor ...`. The theme only adds the
Wayland toolkit variables to `monitors.lua`.

### Changing colours

Use Paradise Tools, or edit `theme/colors.toml` and re-run the installer. Check
a palette the way Omarchy does:

```bash
omarchy agent look theme ~/.config/omarchy/themes/virtual-paradise
```

(Its "no backgrounds" note is expected: the wallpaper lives outside the theme.)

| Role | Default |
|------|---------|
| `accent` | Miku cyan `#00ffee` |
| `background` | Void `#0c0914` |
| `foreground` | Soft white `#eafbfa` |
| `selection` | `#085355` (30% accent over the background) |
| `red` / `green` / `yellow` / `magenta` | `#ff00ff` / `#00ff44` / `#fff033` / `#ff5cea` |
| `gradient` | `#00ffee` ×2, `#14febc`, `#00ff44` ×2, `#ffa85e`, `#ff5cea`, `#ff43f3`, `#ff00ff` ×2 |

### Wallpapers

Your own videos or stills go in `~/.config/omarchy/backgrounds/virtual-paradise/`;
Omarchy's picker finds them and a reinstall or uninstall keeps them.

### Claude Code and agent skills

The installer sets up the coding agent the rice is developed with. Claude Code
comes from Omarchy's package (`omarchy install ai cli claude`); the skills go
into the signed-in account's Claude config. Every skill description is loaded
into every session, so the set is small (~1.5k tokens):

| Skill | What it does |
|-------|--------------|
| [Ponytail](https://github.com/DietrichGebert/ponytail) | Smallest change that solves the task; `/ponytail-review`, `/ponytail-audit` |
| [insecure-defaults](https://github.com/trailofbits/skills), [sharp-edges](https://github.com/trailofbits/skills) | Fail-open configs, weak defaults, footgun review |
| [qt-qml, qt-qml-review, qt-qml-profiler](https://doc.qt.io/agentictools/skills/index.html) | QML practice, review and profiling (pinned commit) |
| `qt-docs` MCP | Qt 6 API lookups |
| [Agent Reach](https://github.com/Panniantong/Agent-Reach) | Read GitHub, YouTube and the web from the agent |

The list lives in `lib/step-agent.sh`; change it and run `./install.sh --agent-only`.
The uninstaller leaves Claude Code and its skills alone.

### Diagnostics

```bash
./install.sh diagnose                 # read-only report, no sudo
./install.sh diagnose --output ~/vp-report.txt
```

---

## 🗑️ Uninstall

```bash
./uninstall.sh        # or: uninstall-virtual-paradise
```

It switches to a stock theme, removes the theme's files, plugins, hook, timer
and menu rows (and anything 2.x left), restores your original configs, puts
Omarchy's default `shell.json` back unless you customised it (a customised one
only loses the theme overlays), and keeps a snapshot in
`~/.local/state/virtual-paradise/uninstall-backup-<timestamp>/`. Wallpapers you
added stay. `--keep-backups` keeps `shell-default.json` and the snapshot;
`--purge-defaults` deletes `shell-default.json` too.

---

## 🔧 Development

### Tests

```bash
./tests/run.sh             # all test cases
./tests/run.sh tc2 tc18    # some of them
```

471 assertions in 26 test cases. Every case runs in a sandbox HOME with shims
for every command that could reach the live session; optional tools
(`shellcheck`, `qmllint`, `quickshell`, `luac`) add checks when present. On an
Omarchy machine TC-1 also compiles every plugin against the installed shell in
a throwaway Quickshell instance.

| Case | Covers |
|------|--------|
| TC-1 | Static checks: syntax, configs, ShellCheck, qmllint, plugin compile |
| TC-2 | The Paradise bar: stock bar plus marked islands, user-plugin install, layout |
| TC-3 | Idempotent installs, edited `~/.zshrc` kept, the shipped layout |
| TC-4, TC-7 | Uninstall: restores your configs, keeps your wallpapers |
| TC-5, TC-6 | XDG paths; no faked Omarchy default layout |
| TC-8 | The theme hook in both directions, without plugin CLI calls |
| TC-9, TC-10 | One wallpaper; the Omarchy menu rows |
| TC-12 | Palette switching keeps every theme file in sync; gradient bridges are OKLCH midpoints |
| TC-13, TC-15 | No pinned font size or monitor rules; readable Hyprland configs |
| TC-14 | Works under sudo and with a reset environment |
| TC-16 | Login and theme-switch speed; every surface carries the declared gradient |
| TC-17 | `shell.json` ownership |
| TC-18 | Upgrade from 2.x: retires exactly what 2.x installed |
| TC-19 | The hook never fails a switch or rewrites an unreadable `shell.json` |
| TC-25, TC-27 | Hex spotlight and the shared cursor server |
| TC-26 | Cooler Boost state |
| TC-28 | Bar drift against Omarchy; the documented tree |
| TC-29 | Nothing animates while idle; screen-reader names |
| TC-30 | Paradise Tools, `vp-setting.sh`, UI sound |
| TC-31 | The greetd splash colours |
| TC-32 | Claude Code and the agent skills |

### Following an Omarchy update

`tools/check-upstream-drift.py` compares Omarchy's `plugins/bar/Bar.qml` and
`BarModel.js` with the copy the Paradise bar was made from. When it reports a
change: copy the two stock files into `plugins/paradise-bar/`, re-apply the
lines marked `VP:`, run the tests (TC-2 checks the bar only adds lines), and
record the review with `--update`.

### Project structure

```
virtual-paradise/
├── assets/               # Glitch still, session splash and scanlines
├── backgrounds/          # The live wallpaper (Miku_hatsune.mp4)
├── bin/                  # Helper scripts (rice layout, transitions, palette tools)
├── cava/                 # Cava config
├── config/               # Bat, editors, qt6ct, terminals, tmux, Yazi, GTK
├── fastfetch/            # Fastfetch config and logo shapes (coloured from the gradient)
├── hypr/                 # Hyprland look'n'feel, input, bindings, autostart
├── lib/                  # Installer steps, shell.json rules, the theme hook
├── micro/                # Micro editor theme
├── plugins/              # paradise-bar, cava, tools, cputemp, edge-glow, hex-spotlight, window-death
├── shell/                # shell.json template, Omarchy menu rows, zshrc
├── sounds/               # UI sounds
├── systemd/              # The day/night variant timer
├── tests/                # Test suite
├── theme/                # colors.toml, shell.toml, btop, VS Code
├── tools/                # Binding check, drift check, UI smoke, history shrink
├── install.sh
├── uninstall.sh
└── VERSION               # 3.0.0
```

See [CONTRIBUTING.md](CONTRIBUTING.md) and [ROADMAP.md](ROADMAP.md).
`tools/shrink-history.sh` rewrites history to drop old wallpaper blobs (it
needs a force-push).

---

## 📄 License

MIT. See [LICENSE](LICENSE).

## 🙏 Credits

[Omarchy](https://omarchy.org), [Hyprland](https://hyprland.org),
[Quickshell](https://quickshell.org), Cava, btop and Fastfetch - and the
Omarchy community.

<div align="center">

[Report a bug](https://github.com/vuhuudo/virtual-paradise/issues) • [Discussions](https://github.com/vuhuudo/virtual-paradise/discussions)

</div>
