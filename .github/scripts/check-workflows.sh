#!/bin/sh
# Check the acceptance points of the quality and release workflows. Offline: it only reads the two files.
# Exit 0 when every point holds; exit 1 and name each failing point otherwise.
set -eu
cd "$(dirname "$0")/../.."

q=.github/workflows/quality.yml
r=.github/workflows/release.yml
fail=0

check() { # check <description> <file> <extended regex>
  if grep -Eq -- "$3" "$2"; then
    echo "ok: $1"
  else
    echo "FAIL: $1 ($2 lacks /$3/)" >&2
    fail=1
  fi
}

# quality.yml: pull requests to main, by hand, offline lint with Spectral and coverage.
check "quality: pull_request trigger" "$q" '^  pull_request:'
check "quality: pull requests limited to main" "$q" '^    branches: \[main\]'
check "quality: workflow_dispatch trigger" "$q" '^  workflow_dispatch:'
check "quality: runs lint.sh (Spectral)" "$q" 'run: sh conformance/lint\.sh'
check "quality: runs coverage.sh" "$q" 'run: sh conformance/coverage\.sh'
if grep -Eq 'hurl|docker|localhost|BASE_URL|curl ' "$q"; then
  echo "FAIL: quality: needs a running API or network service" >&2
  fail=1
else
  echo "ok: quality: needs no running API"
fi
if grep -q 'spectral' conformance/lint.sh; then
  echo "ok: lint.sh runs Spectral"
else
  echo "FAIL: lint.sh does not run Spectral" >&2
  fail=1
fi

# release.yml: v* tags, by hand with a tag input, GitHub Release from the CHANGELOG.
check "release: push of v* tags" "$r" "^    tags: \['v\*'\]"
check "release: workflow_dispatch trigger" "$r" '^  workflow_dispatch:'
check "release: tag input" "$r" '^      tag:'
check "release: tag input required" "$r" '^        required: true'
check "release: uses the tag input" "$r" 'github\.event\.inputs\.tag'
check "release: contents write permission" "$r" '^  contents: write'
check "release: reads CHANGELOG.md" "$r" 'CHANGELOG\.md'
check "release: writes release-notes.md" "$r" '> release-notes\.md'
check "release: creates the release" "$r" 'gh release create .*--notes-file release-notes\.md'
check "release: updates an existing release" "$r" 'gh release edit .*--notes-file release-notes\.md'

# The CHANGELOG extraction must really work: run the same awk on a sample and on the real CHANGELOG.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM
extract() { # extract <version> <file>
  awk -v v="$1" '
    /^## \[/ { if (found) exit; if (index($0, "## [" v "]") == 1) { found = 1; next } }
    found { print }
  ' "$2"
}
cat > "$tmp/sample.md" <<'MD'
# Changelog

## [Unreleased]

## [0.2.0] - 2026-02-01

- second

## [0.1.0] - 2026-01-01

- first
MD
if [ "$(extract 0.2.0 "$tmp/sample.md" | grep -c 'second')" = 1 ] && ! extract 0.2.0 "$tmp/sample.md" | grep -q 'first'; then
  echo "ok: release notes extraction picks only the requested version"
else
  echo "FAIL: release notes extraction does not isolate a version" >&2
  fail=1
fi
if [ -z "$(extract 9.9.9 "$tmp/sample.md")" ]; then
  echo "ok: release notes extraction is empty for an unknown version (the job fails)"
else
  echo "FAIL: release notes extraction returned text for an unknown version" >&2
  fail=1
fi
if [ -f CHANGELOG.md ]; then
  latest=$(sed -n 's/^## \[\([0-9][^]]*\)\].*/\1/p' CHANGELOG.md | head -n 1)
  if [ -n "$latest" ] && [ -n "$(extract "$latest" CHANGELOG.md)" ]; then
    echo "ok: CHANGELOG.md yields notes for $latest"
  else
    echo "FAIL: CHANGELOG.md yields no notes for its latest version" >&2
    fail=1
  fi
else
  echo "FAIL: CHANGELOG.md is missing" >&2
  fail=1
fi

[ "$fail" = 0 ] && echo "check-workflows: ok"
exit "$fail"
