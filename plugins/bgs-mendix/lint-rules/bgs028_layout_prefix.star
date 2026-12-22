# BGS naming conventions, section 4: layout prefix.

RULE_ID = "BGS028"
RULE_NAME = "LayoutPrefix"
DESCRIPTION = "A layout name starts with Responsive_ or Tablet_ or Phone_ or NativePhone_ or Popup_ or Atlas_"
CATEGORY = "naming"
SEVERITY = "error"

KIND = "LAYOUT"
NOUN = "Layout"
PREFIXES = ["Responsive_", "Tablet_", "Phone_", "NativePhone_", "Popup_", "Atlas_"]

# Something that already looks like a prefix: 2 to 5 letters and an underscore.
WRONG_PREFIX = "^[A-Za-z]{2,5}_"

def check():
    violations = []
    for d in documents():
        if d.kind != KIND:
            continue
        ok = False
        for p in PREFIXES:
            if d.name.startswith(p):
                ok = True
                break
        if ok:
            continue
        base = d.name.split("_", 1)[1] if matches(d.name, WRONG_PREFIX) else d.name
        if len(PREFIXES) == 1:
            suggestion = "Rename to %s%s" % (PREFIXES[0], base)
        else:
            suggestion = "Rename it with one of: %s" % ", ".join(PREFIXES)
        violations.append(violation(
            message = "%s '%s' should start with %s" % (NOUN, d.name, " or ".join(PREFIXES)),
            location = location(module = d.module_name, document_type = d.kind.lower(), document_name = d.name),
            suggestion = suggestion,
        ))
    return violations
