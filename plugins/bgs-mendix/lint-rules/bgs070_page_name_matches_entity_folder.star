# BGS naming conventions, sections 4 and 7.1: a page in an entity folder is <Entity>_<Suffix>,
# a snippet SNP_<Entity>_<Name>. A folder '_<Entity>' is for an entity of another module.

RULE_ID = "BGS070"
RULE_NAME = "PageNameMatchesEntityFolder"
DESCRIPTION = "A page in an entity folder starts with <Entity>_, a snippet with SNP_<Entity>_"
CATEGORY = "naming"
SEVERITY = "warning"

RESERVED = ["Flows", "Pages", "Resources", "Unit Tests"]

def folder_entity(name):
    if name.startswith("_"):
        return name[1:].replace(".", " ").split(" ")[-1]
    return name

def check():
    violations = []
    for kind, docs, prefix in [("Page", pages(), ""), ("Snippet", snippets(), "SNP_")]:
        for d in docs:
            seg = d.folder.split("/")
            if seg[0] == "" or seg[0] in RESERVED:
                continue
            entity = folder_entity(seg[0])
            start = prefix + entity + "_"
            if d.name.startswith(start) or (kind == "Snippet" and d.name == prefix + entity):
                continue
            violations.append(violation(
                message = "%s '%s' is in the folder of entity %s, so its name should start with %s" % (
                    kind, d.name, entity, start),
                location = location(module = d.module_name, document_type = kind.lower(), document_name = d.name),
                suggestion = "Rename it to %s..., or move it to the folder of the entity it shows" % start,
            ))
    return violations
