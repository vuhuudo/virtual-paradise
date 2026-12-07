#!/usr/bin/env bash
# Virtual☆Paradise — entries in the Omarchy menu.
#
# Omarchy 4.6 reads exactly one user extension file,
# ~/.config/omarchy/extensions/omarchy-menu.jsonc, and hot-reloads it. The
# theme's rows live in that file between two marker comments, so the installer
# can refresh them and the uninstaller can take them out again without
# touching anything the user wrote. (Releases before 2.0 wrote a separate
# extensions/paradise.json, which Omarchy never loaded.)
#
# Source this file; it defines functions only. Needs python3.

VP_MENU_BEGIN="// >>> Virtual☆Paradise menu (managed by install.sh; uninstall.sh removes it)"
VP_MENU_END="// <<< Virtual☆Paradise menu"

# _vp_menu_edit <menu file> [fragment]: drop the marked block, then insert the
# fragment (when given) in front of the object's closing brace.
_vp_menu_edit() {
  local file="$1" fragment="${2:-}"
  command -v python3 >/dev/null 2>&1 || return 1
  python3 - "$file" "$fragment" "$VP_MENU_BEGIN" "$VP_MENU_END" <<'PY'
import os, re, sys

path, fragment_path, begin, end = sys.argv[1:5]
try:
    with open(path, encoding="utf-8") as fh:
        text = fh.read()
except FileNotFoundError:
    text = "{\n}\n"

lines = text.split("\n")
out, skipping = [], False
for line in lines:
    stripped = line.strip()
    if stripped == begin:
        skipping = True
        continue
    if skipping:
        if stripped == end:
            skipping = False
        continue
    out.append(line)
text = "\n".join(out)

if fragment_path:
    with open(fragment_path, encoding="utf-8") as fh:
        rows = [r.rstrip() for r in fh.read().splitlines() if r.strip()]
    close = text.rfind("}")
    if close == -1:
        text, close = "{\n}\n", 2
    head = text[:close]
    # The row before ours needs a comma. Comment lines do not count: Omarchy
    # strips whole-line // comments before parsing.
    body = [l for l in head.split("\n") if l.strip() and not l.strip().startswith("//")]
    last = body[-1].rstrip() if body else "{"
    if not last.endswith((",", "{")):
        idx = head.rfind(last)
        head = head[:idx + len(last)] + "," + head[idx + len(last):]
    block = "\n".join(["  " + begin] + rows + ["  " + end]) + "\n"
    if not head.endswith("\n"):
        head += "\n"
    text = head + block + text[close:]

if not text.endswith("\n"):
    text += "\n"
os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
tmp = path + ".vp-tmp"
with open(tmp, "w", encoding="utf-8") as fh:
    fh.write(text)
os.replace(tmp, path)
PY
}

# Insert (or refresh) the theme's rows.
vp_menu_install() {
  local file="$1" fragment="$2"
  [[ -f $fragment ]] || return 1
  if [[ -f $file ]] && grep -qF "$VP_MENU_BEGIN" "$file"; then
    # Already current: leave the file alone, the shell reloads on every write.
    local current wanted
    current="$(sed -n "\|$VP_MENU_BEGIN|,\|$VP_MENU_END|p" "$file" | sed '1d;$d' | sed 's/[[:space:]]*$//')"
    wanted="$(grep -v '^[[:space:]]*$' "$fragment" | sed 's/[[:space:]]*$//')"
    [[ $current == "$wanted" ]] && return 0
  fi
  _vp_menu_edit "$file" "$fragment"
}

# Take the theme's rows out again.
vp_menu_remove() {
  local file="$1"
  [[ -f $file ]] && grep -qF "$VP_MENU_BEGIN" "$file" || return 0
  _vp_menu_edit "$file"
}
