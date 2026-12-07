#!/usr/bin/env bash
# shellcheck disable=SC2154,SC2034
# SC2154: installer globals are set by install.sh before these run.
# SC2034: variables are read by install.sh, not here.
# ==============================================================================
#  Virtual☆Paradise — plugin install/enable step
# ==============================================================================
#  Synchronises the theme's own plugins, adds the external ones, applies the
#  override layer and enables the widget set. Sourced by install.sh after the
#  helper libraries.
#
#  One plugin set is defined here and enforced twice by install.sh: after the
#  plugins land (step 3) and again after the bar layout is written (step 4),
#  because writing shell.json can reset plugin enablement.
# ==============================================================================

# External plugins the rice uses: "<id>|<git url>|<enable|keep-off>".
# keep-off plugins are cloned but left for the theme hook (or the user) to
# enable; see the notes in ENFORCE_PLUGIN_SET.
VP_EXTERNAL_PLUGINS=(
  "io.github.woogy7.vitals|https://github.com/Woogy7/omarchy-vitals.git|enable"
  "onlyvishesh.power-manager|https://github.com/onlyVishesh/omarchy-power-manager.git|enable"
  "ssupt.audio-control|https://github.com/ssupt/omarchy-audio-control.git|enable"
  "ssupt.bluetooth-audio|https://github.com/ssupt/omarchy-bluetooth-audio.git|enable"
  "io.github.erikburdett.wavebar|https://github.com/ErikBurdett/omarchy-wavebar.git|enable"
  "io.github.tyrichards.workspaces-jap|https://github.com/TyRichards/omarchy-workspaces-jap.git|enable"
  "io.github.randazraik.xray|https://github.com/RandaZraik/omarchy-xray|enable"
  "io.github.grichard99.omaproton-vpn|https://github.com/grichard99/omaproton-vpn|enable"
  "io.github.kristoferlund.webcam|https://github.com/kristoferlund/omarchy-webcam.git|enable"
  "io.github.jeffcortez23.omarchy-projector-cast|https://github.com/JeffCortez23/omarchy-projector-cast.git|enable"
  "io.github.adamcbrewer.voxtype-aura|https://github.com/adamcbrewer/voxtype-aura.git|keep-off"
)

# Plugins an earlier release installed and this one no longer uses:
#  - the repo's own clones of audio/bluetooth/monitor/power/workspaces/media/
#    memory/background, replaced by maintained external plugins (or, for the
#    background, by Omarchy's own video-capable engine);
#  - jankeesvw.notification-center: Omarchy's notification service owns DND
#    and history, and the watcher leaked one inotifywait per shell reload;
#  - crmne.hyprmoncfg: its panel needs the hyprmoncfgd daemon, which the rice
#    never enabled, so it only retried its socket every 750 ms. Omarchy 4.6
#    manages monitors itself (`omarchy hyprland monitor ...`);
#  - cursor-glow: the pointer trail over terminals, dropped in 2.0 as visual
#    noise (hex-spotlight still uses the shared cursor server).
vp_retired_plugins() {
  local name
  for name in audio bluetooth monitor power workspaces media memory background cursor-glow; do
    # A clone the repository still ships (plugins/bluetooth is the fallback
    # when ssupt.bluetooth-audio is missing) is synced, not retired.
    [[ -d "$REPO_DIR/plugins/$name" ]] && continue
    printf '%s\n' "${CURRENT_USER}.${name}"
  done
  printf '%s\n' jankeesvw.notification-center crmne.hyprmoncfg
}

# `omarchy plugin list --json` walks the whole catalogue, so it is read once
# and refreshed only after a clone changed it.
_VP_PLUGIN_LIST=""
vp_plugin_list_refresh() {
  _VP_PLUGIN_LIST="$(RUN_AS_INSTALL_USER omarchy plugin list --json 2>/dev/null || true)"
}

vp_plugin_known() {
  local id="$1"
  [[ -d "$CONFIG_DIR/omarchy/plugins/$id" ]] && return 0
  [[ -n $_VP_PLUGIN_LIST ]] || return 1
  jq -e --arg id "$id" 'any(.[]; .id == $id)' <<<"$_VP_PLUGIN_LIST" >/dev/null 2>&1
}

