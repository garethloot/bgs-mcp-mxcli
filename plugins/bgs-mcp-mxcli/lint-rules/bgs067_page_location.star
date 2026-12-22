# BGS naming conventions, section 7.2: pages and snippets sit in a Pages folder.

RULE_ID = "BGS067"
RULE_NAME = "PageLocation"
DESCRIPTION = "Pages and snippets sit in <Entity>/Pages, or in the module-wide Pages when not tied to one entity"
CATEGORY = "structure"
SEVERITY = "warning"

RESERVED = ["Flows", "Pages", "Resources", "Unit Tests"]

def placed_ok(folder):
    seg = folder.split("/")
    if seg[0] == "Pages":
        return True
    return len(seg) >= 2 and seg[0] not in RESERVED and seg[1] == "Pages"

def check():
    violations = []
    for kind, docs in [("Page", pages()), ("Snippet", snippets())]:
        for d in docs:
            if placed_ok(d.folder):
                continue
            violations.append(violation(
                message = "%s '%s' belongs in a Pages folder, but it is in '%s'" % (
                    kind, d.name, d.folder or "(module root)"),
                location = location(module = d.module_name, document_type = kind.lower(), document_name = d.name),
                suggestion = "Move it to <Entity>/Pages, or to the module-wide Pages when it is not tied to one entity",
            ))
    return violations
