#!/bin/bash
# Virtual☆Paradise — theme-set hook.
#
# Omarchy runs this hook from its own shell whenever the active theme changes;
# $1 is the new theme name. Installed by install.sh to
#   $XDG_CONFIG_HOME/omarchy/hooks/theme-set.d/virtual-paradise.sh
#
# Entering Virtual Paradise: the bar layout (unless the user customised it),
# the overlays, and the GTK/Yazi/Bat/tmux/fastfetch themes and icons Omarchy
# does not manage. Leaving: the same in reverse; a user-customised shell.json
# is kept in both directions.
#
# The hook must not depend on the repository: it sources the copy of
# shell-layout.sh install.sh puts in ~/.local/share/virtual-paradise, and a
# missing copy makes the layout steps no-ops rather than guesses.

set -uo pipefail

CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
THEME_NAME="${1:-}"
VP_DATA="${XDG_DATA_HOME:-$HOME/.local/share}/virtual-paradise"
VP_STATE="${XDG_STATE_HOME:-$HOME/.local/state}/virtual-paradise"

# Run one function from the installed shell-layout rules.
_layout() {
  [[ -f "$VP_DATA/shell-layout.sh" ]] || return 0
  VP_CONFIG_DIR="$CFG" VP_STATE_DIR="$VP_STATE" \
    bash -c '. "$1"; shift; "$@"' _ "$VP_DATA/shell-layout.sh" "$@" 2>/dev/null || true
}

# ---------------------------------------------------------------------------
# 1. Sync Cava visualizer colors to the newly selected theme
# ---------------------------------------------------------------------------
if [[ -x "$HOME/.local/bin/sync_cava_theme.py" ]] && command -v python3 >/dev/null 2>&1; then
  python3 "$HOME/.local/bin/sync_cava_theme.py" "$THEME_NAME" >/dev/null 2>&1 || true
fi

