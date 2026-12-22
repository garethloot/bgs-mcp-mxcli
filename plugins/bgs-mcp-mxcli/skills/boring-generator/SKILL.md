---
name: boring-generator
description: Only when The Boring Generator Studio Pro extension is installed (its boring_ handlers show up in query_handlers). How to use its handlers on the Studio Pro MCP server (boring_get_current_document, boring_get_generator_settings, boring_create_flows, boring_create_validation_expression, boring_update_validation, boring_move_document). Use whenever a document must be moved to another folder (Lisp cannot move documents), when generating CRUD, entity event, data source or page action flows for an entity, when setting attribute validation or a VAL_ commit validation, when creating a validation expression, or when you need the document open in Studio Pro.
---

# The Boring Generator handlers

The Boring Generator is a Studio Pro extension. Its tools are not in the MCP tool list: they are **handlers** on the `mendix-studio-pro` MCP server.

## Only when the extension is installed

Not every app or Studio Pro has the extension. Check once per session with `query_handlers` `{"operation": "list", "keyword": "boring"}`:

- If no `boring_` handlers come back, the extension is not installed: ignore this skill and never mention or ask for these handlers. Do everything else with the Lisp tools as usual. The only thing that is then impossible is moving an existing document to another folder: tell the user which document should go to which folder, so they can drag it there in the App Explorer.
- If the call fails because the MCP server is not reachable, that is a different problem: stop and tell the user, as the plugin's rules say.

## Calling the handlers

Like every handler, call them in two steps:

1. `query_handlers` with `{"operation": "getDetails", "names": ["boring_..."]}` once per session, to load the schema.
2. `execute_handler` with `{"name": "boring_...", "payload": {...}}`. A tool with no inputs still needs `"payload": {}`.

Answers have the form `{"ok": true, "data": {...}}`; anything else is a failure, so report it and do not retry blindly. Each handler call is a model change (except the two reads), so the plugin's rule applies: never fall back to mxcli when a handler fails.

Load `bgs-naming` and `bgs-folder-structure` before any handler that creates or moves a document. The generator names and places documents from its own settings. Its defaults are BGS, but a developer can change them (see Generator settings versus BGS).

## Handlers

| Handler | Changes the model | Use it to |
|---|---|---|
| `boring_get_current_document` | no | Get the document open in the active editor (id, name, qualifiedName, type, module, folder) and the open app (`name`, `mprPath`, `studioProVersion`). |
| `boring_get_generator_settings` | no | Read Folder and Name per generator from `the-boring-generator.settings.json`. |
| `boring_create_flows` | yes | Generate model, event, data source and page action flows for one entity. |
| `boring_create_validation_expression` | yes | Create or update a Validation Expression document. |
| `boring_update_validation` | yes | Set attribute validation and the `VAL_{Entity}` commit validation of an entity, as the Validation dialog does. |
| `boring_move_document` | yes | Move a document into another folder of its own module. |

## Check the open app first

`boring_get_current_document` returns the `app` block even when no editor is open (`document` is then `null` with a `reason`). Compare `app.mprPath` with the `.mpr` in the current folder before any change. If they differ, Studio Pro has another app open: tell the user and stop.

Use the `document` block when the user says "this page" or "the open microflow": its `id` is the safest input for `boring_move_document`, and `folder` is its module-relative folder (`""` is the module root). It returns no content; read that with the Lisp tools.

## Moving documents: boring_move_document

The Lisp tools have no command to move a document: `create` places a new document, and there is no `move` or folder change for an existing one. Never delete and recreate a document to move it, because that loses its id, so every reference to it breaks. Use `boring_move_document` for every move.

```json
{"name": "boring_move_document",
 "payload": {"qualifiedName": "Sales.ACT_Order_Submit", "folder": "Order/Flows/ACT"}}
```

