# BGS naming conventions, sections 3.1 and 7.1: {PREFIX}_{Entity}_{Action}. The entity in the name
# says which entity folder the flow belongs in, so in an entity folder the two match.
# A folder '_<Entity>' is for an entity of another module; its name without '_' is used.

RULE_ID = "BGS069"
RULE_NAME = "FlowNameMatchesEntityFolder"
DESCRIPTION = "A flow in an entity folder is named {PREFIX}_{Entity}_{Action} (a subflow {Entity}_{Action}) after that entity"
CATEGORY = "naming"
SEVERITY = "warning"

RESERVED = ["Flows", "Pages", "Resources", "Unit Tests"]
UNIT_TESTS = "Unit Tests"
APP_FLOWS = ["AfterStartUp", "BeforeShutDown", "HealthCheck"]
PREFIX = "^[A-Z]{2,4}_"
# For these, the middle part is the service name, not the entity (section 3.2).
SERVICE_PREFIXES = ["PRS_", "POS_"]

def folder_entity(name):
    if name.startswith("_"):
        return name[1:].replace(".", " ").split(" ")[-1]
    return name

def entity_of(folder):
    seg = folder.split("/")
    if seg[0] == UNIT_TESTS:
        return folder_entity(seg[1]) if len(seg) >= 2 else None
    if seg[0] == "" or seg[0] in RESERVED:
        return None
    return folder_entity(seg[0])

def check():
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE" or m.name in APP_FLOWS:
            continue
        entity = entity_of(m.folder)
        if entity == None:
            continue
        if matches(m.name, PREFIX):
            prefix, rest = m.name.split("_", 1)
            prefix = prefix + "_"
            if prefix in SERVICE_PREFIXES:
                continue
            wanted = "%s%s_<Action>" % (prefix, entity)
        else:
            prefix, rest = "", m.name
            wanted = "%s_<Action>" % entity
        if rest == entity or rest.startswith(entity + "_"):
            continue
        violations.append(violation(
            message = "%s '%s' is in the folder of entity %s, so its name should be %s" % (
                m.document_noun_title, m.name, entity, wanted),
            location = location(module = m.module_name, document_type = m.document_noun_title, document_name = m.name),
            suggestion = "Rename it to %s, or move it to the folder of the entity it handles" % wanted,
        ))
    return violations
