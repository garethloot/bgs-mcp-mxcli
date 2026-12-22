# BGS naming conventions, section 7.2: an entity folder holds only Flows, Pages and Resources;
# a unit test entity folder holds only Unit Test Flows and Unit Test Resources.

RULE_ID = "BGS061"
RULE_NAME = "EntityFolderContent"
DESCRIPTION = "An entity folder holds only the folders Flows, Pages and Resources (in Unit Tests: Unit Test Flows and Unit Test Resources), and no documents directly"
CATEGORY = "structure"
SEVERITY = "warning"

RESERVED = ["Flows", "Pages", "Resources", "Unit Tests"]
UNIT_TESTS = "Unit Tests"
ENTITY_CHILDREN = ["Flows", "Pages", "Resources"]
UNIT_TEST_CHILDREN = ["Unit Test Flows", "Unit Test Resources"]

def allowed_children(path):
    """The folders allowed in path if it is an entity folder, else None."""
    seg = path.split("/")
    if len(seg) == 1 and seg[0] not in RESERVED:
        return ENTITY_CHILDREN
    if len(seg) == 2 and seg[0] == UNIT_TESTS:
        return UNIT_TEST_CHILDREN
    return None

def check():
    violations = []
    for f in folders():
        if f.depth < 2:
            continue
        allowed = allowed_children(f.parent_path)
        if allowed == None or f.name in allowed:
            continue
        violations.append(violation(
            message = "Folder '%s' is in entity folder '%s', which should only hold %s" % (
                f.path, f.parent_path, ", ".join(allowed)),
            location = location(module = f.module_name, document_type = "folder", document_name = f.path),
            suggestion = "Move its contents into %s" % " or ".join(allowed),
        ))
    for d in documents():
        if d.folder == "":
            continue
        allowed = allowed_children(d.folder)
        if allowed == None:
            continue
        violations.append(violation(
            message = "%s '%s' sits directly in entity folder '%s'" % (
                d.kind.lower().replace("_", " ").capitalize(), d.name, d.folder),
            location = location(module = d.module_name, document_type = d.kind.lower(), document_name = d.name),
            suggestion = "Move it into %s/%s" % (d.folder, " or ".join(allowed)),
        ))
    return violations
