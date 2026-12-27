#!/bin/sh
# Acceptance checks for ARS-19: the open rules of the contract and their scenarios.
. "$(dirname "$0")/lib.sh"
need_str docs/dominio.md "Never trimmed: stored as sent" "Only names are trimmed" "\`sku\` with surrounding whitespace is \`invalid_format\`" "absent, null or empty" "at most 200 characters" "exactly the" "unknown_reference" "A refresh token that is unknown is a 401"
need_str openapi/catalog.yaml "Only the name is trimmed" "never trimmed" "absent, null or empty is \`required\`" "At most 200 characters" "unknown_reference"
need_str openapi/common.yaml "At most 200" "exactly \`Bearer\`"
need_str openapi/auth.yaml "An unknown, used, expired" "invalid_format"
need_str CHANGELOG.md "Only names are trimmed" "absent, null or empty value is \`required\`" "at most 200 characters" "exactly \`Bearer\`"
f=conformance/hurl/catalogo.hurl
need_str $f '"description": "  padded description  "' 'jsonpath "$.description" == "  padded description  "' '"sku": " pad-{{newUuid}} "' '"category_id": "not-a-uuid"' '"category_id": null' '"category_id": ""' 'unknown_reference' 'jsonpath "$.errors[?(@.field==' "q=$(printf 'a%.0s' $(seq 200))" "q=$(printf 'a%.0s' $(seq 201))" 'header "WWW-Authenticate" == "Bearer"'
[ "$(grep -c "jsonpath \"\$.errors\[?(@.field=='q')\].code\" == \"too_long\"" $f)" -ge 3 ] || fail "$f lacks too_long for q on the three listings"
! grep -q 'WWW-Authenticate" exists' conformance/hurl/*.hurl || fail "WWW-Authenticate must be compared with == \"Bearer\""
need_str conformance/hurl/auth.hurl "refresh 401: unknown token" "@.code=='invalid_format'" 'header "WWW-Authenticate" == "Bearer"'
# Block-scoped checks: each scenario (paragraph of the file) must hold its own request, status and assertion.
block_has() { awk -v RS= -v t="$2" 'index($0,t)==1 { print }' "$1" | grep -Fq -- "$3" && awk -v RS= -v t="$2" 'index($0,t)==1 { print }' "$1" | grep -Fq -- "$4" || fail "$1: scenario '$2' lacks '$3' / '$4'"; }
a=conformance/hurl/auth.hurl
block_has $a "# refresh 401: unknown token" "HTTP 401" 'header "WWW-Authenticate" == "Bearer"'
block_has $a "# login 422: invalid email format" "HTTP 422" "@.field=='email' && @.code=='invalid_format'"
for h in conformance/hurl/*.hurl; do hurlfmt --check "$h" >/dev/null 2>&1 || fail "hurlfmt --check failed for $h"; done
done_checks
