# BGS naming conventions, section 2: entities are PascalCase, without underscores.

RULE_ID = "BGS041"
RULE_NAME = "EntityName"
DESCRIPTION = "An entity name is PascalCase, without underscores"
CATEGORY = "naming"
SEVERITY = "warning"

def check():
    violations = []
    for e in entities():
        if "_" not in e.name and is_pascal_case(e.name):
            continue
        violations.append(violation(
            message = "Entity '%s' should be PascalCase without underscores" % e.qualified_name,
            location = location(module = e.module_name, document_type = "entity", document_name = e.name),
            suggestion = "Use a singular PascalCase name without abbreviations, e.g. HousekeepingRecord",
        ))
    return violations
