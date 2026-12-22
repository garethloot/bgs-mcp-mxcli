---
name: bgs-naming
description: BGS naming conventions for every Mendix document and element - microflow and nanoflow prefixes, the PREFIX_Entity_Action pattern, parameters and variables, pages, snippets, layouts, enumerations, constants, scheduled events, integrations, Java and JavaScript actions, entities, attributes, associations, modules and roles. Load before naming or renaming anything, before creating any document, and when reviewing names. Replaces the Naming sections of microflow-common, validation-microflow, microflow-unit-testing, domain-model-common, java-action and javascript-action.
---

# BGS Naming Conventions

These conventions override every naming rule in the built-in skills. When a built-in skill gives a different name, prefix or casing, follow this skill. The full source with its reasoning is the team's `bgs-naming-conventions.md` (`${CLAUDE_PLUGIN_ROOT}/reference/bgs-naming-conventions.md`); this skill holds what is needed on every use.

## Precedence

- An explicit name from the user wins. Mention the BGS name once if it differs, then use the user's name.
- New documents always follow BGS. Do not copy a deviating name pattern from an existing module.
- Do not rename existing documents unless the user asks; report names that deviate instead.
- Where BGS and the Mendix best practices differ, BGS wins.

## Microflows and nanoflows

Pattern: `{PREFIX}_{Entity}_{Action}`.

- Prefix: three capitals and an underscore, chosen from the lists below. `UT_` and `TF_` are the only shorter prefixes. Use no prefix when no listed type applies.
- Entity: the most prominent entity the flow handles, judged from the context. It also decides the entity folder the flow goes in (see `bgs-folder-structure`).
- Action: a verb phrase that says what happens to the entity, such as `ACT_Order_Submit`. Leave it out only when the prefix already says it, as in `VAL_Training`.
- The context decides the entity: from the Training edit page `ACT_Training_RemoveTrainee`, from the Trainee edit page `ACT_Trainee_AbandonTraining`.
- Use the same verb for the same operation across a module.

Prefixes for pages and general use:

- `ACT_` action button, menu or navigation item.
- `DSS_` data source returning a single object.
- `DSL_` data source returning a list.
- `OEN_` on enter, `OCH_` on change, `OLE_` on leave of an input element.
- `VAL_` validation; returns a Boolean.
- `CAL_` calculated attribute, named `CAL_{Entity}_{Attribute}`.
- Subflow: no prefix, named `{Entity}_{Action}`, such as `Employee_Deactivate`.

Entity events, named `{PREFIX}_{Entity}_{Action}`, such as `ACO_Order_CalculateTotalOrderAmount`:

- Before/after commit `BCO_` / `ACO_`.
- Before/after create `BCR_` / `ACR_`.
- Before/after delete `BDE_` / `ADE_`.
- Before/after rollback `BRO_` / `ARO_`.
- Use these prefixes only for flows that are registered as that event handler.

App events:

- The event microflows themselves are named exactly `AfterStartUp`, `BeforeShutDown` and `HealthCheck`.
- Sub-microflows they call start with `ASU_`, `BSD_` and `HCH_`.

Scheduled events, workflows and case management:

- `SCE_` scheduled event microflow: `SCE_` plus the exact name of its scheduled event.
- `WFA_` workflow user assignment, `WFS_` workflow system action, `WFC_` workflow on-created event.
- `DCM_` every Dynamic Case Management microflow, whatever its type.

Integrations:

- `CWS_` consumed web service, `CRS_` consumed REST, `PWS_` published web service operation.
- `PRS_` published REST and `POS_` published OData operation. For these two the middle part is the service name, not the entity: `PRS_Orders_Authentication`.

Tests:

- `UT_` unit test, named `UT_{Entity}_{Action}_{Scenario}`, such as `UT_Order_CalculateTotal_HappyPath`. The entity is the entity folder under `Unit Tests`. Drop the tested flow's own prefix: test `ACT_Order_CalculateTotal` as `UT_Order_CalculateTotal_EmptyLineItems`. This replaces the naming in `microflow-unit-testing`.
- `TF_` testflow, same pattern.
- Scenario names are descriptive (`HappyPath`, `EmptyList`), never `Test1`.

Validation and before-commit validation:

- An entity validation is `VAL_{Entity}` or `VAL_{Entity}_{Purpose}`, such as `VAL_Employee_NewEdit`; a single-attribute validation `VAL_{Entity}_{Attribute}`.
- A before-commit validation handler is `BCO_{Entity}_Validate`.

## Parameters and variables

