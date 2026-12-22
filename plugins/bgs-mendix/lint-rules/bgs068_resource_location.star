# BGS naming conventions, sections 7.1 and 7.2: enumerations and constants sit in a Resources folder;
# unit test enumerations in Unit Tests/<Entity>/Unit Test Resources.

RULE_ID = "BGS068"
RULE_NAME = "ResourceLocation"
DESCRIPTION = "Enumerations and constants sit in <Entity>/Resources or the module-wide Resources (unit test enumerations in Unit Tests/<Entity>/Unit Test Resources)"
CATEGORY = "structure"
SEVERITY = "warning"

RESERVED = ["Flows", "Pages", "Resources", "Unit Tests"]
UNIT_TESTS = "Unit Tests"

def placed_ok(folder, allow_unit_test):
    seg = folder.split("/")
    if seg[0] == "Resources":
        return True
    if len(seg) >= 2 and seg[0] not in RESERVED and seg[1] == "Resources":
        return True
    return allow_unit_test and len(seg) >= 3 and seg[0] == UNIT_TESTS and seg[2] == "Unit Test Resources"

def check():
    violations = []
    for kind, docs, unit in [("Enumeration", enumerations(), True), ("Constant", constants(), False)]:
        for d in docs:
            if placed_ok(d.folder, unit):
                continue
            violations.append(violation(
                message = "%s '%s' belongs in a Resources folder, but it is in '%s'" % (
                    kind, d.name, d.folder or "(module root)"),
                location = location(module = d.module_name, document_type = kind.lower(), document_name = d.name),
                suggestion = "Move it to <Entity>/Resources when only that entity uses it, otherwise to the module-wide Resources",
            ))
    return violations
