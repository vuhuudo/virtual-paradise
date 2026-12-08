#!/usr/bin/env bash
# Virtual☆Paradise — ownership rules for ~/.config/omarchy/shell.json.
#
# The theme ships a bar layout (shell-paradise.json), but the live shell.json
# belongs to the user. Re-applying the theme on every login used to overwrite
# any layout change the user had made, and leaving the theme overwrote it again
# with the stock layout. Both directions now use a three-way comparison:
#
#   shell-default.json   pristine Omarchy layout, snapshotted once
#   shell-paradise.json  the layout this theme wants
#   shell-layout.applied.json  the last layout this theme actually installed
#   shell.json           the live layout
#
# Apply only when the live file is missing, still the stock default, still the
# previous theme layout, or still the last layout we applied. A file that
# differs from all of those is a user edit and is never overwritten unless the
# caller passes force=1 (install.sh --force-shell-layout). Comparisons use the
# `bar` subtree only; runtime plugin state is merged across a layout write.
#
# Sourced by install.sh, uninstall.sh, the theme-set hook and tests. Defines
# functions only; do not execute it.
#
# Overridable for tests:
#   VP_CONFIG_DIR / CONFIG_DIR / XDG_CONFIG_HOME
#   VP_STATE_DIR / XDG_STATE_HOME
#   VP_SHELL_FORCE=1

# One session-wide lock shared with the theme hook and the updater.
_vp_lock_src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lock.sh"
# shellcheck disable=SC1090,SC1091
[[ -f $_vp_lock_src ]] && . "$_vp_lock_src" 2>/dev/null || true
unset _vp_lock_src

vp_layout_config_dir() {
  printf '%s\n' "${VP_CONFIG_DIR:-${CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}}}"
}

vp_layout_state_dir() {
  printf '%s\n' "${VP_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/virtual-paradise}"
}

vp_layout_live() {
  printf '%s/omarchy/shell.json\n' "$(vp_layout_config_dir)"
}

vp_layout_theme() {
  printf '%s/omarchy/shell-paradise.json\n' "$(vp_layout_config_dir)"
}

vp_layout_default() {
  printf '%s/omarchy/shell-default.json\n' "$(vp_layout_config_dir)"
}

vp_layout_applied() {
  printf '%s/shell-layout.applied.json\n' "$(vp_layout_state_dir)"
}

# True when both files exist and describe the same bar layout.
#
# Omarchy writes runtime plugin state (`plugins`, `disabledPlugins`,
# `cloneSourceRestores`) into the same shell.json as the bar layout. Enabling
# one of the theme's widgets therefore changes the file without touching the
# layout, and a byte comparison would mistake that for a user edit and preserve
# the theme layout forever. Compare the `bar` subtree instead; that is the part
# this theme owns. A malformed or bar-less file is never "equal", so a broken
# file is preserved rather than overwritten.
vp_layout_same() {
  [[ -f $1 && -f $2 ]] || return 1
  local a b
  a="$(jq -S -c '.bar' "$1" 2>/dev/null)" || return 1
  b="$(jq -S -c '.bar' "$2" 2>/dev/null)" || return 1
  [[ -n $a && $a != null && $a == "$b" ]]
}

# True when the live bar is Omarchy's activeBarId fallback rather than a user
# layout. When the Paradise bar cannot load, the host swaps the bar id to
# `omarchy.bar` without asking; that transient state must not be mistaken for a
# customisation and pinned forever.
vp_layout_is_fallback() {
  local live="$1" theme="$2" live_id theme_id
  [[ -f $live && -f $theme ]] || return 1
  live_id="$(jq -r '.bar.id // empty' "$live" 2>/dev/null)" || return 1
  theme_id="$(jq -r '.bar.id // empty' "$theme" 2>/dev/null)" || return 1
  [[ $live_id == omarchy.bar && -n $theme_id && $theme_id != omarchy.bar ]]
}

# True when the live layout carries the signature of the plugin registry
# auto-adding widgets, not a user edit. Enabling a bar widget inserts it into
# its manifest's default section (often centerBegin/centerEnd/tray); the theme
# layout only uses left/center/right, so entries in those sections mean the
# registry scrambled the bar and the theme layout should be re-applied.
vp_layout_autoadd_scrambled() {
  local live="$1" count
  [[ -f $live ]] || return 1
  count="$(jq -r '[(.bar.layout.centerBegin // []), (.bar.layout.centerEnd // []), (.bar.layout.tray // [])] | add | length' "$live" 2>/dev/null)" || return 1
  [[ $count =~ ^[0-9]+$ ]] && (( count > 0 ))
}

