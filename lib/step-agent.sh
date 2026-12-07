#!/usr/bin/env bash
# shellcheck disable=SC2154
# SC2154: installer globals are set by install.sh before these run.
# ==============================================================================
#  Virtual☆Paradise — Claude Code and the agent skills the rice is built with
# ==============================================================================
#  Installs Claude Code through Omarchy and a deliberately small skill set, so a
#  fresh machine gets the same coding agent setup as the theme. Every skill's
#  description is loaded into every session, so each entry below has to earn
#  its tokens (rough always-on cost per session in brackets):
#
#    ponytail           smallest change that solves the task        [~640]
#    insecure-defaults  /audit for fail-open configs, weak defaults  [~120]
#    sharp-edges        footgun and misuse-resistance review         [~230]
#    qt-qml*            QML writing, review and profiling            [~650]
#    qt-docs (MCP)      Qt 6 API lookups; tools load only when used
#    agent-reach        read GitHub, YouTube, the web from the CLI
#
#  Qt's own plugin ships 14 skills (Figma, C++, Widgets, CMake...) for ~2.8k
#  tokens a session, and Claude Code cannot switch off single plugin skills, so
#  the three QML skills are installed on their own from a pinned commit.
#
#  Retired: superpowers (its session hook injects ~800 tokens into every
#  session), static-analysis (needs semgrep/CodeQL, neither covers Bash or
#  QML), second-opinion (needs the Codex or Antigravity CLI).
#
#  Sourced by install.sh after the helper libraries. Runs as the install user:
#  everything lands in that user's Claude config, nothing system-wide except
#  the claude-code package, which Omarchy installs without a password.
# ==============================================================================

# "<marketplace name>|<GitHub repository>"
VP_CLAUDE_MARKETPLACES=(
  "ponytail|DietrichGebert/ponytail"
  "trailofbits|trailofbits/skills"
)
VP_CLAUDE_PLUGINS=(ponytail@ponytail insecure-defaults@trailofbits sharp-edges@trailofbits)
VP_CLAUDE_RETIRED_PLUGINS=(
  superpowers@superpowers-dev
  qt-development-skills@qt-skills-and-tools
  static-analysis@trailofbits
  second-opinion@trailofbits
)
VP_CLAUDE_RETIRED_MARKETPLACES=(superpowers-dev qt-skills-and-tools)

VP_QT_SKILLS_REPO="TheQtCompanyRnD/agent-skills"
VP_QT_SKILLS_REF="6b14b705c2cda548cf7d40d0473320ffea5bb642"
VP_QT_SKILLS=(qt-qml qt-qml-review qt-qml-profiler)
# qt-qml-review runs its deep analysis in this read-only agent when present.
VP_QT_AGENTS=(qml-review-agent)
VP_QT_DOCS_MCP="https://qt-docs-mcp.qt.io/mcp"

VP_AGENT_REACH_URL="https://github.com/Panniantong/Agent-Reach/releases/download/v1.6.1/agent-reach.zip"

# Files the theme placed in the Claude config. A skill directory carries this
# marker; anything without it is the user's own and is never replaced.
VP_CLAUDE_MARKER=".virtual-paradise"

# The Claude CLI as the user runs it. Omarchy's account dispatcher picks the
# signed-in account's config directory, so plugins land where sessions read
# them; /usr/bin/claude directly would always use ~/.claude.
vp_claude_bin() {
  local dispatcher="$HOME/.local/state/omarchy/agent-accounts/bin/claude"
  if [[ -x $dispatcher ]]; then
    printf '%s\n' "$dispatcher"
  else
    command -v claude 2>/dev/null
  fi
}

vp_claude() {
  local bin
  bin="$(vp_claude_bin)" || return 1
  [[ -n $bin ]] || return 1
  RUN_AS_INSTALL_USER "$bin" "$@"
}

