#!/bin/sh
# Acceptance checks for ARS-24: the padded sku sent on create and update stays within 40 characters.
. "$(dirname "$0")/lib.sh"
f=conformance/hurl/catalogo.hurl
n=$(grep -c '"sku": " pad-{{token}} "' $f || true)
[ "$n" = 2 ] || fail "$f: expected the padded sku on create and update (2 occurrences), found $n"
! grep -q '" pad-{{newUuid}} "' $f || fail "$f: the padded sku must not use newUuid (42 characters)"
# {{token}} is the 8 hex characters captured from the first category name (regex ^cat-([0-9a-f]{8})).
grep -q 'token: jsonpath "\$.name" regex "^cat-(\[0-9a-f\]{8})"' $f || fail "$f: token is no longer 8 hex characters"
grep '"sku": " pad-{{token}} "' $f | sed 's/^ *"sku": "//; s/",\{0,1\} *$//; s/{{token}}/00000000/' | while IFS= read -r v; do
  [ "${#v}" -le 40 ] || { echo "acceptance: padded sku '$v' is ${#v} characters, over 40" >&2; exit 1; }
done || bad=1
done_checks
