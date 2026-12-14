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
[![Tests](https://img.shields.io/badge/tests-415%20passed-00ff44?style=flat-square)](tests/)
[![License](https://img.shields.io/badge/license-MIT-fff033?style=flat-square)](LICENSE)
[![Version](https://img.shields.io/badge/version-3.1.0-ff00ff?style=flat-square)](VERSION)

*Omarchy's own desktop in Miku neon: a bar of floating islands, a live Miku
wallpaper, and one turning cyan → green → pink → magenta gradient on every
surface.*

**English** • [Tiếng Việt](README.vi.md)

**[Features](#-features)** • **[Install](#-install)** • **[Configuration](#-configuration)** • **[Future Omarchy releases](#-future-omarchy-releases)** • **[Uninstall](#-uninstall)** • **[Development](#-development)**

</div>

---

## ✨ Features

### 🌈 One gradient

**Cyan → green → pink → magenta**, each pair bridged by its OKLCH midpoint -
aqua `#14febc`, apricot `#ffa85e`, orchid `#ff43f3`. OKLCH keeps lightness and
chroma even along the hue, where a plain RGB blend of green and pink (170° apart)
passes through grey. Hyprland and Omarchy's shell take ten evenly spaced stops:
the four main colours get ~17-22% each, every bridge ~11%.

The gradient is declared once (`gradient` in `theme/colors.toml`) and drawn by
the window borders and their glow, the bar islands, popups, menus, the lock
screen, Cava, the fastfetch logo, the Matrix rain and the shell banner.

### 🏝️ The Paradise bar

Omarchy 4.6's own bar, drawn as three floating islands of the theme's popup
glass, rimmed by the gradient.

- **Left**: Omarchy menu, workspaces, the active window
- **Centre**: Cava, weather, clock, CPU temperature, Vitals, indicators, Omarchy update
- **Right**: tray, keyboard layout, microphone, Bluetooth, audio, network, power

The rims turn with the window border - one linear turn every three seconds -
and so does every other shell surface while it is open: the Omarchy menu
(`SUPER + SPACE`), the app grid (`SUPER + ALT + SPACE`), the emoji and clipboard
pickers, polkit, the bar's popups and the lock screen.

Every widget is Omarchy's own except three of the theme's:

- **Cava**: twelve bars in the gradient, no track title; it sleeps after two
  silent seconds.
- **CPU temperature**: accent while Cooler Boost is on (click to toggle, the fan
  icon turns), warning from 70 °C, urgent and pulsing from 85 °C. Right-click
  shows the sensors.
- **Vitals**: a heart-pulse button; click it for CPU and GPU load, memory and
  disk, each with a meter that turns warning from 75 % and urgent from 90 %.
  It samples only while the card is open, and leaves a powered-down NVIDIA GPU
  asleep.

The bar is a user plugin (`~/.config/omarchy/plugins/<user>.paradise-bar`): no
sudo, nothing in Omarchy's package directories, and nothing cloned from another
repository.

### 🎬 Live wallpaper

`Miku_hatsune.mp4` at its original 2560×1438, 60 fps encode, played by
Omarchy's own background engine. Your own wallpapers go in
`~/.config/omarchy/backgrounds/virtual-paradise/`; installs and uninstalls keep
them.

### 💥 Effects

- **Window death**: `SUPER + Q` / `SUPER + W` close the window in a glitch burst
- **Error shake**: a failed terminal command flashes the window border red
- **Edge glow**: the screen edges flash cyan on a workspace switch and magenta
  on a notification
- **Hex spotlight**: a hex grid lights up around the pointer in a focused terminal
- **Glitch curtain** before log out, reboot and shut down (Omarchy menu →
  Virtual☆Paradise, or `transition.sh logout|reboot|shutdown`)
- **UI sounds** on login, lock, unlock, error and notification
  (`vp-sound.sh toggle` mutes them)
- On demand: `effects.sh rainbow|glow|toggle-blur|shake`,
  `screensaver.sh matrix|starfield|miku`

### 🖥️ Terminal rice

The shell banner and the fastfetch logo run the gradient cell by cell; `ffa` is
fastfetch with the anime logo; `SUPER + ALT + Q` opens the rice layout
(fastfetch, btop, momoisay, Cava and the Matrix rain). Ghostty, Alacritty, Foot
and Kitty share the palette, and so do Yazi, Bat, tmux, Micro, Neovim, Helix,
btop, VS Code and GTK (Nautilus, Libadwaita) with the Tela circle icons.

### 🎨 Palettes

`theme-switcher.sh` recolours every theme file, the shell, the terminals and the
login splash; the gradient's bridges are recomputed for each palette.

```bash
theme-switcher.sh list          # Default, Catppuccin, Tokyo Night, Gruvbox, Nord, Everforest,
                                # Kanagawa, Rosé Pine, Hackerman, Dracula, Mono
theme-switcher.sh catppuccin
theme-switcher.sh custom 5e8eed # or all eight roles: accent secondary tertiary warm pink hot background text
theme-switcher.sh wallpaper     # a palette from the current wallpaper
theme-switcher.sh reset         # back to Default
```

`paradise-variant-by-time.timer` (installed, disabled) switches to Default in
the morning and Tokyo Night in the evening:
`systemctl --user enable --now paradise-variant-by-time.timer`.

---

## 📦 Install

### Requirements

- **Omarchy 4.6 or newer** (Arch Linux, Hyprland with the Lua config, greetd)
- **sudo** for packages, the laptop fan drivers and the login splash colours;
  `--user-only` installs everything else
- Optional: an AUR helper (`yay` or `paru`) for `voxtype-bin` and the fan drivers

### Quick install

```bash
git clone https://github.com/vuhuudo/virtual-paradise.git
cd virtual-paradise
./install.sh
```

The installer runs eleven steps - packages and drivers; directories; the theme's
plugins; the bar layout and menu rows; Hyprland look'n'feel, input, keybindings,
autostart and window rules; helper scripts; component themes; the Omarchy
theme, wallpaper and theme hook; the login splash colours; zsh; Claude Code and
its skills - then activates the theme. It is **idempotent**: run it as often as
you like.

### Install modes

| Command | Description |
|---------|-------------|
| `./install.sh` | Full install |
| `./install.sh --user-only` | Nothing outside your home directory, no sudo |
| `./install.sh --no-boot` / `--boot-only` | Skip / only republish the login splash colours |
| `./install.sh --no-autologin` | Show the greetd login screen instead of autologin |
| `./install.sh --force-shell-layout` | Replace a customised `shell.json` with the theme layout |
| `./install.sh --no-agent` / `--agent-only` | Skip / only install Claude Code and the skills |
| `./install.sh diagnose` | Read-only support report, no sudo |

### Upgrading

Pull and run `./install.sh`. The installer retires exactly what an older
release installed and nothing else:

- **from 3.0**: Paradise Tools and its scripts, and the login intro line in
  `autostart.lua`;
- **from 2.x**: the eleven external plugins, the ten forked widgets, the override
  layer, the plugin updater, the audio watchdog, the post-update hook, and the
  stock plugins 2.x had switched off (Omarchy's lock screen among them) come
  back. The 2.x bar copy in `/usr/share/omarchy` is removed with sudo.

A plugin you added yourself, or a stock plugin you disabled, stays as it is. A
1.x machine should install 2.x first.

### What goes where

| Component | Location |
|-----------|----------|
| Theme | `~/.config/omarchy/themes/virtual-paradise/` |
| Wallpaper | `~/.config/omarchy/backgrounds/virtual-paradise/` |
| Plugins | `~/.config/omarchy/plugins/<user>.{paradise-bar,cava,cputemp,vitals,edge-glow,hex-spotlight,window-death}` |
| Bar layout | `~/.config/omarchy/shell.json` (see [Your shell.json](#your-shelljson)) |
| Menu rows | `~/.config/omarchy/extensions/omarchy-menu.jsonc`, between marker comments |
| Hyprland | `~/.config/hypr/` (look'n'feel, input, bindings; lines added to autostart and hyprland.lua) |
| Scripts | `~/.local/bin/`, tracked in `.vp-files` so a dropped script is pruned |
| Tool themes | Yazi, Bat, tmux, GTK, fastfetch - set by the theme hook, restored when you leave the theme |
| Theme hook | `~/.config/omarchy/hooks/theme-set.d/virtual-paradise.sh` |
| Login splash | `/var/lib/omarchy/login/colors`, through `omarchy-theme-set-splash` |
| Claude Code | the `claude-code` package and your Claude config |

---

## ⚙️ Configuration

### Keybindings

| Shortcut | Action |
|----------|--------|
| `SUPER + ALT + Q` | Rice layout |
| `SUPER + ALT + C` | Cooler Boost (laptop fan) |
| `SUPER + Q` / `SUPER + W` | Close the window with the glitch death |
| `SUPER + R` | Resize mode (H/J/K/L or arrows, ESC/RETURN to leave) |
| `SUPER + SHIFT + R` | Reload Hyprland |
| `SUPER + BACKSLASH` | Omarchy screensaver |
| `SUPER + SPACE` | Omarchy menu, with the Virtual☆Paradise submenu |

Everything else is Omarchy's. The theme only binds free chords - Hyprland runs
every bind for a chord - and takes over the close pair with `o.rebind`;
`tools/check-bindings.py` checks it against the installed Omarchy defaults. Full
list: [KEYBINDINGS.md](KEYBINDINGS.md).

### Your shell.json

The theme writes the bar layout only while `shell.json` is still a layout it
owns: missing, Omarchy's default, the last layout the theme applied, or an older
release's layout. Once you edit the bar, the installer and the theme hook keep
your layout (`./install.sh --force-shell-layout` replaces it). Either way the
theme adds its three overlays to `plugins` while it is active and takes them out
when you switch themes.

### Login screen

Omarchy 4.6 draws the greetd login screen, the boot splash and the shutdown
cover itself; the theme supplies their colours through the `splash_*` keys of
`colors.toml`, and every palette recolours them. Autologin is Omarchy's:
`omarchy system login <user> --autologin|--no-autologin`.

### Text size and monitors

The theme sets neither: font sizes stay in your terminal's config (or
`omarchy display text size <9-20>`), the monitor layout in Omarchy's Display
panel and `omarchy hyprland monitor ...`.

### Changing colours

Edit `theme/colors.toml` (or use `theme-switcher.sh`) and check the palette the
way Omarchy does:

```bash
omarchy agent look theme ~/.config/omarchy/themes/virtual-paradise
```

| Role | Default |
|------|---------|
| `accent` | `#00ffee` |
| `background` | `#0c0914` |
| `foreground` | `#eafbfa` |
| `selection` | `#085355` (30% accent over the background) |
| `red` / `green` / `yellow` / `magenta` | `#ff00ff` / `#00ff44` / `#fff033` / `#ff5cea` |
| `gradient` | `#00ffee` ×2, `#14febc`, `#00ff44` ×2, `#ffa85e`, `#ff5cea`, `#ff43f3`, `#ff00ff` ×2 |

### Claude Code and agent skills

The installer sets up the coding agent the rice is developed with: Claude Code
from Omarchy's package and a small skill set (~1.5k tokens a session) -
[Ponytail](https://github.com/DietrichGebert/ponytail),
[insecure-defaults and sharp-edges](https://github.com/trailofbits/skills), the
[Qt QML skills](https://doc.qt.io/agentictools/skills/index.html) with the
`qt-docs` MCP server, and [Agent Reach](https://github.com/Panniantong/Agent-Reach).
Change the list in `lib/step-agent.sh` and run `./install.sh --agent-only`.
Uninstalling leaves Claude Code and its skills alone.

### Diagnostics

```bash
./install.sh diagnose                 # system, paths, theme state, bar drift, recent shell log
./install.sh diagnose --output ~/vp-report.txt
```

---

## 🔭 Future Omarchy releases

Virtual☆Paradise depends on Omarchy and nothing else, and it is built to notice
when Omarchy moves:

| Depends on | If a later Omarchy changes it |
|------------|-------------------------------|
| Omarchy's `Bar.qml` (copied, plus marked `VP:` lines) | The installer warns that the bar drifted. The copy keeps loading until a change breaks it; then Omarchy's loader falls back to its own bar, so the desktop never loses its bar. |
| The plugin manifest schema | Every theme plugin goes through `omarchy plugin validate` on install; a rejected one is named. |
| `Color.shellValues` (the turning shell surfaces) | The spinner stops after the first refused write; the islands keep turning. |
| `colors.toml`, `shell.toml`, `shell.json` | Standard Omarchy theme files; the layout rules only touch the `bar`, `plugins` and `disabledPlugins` keys. |

After an Omarchy update, `./install.sh` (or `./install.sh diagnose`) tells you
whether anything drifted. Following a bar change takes a few minutes - see
[CONTRIBUTING.md](CONTRIBUTING.md#keeping-the-bar-in-sync-with-omarchy).

---

## 🗑️ Uninstall

```bash
./uninstall.sh        # or: uninstall-virtual-paradise
```

It switches to a stock theme, removes the theme's files, plugins, hook, timer,
scripts and menu rows (and anything an older release left), restores your
original configs, puts Omarchy's default `shell.json` back unless you customised
it (a customised one only loses the theme overlays), and keeps a snapshot in
`~/.local/state/virtual-paradise/uninstall-backup-<timestamp>/`. Your own
wallpapers stay. `--keep-backups` keeps `shell-default.json` and the snapshot;
`--purge-defaults` deletes `shell-default.json` too.

---

## 🔧 Development

```bash
./tests/run.sh             # all 26 test cases, 415 assertions
./tests/run.sh tc2 tc17    # some of them
```

Every case runs against a sandbox HOME with shims for every command that could
reach the live session. Optional tools add checks when present: `shellcheck`,
`qmllint`, `luac`, and on an Omarchy machine a throwaway Quickshell that
compiles every plugin and exercises the gradient spinner.

| Case | Covers |
|------|--------|
| TC-1 | Syntax and config validity, ShellCheck, qmllint, plugin compile, diagnose |
| TC-2 | The Paradise bar: only marked additions to Omarchy's, islands, spinner, user-plugin install |
| TC-3 | Idempotent installs, edited `~/.zshrc` kept, pruned scripts, the shipped layout |
| TC-4, TC-7 | Uninstall: your configs come back, your wallpapers stay |
| TC-5, TC-6 | XDG paths; no faked Omarchy default layout |
| TC-8 | The theme hook in both directions, without plugin CLI calls |
| TC-9, TC-10 | One wallpaper; the Omarchy menu rows |
| TC-11 | Palettes: every theme file in sync, OKLCH bridges, Cava and the fastfetch logo |
| TC-12, TC-14 | No pinned font size or monitor rules; readable Hyprland configs |
| TC-13 | Works under sudo and with a reset environment |
| TC-15 | Login and theme-switch speed, one gradient on every surface, the curtain |
| TC-16 | `shell.json` ownership |
| TC-17 | Upgrades: exactly what older releases installed is retired |
| TC-18 | The theme hook never fails a switch or rewrites an unreadable `shell.json` |
| TC-19, TC-21 | Hex spotlight and the shared cursor server |
| TC-20 | Cooler Boost state |
| TC-22 | Drift against Omarchy's bar, install-time warnings, the documented tree |
| TC-23 | Motion has a reason; screen-reader names |
| TC-24 | UI sound |
| TC-25 | The greetd splash colours |
| TC-26 | Claude Code and the agent skills |

### Project structure

```
virtual-paradise/
├── assets/               # Glitch still and scanlines for the curtain
├── backgrounds/          # The live wallpaper (Miku_hatsune.mp4)
├── bin/                  # Scripts for ~/.local/bin: curtain, effects, palettes, gradient, banner
├── cava/                 # Cava configs (terminal and bar)
├── config/               # Bat, editors, qt6ct, terminals, tmux, Yazi, GTK
├── fastfetch/            # Fastfetch config and logo shapes (coloured from the gradient)
├── hypr/                 # Hyprland look'n'feel, input, bindings, autostart
├── lib/                  # install-helpers, step-*.sh (one per install step), shell-layout, the theme hook
├── micro/                # Micro editor theme
├── plugins/              # paradise-bar, cava, cputemp, vitals, edge-glow, hex-spotlight, window-death
├── shell/                # shell.json template, Omarchy menu rows, zshrc
├── sounds/               # UI sounds
├── systemd/              # The day/night palette timer
├── tests/                # Test suite and fixtures
├── theme/                # colors.toml, shell.toml, btop, VS Code
├── tools/                # Binding check, Omarchy drift check, history shrink
├── install.sh
├── uninstall.sh
└── VERSION               # 3.1.0
```

See [CONTRIBUTING.md](CONTRIBUTING.md), [ROADMAP.md](ROADMAP.md) and
[CHANGELOG.md](CHANGELOG.md).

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