# The config directory of the account sessions use.
vp_claude_dir() {
  local dir="${CLAUDE_CONFIG_DIR:-}"
  if [[ -z $dir ]] && command -v omarchy-agent-account-home >/dev/null 2>&1; then
    dir="$(RUN_AS_INSTALL_USER omarchy-agent-account-home claude 2>/dev/null || true)"
  fi
  printf '%s\n' "${dir:-$HOME/.claude}"
}

vp_claude_ensure_cli() {
  [[ -n "$(vp_claude_bin)" ]] && return 0
  if (( USER_ONLY == 1 )); then
    log_warn "Claude Code is not installed; --user-only installs no packages. Run: omarchy install ai cli claude"
    return 1
  fi
  log_sub "Installing Claude Code through Omarchy (claude-code package)..."
  RUN_AS_INSTALL_USER omarchy install ai cli claude >/dev/null 2>&1 || true
  if [[ -z "$(vp_claude_bin)" ]]; then
    log_warn "Claude Code could not be installed; skipping the agent skills. Run: omarchy install ai cli claude"
    return 1
  fi
}

vp_claude_plugins_sync() {
  local installed marketplaces entry name repo id
  installed="$(vp_claude plugin list --json 2>/dev/null | jq -r '.[].id' 2>/dev/null || true)"
  marketplaces="$(vp_claude plugin marketplace list --json 2>/dev/null | jq -r '.[].name' 2>/dev/null || true)"

  for id in "${VP_CLAUDE_RETIRED_PLUGINS[@]}"; do
    grep -qxF "$id" <<<"$installed" || continue
    vp_claude plugin uninstall "$id" >/dev/null 2>&1 \
      && log_sub "Removed the retired plugin $id"
  done
  for name in "${VP_CLAUDE_RETIRED_MARKETPLACES[@]}"; do
    grep -qxF "$name" <<<"$marketplaces" || continue
    vp_claude plugin marketplace remove "$name" >/dev/null 2>&1 || true
  done

  for entry in "${VP_CLAUDE_MARKETPLACES[@]}"; do
    IFS='|' read -r name repo <<<"$entry"
    grep -qxF "$name" <<<"$marketplaces" && continue
    vp_claude plugin marketplace add "$repo" >/dev/null 2>&1 \
      || log_warn "Could not add the $name plugin marketplace ($repo)."
  done

  for id in "${VP_CLAUDE_PLUGINS[@]}"; do
    grep -qxF "$id" <<<"$installed" && continue
    if vp_claude plugin install "$id" >/dev/null 2>&1; then
      log_sub "Installed the Claude Code plugin $id"
    else
      log_warn "Could not install the Claude Code plugin $id."
    fi
  done
}

