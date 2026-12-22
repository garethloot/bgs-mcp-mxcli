# BGS naming conventions, section 7.1: a SUB folder is required when a Flows folder has more than
# 10 subflows. With 10 or fewer they may sit directly in Flows. Each Flows folder counts separately.

RULE_ID = "BGS065"
RULE_NAME = "SubFolderRequired"
DESCRIPTION = "A Flows folder with more than 10 subflows directly in it moves them into a SUB folder"
CATEGORY = "structure"
SEVERITY = "error"

# Override in .claude/lint-config.yaml under BGS065 -> options -> max_subflows.
MAX_SUBFLOWS = 10
RESERVED = ["Flows", "Pages", "Resources", "Unit Tests"]
APP_FLOWS = ["AfterStartUp", "BeforeShutDown", "HealthCheck"]
PREFIX = "^[A-Z]{2,4}_"

def is_subflow(m):
    if m.microflow_type == "RULE" or m.name in APP_FLOWS:
        return False
    # SUB_ is a deprecated subflow prefix (BGS002): still a subflow.
    return m.name.startswith("SUB_") or not matches(m.name, PREFIX)

def is_flows_folder(path):
    seg = path.split("/")
    return path == "Flows" or (len(seg) == 2 and seg[1] == "Flows" and seg[0] not in RESERVED)

def check():
    limit = int(get_option("max_subflows", MAX_SUBFLOWS))

    counts = {}                 # (module, folder path) -> number of subflows directly in it
    for m in microflows():
        if is_subflow(m) and is_flows_folder(m.folder):
            key = (m.module_name, m.folder)
            counts[key] = counts.get(key, 0) + 1

    violations = []
    for key, n in counts.items():
        if n <= limit:
            continue
        module, path = key
        violations.append(violation(
            message = "Folder '%s' in module %s has %d subflows directly in it; above %d they go in %s/SUB" % (
                path, module, n, limit, path),
            location = location(module = module, document_type = "folder", document_name = path),
            suggestion = "Create %s/SUB and move the subflows into it" % path,
        ))
    return violations
