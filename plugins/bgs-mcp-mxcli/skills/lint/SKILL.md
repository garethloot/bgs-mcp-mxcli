---
name: lint
description: Run the BGS lint rules (BGS001-BGS070) and optionally mxcli's built-in rules on the Mendix app in the current folder, then summarise the findings. Use when the user asks to lint, check or review naming and folders of the Mendix app.
argument-hint: "[all]"
---

# Lint the Mendix app with the BGS rules

1. The app is the `.mpr` in the current folder. The BGS rules must be in `.claude/lint-rules/`; the plugin copies them there at session start. If they are missing, copy `${CLAUDE_PLUGIN_ROOT}/lint-rules/*.star` there first.
2. Run lint. Pass `--rules` with the BGS IDs unless the arguments include `all`:

   ```bash
   mxcli lint -p <App>.mpr --format json --rules BGS001,BGS002,BGS003,BGS004,BGS005,BGS006,BGS007,BGS008,BGS009,BGS010,BGS020,BGS021,BGS022,BGS023,BGS024,BGS025,BGS026,BGS027,BGS028,BGS029,BGS030,BGS031,BGS040,BGS041,BGS042,BGS043,BGS044,BGS045,BGS050,BGS051,BGS052,BGS060,BGS061,BGS062,BGS063,BGS064,BGS065,BGS066,BGS067,BGS068,BGS069,BGS070
   ```

   Lint reads the app as last saved, so unsaved Studio Pro changes are not included. Say so if the user may have unsaved work.
3. Group the findings by rule, errors first, then warnings. For each rule give the count, the convention section from the rule file's header in `${CLAUDE_PLUGIN_ROOT}/lint-rules/`, and the concrete rename or move for each finding. For a longer review, hand the job to the `bgs-mcp-mxcli:bgs-naming-conventions` agent.
4. Do not change the model unless the user asks. When they do, load the `bgs-mcp-mxcli:bgs-naming` and `bgs-mcp-mxcli:bgs-folder-structure` skills first and split the work in two, in this order:
   1. **Everything except moves**, such as renames: through the `mendix-studio-pro` MCP tools, never with mxcli.
   2. **Moves to another folder**, mostly findings of BGS060-BGS070: the MCP server cannot do these. Tell the user so, show the list of moves, and ask them to save, commit and close the app in Studio Pro. Only after they confirm, move the documents with mxcli as described in "Moving existing documents" of the `bgs-folder-structure` skill. Use mxcli for nothing but these moves.

   Re-run lint to confirm the count drops: after step 1 once Studio Pro has saved, and again after step 2.
5. If a finding is intentional, ask before turning the rule off or changing its severity in `.claude/lint-config.yaml`. If a BGS rule itself looks wrong, say so: it is fixed in the plugin's `lint-rules/`, because the copies in `.claude/lint-rules/` are overwritten at session start.
