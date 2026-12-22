#!/bin/sh
# Behavioural check of conformance/run.sh. It runs a copy of the script against stubs for curl, hurl, sleep and
# lint.sh, so it needs neither network nor a running API. The health check must use curl.
. "$(dirname "$0")/lib.sh"

need_file conformance/run.sh
need_file conformance/README.md
[ "$bad" = 0 ] || exit 1
need_str conformance/README.md ADMIN_EMAIL ADMIN_PASSWORD HURL_BIN '--lint' '# op:' 'xit code'

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT INT TERM
mkdir -p "$T/conformance/hurl" "$T/bin"
cp conformance/run.sh "$T/conformance/run.sh"
: >"$T/conformance/hurl/a.hurl"
: >"$T/conformance/hurl/b.hurl"
cat >"$T/conformance/lint.sh" <<'STUB'
#!/bin/sh
echo lint >>"$STUB_LOG"
exit "${LINT_RC:-0}"
STUB
cat >"$T/bin/curl" <<'STUB'
#!/bin/sh
if [ "${CURL_DOWN:-0}" = 1 ]; then
  case "$*" in *http_code*) printf 000 ;; esac
  exit 7
fi
case "$*" in *http_code*) printf 200 ;; esac
exit 0
STUB
cat >"$T/bin/hurl" <<'STUB'
#!/bin/sh
echo "hurl $*" >>"$STUB_LOG"
for a in "$@"; do
  case "$a" in *"${FAIL_FILE:-none}".hurl) exit 1 ;; esac
done
exit 0
STUB
printf '#!/bin/sh\nexit 0\n' >"$T/bin/sleep"
chmod +x "$T/bin/curl" "$T/bin/hurl" "$T/bin/sleep"

URL=http://api.invalid
SECRET='s3cret-Passw0rd-xyz'
# run <expected rc> <label> [VAR=value ...] -- [script arguments]
run() {
  want=$1; label=$2; shift 2
  vars=""
  while [ "$1" != "--" ]; do vars="$vars $1"; shift; done
  shift
  : >"$T/log"
  set +e
  out=$(cd "$T" && env PATH="$T/bin:$PATH" STUB_LOG="$T/log" HURL_BIN="$T/bin/hurl" \
    ADMIN_EMAIL=admin@example.test ADMIN_PASSWORD="$SECRET" $vars sh conformance/run.sh "$@" 2>&1)
  got=$?
  set -e
  [ "$got" = "$want" ] || fail "$label: exit code $got, expected $want"
}
ran() { grep -c "$1" "$T/log" || true; }

run 0 "--help" -- --help
case "$out" in *--lint*) ;; *) fail "--help does not describe --lint" ;; esac
run 2 "no arguments" --
run 0 "--lint passes" -- --lint
[ "$(ran '^lint')" = 1 ] || fail "--lint did not run lint.sh"
[ "$(ran '^hurl')" = 0 ] || fail "--lint ran hurl"
run 1 "--lint propagates the lint exit code" LINT_RC=1 -- --lint
run 3 "hurl not available" HURL_BIN=/nonexistent/hurl -- "$URL"
run 4 "API never healthy" CURL_DOWN=1 -- "$URL"
[ "$(ran '^hurl')" = 0 ] || fail "hurl ran although the API was not healthy"

run 0 "all scenarios pass" -- "$URL"
[ "$(ran '^lint')" = 1 ] || fail "full run did not run lint.sh"
[ "$(ran '^hurl')" = 2 ] || fail "expected one hurl run per .hurl file"
for s in --test "base_url=$URL" admin_email=admin@example.test admin_password=; do
  [ "$(grep -c -- "$s" "$T/log" || true)" = 2 ] || fail "hurl calls lack: $s"
done
case "$out" in *"2 passed, 0 failed"*) ;; *) fail "summary '2 passed, 0 failed' missing" ;; esac
case "$out" in *"$SECRET"*) fail "the admin password is printed" ;; esac

run 1 "one scenario fails" FAIL_FILE=a -- "$URL"
[ "$(ran '^hurl')" = 2 ] || fail "a failing file stopped the remaining ones"
case "$out" in *"1 passed, 1 failed"*) ;; *) fail "summary '1 passed, 1 failed' missing" ;; esac

done_checks
