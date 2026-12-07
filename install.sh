#!/usr/bin/env bash
# ==============================================================================
#  Virtual☆Paradise — rice & theme installer
# ==============================================================================
#  GitHub: https://github.com/vuhuudo/virtual-paradise
#  Requires: Omarchy 4.6 or newer (Arch Linux + Hyprland Lua config + greetd)
#
#  Steps:
#    1  packages, default apps, GPU and fan drivers
#    2  target directories
#    3  the theme's plugins, the external plugins and the island bar
#    4  bar layout (shell.json) and the Omarchy menu entries
#    5  Hyprland look'n'feel, input, keybindings, autostart, window rules
#    6  helper scripts, the self-contained uninstaller, the plugin updater
#    7  Cava, btop, fastfetch, Micro, Yazi, Bat, tmux, GTK and Qt themes
#    8  the Omarchy theme, wallpapers, theme hooks and systemd units
#    9  the greetd login/boot splash palette (sudo)
#   10  zsh, shell aliases and the terminal error hook
#   11  Claude Code and the agent skills (lib/step-agent.sh)
#  and finally activates the theme.
# ==============================================================================

set -eo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Diagnostics are read-only and must work without sudo or an installed theme.
if [[ ${1:-} == diagnose ]]; then
  shift
  exec "$REPO_DIR/bin/vp-diagnose.sh" "$@"
fi

# The override layer (lib/plugin-overrides.sh) is shared with the plugin
# updater, which reverts and re-applies exactly the same layer around
# `omarchy plugin update` (a dirty checkout cannot fast-forward).
export PARADISE_REPO_DIR="$REPO_DIR"
# shellcheck source=lib/shell-layout.sh
. "$REPO_DIR/lib/shell-layout.sh"
# shellcheck source=lib/install-helpers.sh
. "$REPO_DIR/lib/install-helpers.sh"
# shellcheck source=lib/omarchy-menu.sh
. "$REPO_DIR/lib/omarchy-menu.sh"
THEME_NAME="virtual-paradise"
IS_HOOK=0
ENABLE_BOOT=1
BOOT_ONLY=0
USER_ONLY=0
ENABLE_AGENT=1
AGENT_ONLY=0
NO_AUTOLOGIN=0
FORCE_SHELL_LAYOUT=0

for arg in "$@"; do
  case "$arg" in
    -h|--help)
      printf 'Usage: %s [--no-boot] [--boot-only] [--user-only|--no-sudo] [--no-autologin] [--force-shell-layout] [--hook]\n' "$0"
      printf '\nInstalls the Virtual☆Paradise theme (Omarchy 4.6 or newer).\n\n'
      printf '  --no-boot        skip the login/boot splash setup (needs sudo)\n'
      printf '  --boot-only      only refresh the greetd login/boot splash colors (needs sudo)\n'
      printf '  --user-only      install nothing outside your home directory\n'
      printf '  --no-sudo        alias for --user-only\n'
      printf '  --no-autologin   show the greetd login screen instead of logging in automatically\n'
      printf '  --force-shell-layout  replace a customised shell.json with the theme layout\n'
      printf '  --no-agent       skip Claude Code and the agent skills\n'
      printf '  --agent-only     only install or refresh Claude Code and the agent skills\n'
      printf '  --hook           re-apply the overrides and the bar layout only (for scripts)\n'
      printf '  --dry-run        refused on purpose: there is no preview mode\n'
      printf '\nDiagnostics:\n'
      printf '  %s diagnose [--output FILE|--upload]\n' "$0"
      printf '                   print a read-only support report (no sudo, no changes)\n'
      exit 0
      ;;
    --hook)
      IS_HOOK=1
      ENABLE_BOOT=0
      ;;
    --no-boot)
      ENABLE_BOOT=0
      ;;
    --boot-only|--sddm-only)
      # --sddm-only is the 1.x name; on Omarchy 4.6 both refresh the greetd
      # splash, which is the only login theme there is.
      BOOT_ONLY=1
      ;;
    --no-sudo|--user-only)
      USER_ONLY=1
      ENABLE_BOOT=0
      ;;
    --no-autologin)
      NO_AUTOLOGIN=1
      ;;
    --force-shell-layout)
      FORCE_SHELL_LAYOUT=1
      ;;
    --no-agent)
      ENABLE_AGENT=0
      ;;
    --agent-only)
      AGENT_ONLY=1
      ;;
    --dry-run)
      # There is no preview mode: the installer writes to ~/.config, ~/.local
      # and /usr/share and restarts the shell. Refuse loudly rather than look
      # like it did nothing while changing the machine anyway.
      printf 'install.sh: --dry-run is not supported — nothing was installed.\n' >&2
      exit 2
      ;;
    *)
      # A typo ("--user-onyl") must fail instead of running a full install
      # with the wrong privileges.
      printf 'install.sh: unknown option: %s\n' "$arg" >&2
      printf 'Run "%s --help" for the supported options.\n' "$0" >&2
      exit 2
      ;;
  esac
done

# Detect the real user and home directory even when executed via sudo.
if (( EUID == 0 )); then
  if [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != "root" ]]; then
    CURRENT_USER="$SUDO_USER"
    # getent can fail (no NSS entry); under set -e that must not abort.
    USER_HOME="$(getent passwd "$CURRENT_USER" 2>/dev/null | cut -d: -f6 || true)"
    [[ -n $USER_HOME ]] || USER_HOME="$HOME"
    export HOME="$USER_HOME"
  else
    CURRENT_USER="${USER:-$(id -un)}"
  fi

  SUDO_CMD=""
  # --user-only is a promise not to touch system paths, and it has to hold
  # even when the script runs as root (CI containers, `su`, the test suite).
  if (( USER_ONLY == 1 )); then
    HAVE_SUDO=0
  else
    HAVE_SUDO=1
  fi
else
  CURRENT_USER="${USER:-$(id -un)}"
  HAVE_SUDO=0
  SUDO_CMD=""
  if [[ $USER_ONLY -eq 0 ]] && command -v sudo &>/dev/null; then
    if sudo -n true 2>/dev/null; then
      HAVE_SUDO=1
      SUDO_CMD="sudo"
    elif [[ -t 0 && $IS_HOOK -eq 0 ]]; then
      echo -e "\033[38;2;0;245;212m🔑 Virtual☆Paradise needs sudo for the island bar, hardware drivers and the login splash.\033[0m"
      echo -e "\033[2m   Please enter your sudo password:\033[0m"
      if sudo -v; then
        HAVE_SUDO=1
        SUDO_CMD="sudo"
      else
        echo -e "\033[38;2;255;0;85m❌ Sudo authentication failed. Aborting.\033[0m"; exit 1;
      fi
    elif [[ $IS_HOOK -eq 0 ]]; then
      echo -e "\033[38;2;255;183;213mℹ️ Sudo credentials not cached in non-interactive session; running in user-space mode.\033[0m"
    fi
    if [[ $HAVE_SUDO -eq 1 && $IS_HOOK -eq 0 ]]; then
      # Keep the sudo timestamp alive until the install completes. `$!` must be
      # captured in this shell: a "( ... & )" wrapper starts no job of its own,
      # so the loop leaked past exit.
      while true; do sudo -n true; sleep 50; kill -0 "$$" || exit; done 2>/dev/null &
      SUDO_KEEP_ALIVE_PID=$!
    fi
  fi
