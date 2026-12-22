# BGS naming conventions, section 3.2 (entity events): ACO_Order_CalculateTotalOrderAmount.

RULE_ID = "BGS006"
RULE_NAME = "EntityEventHandlerName"
DESCRIPTION = "An entity event handler is named <EventPrefix>_<Entity>_<Action>, e.g. ACO_Order_CalculateTotal"
CATEGORY = "naming"
SEVERITY = "error"

MOMENT = {"Before": "B", "After": "A"}
EVENT = {"Commit": "CO", "Create": "CR", "Delete": "DE", "RollBack": "RO"}

def check():
    violations = []
    for h in entity_event_handlers():
        if h.microflow == "" or h.moment not in MOMENT or h.event not in EVENT:
            continue
        prefix = MOMENT[h.moment] + EVENT[h.event] + "_"
        flow = h.microflow.split(".")[-1]
        entity = h.entity.split(".")[-1]
        start = prefix + entity
        if flow == start or flow.startswith(start + "_"):
            continue
        violations.append(violation(
            message = "'%s' handles %s %s of %s, so its name should start with %s" % (
                flow, h.moment.lower(), h.event.lower(), entity, start),
            location = location(module = h.microflow.split(".")[0], document_type = "Microflow", document_name = flow),
            suggestion = "Rename to %s_<Action>" % start,
        ))
    return violations
