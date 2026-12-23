# BGS Mendix conventions (bgs-mcp-mxcli plugin)

The current folder is a Mendix app: the `.mpr` here is the app, so pass it as `-p <App>.mpr` to every mxcli command. The plugin's files are in `${CLAUDE_PLUGIN_ROOT}`.

## Most important rule: change the model through the Studio Pro MCP server

Do not use mxcli to change the Mendix model. With one exception, below, every model change (create, rename, delete or edit any document, entity, attribute, page, microflow or setting) goes through the `mendix-studio-pro` MCP tools. mxcli is for reading only: `lint`, `show`, `describe`, `search`, `refs`, `callers`, `callees`, `impact`, `check`, `diff`, and `-c` with SHOW, DESCRIBE or SEARCH statements. Do not run `mxcli exec`, `rename`, `fix`, `layout`, `init`, `add-tool`, `widget sync`, `git merge`, or `-c` with a statement that writes, and do not route mxcli writes to Studio Pro with `--mcp`. A hook blocks these commands; when it does, make the change with the MCP tools instead, never look for another way round it. If the MCP server is not available, stop and tell the user rather than falling back to mxcli.

**The one exception: moving documents to another folder.** The MCP server cannot do this, so mxcli may, with `MOVE <doctype> Module.Name TO FOLDER 'Path';` statements in `-c` and nothing else. This usually comes up when fixing lint findings about folders. mxcli can only write while the app is closed in Studio Pro, so never start on your own: finish all MCP changes, show the list of moves, ask the user to save, commit and close the app in Studio Pro, and wait until they confirm. Follow "Moving existing documents" in the `bgs-mcp-mxcli:bgs-folder-structure` skill.

## Studio Pro

The Studio Pro MCP server (`http://localhost:7782/mcp`) works on whatever app Studio Pro has open. Before changing the model through it, check that the open app is this one, for example by comparing its modules with `mxcli -p <App>.mpr ...`. If it is not, tell the user and stop.

## The Boring Generator (only if installed)

If the Studio Pro extension The Boring Generator is installed, the MCP server offers `boring_` handlers, found with `query_handlers` (keyword `boring`) and run with `execute_handler`. Check once per session. If none are listed, ignore this section and never mention them.

- `boring_create_flows`, `boring_create_validation_expression` and `boring_update_validation` generate flows and validation; `boring_get_current_document` gives the open document and app; `boring_get_generator_settings` gives the generator's folders and names; its defaults are BGS, but a developer can change them, so check them before generating.
- Load the `bgs-mcp-mxcli:boring-generator` skill before using any of them.

## Conventions

- All Mendix naming and folder rules come from `${CLAUDE_PLUGIN_ROOT}/reference/bgs-naming-conventions.md`. Where it differs from Mendix's own best practices or from Studio Pro's built-in skills, BGS wins.
- Before using the `mendix-studio-pro` MCP tools, read `${CLAUDE_PLUGIN_ROOT}/reference/studio-pro/system-prompt.md`, not the server's own system prompt. It holds Studio Pro's tool instructions plus the BGS overrides.
- Load the `bgs-mcp-mxcli:bgs-naming` and `bgs-mcp-mxcli:bgs-folder-structure` skills before creating, renaming or moving any Mendix document. Read built-in Studio Pro skills with the MCP `read_file` tool; never load its `folder-structure` skill.
- The `bgs-mcp-mxcli:bgs-naming-conventions` agent reviews names and folders and explains lint findings.

## Linting

At session start the plugin copies its BGS lint rules (BGS001-BGS070) into `.claude/lint-rules/`, where `mxcli lint` picks them up. Those copies are overwritten at every session start: change a rule in the plugin, not in the app. Severities and options can be overridden in `.claude/lint-config.yaml`.

```bash
mxcli lint -p <App>.mpr --format json                       # all rules, built-in and BGS
mxcli lint -p <App>.mpr --format json --rules BGS001,BGS002,BGS003,BGS004,BGS005,BGS006,BGS007,BGS008,BGS009,BGS010,BGS020,BGS021,BGS022,BGS023,BGS024,BGS025,BGS026,BGS027,BGS028,BGS029,BGS030,BGS031,BGS040,BGS041,BGS042,BGS043,BGS044,BGS045,BGS050,BGS051,BGS052,BGS060,BGS061,BGS062,BGS063,BGS064,BGS065,BGS066,BGS067,BGS068,BGS069,BGS070   # BGS rules only
```

Lint reads the app as last saved; unsaved changes in Studio Pro are not included.
