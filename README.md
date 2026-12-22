# bgs-mcp-mxcli marketplace

This repository is a Claude Code plugin marketplace with one plugin, `plugins/bgs-mcp-mxcli`. Its README follows.

## bgs-mcp-mxcli

Claude Code plugin for working on a Mendix app with mxcli and the Studio Pro MCP server, following the BGS naming conventions and folder structure. Open Claude Code in the Mendix app's folder (the one with the `.mpr`); in any other folder the plugin does nothing.

## What it provides

| Part | What it does |
|---|---|
| SessionStart hook | Copies the BGS lint rules into `<app>/.claude/lint-rules/` (kept out of git status through `.git/info/exclude`), and adds the BGS conventions (`rules/bgs-mcp-mxcli.md`) to the session context. |
| Skill `bgs-naming` | Every BGS naming rule. |
| Skill `bgs-folder-structure` | The BGS folder structure; replaces Studio Pro's built-in `folder-structure` skill. |
| Skill `lint` (`/bgs-mcp-mxcli:lint`) | Runs the BGS lint rules and summarises the findings. |
| Agent `bgs-naming-conventions` | Reviews names and folders and explains lint findings; read-only. |
| `lint-rules/` | BGS001-BGS070 Starlark rules for `mxcli lint`. |
| `reference/` | The full conventions document and the BGS version of the Studio Pro system prompt. |

## Setup

```bash
claude plugin marketplace add <path or git URL of this repository>
claude plugin install bgs-mcp-mxcli@bgs-mcp-mxcli
```

Needs `mxcli` on the PATH and bash (Git Bash on Windows) for the hook. For Studio Pro changes, the `mendix-studio-pro` MCP server (`http://localhost:7782/mcp`) must be configured. Set `BGS_MCP_MXCLI_NO_LINT_SYNC=1` to stop the hook from copying the lint rules.

Rule severities and options can be overridden per app in `<app>/.claude/lint-config.yaml`.

## Changing the rules

The source of all rules is `reference/bgs-naming-conventions.md`. Change that first, then the skills, then `reference/studio-pro/system-prompt.md`, then the lint rules. The copies in an app's `.claude/lint-rules/` are overwritten at session start, so never edit them there. Bump `version` in `.claude-plugin/plugin.json` and in the marketplace entry so installs pick up the change.
