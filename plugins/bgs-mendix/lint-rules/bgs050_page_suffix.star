# BGS naming conventions, section 4: pages take a suffix instead of a prefix.
# A warning, not an error: a page that fits none of the suffixes is allowed when none applies.

RULE_ID = "BGS050"
RULE_NAME = "PageSuffix"
DESCRIPTION = "A page name ends with a known suffix (_Overview, _New, _Edit, _NewEdit, _View, _Select, _MultiSelect, _Tooltip, _Workflow)"
CATEGORY = "naming"
SEVERITY = "warning"

# Override in .claude/lint-config.yaml under BGS050 -> options -> suffixes.
SUFFIXES = ["_Overview", "_New", "_Edit", "_NewEdit", "_View", "_Select",
            "_MultiSelect", "_Tooltip", "_Workflow"]

def check():
    suffixes = get_list_option("suffixes", SUFFIXES)
    violations = []
    for p in pages():
        if p.name.startswith("Home_"):
            continue            # home pages: BGS051
        ok = False
        for s in suffixes:
            if p.name.endswith(s):
                ok = True
                break
        if ok:
            continue
        violations.append(violation(
            message = "Page '%s' does not end with a known suffix (%s)" % (p.name, ", ".join(suffixes)),
            location = location(module = p.module_name, document_type = "page", document_name = p.name),
            suggestion = "Use the suffix that matches the page's purpose, e.g. %s_Overview" % p.name.split("_")[0],
        ))
    return violations
