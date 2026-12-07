#!/usr/bin/env bash
# shellcheck disable=SC2154,SC2034
# SC2154: installer globals are set by install.sh before these run.
# SC2034: variables are read by install.sh, not here.
# ==============================================================================
#  Virtual☆Paradise — boot theme step (greetd splash, or legacy SDDM/Plymouth)
# ==============================================================================
#  Shared by the full install, --boot-only and --sddm-only. Sourced by
#  install.sh after the helper and system libraries.
#
#  Omarchy 4.6 replaced SDDM/Plymouth with greetd and its own splash. There the
#  login screen and shutdown cover take their palette from the active theme's
#  colors.toml (`splash_*` keys) through `omarchy-theme-set-splash`; the artwork
#  and layout stay Omarchy's. Older releases keep the rice's SDDM/Plymouth
#  themes below.
# ==============================================================================

INSTALL_SDDM_THEME() {
  [[ -f "$REPO_DIR/lib/sddm.sh" ]] || return 1
  run_privileged bash -c \
    '. "$1/lib/sddm.sh" && sddm_theme_install "/" "$1"' _ "$REPO_DIR"
}

INSTALL_PLYMOUTH_THEME() {
  [[ -f "$REPO_DIR/lib/plymouth.sh" ]] || return 1
  run_privileged bash -c \
    '. "$1/lib/plymouth.sh" && plymouth_theme_install "/" "$1"' _ "$REPO_DIR"
}

# Omarchy's privileged writer fixes the real path, but its skip check and the
# verification below honour this override, so a throwaway root (tests, a staged
# image) can point at its own copy without reading the host's login colors.
NATIVE_SPLASH_COLORS="${OMARCHY_SPLASH_COLORS_PATH:-/var/lib/omarchy/login/colors}"

# The four lines omarchy-theme-set-splash would publish for a colors.toml,
# resolved exactly the way that command resolves them.
native_splash_expected() {
  local file="$1"
  local background foreground accent error color

  [[ -f $file ]] || return 1

  background="$(RUN_AS_INSTALL_USER omarchy-theme-color --file "$file" splash_background background 2>/dev/null || true)"
  foreground="$(RUN_AS_INSTALL_USER omarchy-theme-color --file "$file" splash_foreground foreground 2>/dev/null || true)"
  accent="$(RUN_AS_INSTALL_USER omarchy-theme-color --file "$file" splash_accent accent 2>/dev/null || true)"
  error="$(RUN_AS_INSTALL_USER omarchy-theme-color --file "$file" splash_error red 2>/dev/null || true)"

  for color in background foreground accent error; do
    local value="${!color}"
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
    # written (a release without the boot splash, an unmounted ESP). The login
    # screen is still themed, so that is a warning rather than a failed step.
    log_warn "The greetd login screen was updated, but the boot-splash credential could not be written."
    return 0
  fi

  log_sub "Omarchy greetd splash updated from ${colors_file:-the active theme}."
  return 0
}

# Remove the 4.5-era assets once the machine runs 4.6: they are unused, and a
# stale theme/drop-in would otherwise survive an update forever. Both remove
# functions are marker-guarded, so nothing a user installed by hand is touched.
REMOVE_LEGACY_BOOT_THEMES() {
  local had_legacy=0 dropin unit
  [[ -e /usr/share/sddm/themes/virtual-paradise ]] && had_legacy=1
  [[ -e /etc/sddm.conf.d/zz-virtual-paradise-theme.conf ]] && had_legacy=1
  [[ -e /usr/share/plymouth/themes/virtual-paradise ]] && had_legacy=1
  for unit in plymouth-poweroff.service plymouth-reboot.service; do
    [[ -e "/etc/systemd/system/$unit.d/override.conf" ]] && had_legacy=1
  done

  if [[ -f "$REPO_DIR/lib/sddm.sh" ]]; then
    run_privileged bash -c \
      '. "$1/lib/sddm.sh" && { sddm_theme_remove "/" && sddm_repair_legacy_theme "/"; }' \
      _ "$REPO_DIR" >/dev/null 2>&1 || true
  fi
  if [[ -f "$REPO_DIR/lib/plymouth.sh" ]]; then
    run_privileged bash -c \
      '. "$1/lib/plymouth.sh" && { plymouth_theme_remove "/" && plymouth_repair_legacy_theme "/"; }' \
      _ "$REPO_DIR" >/dev/null 2>&1 || true
  fi

  for unit in plymouth-poweroff.service plymouth-reboot.service; do
    dropin="/etc/systemd/system/$unit.d/override.conf"
    if [[ -f $dropin && -f "$REPO_DIR/plymouth/override.conf" ]] \
        && cmp -s "$REPO_DIR/plymouth/override.conf" "$dropin"; then
      run_privileged rm -f "$dropin" >/dev/null 2>&1 || true
      run_privileged rmdir "/etc/systemd/system/$unit.d" >/dev/null 2>&1 || true
    fi
  done
  [[ $had_legacy -eq 1 ]] && run_privileged systemctl daemon-reload >/dev/null 2>&1 || true

  if [[ $had_legacy -eq 1 ]]; then
    log_sub "Removed the legacy SDDM/Plymouth assets (Omarchy 4.6 uses greetd and its own splash)."
  fi
  return 0
}