- Identify the document with one of `documentId` (best when a name is ambiguous, for example from `boring_get_current_document`), `qualifiedName` (`Module.Document`), or `moduleName` plus `documentName`.
- `folder` is relative to the module and has no module name in it: `Order/Flows/ACT`, not `Sales/Order/Flows/ACT`. `""`, `/` or `root` is the module root; BGS never puts documents there.
- Missing folders on the path are created. Empty folders left behind are not removed; mention them to the user.
- The document is reparented, so its id, content and all references to it stay intact.
- It works for every module document type, including those the Lisp tools cannot read or write (scheduled events, published services, images and others): pages, snippets, layouts, microflows, nanoflows, rules, enumerations, constants, workflows, mappings, JSON structures and so on.
- If the document is already in that folder, the result is `moved: false`. That is a success, not an error.

Limits:

- Only within the document's own module. To move a document to another module, tell the user it must be done by hand in Studio Pro (cut and paste in the App Explorer), and do not try another route.
- Read-only, Marketplace, imported and protected modules are refused. BGS never changes those anyway; use a `_Custom` module.
- The domain model, module security and module settings always stay at the module root.

How to move, the BGS way:

1. Move only when the user asks, or when you just created the document in the wrong folder yourself. Otherwise report deviations (see `bgs-folder-structure`).
2. Pick the target folder with `bgs-folder-structure`. A move does not rename the document: when it goes to another entity folder, check that its name still matches that entity, and propose a rename if it does not.
3. For several documents, call the handler once per document. Calls are independent, so batch them in one turn.
4. After moving subflows into a `Flows` folder, apply the SUB rule: more than 10 subflows directly in one `Flows` folder go into its `SUB` folder.
5. Confirm with `(list-folder Module "Target/Folder")`, and run the BGS lint rules once Studio Pro has saved (BGS060-BGS070 cover folders).

## Generating flows: boring_create_flows

```json
{"name": "boring_create_flows",
 "payload": {"moduleName": "Sales", "entityName": "Order",
   "generators": [
     {"id": "create"}, {"id": "commit"}, {"id": "delete"},
     {"id": "get-by", "filterAttributes": [{"name": "OrderNumber"}]},
     {"id": "dsl"}, {"id": "act-new", "pageQualifiedName": "Sales.Order_NewEdit"},
     {"id": "act-save"}, {"id": "act-delete"},
     {"id": "aco", "action": "CalculateTotalAmount"}]}}
```

- Generator ids: model flows `create`, `get`, `get-by`, `get-create`, `commit`, `commit-list`, `delete`, `delete-list`; entity events `bcr`, `acr`, `bco`, `aco`, `bde`, `ade`, `bro`, `aro`; data sources `dsl`, `dss`; page actions `act-new`, `act-open`, `act-save`, `act-delete`. They run in the order given, and the answer holds one result per generator.
- `get`, `get-by` and `get-create` need `filterAttributes` (stored attributes; `required` defaults to true). `get-by` takes exactly one.
- `act-new` and `act-open` take an optional `pageQualifiedName`. Check that the page exists first; without it, the Show page action is left unset, so tell the user.
- `act-delete` calls the model `delete` flow, so generate `delete` first or in the same call.
- Event handlers (`bcr` ... `aro`) take an optional `action`, appended to the name: `BCR_Order` with `"action": "SetDefaults"` becomes `BCR_Order_SetDefaults`. BGS names an event handler `{PREFIX}_{Entity}_{Action}`, so always pass an `action` that says what the handler does, taken from the user's request. `bco` already defaults to `BCO_{entity}_Validate`; pass an `action` only when the handler does something else.
- Before-events (`bcr`, `bco`, `bde`, `bro`) also accept `generateErrorParser` (creates the `ENU_{entity}_{prefix}_ErrorMessage` enumeration and the `{entity}_Parse{event}ErrorMessage` subflow) and `skipEventStub` (only those two, no handler). Use them only when the user asks for error message parsing.
- An existing non-event flow is skipped, not overwritten. A generator that is turned off in Settings returns an error for that generator.
- Generate only the flows the user asked for. Generating a handler flow does not, as far as the answer says, register it on the entity; check the entity's event handlers in the domain model and tell the user if they still have to be registered.

