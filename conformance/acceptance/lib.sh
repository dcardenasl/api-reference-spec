#!/bin/sh
# Shared helpers for the acceptance checks. Source it from a check script; run from any directory.
set -eu
cd "$(dirname "$0")/../.."
bad=0
fail() { echo "acceptance: $1" >&2; bad=1; }
need_file() { [ -s "$1" ] || fail "missing or empty file: $1"; }
need_str() { f=$1; shift; for s in "$@"; do grep -Fq -- "$s" "$f" || fail "$f lacks: $s"; done; }
need_ops() { n=$1; shift; for o in "$@"; do grep -Eq "operationId: $o\$" $n || fail "operationId not defined: $o"; done; }
need_marks() { f=$1; shift; for o in "$@"; do grep -q "^# op: $o" "$f" || fail "$f lacks scenario marker: # op: $o"; done; }
need_schemas() { f=$1; shift; for s in "$@"; do grep -Eq "^ +$s:\$" "$f" || fail "$f lacks schema: $s"; done; }
need_count() { want=$1; shift; got=$(cat "$@" | grep -c 'operationId:' || true); [ "$got" = "$want" ] || fail "operationId count is $got, expected $want"; }
no_nullable() { ! grep -rq 'nullable:' openapi/ || fail "OpenAPI 3.0 nullable found; use type [x, 'null']"; }
done_checks() { [ "$bad" = 0 ] && echo "acceptance: ok" || exit 1; }
