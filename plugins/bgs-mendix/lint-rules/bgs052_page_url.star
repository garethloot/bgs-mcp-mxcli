# BGS naming conventions, section 4 (page and microflow URLs).
# mxcli exposes the URL of pages only, so microflow URLs are not checked.

RULE_ID = "BGS052"
RULE_NAME = "PageUrl"
DESCRIPTION = "A page URL starts with a static segment, gives each parameter its own segment, and writes static segments in lowercase words joined by '-'"
CATEGORY = "naming"
SEVERITY = "warning"

STATIC = "^[a-z0-9]+(-[a-z0-9]+)*$"
PARAM = "^\\{[^{}]+\\}$"

def split_segments(url):
    """Split a URL on '/', but not on a '/' inside a {parameter} such as {User/Id}."""
    segments = []
    current = ""
    depth = 0
    for c in url.elems():
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
        if c == "/" and depth == 0:
            if current != "":
                segments.append(current)
            current = ""
        else:
            current += c
    if current != "":
        segments.append(current)
    return segments

def problem(url):
    segments = split_segments(url)
    if not segments:
        return None
    if segments[0].startswith("{"):
        return "starts with a parameter instead of a static segment"
    for s in segments:
        if "{" in s or "}" in s:
            if not matches(s, PARAM):
                return "has segment '%s' that mixes text and a parameter" % s
        elif not matches(s, STATIC):
            return "has static segment '%s' that is not lowercase words joined by '-'" % s
    return None

def check():
    violations = []
    for p in pages():
        if not p.url:
            continue
        why = problem(p.url)
        if why == None:
            continue
        violations.append(violation(
            message = "Page '%s' URL '%s' %s" % (p.name, p.url, why),
            location = location(module = p.module_name, document_type = "page", document_name = p.name),
            suggestion = "Use e.g. orders/request-return-label or product/{Product/Name}",
        ))
    return violations