## Validation

- `boring_create_validation_expression` creates `Resources/ValidationExpressions/{Type}/{Type}_{Label}` in the module (the `validation-expression` Folder and Name in Settings), or replaces the document given by `documentId`. Required: `label`, `appliesTo`, `expression`, `message`. Use `$Name` in the expression and `{Name}` in the message for each entry in `params`. `targets` defaults to `["Microflow"]`. Before creating one, look in `Resources/ValidationExpressions` for an existing expression that already does the job (the packaged ones included) and reuse it.
- `boring_update_validation` writes required, unique and rule-based checks per attribute and rebuilds the commit validation microflow (`composerName`, default `VAL_{Entity}` in `{Entity}/Flows/VAL`, both BGS). Each new attribute needs at least one rule: `{"kind": "rule", "ruleQualifiedName": "Module.Rule"}` or `{"kind": "expression", "expressionDocumentId": "..."}`. Attributes you leave out stay as they are. `unique` applies only to persistable entities. Keep `composerName` as `VAL_{Entity}` or `VAL_{Entity}_{Purpose}`.

## Generator settings versus BGS

The generator's defaults follow BGS, but each developer can change Folder and Name in the generator's Settings dialog. Before the first `boring_create_flows`, `boring_create_validation_expression` or `boring_update_validation` call in a session, read `boring_get_generator_settings` and compare each pattern's `folder` and `name` with these BGS defaults (`{entity}` becomes the entity name):

| Generators | BGS folder | BGS name |
|---|---|---|
| `create` ... `delete-list` | `{entity}/Flows/SUB` | `{entity}_Create`, `{entity}_Get`, `{entity}_GetBy_{attribute}`, `{entity}_GetCreate`, `{entity}_Commit`, `{entity}_CommitList`, `{entity}_Delete`, `{entity}_DeleteList` |
| `bcr` ... `aro` | `{entity}/Flows/EEV` | `BCR_{entity}` ... plus the `action` you pass; `bco` is `BCO_{entity}_Validate` |
| `dsl`, `dss` | `{entity}/Flows/DS` | `DSL_{entity}`, `DSS_{entity}` |
| `act-new` ... `act-delete` | `{entity}/Flows/ACT` | `ACT_{entity}_New`, `_Open`, `_Save`, `_Delete` |
| `validation-composer` | `{entity}/Flows/VAL` | `VAL_{entity}` |
| `error-message-enum` | `{entity}/Resources` | `ENU_{entity}_{prefix}_ErrorMessage` |
| `error-message-parser` | `{entity}/Flows/SUB` | `{entity}_Parse{event}ErrorMessage` |
| `validation-expression` | `Resources/ValidationExpressions/{Type}` | `{Type}_{Name}` |
| `seed-row`, `seed-entity`, `seed-root` | `{entity}/Flows/SUB`, `{entity}/Flows`, `Flows/SUB` | `{entity}_Seed_{row}`, `{entity}_Seed`, `{module}_Seed` |
| `seed-after-startup` | `Flows/AEV` | `ASU_{module}_Seed` |

When a pattern you are about to use differs from this table, tell the user before generating and suggest putting the setting back to its default in the Settings dialog, since that fixes every later run. If they want to go ahead anyway, generate, then move each document to its BGS folder with `boring_move_document`, and report names that are still not BGS instead of renaming them on your own.

## After any generator call

1. Read the per-generator results. Report what was created, what was skipped (already existed) and what failed.
2. Check names and folders against `bgs-naming` and `bgs-folder-structure`, and move anything that is in the wrong folder.
3. Run `(check-errors)` on the generated documents, and the BGS lint rules (`bgs-mcp-mxcli:lint`) once Studio Pro has saved.
