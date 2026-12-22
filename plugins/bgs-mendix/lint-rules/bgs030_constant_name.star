# BGS naming conventions, section 5: constants have no prefix and capitalise each word.

RULE_ID = "BGS030"
RULE_NAME = "ConstantName"
DESCRIPTION = "A constant has no prefix and is PascalCase (ReportFileRetentionDays)"
CATEGORY = "naming"
SEVERITY = "warning"

def check():
    violations = []
    for c in constants():
        if "_" not in c.name and is_pascal_case(c.name):
            continue
        violations.append(violation(
            message = "Constant '%s' should have no prefix and capitalise each word" % c.name,
            location = location(module = c.module_name, document_type = "constant", document_name = c.name),
            suggestion = "Use a name a customer understands, e.g. ReportFileRetentionDays",
        ))
    return violations