fi

# Omarchy's own environment. sudo, systemd timers and the user manager do not
# carry OMARCHY_PATH, and without it every `omarchy ...` call fails ("Omarchy
# shell config not found: /shell"). Resolve it the way Omarchy does.
# shellcheck source=lib/omarchy-env.sh
. "$REPO_DIR/lib/omarchy-env.sh"
omarchy_export_env
# The graphical session variables are reset by sudo as well; without them
# `hyprctl reload` cannot find the compositor.
omarchy_resolve_session_env "$CURRENT_USER" || true

# File helpers: replacing a config must not change its mode or its owner.
# shellcheck source=lib/file-ops.sh
. "$REPO_DIR/lib/file-ops.sh"

trap cleanup_install EXIT INT TERM

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
LOCAL_BIN="$HOME/.local/bin"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}"
BACKUP_TIMESTAMP="$(date +%Y%m%d_%H%M%S)"

# Theme-owned paths, resolved once the target user/home is known. The override
# layer caches these when it is sourced, so it must be sourced *after* them:
# under `sudo ./install.sh` HOME is still /root when this file starts.
VP_CONFIG_DIR="$CONFIG_DIR"
VP_STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/virtual-paradise"
VP_DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/virtual-paradise"
# The helper scripts, the uninstaller and the QML readers use this fixed path
# for the theme's runtime state (backups, variant baseline, login shell).
VP_HOME_STATE="$HOME/.local/state/virtual-paradise"
export PARADISE_CONFIG_DIR="$VP_CONFIG_DIR"
export PARADISE_STATE_DIR="$VP_STATE_DIR"
# shellcheck source=lib/plugin-overrides.sh
. "$REPO_DIR/lib/plugin-overrides.sh"

# Step libraries: hardware/packages, shell & window rules, plugins, login.
# shellcheck source=lib/system.sh
. "$REPO_DIR/lib/system.sh"
# shellcheck source=lib/step-shell.sh
. "$REPO_DIR/lib/step-shell.sh"
# shellcheck source=lib/step-plugins.sh
. "$REPO_DIR/lib/step-plugins.sh"
# shellcheck source=lib/step-boot.sh
. "$REPO_DIR/lib/step-boot.sh"
# shellcheck source=lib/step-agent.sh
. "$REPO_DIR/lib/step-agent.sh"

# ------------------------------------------------------------------------------
# Banner
# ------------------------------------------------------------------------------
if [[ $IS_HOOK -eq 0 ]]; then
  if command -v python3 &>/dev/null && [[ -f "$REPO_DIR/bin/paradise_banner.py" ]]; then
    python3 "$REPO_DIR/bin/paradise_banner.py" 2>/dev/null || true
  fi
  echo -e "${C_CYAN}===================================================================================================================${C_RESET}"
  echo -e "${C_BOLD}${C_CYAN}  🌸 Virtual☆Paradise${C_RESET} ${C_GREEN}— Cyberpunk Rice & Theme Installer${C_RESET}"
  echo -e "${C_DIM}  Target User: ${C_PINK}${CURRENT_USER}${C_RESET} ${C_DIM}| Platform: Omarchy 4.6 / Hyprland${C_RESET}"
  echo -e "${C_CYAN}===================================================================================================================${C_RESET}"
  if ! omarchy_has_native_splash; then
    log_warn "Omarchy 4.6 was not detected. This release targets Omarchy 4.6 or newer;"
    log_warn "the desktop theme installs, but the login/boot splash step is skipped."
  fi
fi

# ------------------------------------------------------------------------------
# --boot-only: refresh the greetd splash and stop.
# ------------------------------------------------------------------------------
if [[ $BOOT_ONLY -eq 1 ]]; then
  if INSTALL_BOOT_ANIMATIONS; then
    echo -e "\n${C_BOLD}${C_GREEN}✨ Omarchy greetd splash refreshed.${C_RESET}\n"
    exit 0
  fi
  echo -e "\n${C_BOLD}${C_PINK}⚠ The greetd splash was not refreshed (see warnings above).${C_RESET}\n"
  exit 1
fi

# ------------------------------------------------------------------------------
# --agent-only: Claude Code and the agent skills, nothing else.
# ------------------------------------------------------------------------------
if [[ $AGENT_ONLY -eq 1 ]]; then
  INSTALL_AGENT_TOOLKIT
  echo -e "\n${C_BOLD}${C_GREEN}✨ Claude Code and the agent skills are in place.${C_RESET}\n"
  exit 0
fi

# ------------------------------------------------------------------------------
# --hook: only the tracked override layer and the bar layout. Packages,
# configs, the login splash, helper scripts and shell rc edits are skipped, so
# a hook run cannot touch the network or rewrite a user's setup.
# ------------------------------------------------------------------------------
if [[ $IS_HOOK -eq 1 ]]; then
  po_apply_all
  vp_layout_enter >/dev/null 2>&1 || true
  exit 0
fi

# ------------------------------------------------------------------------------
# 1. Hardware detection & dependency installation
# ------------------------------------------------------------------------------
log_step "1" "$TOTAL_STEPS" "Detecting hardware & installing required system packages..."
CHECK_AND_INSTALL_PACKAGES
CONFIGURE_DEFAULT_APPS
CONFIGURE_GPU_ACCELERATION
CONFIGURE_HARDWARE_DRIVERS

# ------------------------------------------------------------------------------
# 2. Target directories
# ------------------------------------------------------------------------------
log_step "2" "$TOTAL_STEPS" "Creating configuration and runtime directories..."
mkdir -p \
  "$CONFIG_DIR/omarchy/themes/$THEME_NAME" \
  "$CONFIG_DIR/omarchy/backgrounds/$THEME_NAME" \
  "$CONFIG_DIR/omarchy/plugins" \
  "$CONFIG_DIR/omarchy/hooks/theme-set.d" \
  "$CONFIG_DIR/omarchy/hooks/post-update.d" \
  "$CONFIG_DIR/omarchy/extensions" \
  "$CONFIG_DIR/hypr" \
  "$CONFIG_DIR/cava" \
  "$CONFIG_DIR/btop/themes" \
  "$CONFIG_DIR/fastfetch" \
  "$CONFIG_DIR/micro/colorschemes" \
  "$LOCAL_BIN" \
  "$VP_STATE_DIR" \
  "$VP_HOME_STATE"
