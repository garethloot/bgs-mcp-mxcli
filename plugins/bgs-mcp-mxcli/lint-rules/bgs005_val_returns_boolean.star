# BGS naming conventions, section 3.2: VAL_ is a validation flow.

RULE_ID = "BGS005"
RULE_NAME = "ValReturnsBoolean"
DESCRIPTION = "A VAL_ validation flow returns a Boolean"
CATEGORY = "naming"
SEVERITY = "error"

def check():
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE" or not m.name.startswith("VAL_"):
            continue
        if m.return_type == "Boolean":
            continue
        violations.append(violation(
            message = "%s '%s' starts with VAL_ but returns '%s' instead of a Boolean" % (
                m.document_noun_title, m.name, m.return_type or "nothing"),
            location = location(module = m.module_name, document_type = m.document_noun_title, document_name = m.name),
            suggestion = "Return a Boolean, or drop the VAL_ prefix if this is not a validation",
        ))
    return violations
