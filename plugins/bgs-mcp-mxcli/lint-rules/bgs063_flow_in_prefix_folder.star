# BGS naming conventions, section 7.3: a flow sits in the flow folder that holds its prefix.

RULE_ID = "BGS063"
RULE_NAME = "FlowInPrefixFolder"
DESCRIPTION = "A prefixed flow sits in its flow folder (ACT_ in Flows/ACT, DSS_/DSL_ in Flows/DS, ACO_ in Flows/EEV, ...), at entity or module level as section 7.3 allows"
CATEGORY = "structure"
SEVERITY = "warning"

RESERVED = ["Flows", "Pages", "Resources", "Unit Tests"]

# Prefix -> flow folder.
FOLDER = {
    "ACT_": "ACT",
    "DSS_": "DS", "DSL_": "DS",
    "VAL_": "VAL",
    "CAL_": "CAL",
    "BCO_": "EEV", "ACO_": "EEV", "BCR_": "EEV", "ACR_": "EEV",
    "BDE_": "EEV", "ADE_": "EEV", "BRO_": "EEV", "ARO_": "EEV",
    "OEN_": "IEV", "OCH_": "IEV", "OLE_": "IEV",
    "SCE_": "SCE",
    "WFA_": "WFL", "WFS_": "WFL", "WFC_": "WFL",
    "ASU_": "AEV", "BSD_": "AEV", "HCH_": "AEV",
    "DCM_": "DCM",
    "CWS_": "INT", "CRS_": "INT", "PWS_": "INT", "PRS_": "INT", "POS_": "INT",
}
APP_FLOWS = ["AfterStartUp", "BeforeShutDown", "HealthCheck"]

ENTITY_ONLY = ["CAL", "EEV"]
MODULE_ONLY = ["AEV", "DCM", "INT"]

def in_folder(folder, path):
    return folder == path or folder.startswith(path + "/")

def placed_ok(folder, flow_folder):
    seg = folder.split("/")
    if flow_folder not in ENTITY_ONLY and in_folder(folder, "Flows/" + flow_folder):
        return True
    if (flow_folder not in MODULE_ONLY and len(seg) >= 3 and seg[0] not in RESERVED
            and seg[1] == "Flows" and seg[2] == flow_folder):
        return True
    return False

def wanted_text(flow_folder):
    if flow_folder in ENTITY_ONLY:
        return "<Entity>/Flows/%s" % flow_folder
    if flow_folder in MODULE_ONLY:
        return "Flows/%s (module-wide)" % flow_folder
    return "<Entity>/Flows/%s, or Flows/%s when it is not tied to one entity" % (flow_folder, flow_folder)

def check():
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE":
            continue
        if m.name in APP_FLOWS:
            flow_folder, why = "AEV", "is an app event microflow"
        else:
            prefix = m.name.split("_", 1)[0] + "_" if "_" in m.name else ""
            flow_folder = FOLDER.get(prefix)
            if flow_folder == None:
                continue        # subflow, unit test or unknown prefix: other rules
            why = "starts with %s" % prefix
        if placed_ok(m.folder, flow_folder):
            continue
        violations.append(violation(
            message = "%s '%s' %s and belongs in %s, but it is in '%s'" % (
                m.document_noun_title, m.name, why, wanted_text(flow_folder), m.folder or "(module root)"),
            location = location(module = m.module_name, document_type = m.document_noun_title, document_name = m.name),
            suggestion = "Move it to %s" % wanted_text(flow_folder),
        ))
    return violations
