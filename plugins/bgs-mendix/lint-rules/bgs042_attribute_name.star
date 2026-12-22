# BGS naming conventions, section 2: attributes are PascalCase; a technical attribute starts with one underscore.

RULE_ID = "BGS042"
RULE_NAME = "AttributeName"
DESCRIPTION = "An attribute name is PascalCase without underscores; a technical attribute starts with one underscore (_SyncId)"
CATEGORY = "naming"
SEVERITY = "warning"

def check():
    violations = []
    for e in entities():
        for a in attributes_for(e.qualified_name):
            base = a.name[1:] if a.name.startswith("_") else a.name
            if "_" not in base and is_pascal_case(base):
                continue
            violations.append(violation(
                message = "Attribute %s.%s should be PascalCase without underscores (a technical attribute may start with one '_')" % (
                    e.name, a.name),
                location = location(module = e.module_name, document_type = "entity", document_name = e.name),
                suggestion = "Rename to e.g. FirstName, or _FirstName for a technical attribute",
            ))
    return violations
