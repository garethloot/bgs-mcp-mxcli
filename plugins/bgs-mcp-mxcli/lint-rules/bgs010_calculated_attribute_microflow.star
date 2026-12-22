# BGS naming conventions, section 3.2: CAL_{Entity}_{Attribute}.

RULE_ID = "BGS010"
RULE_NAME = "CalculatedAttributeMicroflow"
DESCRIPTION = "The microflow of a calculated attribute is named CAL_<Entity>_<Attribute>"
CATEGORY = "naming"
SEVERITY = "warning"

def check():
    violations = []
    for e in entities():
        for a in attributes_for(e.qualified_name):
            if not a.is_calculated or not a.calculated_microflow:
                continue
            flow = a.calculated_microflow.split(".")[-1]
            wanted = "CAL_%s_%s" % (e.name, a.name.lstrip("_"))
            if flow == wanted:
                continue
            violations.append(violation(
                message = "Calculated attribute %s.%s uses microflow '%s', which should be named %s" % (
                    e.name, a.name, flow, wanted),
                location = location(module = a.calculated_microflow.split(".")[0], document_type = "Microflow", document_name = flow),
                suggestion = "Rename the microflow to %s" % wanted,
            ))
    return violations
