# BGS Studio Pro instructions

BGS versions of the instructions Studio Pro gives its agent (Maia) through the MCP server on `http://localhost:7782/mcp`.

## Files

- `system-prompt.md` - BGS version of `mendix://studio-pro/system-prompt` (Studio Pro 11.18.0). Policy sections are rewritten for BGS; the tool mechanics are Studio Pro's text, unchanged. The plugin's session rules tell Claude Code to read it before using the Studio Pro MCP tools.
- `../../skills/bgs-naming/SKILL.md` - every BGS naming rule, in Maia skill format (also a Claude Code skill of this plugin).
- `../../skills/bgs-folder-structure/SKILL.md` - the BGS folder structure; replaces the built-in `folder-structure` skill.

The source of all rules is `../bgs-naming-conventions.md`. Change that first, then the skills, then the system prompt, then the lint rules.

## What is installed in the app

These files stay in the plugin. Claude Code reads them from there and drives Studio Pro through its MCP server, so the Mendix app gets no skills or `AGENTS.md`; only the lint rules are copied into its `.claude/lint-rules/`. Maia, Studio Pro's own chat, does not see them; use Claude Code for BGS-conform work.

## Updating after a Studio Pro upgrade

The tool mechanics in `system-prompt.md` are a copy. After a Studio Pro upgrade, read the resource `mendix://studio-pro/system-prompt` again, replace everything from "Choosing the right document" up to "Skills list" with the new text, and check the built-in skills that the skill list marks with "BGS:" for new naming or folder rules.
