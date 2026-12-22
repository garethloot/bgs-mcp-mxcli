# BGS naming conventions, section 3.2 (entity events): the prefix is reserved for event handlers.

RULE_ID = "BGS007"
RULE_NAME = "EntityEventPrefixUsage"
DESCRIPTION = "A flow with an entity event prefix (BCO_, ACO_, BCR_, ACR_, BDE_, ADE_, BRO_, ARO_) is registered as that event handler"
CATEGORY = "naming"
SEVERITY = "warning"

PREFIXES = ["BCO_", "ACO_", "BCR_", "ACR_", "BDE_", "ADE_", "BRO_", "ARO_"]
MOMENT = {"Before": "B", "After": "A"}
EVENT = {"Commit": "CO", "Create": "CR", "Delete": "DE", "RollBack": "RO"}

def check():
    # Qualified microflow name -> {prefix it is registered for: True}
    registered = {}
    for h in entity_event_handlers():
        if h.moment in MOMENT and h.event in EVENT:
            registered.setdefault(h.microflow, {})[MOMENT[h.moment] + EVENT[h.event] + "_"] = True

    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type != "MICROFLOW":
            continue
        prefix = m.name[:4]
        if prefix not in PREFIXES:
            continue
        if prefix in registered.get(m.qualified_name, {}):
            continue
        violations.append(violation(
            message = "Microflow '%s' uses entity event prefix %s but is not registered as that event handler on any entity" % (
                m.name, prefix),
            location = location(module = m.module_name, document_type = "Microflow", document_name = m.name),
            suggestion = "Register it as the %s event handler, or rename it (a subflow has no prefix)" % prefix,
        ))
    return violations
