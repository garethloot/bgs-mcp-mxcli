# Naming Conventions and Folder Structure

**Status:** draft for review, 22 December 2026.

**Sources**

| Tag | Source |
|---|---|
| **BGS p.N** | *Mendix Development Guidelines V2.0.0*, page N |
| **MX** | [Mendix: Naming Convention Best Practices](https://docs.mendix.com/refguide/naming-convention-best-practices/) (last modified 18 December 2026) |
| **MX-setup** | [Mendix: App Setup Best Practices](https://docs.mendix.com/refguide/app-setup-best-practices/) (not linked in the PDF; used only for user roles) |
| **MX-general** | [Mendix: General Development Best Practices](https://docs.mendix.com/refguide/general-best-practices/) (not linked in the PDF; used only for page and microflow URLs) |
| **Decision** | Agreed during the review of this document; not literally in either source |

**How the sources were combined**

- Where BGS and Mendix differ, the BGS rule is used.
- All document name prefixes are written in full capitals, except layout prefixes, which keep the default Mendix spelling. Prefixes this changed are marked **changed** and listed in [section 9](#9-prefixes-changed-to-capitals).

---

## 1. Modules and roles

| Item | Convention | Example | Source |
|---|---|---|---|
| Module | UpperCamelCase; names the module's responsibility | `CustomerManagement`, `SharePointIntegration` | MX |
| Customised Marketplace module | `<MarketplaceModuleName>_Custom`. Never modify the original module. | `<MarketplaceModuleName>_Custom` | BGS p.48 |
| Published service module | One module per interface, scoped to one application or platform | | BGS p.64 |
| Module role | Logical name reflecting the access within the module; always in English | `Administrator`, `Employee` | MX |
| User role | UpperCamelCase, singular, reflects the type of user. | `FunctionalAdministrator`, `TechnicalAdministrator`, `ReadOnly` | MX-setup, Decision |

## 2. Domain model

| Item | Convention | Example | Source |
|---|---|---|---|
| Entity | PascalCase, singular, no abbreviations or underscores. | `Customer`, `HousekeepingRecord`, `Secret`, `Setting` | MX |
| Attribute | PascalCase, no abbreviations or underscores | `FirstName`, `TelephoneNumber` | MX |
| Technical attribute (not business data) | Starts with an underscore | `_<AttributeName>` | MX |
| Association | Keep the name Mendix generates | `Person_Address` | MX |
| Multiple associations between the same two entities | Put the purpose between the entity names. | `Person_Delivery_Address` | BGS p.5 |

If an entity is renamed, check that its associations still match. Models built in older Mendix versions need this done by hand. (MX)

## 3. Microflows and nanoflows

### 3.1 Pattern

```
{PREFIX}_{Entity}_{Action}
```

| Part | Rule | Source |
|---|---|---|
| Prefix | Three letters, in capitals. No prefix if no listed type applies. `UT_` and `TF_` are exceptions to the length. | BGS p.8, MX, Decision |
| Entity | The most prominent entity the flow handles, judged from the context. It also indicates which module or folder the flow belongs in. | BGS p.8 |
| Action | Clearly describes what is done to that entity. May be left out when the prefix already says it, as in `VAL_Training`. | BGS p.8-9 |

Context decides the entity. Both flows below clear the same association:

- From the Training edit page: `ACT_Training_RemoveTrainee`
- From the Trainee edit page: `ACT_Trainee_AbandonTraining`

### 3.2 Prefixes

**Pages and general use**

| Type | Prefix | Example or note | Source |
|---|---|---|---|
| Action button, menu or navigation item | `ACT_` | `ACT_Training_RemoveTrainee`. `IVK_` is historical. | BGS p.8, MX |
| Data source returning a single object | `DSS_` | Replaces Mendix `DS_` | BGS p.8 |
| Data source returning a list | `DSL_` | `DSL_Training_GetSelectableTrainers`. Replaces Mendix `DS_`. | BGS p.8-9 |
| On enter | `OEN_` | Input elements | MX |
| On change | `OCH_` | Input elements | MX |
| On leave | `OLE_` | Input elements | MX |
| Validation | `VAL_` | `VAL_Training` | BGS p.9, MX |
| Calculated attribute | `CAL_` | `CAL_{Entity}_{Attribute}` | MX |
| Subflow | *none* | `Employee_Deactivate`. Do not use `SUB_`. | BGS p.8 |
| Deeplink microflow | `DLM_` | **Legacy.** Use page and microflow URLs instead, see section 4. | BGS p.8, Decision |

**Entity events**

| Event | Before | After |
|---|---|---|
| Commit | `BCO_` | `ACO_` |
| Create | `BCR_` | `ACR_` |
| Delete | `BDE_` | `ADE_` |
| Rollback | `BRO_` | `ARO_` |

Example: `ACO_Order_CalculateTotalOrderAmount`. (MX)

**App events** (MX)

| Event | Microflow name | Prefix for the sub-microflows it calls |
|---|---|---|
| After startup | `AfterStartUp` | `ASU_` |
| Before shutdown | `BeforeShutDown` | `BSD_` |
| Health check | `HealthCheck` | `HCH_` |

**Scheduled events, workflows and case management**

| Type | Prefix | Note | Source |
|---|---|---|---|
| Scheduled event microflow | `SCE_` **changed** | Same name as the scheduled event, plus the prefix | BGS p.10, MX |
| Workflow user assignment | `WFA_` | Returns the users who can perform the task | MX |
| Workflow system action | `WFS_` | Accepts a workflow object, returns a task result | MX |
| Workflow on created event | `WFC_` | Runs when a user task is created | MX |
| Dynamic Case Management | `DCM_` | All DCM microflows, whatever their type | MX |

**Integrations**

| Type | Prefix | Source |
|---|---|---|
| Consumed web service operation | `CWS_` | MX |
| Consumed REST operation | `CRS_` | MX |
| Published web service operation | `PWS_` | MX |
| Published REST operation | `PRS_` | BGS p.64, MX |
| Published OData operation | `POS_` | BGS p.64, MX |

For `PRS_` and `POS_`, the middle part is the **service name**, not the entity: `PRS_Orders_Authentication`. This is a deliberate exception. (BGS p.64)

**Tests**

| Type | Prefix | Source |
|---|---|---|
| Unit test | `UT_`. Do not use `TEST_` for new tests, although the Unit Testing module also recognises it. | BGS p.8, MX, Decision |
| Testflow | `TF_` | MX |

A unit test or testflow is named `UT_{Entity}_{Action}_{Scenario}`, for example `UT_Order_CalculateTotal_HappyPath` for `ACT_Order_CalculateTotal`. The entity matches its `Unit Tests/<Entity>` folder, and the tested flow's own prefix is left out. Scenario names are descriptive, never `Test1`. (Decision)

### 3.3 Parameters and variables

The casing shows what a parameter or variable holds. This applies to microflows and nanoflows. (Decision)

| Type | Casing | Example |
|---|---|---|
| Object | PascalCase | `$Customer` |
| List | PascalCase, ending in `List` | `$CustomerList` |
| Everything else: String, Boolean, Integer/Long, Decimal, Date and time, Enumeration | camelCase | `$isValid`, `$windowStart`, `$orderStatus` |

- Do not use names that differ only in casing, such as `$Order` and `$order`, in the same flow. (Decision)
- Built-in Mendix variables, such as `$currentUser` and `$latestError`, keep their own names.
- Java and JavaScript action parameters always use camelCase, including objects and lists. See section 5. (BGS p.33)

## 4. Pages, layouts and snippets

### Pages

Pages take a suffix instead of a prefix. (MX)

| Purpose | Suffix |
|---|---|
| List objects of one entity | `_Overview` |
| Create an object | `_New` |
| Update an object | `_Edit` |
| Create or update an object | `_NewEdit` |
| View an object, read-only | `_View` |
| Select one object | `_Select` |
| Select multiple objects | `_MultiSelect` |
| Tooltip | `_Tooltip` |
| Perform a workflow user task (one page per task) | `_Workflow` |

### Home pages

| Device | Default | Per role |
|---|---|---|
| Desktop | `Home_Desktop_Default` | `Home_Desktop_{UserRole}` |
| Tablet | `Home_Tablet_Default` | `Home_Tablet_{UserRole}` |
| Mobile | `Home_Phone_Default` | `Home_Phone_{UserRole}` |

`Home_` is treated as part of the page name, not as a prefix, so it was not capitalised. (MX)

### Page and microflow URLs

These replace deeplinks. (MX-general)

| Rule | Example |
|---|---|
| Start with a static segment, never with a parameter | `user/{User/Id}` |
| Give each parameter its own segment | `product/{Product/Name}`, not `product-{Product/Name}` |
| Separate words in a static segment with `-` | `orders/request-return-label` |
| Start with a strong, unique prefix so URLs do not conflict | |

URL segments are not document prefixes, so they are not capitalised.

### Snippets and layouts

| Type | Prefix | Source |
|---|---|---|
| Snippet | `SNP_` (Mendix: `SNIP_`) | BGS p.9 |
| Responsive web layout | `Responsive_` | MX |
| Tablet web layout | `Tablet_` | MX |
| Phone web layout | `Phone_` | MX |
| Native phone layout | `NativePhone_` | MX |
| Popup layout | `Popup_` | MX |
| Atlas-specific layout | `Atlas_` | MX |

Layout prefixes use the default Mendix spelling, so they are an exception to both the three-letter and the capitals rule. (Decision)

## 5. Other documents

| Type | Convention | Example | Source |
|---|---|---|---|
| Enumeration | `ENU_` (Mendix: `ENUM_`); name reflects the business context | `ENU_ShippingStatus` | BGS p.9, MX |
| Constant | No prefix, capitalise each word. Must be understandable to customers. Explain it and its possible values in the Documentation field. | `ReportFileRetentionDays` | BGS p.9 |
| Scheduled event | No prefix, capitalise each word. Must be understandable to customers. Document the effect of turning it on or off, the interval and the time. | `DeleteReportFileAfterRetentionPeriod`, with microflow `SCE_DeleteReportFileAfterRetentionPeriod` | BGS p.10 |
| JSON structure | `JSN_` (Mendix: `JSON_`) | | BGS p.10 |
| Import mapping | `IMM_` | | MX |
| Export mapping | `EXM_` | | MX |
| XML schema | `XSD_` | | MX |
| Deeplink document | `DL_`. **Legacy**, see section 4. | | MX, Decision |
| Java action | `JAA_` **changed** | | BGS p.10 |
| JavaScript action | `JSA_` | | BGS p.10 |
| Java(Script) action parameter | camelCase for all types, starting with a lowercase letter; avoid Java reserved words. JavaScript action parameter names may contain only letters. | `audioFile` | BGS p.33, [Mendix](https://docs.mendix.com/refguide/javascript-actions/) |
| Workflow | Matches the context entity; noun + verb; reflects the goal of the process | `EmployeeOnboarding` | MX |

### Published REST and OData services (BGS p.64)

| Item | Convention | Example |
|---|---|---|
| Service document | No prefix, because the name appears in the URL and the OpenAPI documentation | `Orders` |
| Path | Service name plus major version only | `orders/v1/` |
| Resource names | Nouns, not verbs | `Orders`, not `GetOrders` |
| OData exposed set name | Correct irregular plurals; the default only appends an "s" | Fix `Addresss` |

## 6. Branches and versions

| Item | Convention | Example | Source |
|---|---|---|---|
| Feature branch | `feature/<ticket>-<short-description>` | | BGS p.36 |
| Release branch | `release/<version>` | `release/10.5.0` | BGS p.36 |
| Hotfix branch | `hotfix/*`; the rest of the name is not defined | | BGS p.35 |
| Version | `<Mendix major>.<production deployments on that major>.<hotfixes since that release>`, plus a build number here or in the release notes | `10.5.0.<build>` | BGS p.37 |
| Tag on main | The version number | `10.5.0` | BGS p.36 |

Branch names were left in lowercase, because `feature/` is a Git path and not a document prefix.

## 7. Folder structure

### 7.1 Principles

- The structure may vary per module or project, for example by grouping on business process. The structure below is the default. (BGS p.6)
- Create one folder per entity, with a folder per document type inside it. (BGS p.6)
- An entity folder has exactly the name of an entity in the same module. (Decision)
- When the most prominent entity comes from another module, start the folder name with an underscore: `_<Entity>`, for example `_Account` for `Administration.Account`. Such a folder is not checked against the module's entities. The same applies to the entity folders in `Unit Tests`. (Decision)
- Put a flow or page in the folder of the entity that is most prominent in it. (BGS p.6)
- Put documents that apply to several entities, or to the whole module, in the module-wide folders. (BGS p.6)
- Put `Unit Tests` on the same level as the entity folders, with a folder per entity inside it. (BGS p.6)
- Folder names clearly identify their contents. The fixed names `Flows`, `Pages` and `Resources`, and the flow folders such as `ACT` and `DS`, repeat under every entity, which deliberately deviates from the Mendix advice to use unique names. (Decision)
- Inside `Flows`, group flows in the folders from [section 7.3](#73-flow-folders). Create a flow folder only when there is something to put in it. (Decision)
- A `SUB` folder is required when a `Flows` folder has more than 10 subflows. With 10 or fewer, they may sit directly in `Flows`. Count each `Flows` folder separately. (Decision)
- Resources used by one entity go in that entity's `Resources` folder. All others go in the module-wide `Resources` folder. (Decision)

### 7.2 Default structure (BGS p.7, extended)

`<...>` is a placeholder in the PDF. Folders are shown with a trailing `/`; the other lines describe contents. The PDF only has `ACT`, `DS` and `SUB` as flow folders; the others were added by decision.

```
<Module>/
├── <Entity>/
│   ├── Flows/
│   │   ├── ACT/                      action flows
│   │   ├── DS/                       data source flows
│   │   ├── SUB/                      subflows, required above 10
│   │   ├── VAL/                      validation flows
│   │   ├── CAL/                      calculated attribute microflows
│   │   ├── EEV/                      entity event microflows
│   │   ├── IEV/                      input event flows
│   │   ├── SCE/                      scheduled event microflows
│   │   └── WFL/                      workflow microflows
│   ├── Pages/
│   │   ├── Pages
│   │   └── Snippets
│   └── Resources/                     entity-specific
├── _<OtherModuleEntity>/              entity from another module, same content as <Entity>/
├── Unit Tests/
│   └── <Entity>/
│       ├── Unit Test Flows/
│       │   ├── Unit test microflows
│       │   └── Testflows
│       └── Unit Test Resources/
│           └── Unit test enumerations
├── Flows/                             module-wide
│   ├── ACT/                          action flows
│   ├── DS/                           data source flows
│   ├── SUB/                          subflows, required above 10
│   ├── VAL/                          validation flows
│   ├── IEV/                          input event flows
│   ├── SCE/                          scheduled event microflows
│   ├── WFL/                          workflow microflows
│   ├── AEV/                          app event microflows
│   ├── DCM/                          Dynamic Case Management microflows
│   └── INT/                          integration microflows
├── Pages/                             module-wide
│   ├── Pages
│   └── Snippets
└── Resources/                         module-wide
    ├── Enumerations
    └── Constants
```

The PDF labels the module-wide folders `<Module wide Flows>`, `<Module wide Pages>` and `<Module wide Resources>`. Its text calls the last one simply "Resources", so the short names are used here for all three.

### 7.3 Flow folders

These are folder names only, **not prefixes**. A flow keeps its own prefix: `ACO_Order_CalculateTotalOrderAmount` goes in `EEV` and is never named `EEV_Order_...`.

| Folder | Stands for | Holds | Entity | Module-wide | Source |
|---|---|---|---|---|---|
| `ACT` | Action | `ACT_` | Yes | Yes | BGS p.7 |
| `DS` | Data source | `DSS_`, `DSL_` | Yes | Yes | BGS p.7 |
| `SUB` | Subflow | Subflows, which have no prefix. Required above 10 subflows, otherwise optional. | Yes | Yes | BGS p.7, Decision |
| `VAL` | Validation | `VAL_` | Yes | Yes | Decision |
| `CAL` | Calculated attribute | `CAL_` | Yes | No | Decision |
| `EEV` | Entity event | `BCO_`, `ACO_`, `BCR_`, `ACR_`, `BDE_`, `ADE_`, `BRO_`, `ARO_` | Yes | No | Decision |
| `IEV` | Input event | `OEN_`, `OCH_`, `OLE_` | Yes | Yes | Decision |
| `SCE` | Scheduled event | `SCE_` | Yes | Yes | Decision |
| `WFL` | Workflow | `WFA_`, `WFS_`, `WFC_` | Yes | Yes | Decision |
| `AEV` | App event | `AfterStartUp`, `BeforeShutDown`, `HealthCheck`, `ASU_`, `BSD_`, `HCH_` | No | Yes | Decision |
| `DCM` | Dynamic Case Management | `DCM_` | No | Yes | Decision |
| `INT` | Integration | `CRS_`, `CWS_`, `PRS_`, `PWS_`, `POS_` | No | Yes | Decision |

Two types are not in this table: `UT_` and `TF_` flows go under `Unit Tests`, and the legacy `DLM_` flows get no folder of their own.

### 7.4 Project folder on disk

Store exported warning suppression rules in a `DevelopmentResources` folder in the project. (BGS p.33)

## 8. Not covered by either source

These need a rule if you want the document to be complete:

- **Folders** for mappings, JSON structures, XML schemas, published and consumed services, Java and JavaScript actions, layouts, and the workflow and scheduled event documents themselves (their microflows are covered in section 7.3).
- **Prefixes** for rules, message definitions, building blocks, page templates, image collections, regular expressions and task queues.
- **The middle part** of `CRS_`, `CWS_` and `PWS_` names: entity or service?
- **Hotfix branch** names after `hotfix/`.

## 9. Prefixes changed to capitals

| Document | Original | Now | Original source |
|---|---|---|---|
| Scheduled event microflow | `ScE_` | `SCE_` | BGS p.10 (Mendix already uses `SCE_`) |
| Java action | `JaA_` | `JAA_` | BGS p.10 |

`JAA_` (Java) and `JSA_` (JavaScript) now differ by one letter, so they are easier to mix up.
