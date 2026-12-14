#!/usr/bin/env bash
# shellcheck disable=SC2154
# SC2154: installer globals are set by install.sh before these run.
# ==============================================================================
#  Virtual☆Paradise — the theme's shell plugins
# ==============================================================================
#  Every plugin here is the theme's own (plugins/*) and lands in
#  ~/.config/omarchy/plugins/<user>.<name>: the Paradise bar, Cava, the CPU
#  temperature pill, Vitals and three overlays. Every other widget on the bar
#  is Omarchy's own, so nothing is fetched from another repository. What 1.x
#  and 2.x installed is retired here; the ids live in lib/shell-layout.sh.
#
#  Sourced by install.sh after the helper libraries.
# ==============================================================================

# Plugins, state and the first-party bar copy an older release left behind.
vp_retire_old_plugins() {
  local id dir removed=0
  while IFS= read -r id; do
    dir="$CONFIG_DIR/omarchy/plugins/$id"
    [[ -e $dir || -L $dir ]] || continue
    rm -rf "$dir"
    removed=$((removed + 1))
  done < <(vp_retired_ids)
  (( removed > 0 )) && log_sub "Removed $removed plugins an older release installed"

  # 2.x's override layer, plugin pins, post-update hook and bar repair copy.
  rm -rf "$VP_STATE_DIR/overrides-backup" "$VP_DATA_DIR/island-bar" "$VP_DATA_DIR/overrides"
  rm -f "$VP_STATE_DIR/overrides.state" "$VP_STATE_DIR/plugin-versions.lock" \
    "$VP_STATE_DIR/current_live_wallpaper" "$VP_DATA_DIR/plugin-overrides.sh" \
    "$VP_STATE_DIR/palette.json" "$VP_STATE_DIR/palette.lock" \
    "$CONFIG_DIR/omarchy/hooks/post-update.d/virtual-paradise.sh"

  # 2.x put its bar in Omarchy's first-party directory (with sudo). A user
  # plugin may not reuse a first-party id, so the 3.0 bar has a new one and
  # the old copy is only clutter.
  local old_bar="/usr/share/omarchy/shell/plugins/${CURRENT_USER}.island-bar"
  if [[ -d $old_bar ]]; then
    if run_privileged rm -rf "$old_bar" 2>/dev/null; then
      log_sub "Removed the 2.x island bar from /usr/share/omarchy"
    else
      log_warn "The unused 2.x bar is still in $old_bar; remove it with: sudo rm -rf '$old_bar'"
    fi
  fi
  return 0
}

INSTALL_THEME_PLUGINS() {
  log_step "3" "$TOTAL_STEPS" "Installing the Paradise bar, its widgets and overlays..."
  vp_retire_old_plugins

  local pdir id target count=0
  for pdir in "$REPO_DIR"/plugins/*/; do
    pdir="${pdir%/}"
    id="${CURRENT_USER}.${pdir##*/}"
    target="$CONFIG_DIR/omarchy/plugins/$id"
    # Mirror, not merge: a file dropped upstream must not keep loading.
    sync_tree "$pdir" "$target" mirror
    find "$target" -type f \( -name '*.json' -o -name '*.qml' -o -name '*.js' \) \
      -exec sed -i "s/__USER__\./${CURRENT_USER}./g" {} +
    # A later Omarchy may change the plugin manifest schema; say so here
    # instead of leaving a plugin that silently never loads.
    if command -v omarchy &>/dev/null \
      && ! RUN_AS_INSTALL_USER omarchy plugin validate "$target" >/dev/null 2>&1; then
      log_warn "This Omarchy does not accept the $id plugin; it will not load. Update Virtual☆Paradise."
    fi
    count=$((count + 1))
  done
  log_sub "Installed $count plugins as ${CURRENT_USER}.*"

  # The Paradise bar is Omarchy's own bar plus marked island lines, copied
  # from the release recorded in tests/fixtures/upstream-hashes.json. When
  # Omarchy's bar has changed since, the copy keeps working until a change
  # breaks it - and then Omarchy falls back to its stock bar on its own.
  if [[ -f "$REPO_DIR/tools/check-upstream-drift.py" ]] \
    && ! python3 "$REPO_DIR/tools/check-upstream-drift.py" >/dev/null 2>&1; then
    log_warn "Omarchy's bar changed since this Virtual☆Paradise release. The Paradise bar"
    log_warn "  still loads; if it ever does not, Omarchy shows its own bar. Update the theme"
    log_warn "  (git pull && ./install.sh) or see CONTRIBUTING.md, \"Keeping the bar in sync\"."
  fi

  # The registry rescans on demand only.
  if command -v omarchy-shell &>/dev/null; then
    RUN_AS_INSTALL_USER omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
  fi
}
