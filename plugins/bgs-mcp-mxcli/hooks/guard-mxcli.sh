#!/usr/bin/env bash
# bgs-mcp-mxcli PreToolUse hook for Bash and PowerShell. The Mendix model is
# changed only through the Studio Pro MCP server, never through mxcli. This
# blocks (exit 2) an mxcli call that changes the model:
#   - the subcommands exec, rename, fix, layout, init, add-tool, new,
#     widget sync, git merge, git doctor --fix, and the interactive tui, lsp
#     and REPL;
#   - -c/--command with any statement that is not a read (SHOW, DESCRIBE,
#     SEARCH, LIST, SELECT, HELP, EXPLAIN).
# Read-only commands such as lint, show, describe, search, refs, callers,
# check and diff pass. It cannot see mxcli calls inside a script file.
set -uo pipefail

input="$(cat)"
cmd="$(printf '%s' "$input" | sed -nE 's/.*"command"[[:space:]]*:[[:space:]]*"((\\.|[^"\\])*)".*/\1/p' | head -n 1)"
[[ "$cmd" == *mxcli* ]] || exit 0
cmd="$(printf '%s' "$cmd" | sed -e 's/\\n/\n/g; s/\\t/\t/g; s/\\"/"/g; s/\\\\/\\/g')"

block() {
  cat >&2 <<MSG
bgs-mcp-mxcli: blocked. $1
Never change the Mendix model with mxcli: make every model change through the Studio Pro MCP tools (mendix-studio-pro), after reading the BGS Studio Pro system prompt. mxcli is for reading only: lint, show, describe, search, refs, callers, check, diff.
MSG
  exit 2
}

READS=" SHOW DESCRIBE SEARCH LIST SELECT HELP EXPLAIN "
check_mdl() {   # $1 = the MDL given to -c
  local stmt word
  while IFS= read -r stmt; do
    stmt="${stmt#"${stmt%%[![:space:]]*}"}"
    [[ -z "$stmt" || "$stmt" == --* || "$stmt" == //* ]] && continue
    word="${stmt%%[[:space:]]*}"; word="${word^^}"
    [[ "$READS" == *" $word "* ]] || block "mxcli -c runs '$word', which is not a read statement."
  done < <(printf '%s\n' "$1" | tr ';' '\n')
}

# Quote-aware split without running anything; on a quoting error fall back to words.
if ! mapfile -t tok < <(printf '%s' "$cmd" | xargs -n 1 printf '%s\n' 2>/dev/null) || [[ ${#tok[@]} -eq 0 ]]; then
  read -ra tok <<< "$(printf '%s' "$cmd" | tr '\n' ' ')"
fi

n=${#tok[@]}; i=0
while (( i < n )); do
  t="${tok[i]}"; base="${t##*[/\\]}"; base="${base,,}"
  if [[ "$base" != "mxcli" && "$base" != "mxcli.exe" ]]; then ((i++)); continue; fi
  ((i++)); sub=""; sub2=""; mdl=0; help=0; fixflag=0
  while (( i < n )); do
    a="${tok[i]}"
    case "$a" in
      ";"|"&&"|"||"|"|"|"&") break ;;
      -c|--command) ((i++)); mdl=1; check_mdl "${tok[i]:-}" ;;
      --command=*|-c=*) mdl=1; check_mdl "${a#*=}" ;;
      -h|--help|--version) help=1 ;;
      --fix) fixflag=1 ;;
      -p|--project|--mcp|--mcp-dial|--engine)
        [[ -z "$sub" ]] && ((i++)) ;;
      -*) ;;
      *) if [[ -z "$sub" ]]; then sub="${a,,}"; elif [[ -z "$sub2" ]]; then sub2="${a,,}"; fi ;;
    esac
    ((i++))
  done
  (( help )) && continue
  case "$sub" in
    exec|rename|fix|layout|init|add-tool|new|tui|lsp) block "'mxcli $sub' changes the model or opens an interactive session." ;;
    widget) [[ "$sub2" == sync ]] && block "'mxcli widget sync' changes the model." ;;
    git) [[ "$sub2" == merge ]] && block "'mxcli git merge' changes the model."
         [[ "$sub2" == doctor && $fixflag -eq 1 ]] && block "'mxcli git doctor --fix' changes the repository." ;;
    "") (( mdl )) || block "mxcli without a subcommand or -c opens the REPL, which can change the model." ;;
  esac
done
exit 0