vp_plugins_enable() {
  local id
  for id in "$@"; do
    RUN_AS_INSTALL_USER omarchy plugin enable "$id" 2>/dev/null || true
  done
}

vp_plugins_disable() {
  local id
  for id in "$@"; do
    RUN_AS_INSTALL_USER omarchy plugin disable "$id" 2>/dev/null || true
  done
}

# Clone every external plugin that is missing. Returns after one refresh of
# the plugin list, so the enable pass below sees the new clones.
vp_add_external_plugins() {
  local entry id url mode added=0
  local -a args
  vp_plugin_list_refresh
  for entry in "${VP_EXTERNAL_PLUGINS[@]}"; do
    IFS='|' read -r id url mode <<<"$entry"
    vp_plugin_known "$id" && continue
    log_sub "Adding external plugin ${id} from git..."
    args=(plugin add "$url" --yes)
    [[ $mode == enable ]] && args+=(--enable)
    RUN_AS_INSTALL_USER omarchy "${args[@]}" 2>/dev/null \
      || log_warn "Could not add ${id}; the stock widget stays in its place."
    added=1
  done
  (( added == 1 )) && vp_plugin_list_refresh
  return 0
}

vp_remove_retired_plugins() {
  local id
  while IFS= read -r id; do
    vp_plugin_known "$id" || continue
    log_sub "Removing retired plugin ${id}..."
    RUN_AS_INSTALL_USER omarchy plugin remove "$id" --yes 2>/dev/null || true
    rm -rf "${CONFIG_DIR:?}/omarchy/plugins/$id"
  done < <(vp_retired_plugins)
  # The retired notification center left orphaned watchers behind.
  pkill -f 'inotifywait.*omarchy/notifications' 2>/dev/null || true
  return 0
}

# The enable/disable state the theme wants while it is active. Every external
# replacement only disables the stock widget once the replacement exists, so a
# failed clone leaves the stock widget on the bar instead of an empty slot.
ENFORCE_PLUGIN_SET() {
  command -v omarchy &>/dev/null || return 0
  local entry id url mode
  vp_plugin_list_refresh

  for entry in "${VP_EXTERNAL_PLUGINS[@]}"; do
    IFS='|' read -r id url mode <<<"$entry"
    [[ $mode == enable ]] && vp_plugin_known "$id" && vp_plugins_enable "$id"
  done

  vp_plugin_known io.github.woogy7.vitals \
    && vp_plugins_disable harshith.system-monitor omarchy.memory
  # Omarchy 4.6's Display panel (brightness, scale, resolution, refresh rate,
  # arrangement) is how monitors are configured; it lives behind Tools.
  vp_plugins_enable omarchy.monitor
  vp_plugin_known onlyvishesh.power-manager && vp_plugins_disable omarchy.power
  vp_plugin_known ssupt.audio-control && vp_plugins_disable omarchy.audio
  # The theme's own Bluetooth widget is only the fallback for bluetooth-audio.
  vp_plugin_known ssupt.bluetooth-audio && vp_plugins_disable "${CURRENT_USER}.bluetooth"
  vp_plugin_known io.github.tyrichards.workspaces-jap && vp_plugins_disable omarchy.workspaces
  # Bluetooth audio lives behind the Tools menu; the stock widget kept
  # reappearing in centerEnd next to it.
  vp_plugins_disable omarchy.bluetooth

  # Voxtype Aura can only report state through the omarchy-voxtype helper.
  if command -v omarchy-voxtype-status >/dev/null 2>&1; then
    vp_plugins_enable io.github.adamcbrewer.voxtype-aura
  else
    vp_plugins_disable io.github.adamcbrewer.voxtype-aura
  fi

  # A separately installed DND plugin would duplicate the control Omarchy's
  # notification service already owns.
  vp_plugins_disable omarchy.dnd omarchy.do-not-disturb "${CURRENT_USER}.dnd"

  if (( BAR_INSTALL_OK == 1 )); then
    vp_plugins_enable "${CURRENT_USER}.island-bar"
    vp_plugins_disable omarchy.bar mscurtescu.island-bar
  else
    # No usable first-party bar: keep the stock one. shell.json may still
    # name the island bar; Omarchy's activeBarId falls back on its own.
    vp_plugins_enable omarchy.bar
  fi

  vp_layout_hide_tools >/dev/null 2>&1 || true
  return 0
}

