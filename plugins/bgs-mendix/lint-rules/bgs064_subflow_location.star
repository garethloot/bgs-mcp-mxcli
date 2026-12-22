# BGS naming conventions, section 7.1: subflows sit in a Flows folder, or in its SUB folder.

RULE_ID = "BGS064"
RULE_NAME = "SubflowLocation"
DESCRIPTION = "A subflow (a flow without prefix) sits directly in a Flows folder or in Flows/SUB, at entity or module level"
CATEGORY = "structure"
SEVERITY = "warning"

RESERVED = ["Flows", "Pages", "Resources", "Unit Tests"]
UNIT_TESTS = "Unit Tests"
APP_FLOWS = ["AfterStartUp", "BeforeShutDown", "HealthCheck"]
PREFIX = "^[A-Z]{2,4}_"

def placed_ok(folder):
    seg = folder.split("/")
    if folder in ["Flows", "Flows/SUB"]:
        return True
    if len(seg) in [2, 3] and seg[0] not in RESERVED and seg[1] == "Flows" and (len(seg) == 2 or seg[2] == "SUB"):
        return True
    # helper flows for unit tests
    if len(seg) >= 3 and seg[0] == UNIT_TESTS and seg[2] == "Unit Test Flows":
        return True
    return False

def check():
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE":
            continue
        if m.name in APP_FLOWS or matches(m.name, PREFIX):
            continue
        if placed_ok(m.folder):
            continue
        violations.append(violation(
            message = "%s '%s' has no prefix, so it is a subflow, but it is in '%s'" % (
                m.document_noun_title, m.name, m.folder or "(module root)"),
            location = location(module = m.module_name, document_type = m.document_noun_title, document_name = m.name),
            suggestion = "Move it to <Entity>/Flows (or <Entity>/Flows/SUB), or to the module-wide Flows when it is not tied to one entity",
        ))
    return violations