# Write `template` to `out`, keeping the runtime plugin lists and any unknown
# top-level keys from `live`. Replacing the whole file would undo a user's
# plugin enable/disable choices every time the theme layout was re-applied.
# Falls back to a plain copy of the template when jq cannot read a file.
vp_layout_merge() {
  local template="$1" live="$2" out="$3"
  [[ -f $template ]] || return 1

  # A missing live file still goes through the same serialiser as a present
  # one: a byte copy here and a merge on the next run would make a second
  # install look like a change although the content is identical.
  if [[ ! -f $live ]]; then
    jq '.' "$template" >"$out" 2>/dev/null && [[ -s $out ]] && return 0
    cp "$template" "$out"
    return 0
  fi

  jq -s '
    .[0] as $new | .[1] as $old
    | $new
    + ($old | with_entries(select(.key as $k | ($new | has($k)) | not)))
    | if (($old | has("plugins")) or ($new | has("plugins")))
      then .plugins = ($old.plugins // $new.plugins) else . end
    | if (($old | has("disabledPlugins")) or ($new | has("disabledPlugins")))
      then .disabledPlugins = ($old.disabledPlugins // $new.disabledPlugins) else . end
    | if (($old | has("cloneSourceRestores")) or ($new | has("cloneSourceRestores")))
      then .cloneSourceRestores = ($old.cloneSourceRestores // $new.cloneSourceRestores) else . end
  ' "$template" "$live" >"$out" 2>/dev/null && [[ -s $out ]] && return 0
  cp "$template" "$out"
}

# Install a freshly rendered theme layout.
#
# $1 = new theme layout file
# $2 = 1 to force, 0/none to respect user edits
# Prints "applied" or "preserved" on stdout.
vp_layout_install_from() {
  local new_layout="$1" force="${2:-0}"
  local live theme default applied old_theme decision
  live="$(vp_layout_live)"
  theme="$(vp_layout_theme)"
  default="$(vp_layout_default)"
  applied="$(vp_layout_applied)"

  [[ -f $new_layout ]] || return 1
  mkdir -p "$(dirname "$theme")" "$(dirname "$applied")" || return 1

  # Keep the previous theme layout long enough to recognise a re-install over
  # our own previous output. Without this, the first re-install after an
  # upgrade would look like a user edit and be preserved forever.
  old_theme="$(mktemp)" || return 1
  if [[ -f $theme ]]; then
    cp "$theme" "$old_theme" 2>/dev/null || true
  fi

  decision="preserved"
  if [[ $force == 1 || ${VP_SHELL_FORCE:-0} == 1 ]]; then
    decision="applied"
  elif [[ ! -f $live ]]; then
    decision="applied"
  elif vp_layout_same "$live" "$default"; then
    decision="applied"
  elif [[ -s $old_theme ]] && vp_layout_same "$live" "$old_theme"; then
    decision="applied"
  elif vp_layout_same "$live" "$applied"; then
    decision="applied"
  elif vp_layout_is_fallback "$live" "$new_layout"; then
    # Omarchy swapped the bar id to its stock fallback because the first-party
    # bar was temporarily unavailable. That is not a user edit; the installer
    # is about to restore the bar and the theme layout.
    decision="applied"
  elif vp_layout_autoadd_scrambled "$live"; then
    # The plugin registry auto-added widgets into the stock sections while
    # plugins were being enabled. That is a broken bar, not a user edit.
    decision="applied"
  elif vp_layout_names_retired "$live"; then
    # An older release's layout: its widgets are gone, so is the edit.
    decision="applied"
  fi

  if ! cp "$new_layout" "$theme"; then
    rm -f "$old_theme"
    return 1
  fi

  if [[ $decision == applied ]]; then
    local merged
    merged="$(mktemp "$(dirname "$live")/.shell.json.XXXXXX")" || {
      rm -f "$old_theme"
      return 1
    }
    if ! vp_layout_merge "$new_layout" "$live" "$merged"; then
      rm -f "$old_theme" "$merged"
      return 1
    fi
    if ! mv -f "$merged" "$live"; then
      rm -f "$old_theme" "$merged"
      return 1
    fi
    cp "$live" "$applied" 2>/dev/null || true
    rm -f "$merged"
  fi

  rm -f "$old_theme"
  printf '%s\n' "$decision"
}

# Called when the theme becomes active. Prints "applied", "already" or
# "preserved". "already" means the live file is already the theme layout; the
# applied marker is still refreshed.
_vp_layout_enter_unlocked() {
  local live theme default applied merged
  live="$(vp_layout_live)"
  theme="$(vp_layout_theme)"
  default="$(vp_layout_default)"
  applied="$(vp_layout_applied)"

  [[ -f $theme ]] || {
    printf 'preserved\n'
    return 0
  }

  if [[ -f $live ]] \
    && ! vp_layout_same "$live" "$default" \
    && ! vp_layout_same "$live" "$theme" \
    && ! vp_layout_same "$live" "$applied" \
    && ! vp_layout_is_fallback "$live" "$theme" \
    && ! vp_layout_names_retired "$live"; then
    printf 'preserved\n'
    return 0
  fi

  if vp_layout_same "$live" "$theme"; then
    merged="$(mktemp)" || return 1
    if vp_layout_merge "$theme" "$live" "$merged"; then
      mkdir -p "$(dirname "$applied")" 2>/dev/null || true
      cp "$merged" "$applied" 2>/dev/null || true
    fi
    rm -f "$merged"
    printf 'already\n'
    return 0
  fi

  merged="$(mktemp "$(dirname "$live")/.shell.json.XXXXXX")" || return 1
  if ! vp_layout_merge "$theme" "$live" "$merged"; then
    rm -f "$merged"
    return 1
  fi
  if ! mv -f "$merged" "$live"; then
    rm -f "$merged"
    return 1
  fi
  mkdir -p "$(dirname "$applied")" 2>/dev/null || true
  cp "$live" "$applied" 2>/dev/null || true
  rm -f "$merged"
  printf 'applied\n'
}

# Called when another theme becomes active. Prints "restored", "already" or
# "preserved". Only a layout this theme owns is replaced by the stock default;
# a user-customised layout survives a theme switch.
#
# $1 = 1 to restore the stock file even when the bar already matches. The
# uninstaller uses this so the theme's plugin lists cannot survive a removal.
# Theme switches use the default and let the plugin hook set the final state.
_vp_layout_leave_unlocked() {
  local force_restore="${1:-0}"
  local live theme default applied
  live="$(vp_layout_live)"
  theme="$(vp_layout_theme)"
  default="$(vp_layout_default)"
  applied="$(vp_layout_applied)"

  if [[ ! -f $default ]]; then
    printf 'preserved\n'
    return 0
  fi

  if [[ -f $live ]] \
    && ! vp_layout_same "$live" "$default" \
    && ! vp_layout_same "$live" "$applied" \
    && ! vp_layout_same "$live" "$theme" \
    && ! vp_layout_is_fallback "$live" "$theme"; then
    printf 'preserved\n'
    return 0
  fi

  if vp_layout_same "$live" "$default"; then
    if [[ $force_restore == 1 && -f $live ]]; then
      cp "$default" "$live" || return 1
    fi
    rm -f "$applied" 2>/dev/null || true
    printf 'already\n'
    return 0
  fi

  cp "$default" "$live" || return 1
  rm -f "$applied" 2>/dev/null || true
  printf 'restored\n'
}

# Serialise layout writes between the installer, the uninstaller and the
# theme hook: a theme switch and an install must not replace shell.json at the
# same moment.
vp_layout_enter() {
  if declare -F vp_lock >/dev/null 2>&1; then vp_lock || true; fi
  _vp_layout_enter_unlocked "$@"
  local rc=$?
  if declare -F vp_unlock >/dev/null 2>&1; then vp_unlock || true; fi
  return $rc
}

vp_layout_leave() {
  if declare -F vp_lock >/dev/null 2>&1; then vp_lock || true; fi
  _vp_layout_leave_unlocked "$@"
  local rc=$?
  if declare -F vp_unlock >/dev/null 2>&1; then vp_unlock || true; fi
  return $rc
}

# ---------------------------------------------------------------------------
# Plugin state the theme owns inside shell.json
# ---------------------------------------------------------------------------
# Overlays the theme runs while it is active. A third-party non-bar plugin is
# only loaded when it is listed in `plugins`.
VP_OVERLAYS=(edge-glow hex-spotlight window-death)

# What older releases left in shell.json: their own forks, the external
# plugins 2.x installed, Paradise Tools (gone in 3.1), and the stock plugins
# they switched off in favour of those (omarchy.lock among them: left disabled, the session would
# have no lock screen).
VP_RETIRED_OWN=(active-window audio background bluetooth clock cursor-glow dnd
  indicators island-bar lock media memory menu microphone monitor network power
  system-update tools weather workspaces)
VP_RETIRED_EXTERNAL=(io.github.woogy7.vitals onlyvishesh.power-manager
  ssupt.audio-control ssupt.bluetooth-audio io.github.erikburdett.wavebar
  io.github.tyrichards.workspaces-jap io.github.randazraik.xray
  io.github.grichard99.omaproton-vpn io.github.kristoferlund.webcam
  io.github.jeffcortez23.omarchy-projector-cast io.github.adamcbrewer.voxtype-aura
  jankeesvw.notification-center crmne.hyprmoncfg)
VP_RESTORED_STOCK=(omarchy.lock omarchy.audio omarchy.bluetooth omarchy.background
  omarchy.workspaces omarchy.power omarchy.media omarchy.memory omarchy.elsewhen
  omarchy.clock omarchy.weather omarchy.indicators omarchy.active-window
  omarchy.menu omarchy.system-update omarchy.network omarchy.microphone
  omarchy.monitor omarchy.bar)

vp_user() { printf '%s\n' "${CURRENT_USER:-${USER:-$(id -un)}}"; }

# Every retired plugin id, one per line.
vp_retired_ids() {
  local u name
  u="$(vp_user)"
  for name in "${VP_RETIRED_OWN[@]}"; do printf '%s.%s\n' "$u" "$name"; done
  printf '%s\n' "${VP_RETIRED_EXTERNAL[@]}"
}

# True when the bar in a layout file still names a retired plugin.
vp_layout_names_retired() {
  local gone
  [[ -f $1 ]] || return 1
  gone="$(vp_retired_ids | jq -R . | jq -s -c .)"
  jq -e --argjson gone "$gone" '
    [(.bar.id // ""), ((.bar.layout // {}) | .[]? | .[]? | if type == "object" then .id else . end)]
    | any(.[]; . as $i | $gone | index($i))' "$1" >/dev/null 2>&1
}

# Rewrite shell.json through a jq filter; the file is replaced only when the
# result differs, because every write makes the shell reload. Prints "changed"
# or "unchanged".
_vp_layout_jq() {
  local live tmp
  live="$(vp_layout_live)"
  [[ -f $live ]] || { printf 'unchanged\n'; return 0; }
  tmp="$(mktemp "$(dirname "$live")/.shell.json.XXXXXX")" || return 1
  if ! jq "$@" "$live" >"$tmp" 2>/dev/null || [[ ! -s $tmp ]]; then
    rm -f "$tmp"
    return 1
  fi
  if [[ "$(jq -S -c . "$tmp")" == "$(jq -S -c . "$live")" ]]; then
    rm -f "$tmp"
    printf 'unchanged\n'
    return 0
  fi
  mv -f "$tmp" "$live" && printf 'changed\n'
}

# Drop the retired plugins everywhere shell.json names them and re-enable the
# stock plugins an older release switched off. Runs whether or not the layout
# is the user's: an orphaned entry or a disabled lock screen is never a choice.
vp_layout_retire() {
  local gone stock bar
  gone="$(vp_retired_ids | jq -R . | jq -s -c .)"
  stock="$(printf '%s\n' "${VP_RESTORED_STOCK[@]}" | jq -R . | jq -s -c .)"
  bar="$(vp_user).paradise-bar"
  _vp_layout_jq --argjson gone "$gone" --argjson stock "$stock" --arg bar "$bar" '
    def kept: select((if type == "object" then .id else . end) as $i | $gone | index($i) | not);
    (if has("plugins") then .plugins |= map(kept) else . end)
    | (if has("disabledPlugins") then .disabledPlugins -= $stock else . end)
    | (if has("cloneSourceRestores") then .cloneSourceRestores -= $gone else . end)
    | (if (.bar.layout | type) == "object"
       then .bar.layout |= with_entries(.value |= (if type == "array" then map(kept) else . end))
       else . end)
    | (if (.bar.id // "") as $id | $gone | index($id) then .bar.id = $bar else . end)'
}

# Add ("on") or remove ("off") the theme overlays in `plugins`.
vp_overlays() {
  local ids u
  u="$(vp_user)"
  ids="$(printf "$u.%s\n" "${VP_OVERLAYS[@]}" | jq -R . | jq -s -c .)"
  if [[ ${1:-on} == on ]]; then
    _vp_layout_jq --argjson ids "$ids" '
      .plugins = ((.plugins // []) + [$ids[] as $id
        | select(any((.plugins // [])[]; (if type == "object" then .id else . end) == $id) | not)
        | {id: $id}])'
  else
    _vp_layout_jq --argjson ids "$ids" '
      if has("plugins") then .plugins |= map(select((if type == "object" then .id else . end) as $i | $ids | index($i) | not)) else . end'
  fi
}