# ---------------------------------------------------------------------------
# 2. Enter / leave Virtual Paradise
# ---------------------------------------------------------------------------
if [[ "$THEME_NAME" == "virtual-paradise" ]]; then
  # ── ENTERING ──────────────────────────────────────────────────────────────

  # 2a. Bar layout (three-way ownership, lib/shell-layout.sh), the plugin
  # state an older release left, and the overlays. Omarchy reloads shell.json
  # by itself, so nothing is restarted here.
  _layout vp_layout_enter >/dev/null
  _layout vp_layout_retire >/dev/null
  _layout vp_overlays on >/dev/null

  # 2c. Fastfetch config. Keep the user's copy so leaving the theme can put it
  # back instead of deleting whatever was there.
  if [[ -f "$CFG/fastfetch/virtual-paradise.jsonc" ]]; then
    if [[ -f "$CFG/fastfetch/config.jsonc" ]] \
      && ! cmp -s "$CFG/fastfetch/virtual-paradise.jsonc" "$CFG/fastfetch/config.jsonc" \
      && [[ ! -f "$CFG/fastfetch/config.jsonc.paradise.bak" ]]; then
      cp "$CFG/fastfetch/config.jsonc" "$CFG/fastfetch/config.jsonc.paradise.bak" 2>/dev/null || true
    fi
    cp "$CFG/fastfetch/virtual-paradise.jsonc" "$CFG/fastfetch/config.jsonc" 2>/dev/null || true
  fi
  # The logo takes the gradient of the palette that just became active.
  if [[ -f "$CFG/fastfetch/logo.mask" && -x "$HOME/.local/bin/vp-fastfetch-logo.py" ]]; then
    python3 "$HOME/.local/bin/vp-fastfetch-logo.py" "$CFG/fastfetch/logo.mask" \
      "$CFG/fastfetch/logo.txt" >/dev/null 2>&1 || true
  fi

  # 2e. GTK styling. Keep the pre-theme CSS so leaving the theme can restore
  # it; a machine where .bak_default was lost must not overwrite the user's
  # file without a backup.
  if [[ -f "$CFG/omarchy/themes/virtual-paradise/config/gtk.css" ]]; then
    for _gtk in gtk-4.0 gtk-3.0; do
      mkdir -p "$CFG/$_gtk"
      if [[ -f "$CFG/$_gtk/gtk.css" && ! -f "$CFG/$_gtk/gtk.css.bak_default" ]] \
        && ! grep -q "Virtual" "$CFG/$_gtk/gtk.css"; then
        cp "$CFG/$_gtk/gtk.css" "$CFG/$_gtk/gtk.css.bak_default" 2>/dev/null || true
      fi
      cp "$CFG/omarchy/themes/virtual-paradise/config/gtk.css" "$CFG/$_gtk/gtk.css" 2>/dev/null || true
    done
    unset _gtk
  fi

  # 2e2. Tool themes that Omarchy does not manage itself: Yazi, Bat and tmux.
  # The theme directory carries the sources; the hook only has to put them
  # back in place and keep the pre-theme copies when the user had their own.
  _vp_tools="$CFG/omarchy/themes/virtual-paradise/config"
  if [[ -f "$_vp_tools/yazi/theme.toml" ]]; then
    mkdir -p "$CFG/yazi"
    if [[ -f "$CFG/yazi/theme.toml" ]] \
      && ! cmp -s "$_vp_tools/yazi/theme.toml" "$CFG/yazi/theme.toml" \
      && [[ ! -f "$CFG/yazi/theme.toml.paradise.bak" ]]; then
      cp "$CFG/yazi/theme.toml" "$CFG/yazi/theme.toml.paradise.bak" 2>/dev/null || true
    fi
    cp "$_vp_tools/yazi/theme.toml" "$CFG/yazi/theme.toml" 2>/dev/null || true
  fi
  # The cache rebuild takes ~0.7 s, so it only runs when the theme changed.
  if [[ -f "$_vp_tools/bat/themes/VirtualParadise.tmTheme" ]] \
    && ! cmp -s "$_vp_tools/bat/themes/VirtualParadise.tmTheme" "$CFG/bat/themes/VirtualParadise.tmTheme"; then
    mkdir -p "$CFG/bat/themes"
    cp "$_vp_tools/bat/themes/VirtualParadise.tmTheme" "$CFG/bat/themes/" 2>/dev/null || true
    command -v bat >/dev/null 2>&1 && bat cache --build >/dev/null 2>&1 || true
  fi
  if [[ -f "$_vp_tools/tmux/paradise.conf" ]]; then
    mkdir -p "$CFG/tmux"
    cp "$_vp_tools/tmux/paradise.conf" "$CFG/tmux/paradise.conf" 2>/dev/null || true
    if [[ -f "$CFG/tmux/tmux.conf" ]] \
      && ! grep -q 'Virtual☆Paradise tmux theme' "$CFG/tmux/tmux.conf"; then
      [[ -f "$CFG/tmux/tmux.conf.paradise.bak" ]] \
        || cp "$CFG/tmux/tmux.conf" "$CFG/tmux/tmux.conf.paradise.bak" 2>/dev/null || true
      printf '\n# Virtual☆Paradise tmux theme (managed by install.sh; remove this block to opt out)\nsource-file %s\n' \
        "$CFG/tmux/paradise.conf" >> "$CFG/tmux/tmux.conf"
    fi
  fi
  unset _vp_tools

  # 2f. Icons. Omarchy 4.6 resets GNOME's icon theme to Adwaita on every
  # theme switch, before this hook runs, so the theme's Tela set is applied
  # here. Leaving the theme needs nothing: the next switch resets it again.
  if command -v gsettings >/dev/null 2>&1 && [[ -n ${DBUS_SESSION_BUS_ADDRESS:-} ]]; then
    for _icons in /usr/share/icons/Tela-circle-dracula-dark "$HOME/.local/share/icons/Tela-circle-dracula-dark"; do
      if [[ -d $_icons ]]; then
        gsettings set org.gnome.desktop.interface icon-theme "Tela-circle-dracula-dark" >/dev/null 2>&1 || true
        break
      fi
    done
    unset _icons
  fi