# The 4.6 path. A full install defers the color write until after the theme is
# activated (step 10); --boot-only applies it now; --sddm-only is an alias for
# refreshing the login screen.
INSTALL_NATIVE_SPLASH() {
  local colors_file="${THEME_DEST:-$CONFIG_DIR/omarchy/themes/$THEME_NAME}/colors.toml"

  log_step "9" "$TOTAL_STEPS" "Configuring the Omarchy greetd splash & login screen..."

  if [[ $ENABLE_BOOT -ne 1 ]] || ! run_privileged true; then
    log_warn "Sudo privileges not available. Skipping the system-wide splash setup."
    log_warn "Run 'sudo ./install.sh --boot-only' to refresh the login screen."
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

  # The theme is switched in by step 10; writing here would publish the palette
  # of the theme that happened to be active before this install.
  log_sub "The splash follows the active theme; its colors are applied after activation."
  return 0
}

boot_image_age() {
  run_privileged bash -c '
    for f in /boot/EFI/BOOT/BOOTX64.EFI /boot/EFI/Linux/arch-linux.efi \
             /boot/initramfs-linux.img /boot/initrd.img; do
      [ -e "$f" ] || continue
      echo "$f $(( $(date +%s) - $(stat -c %Y "$f") ))"
      exit 0
    done
    exit 1
  ' 2>/dev/null
}

disable_autologin() {
  if omarchy_has_native_splash; then
    if run_privileged omarchy system login --no-autologin; then
      printf 'Disabled the greetd autologin; the login screen is shown now.\n'
      return 0
    fi
    printf 'Could not disable the greetd autologin.\n' >&2
    return 1
  fi

  local conf="/etc/sddm.conf.d/autologin.conf"
  [[ -f $conf ]] || return 0
  grep -qE '^[[:space:]]*User=' "$conf" || return 0

  run_privileged cp -a "$conf" "$conf.paradise.bak" 2>/dev/null || true
  if run_privileged sed -i \
      -e 's/^\([[:space:]]*User=\)/\;#\1/' \
      -e 's/^\([[:space:]]*Session=\)/\;#\1/' \
      "$conf"; then
    printf 'Disabled the SDDM autologin; the login screen is shown now.\n'
    return 0
  fi
  printf 'Could not disable the SDDM autologin.\n' >&2
  return 1
}

