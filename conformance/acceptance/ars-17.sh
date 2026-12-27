#!/bin/sh
# Acceptance checks for ARS-17: category and product names are trimmed. Run with no argument to check everything.
. "$(dirname "$0")/lib.sh"
need_str docs/dominio.md "after trimming whitespace; stored trimmed" "Category and product names are measured and stored after trimming whitespace"
need_str openapi/catalog.yaml "measured and stored after trimming whitespace" "stored trimmed"
need_str CHANGELOG.md "Category and product names are measured and stored after trimming whitespace"
f=conformance/hurl/catalogo.hurl
need_str $f '"name": "  trim-{{newUuid}}  "' '"name": "  {{trim_category_name}}  "' '"name": "   "' 'jsonpath "$.name" == "Trimmed product"' 'jsonpath "$.name" == "Trimmed product v2"' 'b{44}$/' 'p{84}$/'
need_marks $f createCategory updateCategory createProduct updateProduct
hurlfmt --check $f >/dev/null 2>&1 || fail "hurlfmt --check failed for $f"
done_checks
