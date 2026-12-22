# BGS naming conventions, section 3.2: DSL_ is a data source returning a list.

RULE_ID = "BGS004"
RULE_NAME = "DslReturnsList"
DESCRIPTION = "A DSL_ data source flow returns a list"
CATEGORY = "naming"
SEVERITY = "error"

def check():
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE" or not m.name.startswith("DSL_"):
            continue
        if m.return_type.lower().startswith("list"):
            continue
        violations.append(violation(
            message = "%s '%s' starts with DSL_ but does not return a list (it returns '%s')" % (
                m.document_noun_title, m.name, m.return_type or "nothing"),
            location = location(module = m.module_name, document_type = m.document_noun_title, document_name = m.name),
            suggestion = "Return a list, or rename it to DSS_ if it returns one object",
        ))
    return violations
