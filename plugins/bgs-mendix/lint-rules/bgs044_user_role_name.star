# BGS naming conventions, section 1: user roles are UpperCamelCase and singular.

RULE_ID = "BGS044"
RULE_NAME = "UserRoleName"
DESCRIPTION = "A user role name is UpperCamelCase (FunctionalAdministrator)"
CATEGORY = "naming"
SEVERITY = "warning"

def check():
    violations = []
    for r in user_roles():
        if "_" not in r.name and is_pascal_case(r.name):
            continue
        violations.append(violation(
            message = "User role '%s' should be UpperCamelCase" % r.name,
            location = location(module = "", document_type = "user_role", document_name = r.name),
            suggestion = "Use a singular UpperCamelCase name, e.g. FunctionalAdministrator",
        ))
    return violations
