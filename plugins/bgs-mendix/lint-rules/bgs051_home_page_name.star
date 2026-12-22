# BGS naming conventions, section 4: Home_<Desktop|Tablet|Phone>_<Default|UserRole>.

RULE_ID = "BGS051"
RULE_NAME = "HomePageName"
DESCRIPTION = "A home page is named Home_<Desktop|Tablet|Phone>_<Default|UserRole>, with an existing user role"
CATEGORY = "naming"
SEVERITY = "warning"

HOME = "^Home_(Desktop|Tablet|Phone)_([A-Za-z0-9]+)$"

def check():
    roles = {}
    for r in user_roles():
        roles[r.name] = True

    violations = []
    for p in pages():
        if not p.name.startswith("Home_"):
            continue
        found = find_all(p.name, HOME)
        if not found:
            message = "Home page '%s' should be named Home_<Desktop|Tablet|Phone>_<Default|UserRole>" % p.name
            suggestion = "Rename to e.g. Home_Desktop_Default"
        elif found[0][1] != "Default" and found[0][1] not in roles:
            message = "Home page '%s' names user role '%s', which does not exist" % (p.name, found[0][1])
            suggestion = "Use Default, or the name of an existing user role"
        else:
            continue
        violations.append(violation(
            message = message,
            location = location(module = p.module_name, document_type = "page", document_name = p.name),
            suggestion = suggestion,
        ))
    return violations
