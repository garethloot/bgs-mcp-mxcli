# BGS naming conventions, sections 3.2 and 5: the microflow is SCE_ plus the scheduled event's name.

RULE_ID = "BGS009"
RULE_NAME = "ScheduledEventMicroflow"
DESCRIPTION = "The microflow a scheduled event runs is named SCE_<ScheduledEventName>"
CATEGORY = "naming"
SEVERITY = "error"

def check():
    violations = []
    for s in scheduled_events():
        if not s.microflow_name or "." not in s.microflow_name:
            continue            # no microflow, or the catalog could not resolve it
        flow = s.microflow_name.split(".")[-1]
        wanted = "SCE_" + s.name
        if flow == wanted:
            continue
        violations.append(violation(
            message = "Scheduled event '%s' runs microflow '%s', which should be named %s" % (s.name, flow, wanted),
            location = location(module = s.microflow_name.split(".")[0], document_type = "Microflow", document_name = flow),
            suggestion = "Rename the microflow to %s" % wanted,
        ))
    return violations
