# BGS naming conventions, section 5: Java action parameters are camelCase for all types.

RULE_ID = "BGS029"
RULE_NAME = "JavaActionParameterName"
DESCRIPTION = "A Java action parameter is camelCase (also for objects and lists) and is not a Java reserved word"
CATEGORY = "naming"
SEVERITY = "warning"

JAVA_RESERVED = [
    "abstract", "assert", "boolean", "break", "byte", "case", "catch", "char", "class",
    "const", "continue", "default", "do", "double", "else", "enum", "extends", "final",
    "finally", "float", "for", "goto", "if", "implements", "import", "instanceof", "int",
    "interface", "long", "native", "new", "package", "private", "protected", "public",
    "return", "short", "static", "strictfp", "super", "switch", "synchronized", "this",
    "throw", "throws", "transient", "try", "void", "volatile", "while", "true", "false",
    "null", "var", "record", "yield",
]

def check():
    violations = []
    for j in java_actions():
        for p in j.parameters:
            if p.name in JAVA_RESERVED:
                problem = "is a Java reserved word"
            elif not is_camel_case(p.name):
                problem = "is not camelCase"
            else:
                continue
            violations.append(violation(
                message = "Parameter '%s' of Java action '%s' %s" % (p.name, j.name, problem),
                location = location(module = j.module_name, document_type = "java_action", document_name = j.name),
                suggestion = "Use a camelCase name that starts with a lowercase letter, e.g. %s" % (
                    p.name[:1].lower() + p.name[1:]),
            ))
    return violations