log_sub "Directories verified under $CONFIG_DIR and $LOCAL_BIN"

# ------------------------------------------------------------------------------
# 3. The theme's plugins, the external plugins and the island bar
# ------------------------------------------------------------------------------
# Set to 1 only when the first-party bar copy and its enablement succeed.
BAR_INSTALL_OK=0
INSTALL_AND_ENABLE_PLUGINS

# ------------------------------------------------------------------------------
# 4. Bar layout (shell.json) & Omarchy menu entries
# ------------------------------------------------------------------------------
log_step "4" "$TOTAL_STEPS" "Installing status bar layout & menu entries..."

# Snapshot Omarchy's own layout as shell-default.json before the theme layout
# lands. It must never fall back to the theme template; the source is
# overridable only so the tests can exercise "Omarchy not installed".
OMARCHY_SHELL_DEFAULT_SRC="${OMARCHY_SHELL_DEFAULT_SRC:-/usr/share/omarchy/config/omarchy/shell.json}"

if [[ ! -f "$CONFIG_DIR/omarchy/shell-default.json" ]]; then
  if [[ -f "$OMARCHY_SHELL_DEFAULT_SRC" ]]; then
    cp "$OMARCHY_SHELL_DEFAULT_SRC" "$CONFIG_DIR/omarchy/shell-default.json"
  elif [[ -f "$CONFIG_DIR/omarchy/shell.json" ]] \
    && ! grep -qE '__USER__\.|woogy7\.vitals' "$CONFIG_DIR/omarchy/shell.json"; then
    cp "$CONFIG_DIR/omarchy/shell.json" "$CONFIG_DIR/omarchy/shell-default.json"
  else
    log_warn "No pristine Omarchy shell.json found; shell-default.json not created."
    log_info "  uninstall.sh will preserve your shell.json rather than restore a guessed default."
  fi
fi

if [[ -f "$REPO_DIR/shell/shell.json" ]]; then
  # Render the theme layout and let the ownership rules decide whether the
  # live file may be replaced. A customised shell.json is preserved unless
  # --force-shell-layout was passed.
  _vp_layout_tmp="$(mktemp)" || _vp_layout_tmp=""
  if [[ -n $_vp_layout_tmp ]]; then
    sed "s/__USER__/${CURRENT_USER}/g" "$REPO_DIR/shell/shell.json" >"$_vp_layout_tmp"
    _vp_layout_result="$(vp_layout_install_from "$_vp_layout_tmp" "$FORCE_SHELL_LAYOUT" || true)"
    rm -f "$_vp_layout_tmp"

    case "$_vp_layout_result" in
      applied)
        log_sub "Installed the Virtual Paradise shell layout (shell-paradise.json)"
        ;;
      preserved)
        log_warn "Existing ~/.config/omarchy/shell.json contains customizations; preserving it."
        log_info "  Run '$0 --force-shell-layout' to replace it with the theme layout."
        ;;
      *)
        log_warn "Could not install the Virtual Paradise shell layout."
        ;;
    esac
    unset _vp_layout_tmp _vp_layout_result
  else
    log_warn "Could not create a temporary file for the shell layout."
  fi

  # Writing shell.json can reset plugin enablement: enforce the set again.
  if command -v omarchy &>/dev/null; then
    po_apply_all
    ENFORCE_PLUGIN_SET
  fi
fi

# Omarchy 4.6 reads one user menu file and hot-reloads it. The rows from 1.x's
# extensions/paradise.json were never loaded, so that file goes.
rm -f "$CONFIG_DIR/omarchy/extensions/paradise.json"
if vp_menu_install "$CONFIG_DIR/omarchy/extensions/omarchy-menu.jsonc" "$REPO_DIR/shell/omarchy-menu.jsonc"; then
  log_sub "Added the Virtual☆Paradise submenu to the Omarchy menu"
else
  log_warn "Could not add the Virtual☆Paradise rows to the Omarchy menu."
fi

# ------------------------------------------------------------------------------
# 5. Hyprland look'n'feel, input, keybindings, autostart & window rules
# ------------------------------------------------------------------------------
log_step "5" "$TOTAL_STEPS" "Deploying Hyprland look'n'feel, gestures, rules & shortcuts..."

# One timestamped backup dir per install cycle, recorded even on a fresh
# machine: a later re-install must not mistake its own files for the user's
# originals. uninstall.sh restores from it and removes the record.
HYPR_BAK_DIR=""
hypr_state_file="$VP_HOME_STATE/hypr-backup-dir"
if [[ ! -f "$hypr_state_file" ]]; then
  HYPR_BAK_DIR="$CONFIG_DIR/hypr/backup_$BACKUP_TIMESTAMP"
  mkdir -p "$HYPR_BAK_DIR" 2>/dev/null || true
  printf '%s\n' "$HYPR_BAK_DIR" >"$hypr_state_file" 2>/dev/null || true
fi

# 5.1-5.3 The theme owns these three files outright.
for hypr_file in looknfeel.lua input.lua bindings.lua; do
  if [[ -f "$REPO_DIR/hypr/$hypr_file" ]]; then
    hypr_backup "$CONFIG_DIR/hypr/$hypr_file"
    cp "$REPO_DIR/hypr/$hypr_file" "$CONFIG_DIR/hypr/$hypr_file"
  fi
done
log_sub "Applied look'n'feel (glass blur, cyberSpring animations, rotating neon borders), input and keybindings"

# 5.4 Display. Omarchy owns the monitor layout (`omarchy hyprland monitor`);
# the theme only adds the Wayland toolkit variables. Static presets for
# eDP-1/HDMI-A-1/DP-1/DP-2 at scale 1.0 from 1.x are stripped: a block is ours
# only when it names one of those outputs *and* carries the old signature
# fields, so a rule the user wrote is never touched.
monitors_file="$CONFIG_DIR/hypr/monitors.lua"
if [[ -f $monitors_file ]]; then
  legacy_presets="$(awk '
    function flush() {
      if (buf != "") {
        is_preset = (named_edp && scaled && transform0 && pos0) \
          || (named_ext && scaled && autright)
        if (!is_preset) printf "%s", buf
        buf = ""; named_edp = 0; named_ext = 0; scaled = 0
        autright = 0; transform0 = 0; pos0 = 0
      }
    }
    function inspect(line) {
      if (line ~ /output[[:space:]]*=[[:space:]]*"eDP-1"/) named_edp = 1
      if (line ~ /output[[:space:]]*=[[:space:]]*"(HDMI-A-1|DP-1|DP-2)"/) named_ext = 1
      if (line ~ /scale[[:space:]]*=[[:space:]]*1\.0/) scaled = 1
      if (line ~ /position[[:space:]]*=[[:space:]]*"auto-right"/) autright = 1
      if (line ~ /transform[[:space:]]*=[[:space:]]*0/) transform0 = 1
      if (line ~ /position[[:space:]]*=[[:space:]]*"0x0"/) pos0 = 1
    }
    /hl\.monitor\(\{/ {
      buf = $0 "\n"
      inspect($0)
      if ($0 ~ /\}\)/) { flush(); next }
      inblock = 1
      next
    }
    inblock {
      buf = buf $0 "\n"
      inspect($0)
      if ($0 ~ /^\}\)/) { flush(); inblock = 0 }
      next
    }
    { print }
  ' "$monitors_file")"

  if [[ "$legacy_presets" != "$(cat "$monitors_file")" ]]; then
    hypr_backup "$monitors_file"
    printf '%s\n' "$legacy_presets" >"$monitors_file"
    log_sub "Removed the static display presets of an older release"
  fi
  unset legacy_presets

  if ! grep -q "ELECTRON_OZONE_PLATFORM_HINT" "$monitors_file"; then
    hypr_backup "$monitors_file"
    cat << 'EOF' >> "$monitors_file"

