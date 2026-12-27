#!/bin/sh
# Acceptance checks for ARS-20: the k6 benchmark harness, run against a fake `docker` and `curl` (no Docker needed).
. "$(dirname "$0")/lib.sh"
for f in benchmarks/run.sh benchmarks/bounded.pl benchmarks/judge.py benchmarks/k6/scenarios.js; do need_file $f; done
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
bin=$tmp/bin; mkdir -p $bin
cat > $bin/curl <<'X'
#!/bin/sh
exit 0
X
cat > $bin/docker <<'X'
#!/bin/sh
# Fake docker: logs every call; for a k6 run it writes the summary the real k6 script would write.
echo "docker $*" >> "$FAKE_DIR/log"
case $1 in
  run) case "$*" in *"run -d --name"*-db*) [ -z "${FAKE_HANG:-}" ] || { [ "$FAKE_HANG" != deaf ] || trap '' ALRM; exec sleep 30; } ;; esac ;;
esac
case $1 in
  image) case "$*" in *Labels*) printf '%s\n' "${FAKE_SHA-0123456789abcdef0123456789abcdef01234567}" ;; *) echo sha256:fakeimage ;; esac ;;
  port) echo 127.0.0.1:49152 ;;
  version) echo 24.0.0 ;;
  info) case "$*" in *NCPU*) echo 4 ;; *) echo 8000000000 ;; esac ;;
  run)
    case "$*" in
      *" version") echo "k6 v1.0.0 (fake)" ;;
      *scenarios.js*)
        case "$*" in *SCENARIO=seed*) exit 0 ;; esac
        out=$(printf '%s\n' "$@" | sed -n 's/^SUMMARY_FILE=//p' | head -n 1)
        dir=$(printf '%s\n' "$@" | sed -n 's/^\(.*\):\/out$/\1/p' | head -n 1)
        n=$(($(cat "$FAKE_DIR/count" 2>/dev/null || echo 0) + 1)); echo $n > "$FAKE_DIR/count"
        p95=$(echo ${FAKE_P95:-10 10.4 9.8 10.2 10.1} | cut -d' ' -f$(((n - 1) % 5 + 1)))
        err=0; [ "${FAKE_ERRORS_RUN:-0}" = "$n" ] && err=3
        printf '{"requests":6000,"errors":%s,"rps":100.5,"p50_ms":5,"p95_ms":%s,"p99_ms":20}' "$err" "$p95" > "$dir/$(basename "$out")"
        ;;
    esac ;;
esac
exit 0
X
chmod +x $bin/docker $bin/curl
export FAKE_DIR=$tmp
res=$tmp/results

