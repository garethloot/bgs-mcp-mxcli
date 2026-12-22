# BGS naming conventions, section 3.2: prefixes that are not used any more.

RULE_ID = "BGS002"
RULE_NAME = "DeprecatedFlowPrefix"
DESCRIPTION = "A microflow or nanoflow does not use a historical or Mendix-default prefix that BGS replaced (IVK_, DS_, SUB_, TEST_, DLM_, SCH_)"
CATEGORY = "naming"
SEVERITY = "warning"

# Prefix -> what to use instead.
REPLACEMENT = {
    "IVK_": "ACT_ (IVK_ is historical)",
    "DS_": "DSS_ for a single object or DSL_ for a list",
    "SUB_": "no prefix: subflows have none",
    "TEST_": "UT_ for new unit tests",
    "DLM_": "a page or microflow URL (deeplinks are legacy)",
    "SCH_": "SCE_",
    "SE_": "SCE_",
}

def check():
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE":
            continue
        for prefix, instead in REPLACEMENT.items():
            if not m.name.startswith(prefix):
                continue
            violations.append(violation(
                message = "%s '%s' uses the deprecated prefix %s" % (m.document_noun_title, m.name, prefix),
                location = location(module = m.module_name, document_type = m.document_noun_title, document_name = m.name),
                suggestion = "Use %s" % instead,
            ))
            break
    return violations
