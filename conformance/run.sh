#!/bin/sh
# Single entry point of the conformance suite: lints the OpenAPI contract and runs every Hurl scenario file
# against a running API.
# Exit codes: 0 all passed, 1 lint or scenario failure, 2 usage error, 3 hurl not available,
# 4 the API did not become healthy.
set -eu
cd "$(dirname "$0")/.."

usage() {
  cat <<'USAGE'
usage: sh conformance/run.sh BASE_URL
       sh conformance/run.sh --lint
       sh conformance/run.sh --help

  BASE_URL  root URL of the API, for example http://localhost:8080
  --lint    only lint the OpenAPI contract; needs no API and no credentials

environment (BASE_URL mode):
  ADMIN_EMAIL, ADMIN_PASSWORD  credentials of the initial admin (required)
  HURL_BIN                     hurl executable (default: hurl)
  HEALTH_RETRIES               health checks, one second apart (default: 30)

exit codes: 0 passed, 1 lint or scenario failure, 2 usage error, 3 hurl not available, 4 API not healthy
USAGE
}

case "${1:-}" in
  -h|--help) usage; exit 0 ;;
  --lint)
    [ "$#" -eq 1 ] || { usage >&2; exit 2; }
    exec sh conformance/lint.sh
    ;;
  ""|-*) usage >&2; exit 2 ;;
esac
[ "$#" -eq 1 ] || { usage >&2; exit 2; }
base_url=${1%/}

if [ -z "${ADMIN_EMAIL:-}" ] || [ -z "${ADMIN_PASSWORD:-}" ]; then
  echo "run: ADMIN_EMAIL and ADMIN_PASSWORD must be set" >&2
  exit 2
fi
hurl_bin=${HURL_BIN:-hurl}

echo "run: linting the contract"
sh conformance/lint.sh || { echo "run: lint failed" >&2; exit 1; }

if ! command -v "$hurl_bin" >/dev/null 2>&1; then
  echo "run: hurl not found ($hurl_bin); install it or set HURL_BIN" >&2
  exit 3
fi

echo "run: waiting for $base_url/api/v1/health"
tries=${HEALTH_RETRIES:-30}
n=0
while :; do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$base_url/api/v1/health" 2>/dev/null || true)
  [ "$code" = 200 ] && break
  n=$((n + 1))
  if [ "$n" -ge "$tries" ]; then
    echo "run: the API is not healthy at $base_url (last status: ${code:-none})" >&2
    exit 4
  fi
  sleep 1
done

passed=0
failed=0
for f in conformance/hurl/*.hurl; do
  [ -e "$f" ] || continue
  if "$hurl_bin" --test --variable "base_url=$base_url" --variable "admin_email=$ADMIN_EMAIL" \
      --variable "admin_password=$ADMIN_PASSWORD" "$f"; then
    passed=$((passed + 1))
    echo "run: PASS $f"
  else
    failed=$((failed + 1))
    echo "run: FAIL $f"
  fi
done

echo "run: $passed passed, $failed failed"
[ "$failed" -eq 0 ] || exit 1
