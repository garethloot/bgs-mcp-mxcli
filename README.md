# bgs-mcp-mxcli marketplace

This repository is a Claude Code plugin marketplace with one plugin, `plugins/bgs-mcp-mxcli`. Its README follows.

## bgs-mcp-mxcli

Claude Code plugin for working on a Mendix app with the Studio Pro MCP server and mxcli, following the BGS naming conventions and folder structure. Open Claude Code in the Mendix app's folder (the one with the `.mpr`); in any other folder the plugin does nothing.

## What it provides

| Part | What it does |
|---|---|
| PreToolUse hook | Blocks mxcli commands that change the model (`exec`, `rename`, `fix`, `-c` with a write statement and others): model changes go only through the Studio Pro MCP server. mxcli stays available for reading and linting. |
| SessionStart hook | Copies the BGS lint rules into `<app>/.claude/lint-rules/` (kept out of git status through `.git/info/exclude`), and adds the BGS conventions (`rules/bgs-mcp-mxcli.md`) to the session context. |
| Skill `bgs-naming` | Every BGS naming rule. |
| Skill `bgs-folder-structure` | The BGS folder structure; replaces Studio Pro's built-in `folder-structure` skill. |
| Skill `boring-generator` | Only when the Studio Pro extension The Boring Generator is installed: how to use its `boring_` MCP handlers. `boring_move_document` is the only way to move a document to another folder (the Lisp tools cannot), and the skill gives the BGS folder and name for each generator setting, so Claude can spot settings a developer changed. |
| Skill `lint` (`/bgs-mcp-mxcli:lint`) | Runs the BGS lint rules and summarises the findings. |
| Agent `bgs-naming-conventions` | Reviews names and folders and explains lint findings; read-only. |
| `lint-rules/` | BGS001-BGS070 Starlark rules for `mxcli lint`. |
| `reference/` | The full conventions document and the BGS version of the Studio Pro system prompt. |

## Setup

```bash
claude plugin marketplace add <path or git URL of this repository>
claude plugin install bgs-mcp-mxcli@bgs-mcp-mxcli
```

Needs `mxcli` on the PATH and bash (Git Bash on Windows) for the hook. The `mendix-studio-pro` MCP server (`http://localhost:7782/mcp`) must be configured: it is the only way the plugin lets Claude change the model. Set `BGS_MCP_MXCLI_NO_LINT_SYNC=1` to stop the hook from copying the lint rules.

Rule severities and options can be overridden per app in `<app>/.claude/lint-config.yaml`.

## Changing the rules

The source of all rules is `reference/bgs-naming-conventions.md`. Change that first, then the skills, then `reference/studio-pro/system-prompt.md`, then the lint rules. The copies in an app's `.claude/lint-rules/` are overwritten at session start, so never edit them there. Bump `version` in `.claude-plugin/plugin.json` and in the marketplace entry so installs pick up the change.
