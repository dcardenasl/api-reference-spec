#!/bin/sh
# Acceptance checks for ARS-16: last active admin and CSV formula neutralization.
set -eu
cd "$(dirname "$0")/../.."
P=docs/plan/2026-12-21-v0.1-implementacion.md
has() { grep -qiF -- "$2" "$1" || { echo "$1 lacks: $2" >&2; exit 1; }; }
case "${1:-}" in
  c1) has openapi/users.yaml "last active admin"; has docs/dominio.md "last active admin"; has $P "último administrador activo" ;;
  c2) has openapi/jobs.yaml "single quote"; has docs/dominio.md "single quote"; has $P "comilla simple" ;;
  c3) has conformance/hurl/exportacion.hurl '"=1+1'; has conformance/hurl/exportacion.hurl "'=1+1"
      hurlfmt conformance/hurl/exportacion.hurl >/dev/null; has CHANGELOG.md "formula" ;;
  *) echo "usage: sh ars-16.sh c1|c2|c3" >&2; exit 2 ;;
esac
