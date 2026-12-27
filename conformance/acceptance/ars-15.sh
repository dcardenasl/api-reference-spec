#!/bin/sh
# Acceptance checks for ARS-15: Hurl gives a single filtered match as a scalar, so list comparisons must not be used.
set -eu
cd "$(dirname "$0")/../.."
case "${1:-}" in
  c1) ! grep -nE '\[\?\(.* includes ' conformance/hurl/*.hurl ;;
  c2) ! grep -nE '\[\?\(.* count ' conformance/hurl/*.hurl ;;
  c3) test "$(grep -cE 'errors\[\?\(' conformance/hurl/*.hurl | awk -F: '{s+=$2} END {print s}')" -ge 32
      for f in conformance/hurl/*.hurl; do hurlfmt --check "$f" >/dev/null 2>&1 || hurlfmt "$f" >/dev/null; done ;;
  *) echo "usage: sh ars-15.sh c1|c2|c3" >&2; exit 2 ;;
esac
