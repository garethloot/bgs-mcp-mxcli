# BGS naming conventions, section 5: a scheduled event has no prefix and capitalises each word.

RULE_ID = "BGS008"
RULE_NAME = "ScheduledEventName"
DESCRIPTION = "A scheduled event has no prefix and is PascalCase (DeleteReportFileAfterRetentionPeriod)"
CATEGORY = "naming"
SEVERITY = "warning"

def check():
    violations = []
    for s in scheduled_events():
        if "_" not in s.name and is_pascal_case(s.name):
            continue
        base = s.name.split("_", 1)[1] if matches(s.name, "^[A-Za-z]{2,4}_") else s.name
        violations.append(violation(
            message = "Scheduled event '%s' should have no prefix and capitalise each word" % s.name,
            location = location(module = s.module_name, document_type = "scheduled_event", document_name = s.name),
            suggestion = "Rename to %s; its microflow is SCE_%s" % (base, base),
        ))
    return violations
