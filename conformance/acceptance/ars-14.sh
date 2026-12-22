#!/bin/sh
# Acceptance checks for the second round of version QA. Usage: ars-14.sh c1|c10
set -eu
cd "$(dirname "$0")/../.."

c1() {
  main=$(cd "$(git rev-parse --git-common-dir)/.." && pwd)
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  if [ -d "$main/.npm-cache" ]; then
    cp -R "$main/.npm-cache" "$tmp/npm-cache"
    npm_config_cache="$tmp/npm-cache"
    npm_config_prefer_offline=true
    export npm_config_cache npm_config_prefer_offline
  fi
  copy() {
    rm -rf "$tmp/repo"
    mkdir -p "$tmp/repo"
    cp -R openapi conformance .spectral.yaml "$tmp/repo/"
  }
  copy
  if ! sh "$tmp/repo/conformance/lint.sh" >"$tmp/out" 2>&1; then
    cat "$tmp/out" >&2
    echo "acceptance: lint.sh rejects the current contract" >&2
    exit 1
  fi
  for area in auth users catalog jobs audit; do
    copy
    awk '!done && /^ +operationId:/ { print; sub(/operationId:.*/, "bogusKey: 1"); done = 1 } { print }' \
      "openapi/$area.yaml" >"$tmp/repo/openapi/$area.yaml"
    if sh "$tmp/repo/conformance/lint.sh" >"$tmp/out" 2>&1; then
      echo "acceptance: lint.sh accepts an invalid key in an operation of openapi/$area.yaml" >&2
      exit 1
    fi
    if ! grep -q 'unevaluated properties\|bogusKey' "$tmp/out"; then
      cat "$tmp/out" >&2
      echo "acceptance: lint.sh failed for another reason on openapi/$area.yaml" >&2
      exit 1
    fi
  done
  echo "acceptance: ok"
}

c10() {
  sh conformance/acceptance/ars-13.sh c10 >/dev/null
  python3 - <<'PY'
import re, sys

entries, current = [], None
for line in open("conformance/hurl/auditoria.hurl", encoding="utf-8").read().splitlines():
    match = re.match(r"^(GET|POST|PATCH|DELETE|PUT) (\S+)", line)
    if match:
        current = {"method": match[1], "url": match[2].replace("{{base_url}}", ""), "text": ""}
        entries.append(current)
    elif current is not None:
        current["text"] += line + "\n"

bad = []
writes = {"create": "POST", "update": "PATCH", "delete": "DELETE"}
for entity, path in (("category", "categories"), ("product", "products"), ("user", "users")):
    for action, method in writes.items():
        route = r"/api/v1/%s%s$" % (path, "" if action == "create" else r"/\{\{\w+\}\}")
        if not any(e["method"] == method and re.match(route, e["url"]) for e in entries):
            bad.append("no %s of a %s" % (action, entity))
        found = False
        for e in entries:
            url = e["url"]
            if (e["method"] == "GET" and url.startswith("/api/v1/audit-entries?")
                    and re.search(r"[?&]action=%s\b" % action, url)
                    and re.search(r"[?&]entity_id=\{\{\w+\}\}", url)
                    and re.search(r'entity_type" == "%s"' % entity, e["text"])
                    and 'jsonpath "$.meta.total" == 1' in e["text"]
                    and (entity != "user" or 'body not contains "password"' in e["text"])):
                found = True
        if not found:
            bad.append("no filtered audit entry check for %s of a %s" % (action, entity))
for method in ("PATCH", "DELETE"):
    if not any(e["method"] == method and re.match(r"/api/v1/audit-entries/\{\{\w+\}\}$", e["url"])
               and "status >= 404" in e["text"] for e in entries):
        bad.append("no %s attempt on an audit entry expecting status >= 404" % method)
for problem in bad:
    print("acceptance: " + problem, file=sys.stderr)
if bad:
    sys.exit(1)
print("acceptance: ok")
PY
}

case "${1:-}" in
  c1) c1 ;;
  c10) c10 ;;
  *) echo "usage: ars-14.sh c1|c10" >&2; exit 2 ;;
esac