-- Virtual☆Paradise Toolkit & Wayland Envs
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
EOF
    log_sub "Injected Wayland toolkit environment variables into ~/.config/hypr/monitors.lua"
  fi
elif [[ -f "$REPO_DIR/hypr/monitors.lua" ]]; then
  cp "$REPO_DIR/hypr/monitors.lua" "$monitors_file"
  log_sub "Initialized default display configuration"
fi

# 5.5 Autostart. The file is the user's (Omarchy ships its own), so the
# theme's lines are added to it instead of replacing it, and lines from older
# releases are retired: the mpvpaper engine (Omarchy renders video wallpapers
# itself) and the window-death daemon (now an overlay plugin in the shell).
autostart_file="$CONFIG_DIR/hypr/autostart.lua"
if [[ -f $autostart_file ]]; then
  if grep -qE 'o\.launch_on_start\("(toggle_live_wallpaper\.sh|vp_death_daemon\.sh)' "$autostart_file"; then
    hypr_backup "$autostart_file"
    sed -i -E '/o\.launch_on_start\("(toggle_live_wallpaper\.sh|vp_death_daemon\.sh)/d' "$autostart_file"
    log_sub "Retired the mpvpaper / window-death daemon autostart lines"
  fi
  for autostart_cmd in "session_splash.sh" "vp-sound.sh login"; do
    if ! grep -qF "\"$autostart_cmd\"" "$autostart_file"; then
      hypr_backup "$autostart_file"
      printf 'o.launch_on_start("%s")\n' "$autostart_cmd" >>"$autostart_file"
      log_sub "Hooked '$autostart_cmd' to ~/.config/hypr/autostart.lua"
    fi
  done
  unset autostart_cmd
elif [[ -f "$REPO_DIR/hypr/autostart.lua" ]]; then
  cp "$REPO_DIR/hypr/autostart.lua" "$autostart_file"
fi

# 5.6 Window rules. The block is ours (behind its marker) and is refreshed on
# every run, so a rule dropped upstream disappears from installed machines
# too. It goes in front of hyprmoncfg's "load last" line when the user has
# that tool: rules after it would override the layout hyprmoncfg applies.
if [[ -f "$CONFIG_DIR/hypr/hyprland.lua" ]]; then
  VP_RULES_BLOCK=""
  hypr_backup "$CONFIG_DIR/hypr/hyprland.lua"
  extract_rules_block "$CONFIG_DIR/hypr/hyprland.lua" || true
  VP_RULES_BLOCK="$(cat << 'EOF'
-- Virtual Paradise Add-on Window Rules
o.window({ initial_title = "Voxtype Config" }, { float = true, size = { 880, 580 }, center = true })
o.window({ title = "Voxtype Config" }, { float = true, size = { 880, 580 }, center = true })
o.window({ initial_title = "GNOME Network Displays" }, { float = true, size = { 720, 560 }, center = true })
o.window({ title = "GNOME Network Displays" }, { float = true, size = { 720, 560 }, center = true })
o.window({ class = "org.gnome.NetworkDisplays" }, { float = true, size = { 720, 560 }, center = true })
o.window({ class = "org.gnome.Nautilus", title = "File Operation Progress" }, { float = true })
o.window({ class = "org.gnome.Nautilus", title = ".*Properties.*" }, { float = true })
EOF
)"
  insert_rules_block "$CONFIG_DIR/hypr/hyprland.lua"
  log_sub "Configured floating window rules for Voxtype, Cast Screen & Nautilus"
fi

# 5.7 The compositor runs as the user: a config left unreadable (mode 600, or
# root-owned after `sudo ./install.sh`) lands in its error overlay.
for hypr_file in looknfeel.lua input.lua bindings.lua monitors.lua autostart.lua hyprland.lua; do
  ensure_readable_file "$CONFIG_DIR/hypr/$hypr_file" "$CURRENT_USER" || true
done
unset hypr_file

if [[ -f "$REPO_DIR/hypr/hyprland-preview-share-picker.css" ]]; then
  cp "$REPO_DIR/hypr/hyprland-preview-share-picker.css" "$CONFIG_DIR/hypr/hyprland-preview-share-picker.css" 2>/dev/null || true
fi

# Releases before the Lua config shipped a hyprland.conf. Hyprland ignores it
# while hyprland.lua exists, but it looks like a live config, so drop it when
# it is clearly ours.
legacy_hypr_conf="$CONFIG_DIR/hypr/hyprland.conf"
if [[ -f $legacy_hypr_conf ]] && grep -qF 'Virtual☆Paradise Hyprland Config' "$legacy_hypr_conf"; then
  if [[ -f "$CONFIG_DIR/hypr/hyprland.lua" ]]; then
    rm -f "$legacy_hypr_conf"
    log_sub "Removed the legacy hyprland.conf (Omarchy loads hyprland.lua)"
  else
    log_warn "Keeping $legacy_hypr_conf: it is the only Hyprland config on this machine."
  fi
fi

# 5.8 Fcitx5 Vietnamese input method (Unikey)
CONFIGURE_FCITX_UNIKEY

# ------------------------------------------------------------------------------
# 6. Helper scripts, the uninstaller and the plugin updater
# ------------------------------------------------------------------------------
log_step "6" "$TOTAL_STEPS" "Installing binaries & CLI helper tools to $LOCAL_BIN..."

