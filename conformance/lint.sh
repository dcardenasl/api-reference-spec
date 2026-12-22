#!/bin/sh
# Lint the OpenAPI contract with Spectral. It also proves that an invalid contract is rejected, so a plain
# run exercises both the passing case (current contract) and the failing case (invalid copy).
set -eu
cd "$(dirname "$0")/.."

SPECTRAL="npx --yes @stoplight/spectral-cli@6"

if [ "$#" -gt 0 ]; then
  echo "usage: sh conformance/lint.sh" >&2
  exit 2
fi

echo "lint: checking openapi/openapi.yaml (must pass)"
$SPECTRAL lint openapi/openapi.yaml --fail-severity warn

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM
cp -R openapi "$tmp/openapi"
cp .spectral.yaml "$tmp/.spectral.yaml"
# Remove one operationId from the copy; the lint must reject it.
awk '/^ *operationId:/ && !done { done = 1; next } { print }' openapi/auth.yaml > "$tmp/openapi/auth.yaml"
if cmp -s openapi/auth.yaml "$tmp/openapi/auth.yaml"; then
  echo "lint failed: could not build the invalid contract" >&2
  exit 1
fi
echo "lint: checking an invalid contract (must fail)"
if (cd "$tmp" && $SPECTRAL lint openapi/openapi.yaml --fail-severity warn); then
  echo "lint failed: the invalid contract was accepted" >&2
  exit 1
fi
echo "lint: invalid contract rejected as expected"
echo "lint: ok"
