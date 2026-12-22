# BGS naming conventions, section 3.2: DSS_ is a data source returning a single object.

RULE_ID = "BGS003"
RULE_NAME = "DssReturnsObject"
DESCRIPTION = "A DSS_ data source flow returns a single object"
CATEGORY = "naming"
SEVERITY = "error"

def check():
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE" or not m.name.startswith("DSS_"):
            continue
        rt = m.return_type
        if not (rt.lower().startswith("list") or rt in ["", "Void", "Nothing"]):
            continue
        violations.append(violation(
            message = "%s '%s' starts with DSS_ but does not return a single object (it returns '%s')" % (
                m.document_noun_title, m.name, rt or "nothing"),
            location = location(module = m.module_name, document_type = m.document_noun_title, document_name = m.name),
            suggestion = "Return one object, or rename it to DSL_ if it returns a list",
        ))
    return violations
