#!/bin/sh
# Behavioural check of conformance/coverage.sh, run on copies of the contract and scenarios with defects injected.
. "$(dirname "$0")/lib.sh"

need_file conformance/coverage.sh
[ "$bad" = 0 ] || exit 1
need_str conformance/README.md Coverage coverage.sh
need_str README.md coverage.sh

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT INT TERM
reset_tree() {
  rm -rf "$T/repo"
  mkdir -p "$T/repo/conformance"
  cp -R openapi "$T/repo/openapi"
  cp -R conformance/hurl "$T/repo/conformance/hurl"
  cp conformance/coverage.sh "$T/repo/conformance/coverage.sh"
}
# run <expected rc> <label> [args]
run() {
  want=$1; label=$2; shift 2
  set +e
  out=$(cd "$T/repo" && sh conformance/coverage.sh "$@" 2>&1)
  got=$?
  set -e
  [ "$got" = "$want" ] || fail "$label: exit code $got, expected $want"
}
says() { case "$out" in *"$1"*) ;; *) fail "$2: output lacks '$1'" ;; esac; }

reset_tree
run 0 "--help" --help
says coverage.sh "--help"
run 0 "complete contract and scenarios"
says "coverage: 26/26 operations" "complete contract and scenarios"

reset_tree
for f in "$T"/repo/conformance/hurl/*.hurl; do
  grep -v '^# op: getJobResult' "$f" >"$f.new" || true
  mv "$f.new" "$f"
done
run 1 "operation without a scenario"
says getJobResult "operation without a scenario"

reset_tree
printf '# op: notInTheContract\n' >>"$T/repo/conformance/hurl/auth.hurl"
run 1 "marker without an operation"
says notInTheContract "marker without an operation"

done_checks