else
  # ── LEAVING ───────────────────────────────────────────────────────────────

  # 2a. The overlays go; the layout goes back to the stock one when it is
  # still the theme's (below).
  _layout vp_overlays off >/dev/null

  # 2c. Restore the user's Fastfetch config, or remove the theme copy only when
  # it is still byte-identical to what the theme shipped.
  if [[ -f "$CFG/fastfetch/config.jsonc.paradise.bak" ]]; then
    cp "$CFG/fastfetch/config.jsonc.paradise.bak" "$CFG/fastfetch/config.jsonc" 2>/dev/null || true
    rm -f "$CFG/fastfetch/config.jsonc.paradise.bak" 2>/dev/null || true
  elif [[ -f "$CFG/fastfetch/config.jsonc" && -f "$CFG/fastfetch/virtual-paradise.jsonc" ]] \
    && cmp -s "$CFG/fastfetch/config.jsonc" "$CFG/fastfetch/virtual-paradise.jsonc"; then
    rm -f "$CFG/fastfetch/config.jsonc" 2>/dev/null || true
  fi

  # 2d. Restore the pre-theme GTK CSS. Only remove a file still carrying the
  # theme's own styling; a user-edited gtk.css is left in place.
  for _gtk in gtk-4.0 gtk-3.0; do
    if [[ -f "$CFG/$_gtk/gtk.css.bak_default" ]] && ! grep -q "Virtual" "$CFG/$_gtk/gtk.css.bak_default"; then
      cp "$CFG/$_gtk/gtk.css.bak_default" "$CFG/$_gtk/gtk.css" 2>/dev/null || true
    elif [[ -f "$CFG/$_gtk/gtk.css" ]] && grep -q "Virtual" "$CFG/$_gtk/gtk.css"; then
      rm -f "$CFG/$_gtk/gtk.css" 2>/dev/null || true
    fi
  done
  unset _gtk

  # 2e. Restore the tool themes that are not part of the Omarchy theme
  # system: Yazi, Bat and tmux.
  if [[ -f "$CFG/yazi/theme.toml.paradise.bak" ]]; then
    cp "$CFG/yazi/theme.toml.paradise.bak" "$CFG/yazi/theme.toml" 2>/dev/null || true
    rm -f "$CFG/yazi/theme.toml.paradise.bak" 2>/dev/null || true
  else
    rm -f "$CFG/yazi/theme.toml" 2>/dev/null || true
  fi
  if [[ -f "$CFG/bat/themes/VirtualParadise.tmTheme" ]]; then
    rm -f "$CFG/bat/themes/VirtualParadise.tmTheme"
    command -v bat >/dev/null 2>&1 && bat cache --build >/dev/null 2>&1 || true
  fi
  if [[ -f "$CFG/tmux/tmux.conf.paradise.bak" ]]; then
    cp "$CFG/tmux/tmux.conf.paradise.bak" "$CFG/tmux/tmux.conf" 2>/dev/null || true
    rm -f "$CFG/tmux/tmux.conf.paradise.bak" 2>/dev/null || true
  elif [[ -f "$CFG/tmux/tmux.conf" ]]; then
    sed -i '/# Virtual☆Paradise tmux theme (managed by install.sh/,+1d' "$CFG/tmux/tmux.conf" 2>/dev/null || true
  fi
  rm -f "$CFG/tmux/paradise.conf" 2>/dev/null || true

  # 2f. Restore the stock shell layout only if the live file is still the theme
  # layout or the last layout this theme applied. A user edit survives.
  _layout vp_layout_leave >/dev/null
fi