# Place the QML skills (and the review agent) from the pinned Qt commit. A
# directory the user made under the same name is left alone.
vp_claude_qt_skills_sync() {
  local claude_dir tmp archive src name dest
  claude_dir="$(vp_claude_dir)"

  local -a missing=()
  for name in "${VP_QT_SKILLS[@]}"; do
    dest="$claude_dir/skills/$name"
    if [[ -e $dest && ! -e "$dest/$VP_CLAUDE_MARKER" ]]; then
      log_sub "Keeping your own $name skill in $claude_dir/skills"
      continue
    fi
    [[ "$(cat "$dest/$VP_CLAUDE_MARKER" 2>/dev/null)" == "$VP_QT_SKILLS_REF" ]] || missing+=("$name")
  done
  for name in "${VP_QT_AGENTS[@]}"; do
    [[ -f "$claude_dir/agents/$name.md" ]] || missing+=("agent:$name")
  done
  (( ${#missing[@]} > 0 )) || return 0

  tmp="$(mktemp -d)" || return 1
  archive="${VP_QT_SKILLS_TARBALL:-$tmp/qt-skills.tar.gz}"
  if [[ -z ${VP_QT_SKILLS_TARBALL:-} ]] \
      && ! curl -fsSL "https://codeload.github.com/$VP_QT_SKILLS_REPO/tar.gz/$VP_QT_SKILLS_REF" -o "$archive"; then
    log_warn "Could not download the Qt QML skills; check the network and re-run with --agent-only."
    rm -rf "$tmp"
    return 1
  fi
  if ! tar -xzf "$archive" -C "$tmp" --strip-components=1 2>/dev/null; then
    log_warn "The Qt QML skills archive could not be unpacked."
    rm -rf "$tmp"
    return 1
  fi

  for name in "${VP_QT_SKILLS[@]}"; do
    dest="$claude_dir/skills/$name"
    src="$tmp/skills/$name"
    [[ -f "$src/SKILL.md" ]] || { log_warn "The pinned Qt commit has no $name skill."; continue; }
    [[ -e $dest && ! -e "$dest/$VP_CLAUDE_MARKER" ]] && continue
    rm -rf "$dest"
    mkdir -p "$claude_dir/skills"
    cp -R "$src" "$dest"
    printf '%s\n' "$VP_QT_SKILLS_REF" >"$dest/$VP_CLAUDE_MARKER"
  done
  for name in "${VP_QT_AGENTS[@]}"; do
    [[ -f "$tmp/agents/$name.md" ]] || continue
    mkdir -p "$claude_dir/agents"
    cp "$tmp/agents/$name.md" "$claude_dir/agents/$name.md"
  done
  rm -rf "$tmp"
  # A sudo run must not leave root-owned files in the user's Claude config.
  if (( EUID == 0 )) && [[ -n ${CURRENT_USER:-} && $CURRENT_USER != root ]]; then
    chown -R "$CURRENT_USER:" "$claude_dir/skills" "$claude_dir/agents" 2>/dev/null || true
  fi
  log_sub "Installed the Qt QML skills (${VP_QT_SKILLS[*]}) into $claude_dir/skills"
}

vp_claude_mcp_sync() {
  vp_claude mcp get qt-docs >/dev/null 2>&1 && return 0
  if vp_claude mcp add --scope user --transport http qt-docs "$VP_QT_DOCS_MCP" >/dev/null 2>&1; then
    log_sub "Added the Qt documentation MCP server (qt-docs)"
  else
    log_warn "Could not add the Qt documentation MCP server."
  fi
}

# Agent Reach: a uv tool in ~/.local/bin plus a skill linked into every agent.
vp_agent_reach_sync() {
  local claude_dir bin="$LOCAL_BIN/agent-reach"
  claude_dir="$(vp_claude_dir)"
  if [[ ! -x $bin ]]; then
    if ! command -v uv >/dev/null 2>&1; then
      log_warn "uv is missing, so Agent Reach was skipped. Install uv and re-run with --agent-only."
      return 1
    fi
    RUN_AS_INSTALL_USER uv tool install "$VP_AGENT_REACH_URL" >/dev/null 2>&1 \
      || { log_warn "Could not install Agent Reach."; return 1; }
  fi
  # setup turns on the default channels (no logins) and links the skill.
  [[ -e "$claude_dir/skills/agent-reach" ]] && return 0
  if RUN_AS_INSTALL_USER "$bin" setup >/dev/null 2>&1; then
    log_sub "Installed Agent Reach (GitHub, YouTube, Bilibili, V2EX, web; no logins)"
  else
    log_warn "Agent Reach is installed but its setup failed; run: agent-reach setup"
  fi
}

INSTALL_AGENT_TOOLKIT() {
  log_step "11" "$TOTAL_STEPS" "Installing Claude Code and the agent skills..."
  vp_claude_ensure_cli || return 0
  command -v jq >/dev/null 2>&1 || { log_warn "jq is missing; skipping the agent skills."; return 0; }
  vp_claude_plugins_sync
  vp_claude_qt_skills_sync || true
  vp_claude_mcp_sync
  vp_agent_reach_sync || true
  return 0
}