# Names older releases placed in ~/.local/bin. sync_tree merges, so a script
# the repository dropped would otherwise keep answering to its old name; the
# omarchy-* wrappers would even shadow Omarchy's own commands.
rm -rf "$LOCAL_BIN/__pycache__"
rm -f \
  "$LOCAL_BIN"/omarchy-{agent,launch-terminal,system-logout,system-reboot,system-shutdown} \
  "$LOCAL_BIN"/{agy-offline,agy-local,paradise_agent.py,paradise-agent,offline-agent} \
  "$LOCAL_BIN"/{widgets.sh,rice,Miku_missing.mp4,Miku_missing.gif,session_splash.qml} \
  "$LOCAL_BIN"/{format-docx-vn.py,format-docx,vn-docx,logout_splash.qml,memory_detail_notify.sh} \
  "$LOCAL_BIN"/{toggle_btop.sh,vp-effects.sh,ambient_glitch.qml,scanline_overlay.qml} \
  "$LOCAL_BIN"/{vp_death_daemon.sh,vp_death_daemon.qml,vp-login-art.sh,vp-plymouth-art.sh} \
  "$LOCAL_BIN"/toggle_live_wallpaper.sh \
  2>/dev/null || true

if [[ -d "$REPO_DIR/bin" ]]; then
  sync_tree "$REPO_DIR/bin" "$LOCAL_BIN"
  chmod +x "$LOCAL_BIN"/*.sh "$LOCAL_BIN"/*.py "$LOCAL_BIN"/momoisay "$LOCAL_BIN"/momoisay.real 2>/dev/null || true
  ln -nsf "$LOCAL_BIN/paradise_banner.sh" "$LOCAL_BIN/paradise-banner"
  ln -nsf "$LOCAL_BIN/virtual_matrix.py" "$LOCAL_BIN/virtual_matrix"
  ln -nsf "$LOCAL_BIN/cast_screen.sh" "$LOCAL_BIN/cast-screen"
  ln -nsf "$LOCAL_BIN/vp-diagnose.sh" "$LOCAL_BIN/paradise-diagnose"

  # Artwork the glitch curtains and the session splash read next to their
  # QML: the cyber still, the film noise and the scanlines.
  for splash_asset in "assets/session_base.png" "assets/scanlines.png" \
                      "plugins/window-death/noise.jpg" "assets/Glitch.jpg"; do
    [[ -f "$REPO_DIR/$splash_asset" ]] \
      && cp -f "$REPO_DIR/$splash_asset" "$LOCAL_BIN/${splash_asset##*/}" 2>/dev/null || true
  done
  unset splash_asset

  # Self-contained uninstaller: the file in ~/.local/bin is only a wrapper.
  # The real script runs from the theme's data directory, where the libs and
  # payload it needs are mirrored next to it, so it can restore the shell
  # config and remove the legacy login themes even when the repository is gone.
  for payload in lib hypr fastfetch micro plugins bin overrides shell; do
    sync_tree "$REPO_DIR/$payload" "$VP_DATA_DIR/$payload" mirror
  done
  unset payload
  cp "$REPO_DIR/uninstall.sh" "$VP_DATA_DIR/uninstall.sh"
  chmod +x "$VP_DATA_DIR/uninstall.sh"
  rm -rf "$VP_DATA_DIR/plymouth"
  cat > "$LOCAL_BIN/uninstall-virtual-paradise" <<EOF
#!/usr/bin/env bash
# Wrapper: the self-contained uninstaller lives in the theme data directory.
exec "$VP_DATA_DIR/uninstall.sh" "\$@"
EOF
  chmod +x "$LOCAL_BIN/uninstall-virtual-paradise"
  log_sub "Installed helper tools (rice_layout, momoisay, transition, paradise-banner, ...)"
fi

# The installed updater, the theme hook and the post-update hook run without
# the repository, so the shared libraries they source sit flat in the data
# directory as well.
if [[ -f "$REPO_DIR/bin/update-plugins.sh" ]]; then
  mkdir -p "$VP_DATA_DIR"
  for shared_lib in plugin-overrides.sh lock.sh shell-layout.sh omarchy-env.sh; do
    cp "$REPO_DIR/lib/$shared_lib" "$VP_DATA_DIR/$shared_lib"
  done
  unset shared_lib
  ln -nsf "$LOCAL_BIN/update-plugins.sh" "$LOCAL_BIN/paradise-plugin-update"
  log_sub "Installed plugin updater (paradise-plugin-update --check | --apply | --rollback | --status)"

  # Record the revisions that just landed: `omarchy plugin add` clones
  # upstream HEAD, so pinning gives --rollback a known-good target.
  if [[ -n "${CURRENT_USER:-}" ]] && command -v git &>/dev/null; then
    if RUN_AS_INSTALL_USER "$LOCAL_BIN/paradise-plugin-update" --pin >/dev/null 2>&1; then
      log_sub "Pinned installed plugin revisions"
    else
      log_warn "Could not pin plugin revisions; run 'paradise-plugin-update --pin' later."
    fi
  fi
fi

# ------------------------------------------------------------------------------
# 7. Component themes (Cava, btop, fastfetch, Micro, Yazi, Bat, tmux, GTK, Qt)
# ------------------------------------------------------------------------------
log_step "7" "$TOTAL_STEPS" "Installing Cava, Btop, Fastfetch, Micro, Yazi, Bat & tmux theme profiles..."

# Copy a config the user may already have, keeping their original once as
# <file>.paradise.bak so uninstall.sh can put it back.
install_with_backup() {
  local src="$1" dst="$2"
  [[ -f $src ]] || return 0
  mkdir -p "$(dirname "$dst")"
  if [[ -f $dst && ! -f "$dst.paradise.bak" ]] && ! cmp -s "$src" "$dst"; then
    cp "$dst" "$dst.paradise.bak" 2>/dev/null || true
  fi
  cp "$src" "$dst"
}

[[ -f "$REPO_DIR/cava/config" ]] && cp "$REPO_DIR/cava/config" "$CONFIG_DIR/cava/config"
[[ -f "$REPO_DIR/cava/config_bar" ]] && cp "$REPO_DIR/cava/config_bar" "$CONFIG_DIR/cava/config_bar"
[[ -f "$REPO_DIR/theme/btop.theme" ]] \
  && cp "$REPO_DIR/theme/btop.theme" "$CONFIG_DIR/btop/themes/virtual-paradise.theme"

# fastfetch only reads config.jsonc; virtual-paradise.jsonc is the source the
# theme hook re-applies on every switch.
if [[ -d "$REPO_DIR/fastfetch" ]]; then
  cp -R "$REPO_DIR/fastfetch"/. "$CONFIG_DIR/fastfetch/"
  install_with_backup "$CONFIG_DIR/fastfetch/virtual-paradise.jsonc" "$CONFIG_DIR/fastfetch/config.jsonc"
fi

install_with_backup "$REPO_DIR/micro/settings.json" "$CONFIG_DIR/micro/settings.json"
[[ -d "$REPO_DIR/micro/colorschemes" ]] \
  && cp -R "$REPO_DIR/micro/colorschemes"/. "$CONFIG_DIR/micro/colorschemes/"

install_with_backup "$REPO_DIR/config/yazi/theme.toml" "$CONFIG_DIR/yazi/theme.toml"

