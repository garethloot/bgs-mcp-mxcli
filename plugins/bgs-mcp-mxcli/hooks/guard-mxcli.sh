#!/usr/bin/env bash
# bgs-mcp-mxcli PreToolUse hook for Bash and PowerShell. The Mendix model is
# changed through the Studio Pro MCP server, not through mxcli. This blocks
# (exit 2) an mxcli call that changes the model:
#   - the subcommands exec, rename, fix, layout, init, add-tool, new,
#     widget sync, git merge, git doctor --fix, and the interactive tui, lsp
#     and REPL;
#   - -c/--command with any statement that is not a read (SHOW, DESCRIBE,
#     SEARCH, LIST, SELECT, HELP, EXPLAIN) or the one exception below.
# Exception, because the MCP server cannot do it: moving a document to another
# folder of its own module, written in full in -c as
#   MOVE <doctype> Module.Name TO FOLDER 'Path';
# one statement per line. Not to another module, no entities or folders, and
# not while Studio Pro has the app open (mxcli refuses that itself; the ways
# round it, --mcp and MXCLI_ALLOW_STUDIO_PRO_OPEN, are blocked here).
# Read-only commands such as lint, show, describe, search, refs, callers,
# check and diff pass. It cannot see mxcli calls inside a script file.
set -uo pipefail

