# BGS naming conventions, section 7.1: one folder per entity.
# A top-level folder that is not Flows, Pages, Resources or Unit Tests is an entity folder, and so
# is every folder directly in Unit Tests. Its name must be an entity of the same module.
# A folder whose name starts with '_' (e.g. '_Account') is for an entity of another module and is
# not checked.

RULE_ID = "BGS060"
RULE_NAME = "EntityFolderExists"
DESCRIPTION = "An entity folder is named after an entity in its own module; folders starting with '_' (entities of other modules) are skipped"
CATEGORY = "structure"
SEVERITY = "error"

# Override in .claude/lint-config.yaml under BGS060 -> options -> reserved_folders.
RESERVED = ["Flows", "Pages", "Resources", "Unit Tests"]
UNIT_TESTS = "Unit Tests"

def check():
    reserved = get_list_option("reserved_folders", RESERVED)

    entity_names = {}           # module name -> {entity name: True}
    for e in entities():
        entity_names.setdefault(e.module_name, {})[e.name] = True

    violations = []
    for f in folders():
        if f.depth == 1 and f.name not in reserved:
            where = "top-level folder"
        elif f.depth == 2 and f.parent_path == UNIT_TESTS:
            where = "folder in '%s'" % UNIT_TESTS
        else:
            continue
        if f.name.startswith("_"):
            continue            # entity of another module: not checked
        if f.name in entity_names.get(f.module_name, {}):
            continue
        violations.append(violation(
            message = "Folder '%s' is an entity folder (%s), but module %s has no entity '%s'" % (
                f.path, where, f.module_name, f.name),
            location = location(module = f.module_name, document_type = "folder", document_name = f.path),
            suggestion = "Rename it to an entity of %s, prefix it with '_' if it is for an entity of another module (e.g. '_Account'), or move its contents to the module-wide Flows, Pages or Resources" % f.module_name,
        ))
    return violations
