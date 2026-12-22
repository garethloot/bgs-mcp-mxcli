# BGS naming conventions, section 1: modules are UpperCamelCase; customised Marketplace modules end in _Custom.

RULE_ID = "BGS040"
RULE_NAME = "ModuleName"
DESCRIPTION = "A module name is UpperCamelCase, optionally ending in _Custom for a customised Marketplace module"
CATEGORY = "naming"
SEVERITY = "warning"

def check():
    violations = []
    for m in modules():
        base = m.name[:-len("_Custom")] if m.name.endswith("_Custom") else m.name
        if "_" not in base and is_pascal_case(base):
            continue
        violations.append(violation(
            message = "Module '%s' should be UpperCamelCase (or <MarketplaceModule>_Custom)" % m.name,
            location = location(module = m.name, document_type = "module", document_name = m.name),
            suggestion = "Name the module after its responsibility, e.g. CustomerManagement",
        ))
    return violations