po_install_island_bar() {
  local src_dir="$REPO_DIR/bars/island-bar"
  local dest_root="/usr/share/omarchy/shell/plugins"
  local dest_dir="$dest_root/${CURRENT_USER}.island-bar"
  local data_dir="$HOME/.local/share/virtual-paradise"
  local repair_dir="$data_dir/island-bar"

  if [[ ! -d "$src_dir" ]]; then
    log_warn "Island Bar sources missing at $src_dir"
    return 1
  fi

  # Render the bundle once into a user-owned repair copy. The post-update hook
  # uses this when the first-party copy is missing; keeping it even when the
  # system copy cannot be written (--user-only, no sudo) means a later repair
  # does not need the repository to still exist.
  mkdir -p "$data_dir" 2>/dev/null || {
    log_warn "Could not create $data_dir — skipping Paradise Island Bar."
    return 1
  }
  local stage
  stage="$(mktemp -d "$data_dir/.island-bar-stage.XXXXXX")" || {
    log_warn "Could not create staging dir — skipping Paradise Island Bar."
    return 1
  }
  : >"$stage/.paradise-files"

  # Every file the bundle ships, rather than a hand-maintained subset: a QML
  # component added to bars/island-bar/ has to reach the deployed copy, or the
  # bar ends up importing a component that is not installed alongside it.
  local src f
  for src in "$src_dir"/*.qml "$src_dir"/*.js "$src_dir"/*.json; do
    [[ -f $src ]] || continue
    f="$(basename "$src")"
    if ! sed "s/__USER__/${CURRENT_USER}/g" "$src" >"$stage/$f" 2>/dev/null; then
      rm -rf "$stage"
      log_warn "Could not render $src"
      return 1
    fi
    printf '%s\n' "$f" >>"$stage/.paradise-files"
  done

  rm -rf "$repair_dir" 2>/dev/null || true
  if ! mv "$stage" "$repair_dir" 2>/dev/null; then
    rm -rf "$stage"
    log_warn "Could not publish the island bar repair copy at $repair_dir."
    return 1
  fi

  # Nothing to do when the first-party copy already matches the repair copy:
  # no sudo prompt and no plugin rescan on a re-run.
  if [[ -d $dest_dir ]] && diff -rq "$repair_dir" "$dest_dir" >/dev/null 2>&1; then
    log_sub "Paradise Island Bar is up to date at $dest_dir"
    return 0
  fi

  if [[ ! -w "$dest_root" ]] && ! run_privileged true; then
    # --user-only or no sudo. An installed copy keeps working even when it is
    # older than the repository; falling back to the stock bar here used to
    # swap the user's bar on every --user-only run.
    if [[ -f "$dest_dir/manifest.json" ]]; then
      log_warn "Paradise Island Bar at $dest_dir is older than this release; re-run with sudo to update it."
      return 0
    fi
    log_warn "Cannot write $dest_root and no sudo available — Paradise Island Bar skipped."
    log_info "  sudo mkdir -p '$dest_dir' && sudo cp -r '$repair_dir'/. '$dest_dir'/"
    log_info "  A repair copy is available at $repair_dir for the post-update hook."
    return 1
  fi

  run_privileged mkdir -p "$dest_dir" 2>/dev/null || {
    log_warn "Could not create $dest_dir — skipping Paradise Island Bar."
    return 1
  }

  # The previous manifest lists the files this theme installed. Files removed
  # upstream are pruned so a stale component cannot keep loading; anything the
  # user added to the directory is not in the list and is left alone.
  local old_files=""
  if [[ -f "$dest_dir/.paradise-files" ]]; then
    old_files="$(cat "$dest_dir/.paradise-files" 2>/dev/null || true)"
  fi

  for src in "$repair_dir"/* "$repair_dir"/.paradise-files; do
    [[ -f $src ]] || continue
    f="$(basename "$src")"
    # -f: a root-owned copy from an older run must not block the write.
    if ! run_privileged cp -f "$src" "$dest_dir/$f" 2>/dev/null; then
      log_warn "Could not write $dest_dir/$f"
      return 1
    fi
  done

  if [[ -n $old_files && -f "$repair_dir/.paradise-files" ]]; then
    while IFS= read -r f; do
      [[ -n $f ]] || continue
      grep -qxF "$f" "$repair_dir/.paradise-files" 2>/dev/null || \
        run_privileged rm -f "$dest_dir/$f" 2>/dev/null || true
    done <<<"$old_files"
  fi

  # The registry only rescans on demand, so ask for one now rather than
  # leaving the shell on the previous bar until the next restart.
  RUN_AS_INSTALL_USER omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
  log_sub "Installed Paradise Island Bar to $dest_dir (repair copy: $repair_dir)"
}

INSTALL_AND_ENABLE_PLUGINS() {
  log_step "3" "$TOTAL_STEPS" "Installing and enabling custom Quickshell plugins for user '$CURRENT_USER'..."

  if command -v omarchy &>/dev/null; then
    vp_plugin_list_refresh
    vp_remove_retired_plugins
    # Omarchy renders video wallpapers itself; the stock background plugin
    # owns the layer again.
    vp_plugins_enable omarchy.background
  fi
  # A burst daemon from a release before the window-death overlay plugin.
  pkill -f 'vp_death_daemon.qml' 2>/dev/null || true

  [[ -d "$REPO_DIR/plugins" ]] || return 0

  local pdir plugin_name target_plugin_id target_dir count=0
  local -a own_ids=()
  for pdir in "$REPO_DIR"/plugins/*/; do
    pdir="${pdir%/}"
    [[ -n "$(find "$pdir" -mindepth 1 -maxdepth 1 -print -quit 2>/dev/null)" ]] || continue
    plugin_name="$(basename "$pdir")"
    target_plugin_id="${CURRENT_USER}.${plugin_name}"
    target_dir="$CONFIG_DIR/omarchy/plugins/$target_plugin_id"

    # Mirror, not merge: a file renamed or dropped upstream must not linger
    # and keep loading next to its replacement.
    sync_tree "$pdir" "$target_dir" mirror

    # Bind the plugin to this user's namespace.
    find "$target_dir" -type f \( -name "*.json" -o -name "*.qml" -o -name "*.js" \) -exec sed -i \
      -e "s/__USER__\./${CURRENT_USER}./g" \
      -e "s/\"id\": \"[^\"]*\.${plugin_name}\"/\"id\": \"${target_plugin_id}\"/g" \
      -e "s/moduleName: \"[^\"]*\.${plugin_name}\"/moduleName: \"${target_plugin_id}\"/g" {} +
    own_ids+=("$target_plugin_id")
    count=$((count + 1))
  done
  log_sub "Synchronized and calibrated ${count} plugins for '${CURRENT_USER}'"

  command -v omarchy &>/dev/null || return 0

  RUN_AS_INSTALL_USER omarchy-shell shell rescanPlugins 2>/dev/null || true
  vp_plugins_enable "${own_ids[@]}"
  log_sub "Enabled all ${#own_ids[@]} Virtual Paradise plugins in Omarchy shell"

  vp_add_external_plugins

  # Paradise Island Bar is installed as a first-party plugin so it inherits
  # the host ShellRoot: a third-party bar only receives a scoped plugin shell
  # whose service lookups are gated to the bar's own id, which is why
  # service-backed widgets (ssupt.audio-control) resolved null there. A
  # missing bar is a warning, not a fatal error.
  if po_install_island_bar; then
    if enable_plugin_retry "${CURRENT_USER}.island-bar"; then
      BAR_INSTALL_OK=1
    else
      log_warn "Paradise Island Bar could not be enabled: ${LAST_PLUGIN_ERROR:-unknown error}"
    fi
  else
    log_warn "Paradise Island Bar is unavailable; Omarchy will use its bundled bar."
  fi

  # Once every plugin is on disk: patch them all in one pass, then enforce
  # the theme's plugin set.
  po_apply_all
  ENFORCE_PLUGIN_SET
}
