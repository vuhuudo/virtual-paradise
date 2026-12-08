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

Virtual☆Paradise 2.x targets Omarchy 4.6 and newer. Before relying on an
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
TC-28 fails when the baseline misses a change.

## No third-party plugins

Every widget on the bar is Omarchy's own or ships in `plugins/`. A new feature
is a theme plugin here, or a change to `theme/shell.toml` when it is only a
look; the installer clones nothing from other plugin repositories. A plugin id
that leaves the theme goes into `VP_RETIRED_OWN` in `lib/shell-layout.sh`, so
an upgrade removes it from disk and from `shell.json`.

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

### Manual UI smoke

With a live Omarchy session, drive the settings panel end to end:

```bash
./tools/ui-smoke.sh --screenshots /tmp/vp-ui
```

It opens Settings, sets an accent, generates a triad, checks undo/redo/reset
through `palette.json`, captures optional screenshots, and restores the palette
and variant on exit. It is intentionally not part of CI.

Compare a run against a saved baseline (crop out the live bar clock):

```bash
# First run saves the baseline; --baseline-auto picks
# <width>x<height>-scale<scale> for the focused monitor
./tools/ui-smoke.sh --baseline-auto /tmp/vp-ui-baseline \
  --crop '1490,50 420x880'

# Later runs compare automatically
./tools/ui-smoke.sh --baseline /tmp/vp-ui-baseline \
  --crop '1490,50 420x880' --threshold 1000
```

`tools/ui-diff.sh BASELINE NEW --crop WxH+X+Y --threshold N` is available for
captures produced with `--screenshots`. The reference 1920×1080 baseline lives
in `tests/golden/1920x1080-scale1/`.