# Bat: the theme file is additive; the cache rebuild is what makes bat see it.
if [[ -d "$REPO_DIR/config/bat/themes" ]]; then
  mkdir -p "$CONFIG_DIR/bat/themes"
  cp -R "$REPO_DIR/config/bat/themes"/. "$CONFIG_DIR/bat/themes/" 2>/dev/null || true
  command -v bat >/dev/null 2>&1 && RUN_AS_INSTALL_USER bat cache --build >/dev/null 2>&1 || true
fi

# tmux: install the palette and source it from the user's tmux.conf behind a
# marker, so uninstall can strip it again. Omarchy's own tmux.conf keeps its
# ANSI colours; this only adds the status bar palette.
if [[ -f "$REPO_DIR/config/tmux/paradise.conf" ]]; then
  mkdir -p "$CONFIG_DIR/tmux"
  cp "$REPO_DIR/config/tmux/paradise.conf" "$CONFIG_DIR/tmux/paradise.conf"
  if [[ -f "$CONFIG_DIR/tmux/tmux.conf" ]] \
    && ! grep -q 'Virtual☆Paradise tmux theme' "$CONFIG_DIR/tmux/tmux.conf"; then
    [[ -f "$CONFIG_DIR/tmux/tmux.conf.paradise.bak" ]] \
      || cp "$CONFIG_DIR/tmux/tmux.conf" "$CONFIG_DIR/tmux/tmux.conf.paradise.bak" 2>/dev/null || true
    printf '\n# Virtual☆Paradise tmux theme (managed by install.sh; remove this block to opt out)\nsource-file %s\n' \
      "$CONFIG_DIR/tmux/paradise.conf" >> "$CONFIG_DIR/tmux/tmux.conf"
  fi
fi

# GTK 3/4 (Nautilus, dialogs, libadwaita). The pre-theme CSS is kept as
# gtk.css.bak_default for the theme hook and the uninstaller.
if [[ -f "$REPO_DIR/config/gtk.css" ]]; then
  for gtk_dir in gtk-4.0 gtk-3.0; do
    mkdir -p "$CONFIG_DIR/$gtk_dir"
    if [[ -f "$CONFIG_DIR/$gtk_dir/gtk.css" && ! -f "$CONFIG_DIR/$gtk_dir/gtk.css.bak_default" ]]; then
      cp "$CONFIG_DIR/$gtk_dir/gtk.css" "$CONFIG_DIR/$gtk_dir/gtk.css.bak_default" 2>/dev/null || true
    fi
    cp "$REPO_DIR/config/gtk.css" "$CONFIG_DIR/$gtk_dir/gtk.css"
  done
  unset gtk_dir
fi
# The Tela icon set is applied by the theme hook: Omarchy 4.6 resets GNOME's
# icon theme to Adwaita on every theme switch, and the hook runs after that.

# Optional qt6ct colour scheme, for machines that switch Qt to qt6ct.
if [[ -f "$REPO_DIR/config/qt6ct/colors/VirtualParadise.conf" ]]; then
  mkdir -p "$CONFIG_DIR/qt6ct/colors"
  cp "$REPO_DIR/config/qt6ct/colors/VirtualParadise.conf" "$CONFIG_DIR/qt6ct/colors/VirtualParadise.conf"
fi