# bench APP SCENARIO [ENV...] -> runs the harness against the fake docker; sets rc and clears the call log
bench() {
  : > $tmp/log; rm -f $tmp/count; rm -rf $res
  app=$1; sc=$2; shift 2
  set +e
  env PATH="$bin:$PATH" APP_IMAGE=registry.test/$app:v0.1.0 RESULTS_DIR=$res "$@" sh benchmarks/run.sh $app $sc >$tmp/out 2>$tmp/err
  rc=$?
  set -e
}
field() { python3 -I -c 'import json,sys
d = json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."):
    d = d[int(k)] if isinstance(d, list) else d[k]
print(d)' "$1" "$2"; }

# (1) limits, pool size and reseed before the scenario
bench springboot health
[ $rc = 0 ] || fail "harness failed on a clean run (rc=$rc): $(cat $tmp/err)"
log=$tmp/log
grep -E 'docker run -d --name [^ ]+-api .*--cpus 2 --memory 1g' $log >/dev/null || fail "API does not run with 2 CPUs and 1 GB"
grep -E 'docker run -d --name [^ ]+-db .*--cpus 1 --memory 1g .*postgres:19' $log >/dev/null || fail "PostgreSQL 19 does not run with 1 CPU and 1 GB"
grep -E 'docker run --rm .*--cpus 1 .*grafana/k6' $log >/dev/null || fail "k6 does not run with 1 CPU"
grep -Fq 'DB_POOL_SIZE=10' $log || fail "pool size not applied"
grep -Fq 'SPRING_DATASOURCE_HIKARI_MAXIMUM_POOL_SIZE=10' $log || fail "Spring Boot pool size not applied"
grep -Fq 'DATABASE_URL=jdbc:postgresql://db:5432/bench?user=bench&password=bench' $log || fail "Spring Boot needs a JDBC database URL"
bench nestjs health POOL_SIZE=7
grep -Fq 'DB_POOL_SIZE=7' $tmp/log || fail "POOL_SIZE is not applied to every app"
bench laravel health
first_rm=$(grep -n 'docker rm -f' $tmp/log | head -n 1 | cut -d: -f1)
db_start=$(grep -n 'docker run -d --name [^ ]*-db' $tmp/log | head -n 1 | cut -d: -f1)
seed=$(grep -n 'SCENARIO=seed' $tmp/log | head -n 1 | cut -d: -f1)
first_run=$(grep -n 'SCENARIO=health' $tmp/log | head -n 1 | cut -d: -f1)
[ -n "$first_rm" ] && [ "$first_rm" -lt "$db_start" ] || fail "the database is not recreated before it starts"
[ -n "$seed" ] && [ "$db_start" -lt "$seed" ] && [ "$seed" -lt "$first_run" ] || fail "the database is not seeded through the API before the first run"
# reseed before each run: the sequence of recreate, seed, measure repeats five times
seq=$(grep -E 'docker run -d --name [^ ]+-db|SCENARIO=seed|SCENARIO=health' $tmp/log | sed -E 's/.*-db .*/db/; s/.*SCENARIO=seed.*/seed/; s/.*SCENARIO=health.*/run/' | tr '\n' ' ')
[ "$seq" = "db seed run db seed run db seed run db seed run db seed run " ] || fail "each run must start from a recreated, reseeded database (got: $seq)"
[ "$(grep -c 'docker network create' $tmp/log)" = 5 ] || fail "the stack must be recreated before each of the five runs"

# (2) scenarios, warm-up, five runs and rotating order
for sc in health products create login; do
  bench springboot $sc
  [ $rc = 0 ] || fail "scenario $sc failed (rc=$rc)"
  r=$res/springboot-$sc-rate-r0.json
  need_file $r
  [ "$(field $r accepted)" = 5 ] || fail "$sc: five accepted runs expected"
  [ "$(grep -c "SCENARIO=$sc" $tmp/log)" = 5 ] || fail "$sc: five k6 runs expected"
  [ "$(field $r load.warmup_seconds)" = 20 ] && [ "$(field $r load.duration_seconds)" = 60 ] || fail "$sc: 20 s warm-up and 60 s measured expected"
done
need_str benchmarks/k6/scenarios.js "warmup" "measure" "/api/v1/health" "/api/v1/products" "/api/v1/auth/login" "constant-arrival-rate" "constant-vus"
# the campaign applies the rotated order of the round to the real execution
need_str benchmarks/k6/scenarios.js "data.0.id" "reqs.count / seconds(DURATION)"
need_file benchmarks/campaign.sh
campaign() { # ROUND -> apps in the order their API containers were started
  : > $tmp/log; rm -f $tmp/count; rm -rf $res
  env PATH="$bin:$PATH" ROUND=$1 RESULTS_DIR=$res IMAGE_SPRINGBOOT=img/springboot IMAGE_NESTJS=img/nestjs IMAGE_LARAVEL=img/laravel \
    sh benchmarks/campaign.sh health >$tmp/out 2>$tmp/err || fail "campaign round $1 failed: $(cat $tmp/err)"
  grep -E 'docker run -d --name [^ ]+-api' $tmp/log | sed -E 's/.* img\/([a-z]+).*/\1/' | uniq | tr '\n' ' '
}
for r in 0 1 2 3; do
  want="$(python3 -I benchmarks/judge.py order $r) "
  got=$(campaign $r)
  [ "$got" = "$want" ] || fail "round $r ran in the order '$got', expected '$want'"
  need_file $res/$(echo $want | cut -d' ' -f1)-health-rate-r$r.json
done
python3 -I benchmarks/judge.py self-test >/dev/null || fail "judge self-test failed"
for pos in 1 2 3; do
  seen=$(for r in 0 1 2; do python3 -I benchmarks/judge.py order $r | cut -d' ' -f$pos; done | sort -u | wc -l | tr -d ' ')
  [ "$seen" = 3 ] || fail "the order does not rotate in position $pos"
done
[ "$(python3 -I benchmarks/judge.py order 0)" = "$(python3 -I benchmarks/judge.py order 3)" ] || fail "the order should repeat every three rounds"

# (3) JSON with SHA, versions and hardware, ending within 10 minutes
bench springboot health ROUND=2
r=$res/springboot-health-rate-r2.json
need_file $r
for k in sha versions.k6 versions.docker versions.postgres_image image hardware.os hardware.cpu hardware.docker_cpus hardware.docker_memory_bytes limits.api_cpus limits.db_pool_size median cv status; do
  field $r $k >/dev/null 2>&1 || fail "result lacks $k"
done
[ "$(field $r sha)" = 0123456789abcdef0123456789abcdef01234567 ] || fail "result SHA is wrong"
[ "$(field $r elapsed_seconds)" -le 600 ] || fail "the call took more than 10 minutes"
bench springboot health FAKE_SHA=
[ $rc = 5 ] || fail "a missing SHA must stop the call (rc=$rc)"
bench springboot health MAX_SECONDS=90
[ $rc = 3 ] || fail "a call that cannot finish its runs within the limit must not report them (rc=$rc)"
need_str benchmarks/run.sh "MAX_SECONDS"
# a blocked dependency must not keep the call alive beyond MAX_SECONDS: the watchdog stops it with exit 4
# ps is unavailable here (stubbed to fail): the stop must not depend on it
printf '#!/bin/sh\nexit 1\n' > $bin/ps; chmod +x $bin/ps
t0=$(date +%s)
bench springboot health FAKE_HANG=1 MAX_SECONDS=3 RESET_ESTIMATE=0 WARMUP=0 DURATION=0
t1=$(date +%s)
[ $rc = 4 ] || fail "a blocked call must stop with exit 4 at the limit (rc=$rc)"
[ $((t1 - t0)) -le 10 ] || fail "the blocked call was not stopped near the limit ($((t1 - t0))s)"
grep -Fq 'docker rm -f' $tmp/log || fail "the stack is not removed after the timeout"
# docker ignores SIGALRM, so the second layer (the parent kills the child) is checked where signalling a child is
# allowed. The runner sandbox forbids it; run this script outside it to cover this case.
if perl -e '$p = fork; if (!$p) { sleep 5; exit } exit(kill("KILL", $p) ? 0 : 1)'; then
  t0=$(date +%s)
  bench springboot health FAKE_HANG=deaf MAX_SECONDS=3 RESET_ESTIMATE=0 WARMUP=0 DURATION=0
  t1=$(date +%s)
  [ $rc = 4 ] && [ $((t1 - t0)) -le 10 ] || fail "a call that ignores SIGALRM was not stopped (rc=$rc, $((t1 - t0))s)"
else
  echo "acceptance: skipped the SIGALRM-deaf case: signalling a child is not allowed here" >&2
fi
rm -f $bin/ps
bench springboot nothing
[ $rc = 2 ] || fail "an unknown scenario must be a usage error (rc=$rc)"

# (4) HTTP errors reject a run; variation above 15% is inconclusive
bench nestjs products FAKE_ERRORS_RUN=3
[ $rc = 3 ] || fail "a run with HTTP errors must reject the result (rc=$rc)"
r=$res/nestjs-products-rate-r0.json
[ "$(field $r status)" = rejected ] || fail "status should be rejected"
[ "$(field $r runs.2.accepted)" = False ] || fail "the run with errors must be discarded"
bench nestjs products "FAKE_P95=10 20 10 30 10"
[ $rc = 0 ] || fail "an inconclusive result is still written (rc=$rc)"
[ "$(field $res/nestjs-products-rate-r0.json status)" = inconclusive ] || fail "a variation above 15% must be inconclusive"
bench nestjs products "FAKE_P95=10 10.5 10 10.5 10"
[ "$(field $res/nestjs-products-rate-r0.json status)" = ok ] || fail "a variation below 15% must be ok"
bench laravel health MODE=concurrency
[ "$(field $res/laravel-health-concurrency-r0.json metric)" = rps ] || fail "concurrency mode reports requests per second"
done_checks
