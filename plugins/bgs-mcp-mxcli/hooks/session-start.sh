#!/usr/bin/env bash
# bgs-mcp-mxcli SessionStart hook. Does nothing unless the project folder holds a
# Mendix app (<App>.mpr). Then it:
#   1. syncs the plugin's BGS### lint rules into <project>/.claude/lint-rules/,
#      where mxcli lint picks them up, and keeps them out of the project's git
#      status (local only);
#   2. prints the plugin's rules/*.md, which Claude Code adds to the session
#      context (plugins cannot ship CLAUDE.md), with ${CLAUDE_PLUGIN_ROOT}
#      replaced by the plugin's path.
# Set BGS_MCP_MXCLI_NO_LINT_SYNC=1 to skip step 1.
set -uo pipefail

PLUGIN="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
PROJECT="${CLAUDE_PROJECT_DIR:-$PWD}"

shopt -s nullglob
mprs=("$PROJECT"/*.mpr)
[[ ${#mprs[@]} -gt 0 ]] || exit 0

# --- 1. lint rules --------------------------------------------------------
if [[ "${BGS_MCP_MXCLI_NO_LINT_SYNC:-0}" != "1" ]]; then
  dest="$PROJECT/.claude/lint-rules"
  mkdir -p "$dest"
  is_ours() { head -n 1 "$1" 2>/dev/null | grep -q '^# BGS naming conventions'; }
  synced=()
  for src in "$PLUGIN"/lint-rules/*.star; do
    name="$(basename "$src")"; dst="$dest/$name"
    if [[ -e "$dst" ]] && ! is_ours "$dst"; then
      echo "bgs-mcp-mxcli: left $name alone (exists and is not a BGS rule)" >&2
      continue
    fi
    cmp -s "$src" "$dst" 2>/dev/null || cp -f "$src" "$dst"
    synced+=(".claude/lint-rules/$name")
  done
  # Remove BGS rules the plugin no longer ships.
  for dst in "$dest"/bgs*.star; do
    [[ -e "$PLUGIN/lint-rules/$(basename "$dst")" ]] && continue
    is_ours "$dst" && rm -f "$dst"
  done
  # Keep the copies out of the project's git status.
  if [[ -d "$PROJECT/.git" ]]; then
    ex="$PROJECT/.git/info/exclude"; mkdir -p "$(dirname "$ex")"; touch "$ex"
    for p in "${synced[@]}"; do grep -qxF "/$p" "$ex" || echo "/$p" >> "$ex"; done
  fi
fi

# --- 2. rules into context -----------------------------------------------
root="${PLUGIN//\\//}"
for f in "$PLUGIN"/rules/*.md; do
  printf '\n<!-- bgs-mcp-mxcli rule: %s -->\n' "$(basename "$f")"
  text="$(cat "$f")"
  printf '%s\n' "${text//'${CLAUDE_PLUGIN_ROOT}'/"$root"}"
done
exit 0
