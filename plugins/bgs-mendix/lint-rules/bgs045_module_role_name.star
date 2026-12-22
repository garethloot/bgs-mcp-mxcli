# BGS naming conventions, section 1: module roles have a logical English name (Administrator, Employee).

RULE_ID = "BGS045"
RULE_NAME = "ModuleRoleName"
DESCRIPTION = "A module role name is PascalCase (Administrator, Employee)"
CATEGORY = "naming"
SEVERITY = "warning"

def check():
    violations = []
    seen = {}
    for r in module_roles():
        if r.name in seen:
            continue
        seen[r.name] = True
        name = r.name.split(".")[-1]
        if "_" not in name and is_pascal_case(name):
            continue
        violations.append(violation(
            message = "Module role '%s' should be PascalCase" % r.name,
            location = location(module = r.module_name, document_type = "module_role", document_name = name),
            suggestion = "Use a logical English name that reflects the access, e.g. Administrator",
        ))
    return violations
