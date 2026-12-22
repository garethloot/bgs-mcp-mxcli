# BGS naming conventions, section 3.2: microflow and nanoflow prefixes.

RULE_ID = "BGS001"
RULE_NAME = "KnownFlowPrefix"
DESCRIPTION = "A microflow or nanoflow prefix is one from the BGS conventions (section 3.2); subflows have no prefix"
CATEGORY = "naming"
SEVERITY = "error"

# Override in .claude/lint-config.yaml under BGS001 -> options -> prefixes.
KNOWN = [
    "ACT_", "DSS_", "DSL_", "OEN_", "OCH_", "OLE_", "VAL_", "CAL_",
    "BCO_", "ACO_", "BCR_", "ACR_", "BDE_", "ADE_", "BRO_", "ARO_",
    "ASU_", "BSD_", "HCH_",
    "SCE_", "WFA_", "WFS_", "WFC_", "DCM_",
    "CWS_", "CRS_", "PWS_", "PRS_", "POS_",
    "UT_", "TF_",
]

# Prefixes BGS002 reports as deprecated; not reported twice here.
DEPRECATED = ["IVK_", "DS_", "SUB_", "TEST_", "DLM_", "SCH_", "SE_"]

PREFIX = "^[A-Z]{2,4}_"

def check():
    known = get_list_option("prefixes", KNOWN)
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE":
            continue
        if not matches(m.name, PREFIX):
            continue
        prefix = m.name.split("_", 1)[0] + "_"
        if prefix in known or prefix in DEPRECATED:
            continue
        violations.append(violation(
            message = "%s '%s' uses prefix %s, which is not in the BGS conventions" % (
                m.document_noun_title, m.name, prefix),
            location = location(module = m.module_name, document_type = m.document_noun_title, document_name = m.name),
            suggestion = "Use a prefix from section 3.2, or drop it if this is a subflow",
        ))
    return violations
