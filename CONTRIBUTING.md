# Contributing

## Getting the test suite green first

```bash
git config core.hooksPath .githooks   # enables the commit-msg hook, once per clone
./tests/run.sh                        # ~5 minutes, touches nothing outside a temp HOME
```

The suite runs the installer and uninstaller against a throwaway `HOME` with a
`PATH` shim directory, so it never writes to your real config, `/usr/share`,
`systemctl` or `pacman`. Anything that reaches the live session has to be in
that shim list too (`tests/lib.sh`): an unshimmed `omarchy-restart-shell` once
quit the developer's real shell mid-run. Add new session commands there before
a test can reach them. `jq` is deliberately *not* shimmed: the omarchy package
depends on it, the code uses it without a fallback, and the suite runs the
real one. If it fails, the failure names the case; run just that
one while iterating:

```bash
./tests/run.sh tc4 tc7
```

`shellcheck` is part of TC-1 when installed. CI installs it, so run it locally
too if you can:

```bash
shellcheck -S warning install.sh uninstall.sh lib/*.sh bin/*.sh tools/*.sh tests/*.sh
# without a system package: uvx --from shellcheck-py shellcheck -S warning ...
```

Virtual☆Paradise 3.x targets Omarchy 4.6 and newer. Before relying on an
Omarchy behaviour, read it in the installed tree (`/usr/share/omarchy`, never
edit it): which files a theme may ship (`omarchy-theme-set`,
`default/themed/*.tpl`), the one menu file the shell reads
(`extensions/omarchy-menu.jsonc`), the plugin ids that exist (`find
/usr/share/omarchy/shell/plugins -name manifest.json`), and the Lua helpers
(`default/hypr/helpers.lua`: `o.bind`, `o.rebind`, `o.window`).

## Commit messages

[Conventional Commits](https://www.conventionalcommits.org/), enforced by
`.githooks/commit-msg`:

```
<type>[(scope)]: <summary>
```

| Type | For |
| :--- | :--- |
| `feat` | new behaviour |
| `fix` | a bug fix |
| `docs` | README and comments only |
| `test` | test suite only |
| `refactor` | no behaviour change |
| `chore` | tooling, dependencies |
| `perf`, `style`, `build`, `ci`, `revert` | the obvious |

Write the body as *why*, not what — the diff already says what. If a change
fixes something subtle, say what broke and what it looked like, because that is
what the next person searches for.

## Keeping the bar in sync with Omarchy

`plugins/paradise-bar` is Omarchy's `plugins/bar/Bar.qml` and `BarModel.js`
plus a few lines marked `VP:` (the islands) and `Island.qml`. An upstream fix
does not reach the copy on its own, so the repo records a hash of the upstream
files at the last review:

```bash
tools/check-upstream-drift.py            # report what changed upstream
tools/check-upstream-drift.py --update   # re-record after rebasing
```

After an Omarchy update that changes the bar: copy the two stock files over
the theme's copies, re-apply the `VP:` lines (`git diff` shows them), and run
the tests. TC-2 fails if the copy changes anything but those added lines, and
TC-22 fails when the baseline misses a change.

Copying the bar is the one place the theme follows Omarchy's code instead of
its interfaces. When Omarchy's bar drifts, the installer and
`./install.sh diagnose` say so, and if the copy ever fails to load, Omarchy's
loader falls back to its stock bar - so a late rebase costs looks, not a
working desktop.

## Adding to the theme

- **A look** goes in `theme/shell.toml` (Omarchy's surfaces), `theme/colors.toml`
  or a component theme under `config/`. A colour used in a gradient should come
  from `gradient` in `colors.toml` (`bin/vp_gradient.py` reads it) rather than
  a hex of its own, so every palette recolours it.
- **A widget or overlay** is a theme plugin in `plugins/<name>/` with
  `__USER__.<name>` as its id; the installer installs every directory there and
  runs `omarchy plugin validate` on it. Put a bar widget in `shell/shell.json`
  and an overlay in `VP_OVERLAYS` (`lib/shell-layout.sh`).
- **A script** goes in `bin/`; it reaches `~/.local/bin` through a manifest, so
  removing it later prunes it from installed machines too.
- **Removing a plugin**: add its name to `VP_RETIRED_OWN` in
  `lib/shell-layout.sh`, and an upgrade removes it from disk and from
  `shell.json`.

There are no third-party plugins: the installer clones nothing from other
plugin repositories, and a feature that needs one is written here instead.

## Two traps this codebase has hit more than once

Worth knowing before you add shell here, because the test suite has caught
both:

- **`set -e -o pipefail` plus a glob that matches nothing aborts the script.**
  A command substitution like `x="$(ls dir/*.bak | head -1)"` returns non-zero
  when the glob is empty. Guard it (`|| true`) or use `shopt -s nullglob` in a
  subshell.
- **Backing up a file that is already ours.** Restore-on-uninstall derives the
  original from a `.bak` sibling. If a second run takes that backup after the
  first run already overwrote the file, the "original" is our own output and
  uninstall restores the rice. Only back up when the file is genuinely the
  user's — see the fcitx5 and `shell-default.json` cases.
