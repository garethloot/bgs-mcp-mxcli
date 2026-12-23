# bgs-mcp-mxcli marketplace

This repository is a Claude Code plugin marketplace with one plugin, `plugins/bgs-mcp-mxcli`. Its README follows.

## bgs-mcp-mxcli

Claude Code plugin for working on a Mendix app with the Studio Pro MCP server and mxcli, following the BGS naming conventions and folder structure. Open Claude Code in the Mendix app's folder (the one with the `.mpr`); in any other folder the plugin does nothing.

## What it provides

| Part | What it does |
|---|---|
| PreToolUse hook | Blocks mxcli commands that change the model (`exec`, `rename`, `fix`, `-c` with a write statement and others): model changes go through the Studio Pro MCP server. mxcli stays available for reading and linting, and for one change the MCP server cannot make: moving documents to another folder in the same module, with the app closed in Studio Pro. |
| SessionStart hook | Copies the BGS lint rules into `<app>/.claude/lint-rules/` (kept out of git status through `.git/info/exclude`), and adds the BGS conventions (`rules/bgs-mcp-mxcli.md`) to the session context. |
| Skill `bgs-naming` | Every BGS naming rule. |
| Skill `bgs-folder-structure` | The BGS folder structure; replaces Studio Pro's built-in `folder-structure` skill. |
| Skill `boring-generator` | Only when the Studio Pro extension The Boring Generator is installed: how to use its `boring_` MCP handlers. The skill gives the BGS folder and name for each generator setting, so Claude can spot settings a developer changed. |
| Skill `lint` (`/bgs-mcp-mxcli:lint`) | Runs the BGS lint rules and summarises the findings. |
| Agent `bgs-naming-conventions` | Reviews names and folders and explains lint findings; read-only. |
| `lint-rules/` | BGS001-BGS070 Starlark rules for `mxcli lint`. |
| `reference/` | The full conventions document and the BGS version of the Studio Pro system prompt. |

## Setup

Requirements:

- `mxcli` on the PATH.
- bash for the hooks (Git Bash on Windows).
- Studio Pro running with its MCP server at `http://localhost:7782/mcp`. Claude changes the model through it; only moving documents to another folder is done with mxcli, after you commit and close the app in Studio Pro. If Claude Code does not know the server yet, add it once:

  ```bash
  claude mcp add --transport http mendix-studio-pro http://localhost:7782/mcp
  ```

- Optional: the Studio Pro extension The Boring Generator, for the `boring-generator` skill.

Install from a terminal:

```bash
claude plugin marketplace add garethloot/bgs-mcp-mxcli
claude plugin install bgs-mcp-mxcli@bgs-mcp-mxcli
```

Or inside Claude Code:

```
/plugin marketplace add garethloot/bgs-mcp-mxcli
/plugin install bgs-mcp-mxcli@bgs-mcp-mxcli
```

If the repository is private, you need read access to it on GitHub, and git must be signed in to GitHub.

Update to the latest version, then restart Claude Code:

```bash
claude plugin marketplace update bgs-mcp-mxcli
claude plugin update bgs-mcp-mxcli@bgs-mcp-mxcli
```

Open Claude Code in the Mendix app's folder (the one with the `.mpr`). At session start the plugin copies the BGS lint rules into `.claude/lint-rules/`; run them with `/bgs-mcp-mxcli:lint`. Set `BGS_MCP_MXCLI_NO_LINT_SYNC=1` to stop the hook from copying the lint rules.

Rule severities and options can be overridden per app in `<app>/.claude/lint-config.yaml`.

## Changing the rules

The source of all rules is `reference/bgs-naming-conventions.md`. Change that first, then the skills, then `reference/studio-pro/system-prompt.md`, then the lint rules. The copies in an app's `.claude/lint-rules/` are overwritten at session start, so never edit them there. Bump `version` in `.claude-plugin/plugin.json` and in the marketplace entry so installs pick up the change.
