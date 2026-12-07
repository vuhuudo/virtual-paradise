#!/usr/bin/env bash
# shellcheck disable=SC2154,SC2034
# SC2154: installer globals are set by install.sh before these run.
# SC2034: variables are read by install.sh, not here.
# ==============================================================================
#  Virtual☆Paradise — login & boot step (Omarchy 4.6 greetd splash)
# ==============================================================================
#  Omarchy 4.6 draws the login screen, the boot splash and the shutdown cover
#  itself. A theme cannot replace that artwork; it supplies the palette through
#  the `splash_*` keys of colors.toml, which `omarchy-theme-set-splash`
#  publishes to /var/lib/omarchy/login/colors (and the boot credential). This
#  step publishes and verifies those colors, handles --no-autologin and removes
#  the SDDM/Plymouth themes that rice 1.x installed on Omarchy 4.5.
#
#  Sourced by install.sh after the helper libraries.
# ==============================================================================

# Omarchy's privileged writer fixes the real path, but its skip check and the
# verification below honour this override, so a throwaway root (tests, a staged
# image) can point at its own copy without reading the host's login colors.
NATIVE_SPLASH_COLORS="${OMARCHY_SPLASH_COLORS_PATH:-/var/lib/omarchy/login/colors}"

# The four lines omarchy-theme-set-splash would publish for a colors.toml,
# resolved exactly the way that command resolves them.
native_splash_expected() {
  local file="$1"
  local background foreground accent error color value

  [[ -f $file ]] || return 1

  background="$(RUN_AS_INSTALL_USER omarchy-theme-color --file "$file" splash_background background 2>/dev/null || true)"
  foreground="$(RUN_AS_INSTALL_USER omarchy-theme-color --file "$file" splash_foreground foreground 2>/dev/null || true)"
  accent="$(RUN_AS_INSTALL_USER omarchy-theme-color --file "$file" splash_accent accent 2>/dev/null || true)"
  error="$(RUN_AS_INSTALL_USER omarchy-theme-color --file "$file" splash_error red 2>/dev/null || true)"

  for color in background foreground accent error; do
    value="${!color}"
    value="${value#\#}"
    value="${value,,}"
    [[ $value =~ ^[0-9a-f]{6}$ ]] || return 1
    printf -v "$color" '%s' "$value"
  done

  printf 'background=#%s\nforeground=#%s\naccent=#%s\nerror=#%s\n' \
    "$background" "$foreground" "$accent" "$error"
}

# The colors.toml Omarchy currently stages. The splash command reads this same
# theme, so verification compares like with like. `omarchy theme current` prints
# the display name ("Virtual Paradise"), which is not the directory slug, so
# read the staged file (or theme.name + omarchy-theme-dir) instead.
native_splash_current_colors() {
  local state="$HOME/.local/state/omarchy/current"
  local slug dir
  if [[ -f "$state/theme/colors.toml" ]]; then
    printf '%s\n' "$state/theme/colors.toml"
    return 0
  fi
  slug="$(head -n 1 "$state/theme.name" 2>/dev/null || true)"
  [[ -n $slug ]] || return 1
  dir="$(RUN_AS_INSTALL_USER omarchy theme dir "$slug" 2>/dev/null || true)"
  [[ -n $dir && -f "$dir/colors.toml" ]] || return 1
  printf '%s\n' "$dir/colors.toml"
}

# Publish the active theme's splash colors. $1 is the colors.toml to expect;
# when omitted, the current theme's is resolved. The login copy is readable, so
# it can be verified after the privileged writer runs.
REFRESH_NATIVE_SPLASH() {
  local colors_file="${1:-}" expected actual rc=0
  [[ -n $colors_file ]] || colors_file="$(native_splash_current_colors || true)"

  RUN_AS_INSTALL_USER omarchy-theme-set-splash || rc=1

  expected="$(native_splash_expected "$colors_file" 2>/dev/null || true)"
  actual="$(sed '/^#/d' "$NATIVE_SPLASH_COLORS" 2>/dev/null || true)"

  if [[ -n $expected && $actual != "$expected" ]]; then
    log_warn "The greetd splash colors do not match the active theme."
    log_warn "Run 'omarchy theme set virtual-paradise' as $CURRENT_USER and check /var/lib/omarchy/login/colors."
    return 1
  fi

  if (( rc != 0 )); then
    # Omarchy reports a failure when the ESP boot credential could not be
    # written (an unmounted ESP, a machine without the boot splash). The login
    # screen is still themed, so that is a warning rather than a failed step.
    log_warn "The greetd login screen was updated, but the boot-splash credential could not be written."
    return 0
  fi

  log_sub "Omarchy greetd splash updated from ${colors_file:-the active theme}."
  return 0
}

# Remove the SDDM/Plymouth themes an older release installed. Omarchy 4.6 does
# not use them, and a stale Plymouth selection would outlive every update.
REMOVE_LEGACY_BOOT_THEMES() {
  [[ -f "$REPO_DIR/lib/legacy-boot.sh" ]] || return 0
  # shellcheck source=lib/legacy-boot.sh
  . "$REPO_DIR/lib/legacy-boot.sh"
  vp_legacy_boot_present / || return 0

  if run_privileged bash -c '. "$1" && vp_legacy_boot_cleanup /' \
      _ "$REPO_DIR/lib/legacy-boot.sh" >/dev/null 2>&1; then
    log_sub "Removed the SDDM/Plymouth themes left by Virtual☆Paradise 1.x (Omarchy 4.6 uses greetd)."
  else
    log_warn "Could not remove the SDDM/Plymouth themes left by an older release."
  fi
  return 0
}

disable_autologin() {
  if run_privileged omarchy system login --no-autologin; then
    printf 'Disabled the greetd autologin; the login screen is shown now.\n'
    return 0
  fi
  printf 'Could not disable the greetd autologin.\n' >&2
  return 1
}

# Step 9. A full install defers the color write until after the theme is
# activated (the final step); --boot-only applies it now.
INSTALL_BOOT_ANIMATIONS() {
  local colors_file="${THEME_DEST:-$CONFIG_DIR/omarchy/themes/$THEME_NAME}/colors.toml"

  log_step "9" "$TOTAL_STEPS" "Configuring the Omarchy greetd splash & login screen..."

  if ! omarchy_has_native_splash; then
    log_warn "This Omarchy has no greetd splash; the login screen needs Omarchy 4.6 or newer."
    return 1
  fi

  if [[ $ENABLE_BOOT -ne 1 ]] || ! run_privileged true; then
    log_warn "Sudo privileges not available. Skipping the system-wide splash setup."
    log_warn "Run './install.sh --boot-only' with sudo to refresh the login screen."
    return 1
  fi

  REMOVE_LEGACY_BOOT_THEMES

  if [[ $NO_AUTOLOGIN -eq 1 ]]; then
    disable_autologin || true
  fi

  if [[ $BOOT_ONLY -eq 1 ]]; then
    REFRESH_NATIVE_SPLASH "$colors_file" || return 1
    return 0
  fi

  # The theme is switched in at the end of the install; writing here would
  # publish the palette of the theme that happened to be active before it.
  log_sub "The splash follows the active theme; its colors are applied after activation."
  return 0
}
