#!/bin/sh
# Acceptance checks for the scenario defects found by version QA. Usage: ars-13.sh c8|c10|c15
set -eu
cd "$(dirname "$0")/../.."
python3 - "${1:?usage: ars-13.sh c8|c10|c15}" <<'PY'
import glob, re, sys

METHOD = re.compile(r"^(GET|POST|PATCH|DELETE|PUT) (\S+)")

def entries(path):
    result, comments, current = [], [], None
    for line in open(path, encoding="utf-8").read().splitlines():
        match = METHOD.match(line)
        if match:
            current = {"method": match[1], "url": match[2], "comments": comments, "lines": [], "file": path}
            result.append(current)
            comments = []
        elif line.startswith("#"):
            comments.append(line)
        elif current is not None:
            current["lines"].append(line)
    return result

def status(entry):
    for line in entry["lines"]:
        match = re.match(r"^HTTP (\d{3}|\*)", line)
        if match:
            return match[1]
    return None

def path_of(entry):
    return entry["url"].replace("{{base_url}}", "").split("?")[0]

def c8():
    bad, created, checked = [], [], 0
    for entry in entries("conformance/hurl/catalogo.hurl"):
        resource = re.match(r"/api/v1/(categories|products)(/|$)", path_of(entry))
        if not resource or entry["method"] not in ("POST", "PATCH"):
            continue
        key = {"categories": "name", "products": "sku"}[resource[1]]
        found = re.search(r'"%s"\s*:\s*"([^"]*)"' % key, "\n".join(entry["lines"]))
        if not found:
            continue
        value = found[1]
        if status(entry) == "409":
            checked += 1
            if not any(k == resource[1] and v.lower() == value.lower() for k, v in created):
                bad.append("catalogo.hurl: 409 sends %s=%s, which no earlier request created" % (key, value))
        elif status(entry) in ("200", "201"):
            created.append((resource[1], value))
    if not checked:
        bad.append("no 409 duplicate scenario found")
    return bad

def c10():
    bad, filtered = [], set()
    for entry in entries("conformance/hurl/auditoria.hurl"):
        if entry["method"] != "GET" or path_of(entry) != "/api/v1/audit-entries":
            continue
        action = re.search(r"[?&]action=(create|update|delete)\b", entry["url"])
        if action:
            if status(entry) == "200":
                filtered.add(action[1])
            continue
        for line in entry["lines"]:
            if re.search(r'data\[\d+\]\.(?!occurred_at\b)', line):
                bad.append("positional assert without action filter: " + line.strip())
    for action in ("create", "update", "delete"):
        if action not in filtered:
            bad.append("no entry is located with the filter action=" + action)
    return bad

PROTECTED = """logout POST /auth/logout
listUsers GET /users
createUser POST /users
getUser GET /users/{id}
updateUser PATCH /users/{id}
deleteUser DELETE /users/{id}
getCurrentUser GET /users/me
updateCurrentUser PATCH /users/me
listCategories GET /categories
createCategory POST /categories
getCategory GET /categories/{id}
updateCategory PATCH /categories/{id}
deleteCategory DELETE /categories/{id}
listProducts GET /products
createProduct POST /products
getProduct GET /products/{id}
updateProduct PATCH /products/{id}
deleteProduct DELETE /products/{id}
createProductExport POST /products/exports
getJob GET /jobs/{id}
getJobResult GET /jobs/{id}/result
listAuditEntries GET /audit-entries
getAuditEntry GET /audit-entries/{id}"""

def c15():
    found = entries("conformance/hurl/auth.hurl")
    bad = []
    for row in PROTECTED.splitlines():
        op, method, route = row.split()
        pattern = re.compile("/api/v1" + re.escape(route).replace(r"\{id\}", r"\{\{newUuid\}\}") + "$")
        ok = any(
            "# op: " + op in e["comments"] and e["method"] == method and pattern.match(path_of(e))
            and status(e) == "401"
            and not any(l.startswith("Authorization:") for l in e["lines"])
            and any("WWW-Authenticate" in l for l in e["lines"])
            and any("application/problem+json" in l for l in e["lines"])
            for e in found)
        if not ok:
            bad.append("auth.hurl lacks a 401 without token for %s (%s %s)" % (op, method, route))
    return bad

problems = {"c8": c8, "c10": c10, "c15": c15}[sys.argv[1]]()
for problem in problems:
    print("acceptance: " + problem, file=sys.stderr)
if problems:
    sys.exit(1)
print("acceptance: ok")
PY
