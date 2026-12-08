# Virtual☆Paradise — Roadmap

What each release set out to do, what is known to be missing, and what comes
next. The details of every change are in [CHANGELOG.md](CHANGELOG.md).

---

## 3.1 — One gradient, less surface (shipped)

**Goal:** the theme's look in one place, and nothing that does not earn its keep.

- [x] A four-colour gradient (cyan → green → pink → magenta) with OKLCH bridges,
      declared once in `colors.toml` and drawn by every surface (TC-11, TC-15).
- [x] The gradient turns like the window border: the bar islands always, the
      Omarchy menu, app grid, pickers, popups and lock screen while open (TC-2).
- [x] Cava back on the bar as a theme plugin; the Cooler Boost fan turns.
- [x] The fastfetch logo coloured from the gradient instead of baked bands.
- [x] Paradise Tools and the login intro removed, with every script only they
      used; `~/.local/bin` synced through a manifest.
- [x] Early warning when a newer Omarchy moves under the theme: bar drift and
      plugin validation at install, a self-stopping spinner (TC-22).

## 3.0 — Omarchy's own desktop, no add-ons (shipped)

- [x] The bar rebuilt on Omarchy 4.6's `Bar.qml` with marked island lines,
      installed as a user plugin (TC-2).
- [x] Eleven external plugins, the override layer, the plugin updater, the
      audio watchdog, ten widget forks and screen casting removed.
- [x] Upgrades retire exactly what 2.x installed and re-enable the stock
      plugins it disabled, Omarchy's lock screen among them (TC-17).

## 2.0 — Omarchy 4.6 only (shipped)

- [x] The 4.5 SDDM/Plymouth stack replaced by the greetd splash colours (TC-25).
- [x] The Virtual☆Paradise rows in the one menu file 4.6 reads (TC-10).
- [x] Claude Code and a lean agent skill set as install step 11 (TC-26).

---

## Known limits

- **Window borders keep the Default gradient under other palettes.** The
  border, glow and shadow come from `hypr/looknfeel.lua`, which lives outside
  the theme directory the switcher rewrites. Omarchy's border template does
  follow the palette.
- **Notifications do not turn.** Their layer is always mapped, so there is no
  "open" moment for the spinner to follow.
- **The bar copy needs a rebase when Omarchy changes its bar.** The installer
  says when; until then the copy keeps working, and Omarchy falls back to its
  stock bar if it ever does not load.
- **No screenshots in the README yet.**

## Next

- [ ] Window borders that follow the active palette (read the gradient from
      the theme in `looknfeel.lua`).
- [ ] Rebase `plugins/paradise-bar` on each Omarchy release that changes
      `Bar.qml`, and record it with `tools/check-upstream-drift.py --update`.
- [ ] Screenshots of the bar, a menu and the curtain for the README.
