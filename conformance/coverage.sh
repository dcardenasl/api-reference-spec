#!/bin/sh
# Compare the operations of the OpenAPI contract with the scenario markers of the Hurl files.
# Exit 0 when every operationId has a `# op: <operationId>` marker and every marker names an operation.
set -eu
cd "$(dirname "$0")/.."

usage() {
  cat <<'USAGE'
usage: sh conformance/coverage.sh [--help]

Lists the operationId values in openapi/*.yaml and the "# op: <operationId>" markers in
conformance/hurl/*.hurl, and compares them.

  exit 0  every operation has a scenario and every marker has an operation
  exit 1  an operation has no scenario, a marker names no operation, or an operationId is
          duplicated in the contract (all are listed). Several scenarios may share one marker.
  exit 2  usage error
USAGE
}

case "${1-}" in
  --help|-h) usage; exit 0 ;;
  "") ;;
  *) usage >&2; exit 2 ;;
esac

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

sed -n 's/^[[:space:]]*operationId:[[:space:]]*\([A-Za-z0-9_.-]*\).*/\1/p' openapi/*.yaml | sort >"$tmp/ops.all"
uniq -d "$tmp/ops.all" >"$tmp/dups"
uniq "$tmp/ops.all" >"$tmp/ops"
sed -n 's/^# op: \([A-Za-z0-9_.-]*\).*/\1/p' conformance/hurl/*.hurl | sort -u >"$tmp/marks"

comm -23 "$tmp/ops" "$tmp/marks" >"$tmp/uncovered"
comm -13 "$tmp/ops" "$tmp/marks" >"$tmp/orphans"

total=$(wc -l <"$tmp/ops" | tr -d ' ')
missing=$(wc -l <"$tmp/uncovered" | tr -d ' ')
orphan=$(wc -l <"$tmp/orphans" | tr -d ' ')
dup=$(wc -l <"$tmp/dups" | tr -d ' ')
covered=$((total - missing))

echo "coverage: $covered/$total operations have a scenario"
while read -r o; do echo "coverage: operation without a scenario: $o" >&2; done <"$tmp/uncovered"
while read -r o; do echo "coverage: marker without an operation: $o" >&2; done <"$tmp/orphans"
while read -r o; do echo "coverage: duplicate operationId in the contract: $o" >&2; done <"$tmp/dups"

if [ "$dup" -gt 0 ] || [ "$missing" -gt 0 ] || [ "$orphan" -gt 0 ] || [ "$total" -eq 0 ]; then
  exit 1
fi