# UI sounds (login, lock, unlock, error, notify), played by vp-sound.sh.
if [[ -d "$REPO_DIR/sounds" ]]; then
  mkdir -p "$HOME/.local/share/sounds/virtual-paradise"
  cp "$REPO_DIR/sounds"/*.oga "$HOME/.local/share/sounds/virtual-paradise/" 2>/dev/null || true
fi
log_sub "Component themes installed (Cava, Btop, Fastfetch, Micro, Yazi, Bat, tmux, GTK/Nautilus, Qt)"

# ------------------------------------------------------------------------------
# 8. The Omarchy theme, wallpapers, hooks & systemd units
# ------------------------------------------------------------------------------
log_step "8" "$TOTAL_STEPS" "Installing theme assets, live wallpapers & hooks..."
THEME_DEST="$CONFIG_DIR/omarchy/themes/$THEME_NAME"
if [[ "$REPO_DIR" != "$THEME_DEST" ]]; then
  # Only what the theme itself needs. theme/ and config/terminal|editor are
  # flattened into the root below; config/ (GTK, Yazi, Bat, tmux) and
  # overrides/ are read back by the theme-set hook. Everything installed to
  # its own place stays out.
  #
  # backgrounds/ is excluded on purpose: ~160 MB of video. Omarchy stages the
  # whole theme directory on every theme switch (that took over 15 s), and it
  # scans ~/.config/omarchy/backgrounds/<theme>/ for wallpapers anyway.
  #
  # One list feeds both the rsync excludes and the cleanup: --exclude also
  # stops pruning a copy an earlier run placed, so the two must agree.
  THEME_STRIP=(
    .git .github .githooks .gitignore
    tests tools docs backgrounds sounds assets
    install.sh uninstall.sh README.md README.vi.md ROADMAP.md CHANGELOG.md
    CONTRIBUTING.md KEYBINDINGS.md SECURITY.md LICENSE VERSION
    plugins bars bin lib shell systemd sddm plymouth micro cava fastfetch
  )
  strip_args=()
  for item in "${THEME_STRIP[@]}"; do strip_args+=(--exclude="$item"); done

  # Copy without --delete: a file the user drops into the theme directory must
  # survive a reinstall; theme files removed upstream are pruned through the
  # manifest. A failure here is reported: it is the step that delivers the
  # theme.
  if ! sync_manifest "$REPO_DIR" "$THEME_DEST" "${strip_args[@]}"; then
    log_warn "Theme copy failed. The theme may be incomplete — re-run the installer."
  fi
  for item in "${THEME_STRIP[@]}"; do
    rm -rf "${THEME_DEST:?}/$item"
  done
  unset item strip_args
  find "$THEME_DEST" \( -name '__pycache__' -o -name '*.pyc' \) -prune -exec rm -rf {} + 2>/dev/null || true

  # A fresh install replaces the theme files with the repository's originals,
  # so the variant switcher's palette baseline goes with them.
  rm -rf "$VP_HOME_STATE/theme-variant-orig"
  rm -f "$VP_HOME_STATE/current_variant" "$VP_HOME_STATE/theme-variant-map"
fi

# Omarchy reads the theme files from the theme root: flatten theme/,
# config/terminal and config/editor there. A theme file Omarchy can generate
# itself is not shipped; Omarchy renders it from colors.toml.
for flat_dir in theme config/terminal config/editor; do
  [[ -d "$THEME_DEST/$flat_dir" ]] && cp -R "$THEME_DEST/$flat_dir"/. "$THEME_DEST/" 2>/dev/null || true
done
unset flat_dir
[[ -f "$THEME_DEST/hypr/hyprland-preview-share-picker.css" ]] \
  && cp "$THEME_DEST/hypr/hyprland-preview-share-picker.css" "$THEME_DEST/" 2>/dev/null || true
# Files 1.x flattened into the root that Omarchy 4.6 now generates (or never
# read): left behind, they would override the generated copies forever.
# (assets/ is in THEME_STRIP above, which only runs outside a checkout.)
rm -f "$THEME_DEST"/{chromium.theme,keyboard.rgb,icons.theme,colors.css,unlock.png,preview-unlock.png}
rm -rf "$THEME_DEST/plugins/media"
log_sub "Flattened theme/, config/terminal and config/editor into the Omarchy theme root"

# A preview image keeps the theme picker off the slow path (it would otherwise
# render the first wallpaper it finds).
[[ -f "$REPO_DIR/assets/Glitch.jpg" ]] \
  && cp -f "$REPO_DIR/assets/Glitch.jpg" "$THEME_DEST/preview.jpg" 2>/dev/null || true

# The wallpapers live outside the theme directory (see above). Copy without
# --delete: a user's own wallpaper here must survive a reinstall.
WALLPAPER_DEST="$CONFIG_DIR/omarchy/backgrounds/$THEME_NAME"
if [[ -d "$REPO_DIR/backgrounds" ]]; then
  mkdir -p "$WALLPAPER_DEST"
  sync_manifest "$REPO_DIR/backgrounds" "$WALLPAPER_DEST" || true
  log_sub "Installed wallpapers to $WALLPAPER_DEST"
fi

# Theme-set hook: plugin state, overrides, GTK/tool themes, icons and the
# live wallpaper whenever the active theme changes.
if [[ -f "$REPO_DIR/lib/theme-set-hook.sh" ]]; then
  cp "$REPO_DIR/lib/theme-set-hook.sh" "$CONFIG_DIR/omarchy/hooks/theme-set.d/virtual-paradise.sh"
  chmod +x "$CONFIG_DIR/omarchy/hooks/theme-set.d/virtual-paradise.sh"
  log_sub "Installed the theme-set hook for plugin & widget lifecycle management"
fi

# Post-update hook: `omarchy update` runs it as the user after packages and
# migrations. It verifies the island bar, repairs it from the user-owned copy
# when it can, re-applies the overrides and never edits a package-owned file.
if [[ -f "$REPO_DIR/lib/post-update-hook.sh" ]]; then
  cp "$REPO_DIR/lib/post-update-hook.sh" "$CONFIG_DIR/omarchy/hooks/post-update.d/virtual-paradise.sh"
  chmod +x "$CONFIG_DIR/omarchy/hooks/post-update.d/virtual-paradise.sh"
  log_sub "Installed the post-update repair hook (island bar, overrides, shell layout)"
fi

# systemd user units. The plugin check only reports (applying an update
# restarts the shell, so that stays a typed action); the audio watchdog acts
# unattended because the audio panel cannot recover a wedged backend itself.
# The day/night variant changes the desktop behind the user's back, so it is
# installed but left disabled. 1.x also shipped a wallpaper rotation timer;
# with one wallpaper there is nothing to rotate, so it is removed.
if [[ -d "$REPO_DIR/systemd" ]]; then
  mkdir -p "$CONFIG_DIR/systemd/user"
  command -v systemctl &>/dev/null \
    && { systemctl --user disable --now paradise-wallpaper-rotate.timer >/dev/null 2>&1 || true; }
  rm -f "$CONFIG_DIR"/systemd/user/paradise-wallpaper-rotate.{service,timer}
  cp "$REPO_DIR"/systemd/paradise-*.{service,timer} "$CONFIG_DIR/systemd/user/"
  if command -v systemctl &>/dev/null; then
    systemctl --user daemon-reload >/dev/null 2>&1 || true
    for timer in paradise-plugin-check.timer paradise-audio-watchdog.timer; do
      if systemctl --user enable --now "$timer" >/dev/null 2>&1; then
        log_sub "Enabled $timer"
      else
        log_sub "$timer installed but not enabled; enable with: systemctl --user enable --now $timer"
      fi
    done
    unset timer
    log_sub "Day/night variant installed (opt-in, disabled):"
    log_sub "  systemctl --user enable --now paradise-variant-by-time.timer"
  fi
fi

# ------------------------------------------------------------------------------
# 9. The greetd login/boot splash palette
# ------------------------------------------------------------------------------
if [[ $ENABLE_BOOT -eq 1 && $HAVE_SUDO -eq 1 ]]; then
  INSTALL_BOOT_ANIMATIONS || true
else
  log_step "9" "$TOTAL_STEPS" "Login/boot splash setup skipped (requires sudo / --no-boot)"
fi

# ------------------------------------------------------------------------------
# 10. Shell environment (zsh, aliases, banner, terminal error hook)
# ------------------------------------------------------------------------------
log_step "10" "$TOTAL_STEPS" "Configuring shell environment, Search☆Hub, aliases & error shake hooks..."

# 10.1 Oh My Zsh and plugins
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  log_sub "Installing Oh My Zsh framework..."
  git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh" >/dev/null 2>&1 || true
fi
mkdir -p "$HOME/.oh-my-zsh/custom/plugins"
for zsh_plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  [[ -d /usr/share/zsh/plugins/$zsh_plugin ]] \
    && ln -nsf "/usr/share/zsh/plugins/$zsh_plugin" "$HOME/.oh-my-zsh/custom/plugins/$zsh_plugin" 2>/dev/null || true
done
unset zsh_plugin
if [[ ! -d "$HOME/.oh-my-zsh/custom/plugins/zsh-completions" ]]; then
  git clone --depth=1 https://github.com/zsh-users/zsh-completions.git "$HOME/.oh-my-zsh/custom/plugins/zsh-completions" >/dev/null 2>&1 || true
fi

# 10.2 The rice's zshrc
if [[ -f "$REPO_DIR/shell/zshrc" ]]; then
  [[ -f "$HOME/.zshrc" ]] && cp "$HOME/.zshrc" "$HOME/.zshrc.bak.$BACKUP_TIMESTAMP" 2>/dev/null || true
  cp "$REPO_DIR/shell/zshrc" "$HOME/.zshrc"
  log_sub "Synchronized ~/.zshrc"
fi

# Backups are timestamped per run, so repeated installs pile up. The OLDEST
# entry is the user's genuine pre-install state and is always kept; only the
# middle copies (identical post-install snapshots) are trimmed.
prune_backups() (
  local dir="$1" pattern="$2" keep="$3" protect="${4:-}" f n=0 total=0
  # nullglob in a subshell: a non-matching glob must not abort under pipefail.
  shopt -s nullglob
  # shellcheck disable=SC2206  # the glob must expand into the array
  local matches=("$dir"/$pattern)
  (( ${#matches[@]} == 0 )) && return 0
  total=${#matches[@]}
  # Explicit `if` blocks: a false `&&` chain would trip `set -e` mid-loop.
  printf '%s\n' "${matches[@]}" | sort -r | while read -r f; do
    n=$((n + 1))
    if (( n == 1 )); then continue; fi          # newest snapshot
    if (( n == total )); then continue; fi     # original pre-install state
    if [[ -n $protect && $f == "$protect" ]]; then continue; fi  # uninstall target
    if (( n > keep )); then rm -rf "$f"; fi
  done
)
prune_backups "$HOME" ".zshrc.bak.*" 5
[[ -n $HYPR_BAK_DIR ]] && prune_backups "$CONFIG_DIR/hypr" "backup_*" 5 \
  "$(head -n1 "$hypr_state_file" 2>/dev/null || true)"

# 10.3 Default shell: zsh. The path must be listed in /etc/shells verbatim:
# pam_shells compares strings, so /usr/sbin/zsh (a symlink to the same binary)
# is rejected and the login loops with "Authentication error".
if command -v zsh &>/dev/null; then
  LOGIN_SHELL="$(resolve_login_shell)"
  CURRENT_LOGIN_SHELL="$(getent passwd "$CURRENT_USER" 2>/dev/null | cut -d: -f7 || true)"

  if [[ -n $LOGIN_SHELL ]]; then
    if ! grep -qxF "$LOGIN_SHELL" /etc/shells 2>/dev/null; then
      log_sub "Registering ${LOGIN_SHELL} as a login shell..."
      run_privileged sh -c 'grep -qxF "$1" /etc/shells || printf "%s\n" "$1" >> /etc/shells' \
        _ "$LOGIN_SHELL" 2>/dev/null || true
    fi

    if ! grep -qxF "$LOGIN_SHELL" /etc/shells 2>/dev/null; then
      log_warn "Leaving the login shell unchanged: ${LOGIN_SHELL} is not listed in /etc/shells (PAM would reject it)."
    elif [[ "$CURRENT_LOGIN_SHELL" != "$LOGIN_SHELL" ]]; then
      log_sub "Setting default login shell to ${LOGIN_SHELL} for '${CURRENT_USER}'..."
      if run_privileged chsh -s "$LOGIN_SHELL" "$CURRENT_USER" 2>/dev/null; then
        # Remember the first previous shell so uninstall.sh can put it back.
        if [[ -n $CURRENT_LOGIN_SHELL && ! -f "$VP_HOME_STATE/login-shell.previous" ]]; then
          printf '%s\n' "$CURRENT_LOGIN_SHELL" >"$VP_HOME_STATE/login-shell.previous" 2>/dev/null || true
        fi
      else
        log_warn "Could not change the login shell to ${LOGIN_SHELL}."
      fi
    fi

    systemctl --user set-environment SHELL="$LOGIN_SHELL" 2>/dev/null || true
    hyprctl eval "hl.env('SHELL', '$LOGIN_SHELL')" 2>/dev/null || true
  fi
  if [[ -f "$CONFIG_DIR/ghostty/config" ]] && ! grep -q "^command = " "$CONFIG_DIR/ghostty/config"; then
    # Back up before editing in place, so uninstall.sh has something to restore.
    [[ -f "$CONFIG_DIR/ghostty/config.paradise.bak" ]] \
      || cp "$CONFIG_DIR/ghostty/config" "$CONFIG_DIR/ghostty/config.paradise.bak" 2>/dev/null || true
    sed -i '/^# Window/a command = /usr/bin/zsh' "$CONFIG_DIR/ghostty/config" 2>/dev/null || true
  fi
fi

configure_shell_file "$HOME/.bashrc"
configure_shell_file "$HOME/.zshrc"

if command -v zsh &>/dev/null && [[ -f "$HOME/.zshrc" ]]; then
  zsh -c "zcompile ~/.zshrc" 2>/dev/null || true
  log_sub "Compiled ~/.zshrc bytecode cache (~/.zshrc.zwc)"
fi

# ------------------------------------------------------------------------------
# 11. Claude Code and the agent skills
# ------------------------------------------------------------------------------
if [[ $ENABLE_AGENT -eq 1 ]]; then
  INSTALL_AGENT_TOOLKIT
else
  log_step "11" "$TOTAL_STEPS" "Claude Code and the agent skills skipped (--no-agent)"
fi

# ------------------------------------------------------------------------------
# Activation & live reload
# ------------------------------------------------------------------------------
log_info "\n${C_BOLD}${C_PINK}Applying Virtual☆Paradise theme & reloading compositor...${C_RESET}"

# Invalidate the theme picker's preview cache.
rm -rf "$CACHE_DIR/omarchy/theme-selector" 2>/dev/null || true

if command -v omarchy &>/dev/null; then
  # OMARCHY_THEME_WAIT=1: return only after the app retints and the theme hook
  # ran, so the plugin set below is enforced last and the splash check reads
  # the colors this switch wrote.
  RUN_AS_INSTALL_USER env OMARCHY_THEME_WAIT=1 omarchy theme set "$THEME_NAME" 2>/dev/null || true

  if [[ $ENABLE_BOOT -eq 1 && $HAVE_SUDO -eq 1 ]] && omarchy_has_native_splash; then
    REFRESH_NATIVE_SPLASH "$THEME_DEST/colors.toml" || true
  fi

  RUN_AS_INSTALL_USER omarchy theme bg cache 2>/dev/null || true
  RUN_AS_INSTALL_USER omarchy restart shell 2>/dev/null || true

  # The restart can race plugin discovery: enforce the plugin set last.
  ENFORCE_PLUGIN_SET
fi

if command -v hyprctl &>/dev/null; then
  RUN_AS_INSTALL_USER hyprctl reload 2>/dev/null || true
fi

echo -e "\n${C_BOLD}${C_GREEN}✨ Virtual☆Paradise Theme & Rice successfully installed for '${CURRENT_USER}'!${C_RESET}"
echo -e "${C_CYAN}───────────────────────────────────────────────────────────────────${C_RESET}"
echo -e " ${C_BOLD}Useful shortcuts:${C_RESET}"
echo -e "   ${C_GREEN}SUPER + ALT + Q${C_RESET}         ➔ Rice layout (fastfetch, btop, Cava, Matrix)"
echo -e "   ${C_GREEN}SUPER + ALT + C${C_RESET}         ➔ Toggle Cooler Boost"
echo -e "   ${C_GREEN}SUPER + SHIFT + K${C_RESET}       ➔ Cast screen (wireless display)"
echo -e "   ${C_GREEN}SUPER + Q / SUPER + W${C_RESET}   ➔ Close window with the red glitch death"
echo -e "   ${C_GREEN}SUPER + SPACE${C_RESET}           ➔ Omarchy menu ➔ Virtual☆Paradise"
echo -e "   ${C_GREEN}ffa${C_RESET}                     ➔ Fastfetch with the anime Braille logo"
echo -e "${C_CYAN}───────────────────────────────────────────────────────────────────${C_RESET}\n"
