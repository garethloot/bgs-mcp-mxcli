---
name: bgs-folder-structure
description: BGS folder structure for Mendix modules - entity folders with Flows, Pages and Resources, the flow folders ACT, DS, SUB, VAL, CAL, EEV, IEV, SCE, WFL, AEV, DCM and INT, module-wide folders, Unit Tests, and '_' folders for entities of other modules. Load before creating, moving or organising any document, and whenever you decide which folder a document belongs in. Replaces the built-in folder-structure skill.
---

# BGS Folder Structure

This skill replaces the built-in `folder-structure` skill. Do not load that skill; where any other skill places a document differently, follow this one. Load `bgs-naming` with it: a document's name and its folder are chosen together.

## Default structure

`<Entity>` is a placeholder; every other folder name is literal and spelled exactly as shown.

- `<Entity>/` - one folder per entity of the module.
  - `Flows/` - with flow folders inside, see Flow folders.
  - `Pages/` - pages and snippets of this entity.
  - `Resources/` - enumerations and constants used only by this entity.
- `_<Entity>/` - for an entity of another module, such as `_Account` for `Administration.Account`. Same content as an entity folder.
- `Unit Tests/`
  - `<Entity>/` (or `_<Entity>/`)
    - `Unit Test Flows/` - `UT_` unit tests and `TF_` testflows.
    - `Unit Test Resources/` - unit test enumerations.
- `Flows/` - module-wide flows, with flow folders inside.
- `Pages/` - module-wide pages and snippets.
- `Resources/` - module-wide enumerations and constants.

## Flow folders

These are folder names, not prefixes: a flow keeps its own prefix. `ACO_Order_CalculateTotalOrderAmount` goes in `Order/Flows/EEV` and is never named `EEV_...`.

Allowed in an entity's `Flows` and in the module-wide `Flows`:

- `ACT` - `ACT_` flows.
- `DS` - `DSS_` and `DSL_` flows.
- `SUB` - subflows (no prefix). See the SUB rule below.
- `VAL` - `VAL_` flows.
- `IEV` - `OEN_`, `OCH_`, `OLE_` flows.
- `SCE` - `SCE_` flows.
- `WFL` - `WFA_`, `WFS_`, `WFC_` flows.

Only in an entity's `Flows`:

- `CAL` - `CAL_` flows.
- `EEV` - `BCO_`, `ACO_`, `BCR_`, `ACR_`, `BDE_`, `ADE_`, `BRO_`, `ARO_` flows.

Only in the module-wide `Flows`:

- `AEV` - `AfterStartUp`, `BeforeShutDown`, `HealthCheck` and their `ASU_`, `BSD_`, `HCH_` sub-microflows.
- `DCM` - `DCM_` flows.
- `INT` - `CRS_`, `CWS_`, `PRS_`, `PWS_`, `POS_` flows.

`UT_` and `TF_` flows go under `Unit Tests`. Legacy `DLM_` flows get no folder of their own.

## Placement rules

- Put a flow, page or snippet in the folder of the entity that is most prominent in it. That is the same entity as in its name: `ACT_Order_Submit` goes in `Order/Flows/ACT`, `Order_Overview` in `Order/Pages`.
- Put documents that apply to several entities, or to the whole module, in the module-wide `Flows`, `Pages` or `Resources`.
- An entity folder has exactly the name of an entity in the same module. When the most prominent entity belongs to another module, use `_<Entity>`.
- An entity folder holds only `Flows`, `Pages` and `Resources`, never documents directly. A `Unit Tests/<Entity>` folder holds only `Unit Test Flows` and `Unit Test Resources`.
- Inside `Flows`, use only the flow folders listed above, at the level where they are allowed.
- SUB rule: subflows may sit directly in a `Flows` folder while there are 10 or fewer of them there. When a `Flows` folder would get more than 10 subflows directly in it, they go in its `SUB` folder. Count each `Flows` folder separately.
- Pages and snippets sit in `Pages`. Enumerations and constants sit in `Resources`.
- Create a folder only when you put a document in it. Do not pre-create empty folders.
- Folders not covered here (mappings, JSON structures, XML schemas, services, Java and JavaScript actions, layouts, the workflow and scheduled event documents themselves): ask the user, or follow a folder the module already uses for that type.

## Procedure