INSTALL_BOOT_ANIMATIONS() {
  if omarchy_has_native_splash; then
    INSTALL_NATIVE_SPLASH
    return
  fi

  log_step "9" "$TOTAL_STEPS" "Configuring Plymouth Boot Animation, SDDM Display Manager & UKI Kernel..."
  local sddm_ok=0 plymouth_ok=0

  if [[ $ENABLE_BOOT -eq 1 ]] && run_privileged true; then
    # 1. SDDM Setup
    #
    # The theme goes into its own directory and is selected with a drop-in;
    # patching /usr/share/sddm/themes/omarchy (owned by omarchy-settings) meant
    # a package update reverted half of it and uninstall.sh had nothing to
    # restore. sddm_theme_install also repairs machines that ran the old
    # in-place patch.
    if INSTALL_SDDM_THEME; then
      sddm_ok=1
      log_sub "Installed SDDM theme 'virtual-paradise' (Omarchy's theme left untouched)"
    else
      log_warn "SDDM theme was not installed; the login screen is unchanged."
    fi

    if [[ $NO_AUTOLOGIN -eq 1 ]]; then
      disable_autologin || true
    fi

    # 2. Plymouth Theme Setup
    #
    # The theme goes into its own directory and is selected by name. The old
    # installer overwrote /usr/share/plymouth/themes/omarchy/omarchy.script and
    # dropped ~330 generated PNGs into that package-owned directory: a package
    # update reverted the animation and uninstall.sh had nothing to restore.
    # plymouth_theme_install also repairs machines that ran the old in-place
    # patch.
    if INSTALL_PLYMOUTH_THEME; then
      plymouth_ok=1
      log_sub "Installed Plymouth theme 'virtual-paradise' (Omarchy's theme left untouched)"
    else
      log_warn "Plymouth theme was not installed; the boot splash is unchanged."
    fi

    # Systemd overrides for instant Plymouth handover (no SDDM delay). These
    # are our own drop-ins; uninstall.sh removes them again.
    run_privileged mkdir -p /etc/systemd/system/plymouth-poweroff.service.d /etc/systemd/system/plymouth-reboot.service.d
    if [[ -f "$REPO_DIR/plymouth/override.conf" ]]; then
      run_privileged cp "$REPO_DIR/plymouth/override.conf" "/etc/systemd/system/plymouth-poweroff.service.d/override.conf"
      run_privileged cp "$REPO_DIR/plymouth/override.conf" "/etc/systemd/system/plymouth-reboot.service.d/override.conf"
      run_privileged systemctl daemon-reload
    fi

    # Rebuild UKI / initramfs
    #
    # Both paths are tried and the output is shown. The old code picked one
    # with an if/elif and threw the output away, so a failing rebuild left
    # the boot image with the previous splash and the installer said nothing:
    # the theme was installed, the machine rebooted, and the splash was
    # exactly the same. The mtime of the boot image is checked afterwards so
    # a silently skipped rebuild cannot pass as a success.
    local rebuild_ok=0
    local image_info image age

    if command -v limine-mkinitcpio &>/dev/null; then
      log_sub "Rebuilding UKI image with limine-mkinitcpio..."
      if run_privileged limine-mkinitcpio; then
        rebuild_ok=1
      else
        log_warn "limine-mkinitcpio failed; falling back to mkinitcpio -P."
      fi
    fi

    if [[ $rebuild_ok -eq 0 ]] && command -v mkinitcpio &>/dev/null; then
      log_sub "Rebuilding initramfs with mkinitcpio -P..."
      if run_privileged mkinitcpio -P; then
        rebuild_ok=1
      else
        log_warn "mkinitcpio -P failed."
      fi
    fi

    if [[ $rebuild_ok -eq 1 ]]; then
      image_info="$(boot_image_age || true)"
      image="${image_info%% *}"
      age="${image_info##* }"
      if [[ -n $image && $image =~ ^/ && $age =~ ^[0-9]+$ && $age -gt 600 ]]; then
        log_warn "The boot image $image was not updated (older than 10 minutes)."
        log_warn "The new splash only shows up after the boot image is rebuilt."
      elif [[ -n $image ]]; then
        log_sub "Boot image rebuilt: $image"
      else
        log_warn "The boot image could not be located after the rebuild."
      fi
    else
      log_warn "The boot image was NOT rebuilt - the old splash stays until it is."
      log_warn "Run 'sudo mkinitcpio -P' (or 'sudo limine-mkinitcpio') by hand, then reboot."
    fi

    # --boot-only promises the boot/login themes; report failure instead of
    # printing success when neither could be installed.
    if [[ $sddm_ok -eq 0 && $plymouth_ok -eq 0 && $BOOT_ONLY -eq 1 ]]; then
      log_warn "Neither the SDDM nor the Plymouth theme could be installed."
      return 1
    fi
  else
    log_warn "Sudo privileges not available. Skipping system-wide Plymouth/SDDM setup."
    log_warn "Run 'sudo ./install.sh --boot-only' to enable boot & shutdown animations."
    return 1
  fi
  return 0
}