- Object: PascalCase, `$Customer`.
- List: PascalCase ending in `List`, `$CustomerList`.
- Every other type (String, Boolean, Integer, Long, Decimal, Date and time, Enumeration): camelCase, `$isValid`, `$windowStart`, `$orderStatus`.
- Never use two names in one flow that differ only in casing, such as `$Order` and `$order`.
- Built-in variables such as `$currentUser` and `$latestError` keep their own names.

## Pages, snippets and layouts

- Pages take a suffix, not a prefix: `{Entity}_Overview`, `_New`, `_Edit`, `_NewEdit`, `_View`, `_Select`, `_MultiSelect`, `_Tooltip`, `_Workflow` (one page per workflow user task). Use the suffix that fits the purpose; when none fits, a descriptive name is allowed.
- Home pages: `Home_Desktop_Default`, `Home_Tablet_Default`, `Home_Phone_Default`, or `Home_{Device}_{UserRole}` per role, with an existing user role.
- Snippets: `SNP_{Entity}_{Name}`, such as `SNP_Customer_Card`.
- Layouts keep the Mendix spelling: `Responsive_`, `Tablet_`, `Phone_`, `NativePhone_`, `Popup_`, `Atlas_`.
- Widget names stay as the page skills say: unique, descriptive camelCase.

## Page and microflow URLs

These replace deeplinks; do not create new `DLM_` microflows or `DL_` deeplink documents.

- Start with a static segment, never a parameter: `user/{User/Id}`.
- Give each parameter its own segment: `product/{Product/Name}`, not `product-{Product/Name}`.
- Write static segments in lowercase words joined by `-`: `orders/request-return-label`.
- Start with a strong, unique prefix so URLs do not conflict.

## Other documents

- Enumeration `ENU_`, named for the business context: `ENU_ShippingStatus`.
- Constant: no prefix, each word capitalised, understandable to customers: `ReportFileRetentionDays`. Always fill its Documentation with what it does and its possible values.
- Scheduled event: no prefix, each word capitalised, understandable to customers: `DeleteReportFileAfterRetentionPeriod`, with microflow `SCE_DeleteReportFileAfterRetentionPeriod`. Document the effect of turning it on or off, the interval and the time.
- JSON structure `JSN_`, import mapping `IMM_`, export mapping `EXM_`, XML schema `XSD_`.
- Java action `JAA_`, JavaScript action `JSA_`.
- Workflow: matches the context entity, noun plus verb, reflects the goal: `EmployeeOnboarding`.
- Published REST and OData service document: no prefix, because the name is in the URL: `Orders`. Path is the service name plus major version, `orders/v1/`. Resources are nouns (`Orders`, not `GetOrders`). Fix irregular plurals in OData exposed set names (`Addresses`, not `Addresss`).

## Java and JavaScript action parameters

- camelCase for every parameter type, objects and lists included, starting with a lowercase letter: `audioFile`, `customerList`. This replaces the PascalCase rule in `java-action` and `javascript-action`.
- Avoid Java reserved words.
- JavaScript action parameters contain only letters.
- The generated Java field and constructor argument and the JavaScript function argument follow the metamodel name; keep them in step as the built-in skills describe.

## Domain model

- Entity: PascalCase, singular, no abbreviations, no underscores: `Customer`, `HousekeepingRecord`.
- Attribute: PascalCase, no abbreviations, no underscores: `FirstName`. A technical attribute (not business data) starts with one underscore: `_SyncId`.
- Association: the name Mendix generates, `{FromEntity}_{ToEntity}`, such as `Person_Address`. With several associations between the same two entities, put the purpose between the names: `Person_Delivery_Address`. Never use a free-text or snake_case label as the association name; this replaces the label rule in `domain-model-common`.
- After renaming an entity, check that its associations still match.

## Modules and roles

- Module: UpperCamelCase, named for its responsibility: `CustomerManagement`.
- Customised Marketplace module: `{MarketplaceModuleName}_Custom`. Never change the original module.
- Published service module: one module per interface, scoped to one application or platform.
- Module role: a logical English name that reflects the access: `Administrator`, `Employee`.
- User role: UpperCamelCase and singular, the type of user: `FunctionalAdministrator`, `ReadOnly`.

## Constraints

- Never invent a prefix. A flow that fits no listed type has no prefix and is a subflow.
- Do not use the historical prefixes `IVK_`, `DS_`, `SUB_`, `TEST_`, `SCH_`, `SNIP_`, `ENUM_`, `JSON_`, `JaA_` or `ScE_` for new documents, even when a built-in skill or the module uses them.
- `DSS_` must return one object, `DSL_` a list, `VAL_` a Boolean. Choose the return type and the prefix together.
- Names cannot be Java keywords or Mendix reserved names (`type`, `id`, `owner`, `context`, `changedDate` and the others in the system prompt). Choose a descriptive alternative, such as `AddedOn` instead of `CreatedDate`.
