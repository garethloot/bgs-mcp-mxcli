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

The Lisp tools cannot move a document: `create` only places new ones. Never delete and recreate a document to move it, because its id changes and every reference to it breaks.

- When The Boring Generator extension is installed (`query_handlers` with keyword `boring` lists `boring_move_document`), move with that handler: `{"qualifiedName": "Sales.ACT_Order_Submit", "folder": "Order/Flows/ACT"}`. It keeps the id and references, creates missing folders, and works for every document type in the document's own module. See the `boring-generator` skill.
- When it is not installed, do not move anything. Tell the user which document belongs in which folder, so they can move it in the App Explorer.
- Moving to another module is never possible through the tools; the user does that in Studio Pro.

## Existing modules

- New documents always follow this structure, even when the module is flat or uses other folder names such as `Events` or `UIEvents`.
- Do not move, rename or restructure existing folders or documents unless the user asks. Report deviations instead, with the folder each document should be in. When the user asks, move them as described in Moving existing documents.
- Section 7.1 of the conventions allows a module to group on business process instead. If a module clearly does that on purpose, ask the user before mixing the two structures.
- When the user names a folder explicitly, use it.

## Constraints

- The built-in `folder-structure` skill's `Events` folder, documents directly in the entity folder, and its `DS_`, `SUB_` and `NAV_` prefixes are not BGS. Never use them.
- Never put a document in the module root.
- A move changes nothing about the document's name; when you move a document to another entity folder, check that its name still matches that entity.