input="$(cat)"
raw="$(printf '%s' "$input" | sed -nE 's/.*"command"[[:space:]]*:[[:space:]]*"((\\.|[^"\\])*)".*/\1/p' | head -n 1)"
[[ "$raw" == *mxcli* ]] || exit 0

block() {
  cat >&2 <<MSG
bgs-mcp-mxcli: blocked. $1
Make model changes through the Studio Pro MCP tools (mendix-studio-pro), after reading the BGS Studio Pro system prompt. mxcli is for reading: lint, show, describe, search, refs, callers, check, diff.
Only exception: moving documents to another folder in the same module, with mxcli -c "MOVE <doctype> Module.Name TO FOLDER 'Path';", after a commit and with the app closed in Studio Pro. See "Moving existing documents" in the bgs-mcp-mxcli:bgs-folder-structure skill.
MSG
  exit 2
}

READS=" SHOW DESCRIBE SEARCH LIST SELECT HELP EXPLAIN "
DOCTYPE="(PAGE|SNIPPET|BUILDING BLOCK|LAYOUT|MENU|MICROFLOW|NANOFLOW|WORKFLOW|TASK QUEUE|SCHEDULED EVENT|ENUMERATION|CONSTANT|REGULAR EXPRESSION|JSON STRUCTURE|IMPORT MAPPING|EXPORT MAPPING|JAVA ACTION|JAVASCRIPT ACTION|DATABASE CONNECTION|DATA TRANSFORMER|IMAGE COLLECTION|ICON COLLECTION|(CONSUMED|PUBLISHED) (REST|ODATA) SERVICE|BUSINESS EVENT SERVICE)"
NAME='("[A-Za-z0-9_]+"|[A-Za-z0-9_]+)'
MOVE_RE="^MOVE +$DOCTYPE +$NAME\\.$NAME +TO +FOLDER +'[^'\$\`]+'[[:space:]]*\$"
moves=0
check_mdl() {   # $1 = the MDL given to -c
  local stmt word
  while IFS= read -r stmt; do
    stmt="${stmt#"${stmt%%[![:space:]]*}"}"
    [[ -z "$stmt" || "$stmt" == --* || "$stmt" == //* ]] && continue
    word="${stmt%%[[:space:]]*}"; word="${word^^}"
    if [[ "$word" == MOVE ]]; then
      shopt -s nocasematch
      [[ "$stmt" =~ $MOVE_RE ]] || block "This MOVE is not allowed: $stmt
Allowed is only MOVE <doctype> Module.Name TO FOLDER 'Path', on one line."
      shopt -u nocasematch
      moves=1
    else
      [[ "$READS" == *" $word "* ]] || block "mxcli -c runs '$word', which is not a read statement."
    fi
  done < <(printf '%s\n' "$1" | tr ';\001' '\n\n')
}

# Split the command into words without running anything. Prints one word per
# line: "w" plus the word, with its newlines as \001, or "s" for a separator
# between commands (; & | newline and parentheses).
split_words() {
  printf '%s\n' "$raw" | LC_ALL=C awk '
    function flush() { if (has) print "w" w; w = ""; has = 0 }
    function sep() { flush(); print "s" }
    {
      n = length($0); s = ""; N = "\001"
      for (i = 1; i <= n; i++) {          # JSON string escapes
        c = substr($0, i, 1)
        if (c != "\\") { s = s c; continue }
        c = substr($0, ++i, 1)
        if (c == "n") s = s N
        else if (c == "t") s = s "\t"
        else if (c == "r") continue
        else if (c == "u") { s = s "\\u" }
        else s = s c
      }
      n = length(s); q = ""
      for (i = 1; i <= n; i++) {
        c = substr(s, i, 1); d = substr(s, i + 1, 1)
        if (q == "\047") { if (c == q) q = ""; else w = w c; continue }
        if (q == "\"") {
          if (c == q) q = ""
          else if ((c == "\\" || c == "`") && (d == "\"" || d == "\\" || d == "$" || d == "`")) { w = w d; i++ }
          else w = w c
          continue
        }
        if (c == "\047" || c == "\"") { q = c; has = 1 }
        else if ((c == "\\" || c == "`") && d == N) i++
        else if (c == "\\" && d !~ /[A-Za-z0-9_.]/ && d != "") { w = w d; has = 1; i++ }
        else if (c == " " || c == "\t") flush()
        else if (c == "&" && (d == ">" || substr(s, i - 1, 1) ~ /[<>]/)) { w = w c; has = 1 }
        else if (c == N || c ~ /[;&|()]/) sep()
        else { w = w c; has = 1 }
      }
      flush()
    }'
}
mapfile -t tok < <(split_words)

n=${#tok[@]}; i=0
while (( i < n )); do
  t="${tok[i]:1}"; base="${t##*[/\\]}"; base="${base,,}"
  if [[ "${tok[i]}" == s || ( "$base" != "mxcli" && "$base" != "mxcli.exe" ) ]]; then ((i++)); continue; fi
  ((i++)); sub=""; sub2=""; mdl=0; help=0; fixflag=0; mcp=0; moves=0
  while (( i < n )) && [[ "${tok[i]}" != s ]]; do
    a="${tok[i]:1}"
    case "$a" in
      -c|--command|-qc)
        mdl=1
        if (( i + 1 < n )) && [[ "${tok[i+1]}" == w* ]]; then ((i++)); check_mdl "${tok[i]:1}"; fi ;;
      --command=*|-c=*|-qc=*) mdl=1; check_mdl "${a#*=}" ;;
      -c*) mdl=1; check_mdl "${a#-c}" ;;
      -h|--help|--version) help=1 ;;
      --fix) fixflag=1 ;;
      --mcp|--mcp-dial) mcp=1; ((i++)) ;;
      --mcp*) mcp=1 ;;
      -p|--project|--engine|--mdl) ((i++)) ;;
      -*) ;;
      *) if [[ "$a" =~ ^[0-9]*[\<\>] ]]; then [[ "$a" =~ [\<\>]$ ]] && ((i++))
         elif [[ -z "$sub" ]]; then sub="${a,,}"; elif [[ -z "$sub2" ]]; then sub2="${a,,}"; fi ;;
    esac
    ((i++))
  done
  (( help )) && continue
  if (( moves )); then
    (( mcp )) && block "Moves with mxcli must not go through --mcp."
    [[ "$raw" == *MXCLI_ALLOW_STUDIO_PRO_OPEN* ]] && block "Moves need the app closed in Studio Pro; do not override that check."
  fi
  case "$sub" in
    exec|rename|fix|layout|init|add-tool|new|tui|lsp) block "'mxcli $sub' changes the model or opens an interactive session." ;;
    widget) [[ "$sub2" == sync ]] && block "'mxcli widget sync' changes the model." ;;
    git) [[ "$sub2" == merge ]] && block "'mxcli git merge' changes the model."
         [[ "$sub2" == doctor && $fixflag -eq 1 ]] && block "'mxcli git doctor --fix' changes the repository." ;;
    "") (( mdl )) || block "mxcli without a subcommand or -c opens the REPL, which can change the model." ;;
  esac
done
exit 0
