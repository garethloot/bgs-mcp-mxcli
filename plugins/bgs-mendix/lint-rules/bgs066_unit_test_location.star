# BGS naming conventions, section 7.2: Unit Tests/<Entity>/Unit Test Flows holds unit tests and testflows.

RULE_ID = "BGS066"
RULE_NAME = "UnitTestLocation"
DESCRIPTION = "A UT_ unit test or TF_ testflow sits in Unit Tests/<Entity>/Unit Test Flows"
CATEGORY = "structure"
SEVERITY = "warning"

UNIT_TESTS = "Unit Tests"
PREFIXES = ["UT_", "TF_", "TEST_"]

def placed_ok(folder):
    seg = folder.split("/")
    return len(seg) >= 3 and seg[0] == UNIT_TESTS and seg[2] == "Unit Test Flows"

def check():
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE":
            continue
        is_test = False
        for p in PREFIXES:
            if m.name.startswith(p):
                is_test = True
                break
        if not is_test or placed_ok(m.folder):
            continue
        violations.append(violation(
            message = "%s '%s' is a unit test or testflow but is in '%s'" % (
                m.document_noun_title, m.name, m.folder or "(module root)"),
            location = location(module = m.module_name, document_type = m.document_noun_title, document_name = m.name),
            suggestion = "Move it to %s/<Entity>/Unit Test Flows" % UNIT_TESTS,
        ))
    return violations