1. List the module root with `(list-folder Module)` and the relevant entity folder with `(list-folder Module "<Entity>/Flows")`. A missing folder is an error, which tells you it does not exist yet.
2. Determine the entity from the document's name and context, and check that it exists in the domain model of the module. If it lives in another module, the folder is `_<Entity>`.
3. Choose the folder with the rules above. For a subflow, count the subflows already directly in that `Flows` folder: if adding it makes more than 10, use `Flows/SUB`.
4. Pass the full path to `create`, for example `(create Microflows$Microflow Sales "Order/Flows/ACT" ...)`. Missing folders are created automatically.

## Moving existing documents

The Studio Pro MCP server cannot move a document to another folder, so do not look for a method or handler that does. Never delete and recreate a document to move it: its id changes and every reference to it breaks.

Moving is the only model change allowed through mxcli, and only to another folder in the same module. Creating, renaming, editing and deleting always go through the MCP server. mxcli writes to the files on disk, so Studio Pro must not have the app open: it does not reload the files, and its next save would discard the moves.

1. Do every other change first, such as renames through the MCP server, because the server is not available while Studio Pro is closed. Use the new names in the moves.
2. Show the user the full list of moves: document, current folder, new folder. Look up the current folders with `mxcli -p "<App>.mpr" -c "LIST FOLDERS IN Module"`. Leave out Marketplace modules.
3. Tell the user you cannot move documents while Studio Pro is open, and ask them to save everything, commit, close the app in Studio Pro, and tell you when that is done. Then stop and wait.
4. When they confirm, run `git status --short`. If the `.mpr` or `mprcontents/` has uncommitted changes, ask them to commit first: the commit is the only way back.
5. Run the moves with the Bash tool, each statement on one line and written out in full:

   ```bash
   mxcli -p "<App>.mpr" -c "
   MOVE MICROFLOW Sales.ACT_Order_Submit TO FOLDER 'Order/Flows/ACT';
   MOVE PAGE Sales.Order_Overview TO FOLDER 'Order/Pages';
   MOVE ENUMERATION Sales.ENU_OrderStatus TO FOLDER 'Order/Resources';
   "
   ```

   Use at most about 50 moves per command.
6. Check the result with `LIST FOLDERS IN Module` and the BGS lint rules, then tell the user what moved, that they can open the app again, and that they should check it for errors and commit.

About the `MOVE` statement:

- The path starts at the module root, uses `/` between folders, and has no module name in it. Missing folders are created. References to the document keep working, because its qualified name does not change.
- Document types: `MICROFLOW`, `NANOFLOW`, `PAGE`, `SNIPPET`, `LAYOUT`, `BUILDING BLOCK`, `MENU`, `ENUMERATION`, `CONSTANT`, `WORKFLOW`, `SCHEDULED EVENT`, `TASK QUEUE`, `REGULAR EXPRESSION`, `JSON STRUCTURE`, `IMPORT MAPPING`, `EXPORT MAPPING`, `JAVA ACTION`, `JAVASCRIPT ACTION`, `CONSUMED REST SERVICE`, `PUBLISHED REST SERVICE`, `CONSUMED ODATA SERVICE`, `PUBLISHED ODATA SERVICE`. `mxcli syntax move` lists the rest.
- A document type mxcli cannot move, such as an XML schema, is moved by the user in the App Explorer.
- A hook blocks everything else: moving to another module, `MOVE ENTITY`, `MOVE FOLDER`, `DROP FOLDER`, `mxcli exec`, and `--mcp`. Moving to another module is done by the user in Studio Pro.
- Folders that end up empty stay behind. Name them, so the user can delete them in the App Explorer.
- The moves run one by one. When one fails, the moves before it stay and those after it have not run: fix the statement and run the rest. To undo everything instead, ask the user before restoring the commit.
- When mxcli reports that Studio Pro has the project open, ask the user to close it. Never delete the `.lock` file or set `MXCLI_ALLOW_STUDIO_PRO_OPEN`.

If the user does not want to close Studio Pro, move nothing and give them the list, so they can move the documents in the App Explorer.

## Existing modules

- New documents always follow this structure, even when the module is flat or uses other folder names such as `Events` or `UIEvents`.
- Do not move, rename or restructure existing folders or documents unless the user asks. Report deviations instead, with the folder each document should be in. When the user asks, move them as described in Moving existing documents.
- Section 7.1 of the conventions allows a module to group on business process instead. If a module clearly does that on purpose, ask the user before mixing the two structures.
- When the user names a folder explicitly, use it.

## Constraints

- The built-in `folder-structure` skill's `Events` folder, documents directly in the entity folder, and its `DS_`, `SUB_` and `NAV_` prefixes are not BGS. Never use them.
- Never put a document in the module root.
- A move changes nothing about the document's name; when you move a document to another entity folder, check that its name still matches that entity.
