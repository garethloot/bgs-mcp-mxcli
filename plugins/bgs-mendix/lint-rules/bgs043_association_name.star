# BGS naming conventions, section 2: keep the Mendix name <From>_<To>, or <From>_<Purpose>_<To>.

RULE_ID = "BGS043"
RULE_NAME = "AssociationName"
DESCRIPTION = "An association is named <FromEntity>_<ToEntity>, or <FromEntity>_<Purpose>_<ToEntity> when two entities have several associations"
CATEGORY = "naming"
SEVERITY = "warning"

def check():
    violations = []
    for a in associations():
        frm = a.from_entity.split(".")[-1]
        to = a.to_entity.split(".")[-1]
        if a.name == frm + "_" + to:
            continue
        if a.name.startswith(frm + "_") and a.name.endswith("_" + to) and len(a.name) > len(frm) + len(to) + 2:
            continue
        violations.append(violation(
            message = "Association '%s' between %s and %s should be named %s_%s or %s_<Purpose>_%s" % (
                a.qualified_name, frm, to, frm, to, frm, to),
            location = location(module = a.module_name, document_type = "association", document_name = a.name),
            suggestion = "Rename to %s_%s; check the name after renaming an entity" % (frm, to),
        ))
    return violations
