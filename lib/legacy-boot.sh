#!/usr/bin/env bash
# Virtual☆Paradise — cleanup of the Omarchy 4.5 login/boot themes.
#
# Rice 1.x installed its own SDDM greeter and Plymouth splash. Omarchy 4.6
# replaced both with greetd and its own splash, so 2.x installs neither and
# only removes what an older release left behind. Every removal is guarded by
# the marker the old installer wrote, so a theme the user put there by hand is
# never touched.
#
# Source this file; every function takes the filesystem root as $1 ("/" on a
# real machine, a scratch directory in the test suite) and must run as root on
# a real machine.

VP_LEGACY_SDDM_MARKER="Virtual☆Paradise SDDM theme"
VP_LEGACY_SDDM_CONF_MARKER="Installed by Virtual Paradise"
VP_LEGACY_PLYMOUTH_MARKER="Virtual☆Paradise Plymouth theme"

# The shutdown drop-ins 1.x installed only reordered plymouth-{poweroff,
# reboot} after getty; they are recognised by that exact content.
_vp_legacy_dropin_is_ours() {
  [[ -f $1 ]] || return 1
  [[ "$(grep -v '^[[:space:]]*$' "$1")" == $'[Unit]\nAfter=\nAfter=getty@tty1.service plymouth-start.service' ]]
}

# Whether any 1.x login/boot leftovers exist under $1.
vp_legacy_boot_present() {
  local root="${1%/}" unit
  [[ -e "$root/usr/share/sddm/themes/virtual-paradise" ]] && return 0
  [[ -e "$root/etc/sddm.conf.d/zz-virtual-paradise-theme.conf" ]] && return 0
  [[ -e "$root/usr/share/plymouth/themes/virtual-paradise" ]] && return 0
  [[ -d "$root/var/lib/virtual-paradise" ]] && return 0
  for unit in plymouth-poweroff plymouth-reboot; do
    _vp_legacy_dropin_is_ours "$root/etc/systemd/system/$unit.service.d/override.conf" && return 0
  done
  grep -qsE '^[[:space:]]*Theme[[:space:]]*=[[:space:]]*virtual-paradise[[:space:]]*$' "$root/etc/plymouth/plymouthd.conf" && return 0
  [[ -f "$root/etc/sddm.conf.d/autologin.conf.paradise.bak" ]] && return 0
  return 1
}

# Point plymouthd.conf back at the theme that was active before the rice, or
# drop the Theme= line so Plymouth uses its own default.
_vp_legacy_plymouth_reselect() {
  local root="$1" conf previous
  conf="$root/etc/plymouth/plymouthd.conf"
  [[ -f $conf ]] || return 0
  grep -qE '^[[:space:]]*Theme[[:space:]]*=[[:space:]]*virtual-paradise[[:space:]]*$' "$conf" || return 0

  previous="$(head -n 1 "$root/var/lib/virtual-paradise/plymouth/previous-theme" 2>/dev/null || true)"
  [[ $previous == virtual-paradise ]] && previous=""
  if [[ -n $previous && -d "$root/usr/share/plymouth/themes/$previous" ]]; then
    sed -i -E "s|^[[:space:]]*Theme[[:space:]]*=.*|Theme=$previous|" "$conf"
  elif [[ -d "$root/usr/share/plymouth/themes/omarchy" ]]; then
    sed -i -E 's|^[[:space:]]*Theme[[:space:]]*=.*|Theme=omarchy|' "$conf"
  else
    sed -i '/^[[:space:]]*Theme[[:space:]]*=/d' "$conf"
  fi
}

# Remove every 1.x login/boot leftover under $1. Prints one line per removal.
vp_legacy_boot_cleanup() {
  local root="${1%/}" dir conf unit dropin
  local -i reload=0

  dir="$root/usr/share/sddm/themes/virtual-paradise"
  # The earliest releases wrote no marker; their greeter played the GIF.
  if [[ -d $dir ]] && { grep -qsF "$VP_LEGACY_SDDM_MARKER" "$dir/Main.qml" \
      || grep -qs 'Miku_animated_full\.gif' "$dir/Main.qml"; }; then
    rm -rf "$dir" && printf 'legacy: removed the SDDM theme %s\n' "$dir"
  fi

  conf="$root/etc/sddm.conf.d/zz-virtual-paradise-theme.conf"
  if [[ -f $conf ]] && grep -qsF "$VP_LEGACY_SDDM_CONF_MARKER" "$conf"; then
    rm -f "$conf" && printf 'legacy: removed %s\n' "$conf"
  fi

  # --no-autologin on 4.5 commented the SDDM autologin out and kept the
  # original next to it.
  conf="$root/etc/sddm.conf.d/autologin.conf"
  if [[ -f "$conf.paradise.bak" ]]; then
    if [[ -f $conf ]]; then
      mv -f "$conf.paradise.bak" "$conf" && printf 'legacy: restored %s\n' "$conf"
    else
      rm -f "$conf.paradise.bak"
    fi
  fi

  dir="$root/usr/share/plymouth/themes/virtual-paradise"
  if [[ -d $dir ]] && grep -qsF "$VP_LEGACY_PLYMOUTH_MARKER" "$dir/virtual-paradise.marker"; then
    rm -rf "$dir" && printf 'legacy: removed the Plymouth theme %s\n' "$dir"
  fi
  _vp_legacy_plymouth_reselect "$root"

  for unit in plymouth-poweroff plymouth-reboot; do
    dropin="$root/etc/systemd/system/$unit.service.d/override.conf"
    if _vp_legacy_dropin_is_ours "$dropin"; then
      rm -f "$dropin" && reload=1
      rmdir "${dropin%/*}" 2>/dev/null || true
      printf 'legacy: removed %s\n' "$dropin"
    fi
  done

  rm -rf "$root/var/lib/virtual-paradise" 2>/dev/null || true

  if (( reload == 1 )) && [[ -z ${1%/} ]] && command -v systemctl >/dev/null 2>&1; then
    systemctl daemon-reload >/dev/null 2>&1 || true
  fi
  return 0
}
