# BGS naming conventions, section 7.3: the folders inside a Flows folder.

RULE_ID = "BGS062"
RULE_NAME = "FlowSubfolderName"
DESCRIPTION = "A folder in Flows is one of the flow folders: ACT, DS, SUB, VAL, CAL, EEV, IEV, SCE, WFL in an entity; ACT, DS, SUB, VAL, IEV, SCE, WFL, AEV, DCM, INT module-wide"
CATEGORY = "structure"
SEVERITY = "warning"

RESERVED = ["Flows", "Pages", "Resources", "Unit Tests"]
ENTITY_FOLDERS = ["ACT", "DS", "SUB", "VAL", "CAL", "EEV", "IEV", "SCE", "WFL"]
MODULE_FOLDERS = ["ACT", "DS", "SUB", "VAL", "IEV", "SCE", "WFL", "AEV", "DCM", "INT"]

def check():
    violations = []
    for f in folders():
        seg = f.parent_path.split("/")
        if f.parent_path == "Flows":
            allowed, level = MODULE_FOLDERS, "module-wide Flows folder"
        elif len(seg) == 2 and seg[1] == "Flows" and seg[0] not in RESERVED:
            allowed, level = ENTITY_FOLDERS, "Flows folder of entity %s" % seg[0]
        else:
            continue
        if f.name in allowed:
            continue
        violations.append(violation(
            message = "Folder '%s' is not a flow folder allowed in the %s (%s)" % (
                f.path, level, ", ".join(allowed)),
            location = location(module = f.module_name, document_type = "folder", document_name = f.path),
            suggestion = "Use one of the flow folders from section 7.3, or move the flows to the level where their folder is allowed",
        ))
    return violations
