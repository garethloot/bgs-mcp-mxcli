# BGS naming conventions, section 5: explain a constant and its possible values in its Documentation.

RULE_ID = "BGS031"
RULE_NAME = "ConstantDocumented"
DESCRIPTION = "A constant has documentation that explains it and its possible values"
CATEGORY = "quality"
SEVERITY = "warning"

def check():
    violations = []
    for c in constants():
        if c.description.strip() != "":
            continue
        violations.append(violation(
            message = "Constant '%s' has no documentation" % c.name,
            location = location(module = c.module_name, document_type = "constant", document_name = c.name),
            suggestion = "Explain in the Documentation field what the constant does and which values it accepts",
        ))
    return violations
