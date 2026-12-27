#!/bin/sh
# Benchmark harness (ADR 0003): one app and one scenario per call.
# Usage: APP_IMAGE=<image> sh benchmarks/run.sh APP SCENARIO
#   APP       springboot | nestjs | laravel
#   SCENARIO  health | products | create | login
# Starts PostgreSQL and the API from the production image with the ADR 0003 limits and, before each of the 5 runs,
# recreates and seeds the database through the API; measures it with k6 (20 s warm-up, 60 s measured) and writes
# benchmarks/results/APP-SCENARIO-MODE-rROUND.json. It ends within MAX_SECONDS (600).
# Environment (defaults in brackets):
#   APP_IMAGE       image of the app at its published tag (required)
#   APP_SHA         commit of the app; defaults to the image label org.opencontainers.image.revision
#   MODE            rate (fixed request rate, latency p95) | concurrency (fixed virtual users, requests/s) [rate]
#   RATE, VUS       request rate per second and virtual users [per scenario, 20]
#   ROUND           campaign round, selects the rotated order of apps (see `python3 benchmarks/judge.py order`) [0]
#   RUNS, WARMUP, DURATION, MAX_SECONDS  [5, 20, 60, 600]
#   RESET_ESTIMATE  seconds assumed for recreating and seeding before the first run is measured [30]
#   POOL_SIZE       database connection pool size, the same for every app [10]
#   RESULTS_DIR     [benchmarks/results]
# Exit: 0 result written (status ok or inconclusive), 2 usage, 3 result rejected (HTTP errors or too few runs),
# 4 the call exceeded MAX_SECONDS, 5 environment problem.
set -eu
cd "$(dirname "$0")/.."
HERE=$(pwd)

APP=${1:-}; SCENARIO=${2:-}
case $APP in springboot|nestjs|laravel) ;; *) echo "usage: run.sh springboot|nestjs|laravel health|products|create|login" >&2; exit 2 ;; esac
case $SCENARIO in health|products|create|login) ;; *) echo "usage: run.sh springboot|nestjs|laravel health|products|create|login" >&2; exit 2 ;; esac
: "${APP_IMAGE:?set APP_IMAGE to the production image of the app}"

MODE=${MODE:-rate}
case $MODE in rate) METRIC=p95_ms ;; concurrency) METRIC=rps ;; *) echo "MODE must be rate or concurrency" >&2; exit 2 ;; esac
case $SCENARIO in health) def_rate=500 ;; products) def_rate=200 ;; create) def_rate=100 ;; login) def_rate=10 ;; esac
RATE=${RATE:-$def_rate}; VUS=${VUS:-20}; ROUND=${ROUND:-0}
RUNS=${RUNS:-5}; WARMUP=${WARMUP:-20}; DURATION=${DURATION:-60}; MAX_SECONDS=${MAX_SECONDS:-600}
POOL_SIZE=${POOL_SIZE:-10}
RESET_ESTIMATE=${RESET_ESTIMATE:-30}   # seconds to recreate and seed, before the first one is measured
RESULTS_DIR=${RESULTS_DIR:-$HERE/benchmarks/results}
POSTGRES_IMAGE=${POSTGRES_IMAGE:-postgres:19}
K6_IMAGE=${K6_IMAGE:-grafana/k6:latest}
API_CPUS=2; API_MEMORY=1g; DB_CPUS=1; DB_MEMORY=1g; K6_CPUS=1
ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.test}
ADMIN_PASSWORD=${ADMIN_PASSWORD:-Bench-Admin-1234}
JWT_SECRET=${JWT_SECRET:-benchmark-secret-benchmark-secret-0123456789}
SEED_PRODUCTS=${SEED_PRODUCTS:-1000}

START=$(date +%s)
WORK=$(mktemp -d)
NET=ars-bench-$$
DB=$NET-db; API=$NET-api
K6C=$NET-k6
# Hard limit for the whole call. Every external command goes through `run`, which gives it only the time that is left
# (see bounded.pl): no watchdog, no ps and no signal from this script to another process. When the limit is reached
# the script exits 4 and the EXIT trap removes the containers, each removal with its own short limit.
DEADLINE=$((START + MAX_SECONDS))
exec 3>&2 # the timeout message must not be lost when a call redirects its output
bounded() { perl "$HERE/benchmarks/bounded.pl" "$@"; }
timed_out() { echo "bench: the call exceeded ${MAX_SECONDS}s and was stopped" >&3; exit 4; }
run() {
  left=$((DEADLINE - $(date +%s)))
  [ "$left" -gt 0 ] || timed_out
  _rc=0
  bounded "$left" "$@" || _rc=$?
  [ "$(date +%s)" -lt "$DEADLINE" ] || timed_out
  return $_rc
}
teardown() {
  bounded 30 docker rm -f "$API" "$DB" "$K6C" >/dev/null 2>&1 || true
  bounded 30 docker network rm "$NET" >/dev/null 2>&1 || true
}
cleanup() {
  teardown
  rm -rf "$WORK"
}
trap cleanup EXIT
trap 'exit 130' INT TERM
log() { echo "bench: $*" >&2; }

# Same pool size for every app. Each framework reads its own variable; DB_POOL_SIZE is the shared one.
pool_env() {
  printf '%s\n' "-e" "DB_POOL_SIZE=$POOL_SIZE"
  case $APP in
    springboot) printf '%s\n' "-e" "SPRING_DATASOURCE_HIKARI_MAXIMUM_POOL_SIZE=$POOL_SIZE" ;;
  esac
}

# The URL format is each app's own: Spring Boot takes a JDBC URL with the credentials as parameters.
case $APP in
  springboot) DATABASE_URL="jdbc:postgresql://db:5432/bench?user=bench&password=bench" ;;
  *) DATABASE_URL="postgres://bench:bench@db:5432/bench" ;;
esac

start_stack() {
  # The database is recreated: remove the old containers and network, then start new ones.
  teardown
  run docker network create "$NET" >/dev/null
  run docker run -d --name "$DB" --network "$NET" --network-alias db --cpus "$DB_CPUS" --memory "$DB_MEMORY" \
    -e POSTGRES_USER=bench -e POSTGRES_PASSWORD=bench -e POSTGRES_DB=bench "$POSTGRES_IMAGE" >/dev/null
  i=0
  until run docker exec "$DB" pg_isready -U bench -d bench >/dev/null 2>&1; do
    i=$((i + 1)); [ $i -le 60 ] || { log "PostgreSQL did not become ready"; exit 5; }
    run sleep 1
  done
  # shellcheck disable=SC2046
  run docker run -d --name "$API" --network "$NET" --network-alias api --cpus "$API_CPUS" --memory "$API_MEMORY" \
    -p 127.0.0.1::8080 \
    -e "DATABASE_URL=$DATABASE_URL" -e "JWT_SECRET=$JWT_SECRET" \
    -e "ADMIN_EMAIL=$ADMIN_EMAIL" -e "ADMIN_PASSWORD=$ADMIN_PASSWORD" \
    $(pool_env) "$APP_IMAGE" >/dev/null
  PORT=$(run docker port "$API" 8080/tcp | head -n 1 | sed 's/.*://')
  i=0
  until run curl -fsS "http://127.0.0.1:$PORT/api/v1/health" >/dev/null 2>&1; do
    i=$((i + 1)); [ $i -le 120 ] || { log "the API did not become healthy"; exit 5; }
    run sleep 1
  done
  # Laravel's image runs the queue worker as a separate role. It starts inside the API container so that both share
  # the API limits (ADR 0003: worker included); the other two run their worker in the API process.
  [ "$APP" != laravel ] || run docker exec -d "$API" /app/scripts/docker-entrypoint.sh worker
}

# k6 SUMMARY_NAME ENV... : one k6 container with 1 CPU; the summary lands in $WORK/SUMMARY_NAME.
k6() {
  name=$1; shift
  run docker run --rm --name "$K6C" --network "$NET" --cpus "$K6_CPUS" --user "$(id -u):$(id -g)" \
    -v "$HERE/benchmarks/k6:/k6:ro" -v "$WORK:/out" \
    -e BASE_URL=http://api:8080 -e "ADMIN_EMAIL=$ADMIN_EMAIL" -e "ADMIN_PASSWORD=$ADMIN_PASSWORD" \
    -e "SUMMARY_FILE=/out/$name" -e "MODE=$MODE" -e "RATE=$RATE" -e "VUS=$VUS" \
    -e "WARMUP=${WARMUP}s" -e "DURATION=${DURATION}s" "$@" \
    "$K6_IMAGE" run --quiet /k6/scenarios.js
}

log "$APP $SCENARIO ($MODE), image $APP_IMAGE"

APP_SHA=${APP_SHA:-$(run docker image inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$APP_IMAGE" 2>/dev/null || true)}
case $APP_SHA in ""|"<no value>") log "no commit SHA: set APP_SHA or label the image org.opencontainers.image.revision"; exit 5 ;; esac

# Every run starts from a recreated, freshly seeded database (reseed before each run of the scenario), so a run
# never inherits the rows of the previous one (the create scenario inserts products).
reset_and_seed() {
  start_stack
  log "seeding through the API ($SEED_PRODUCTS products)"
  k6 seed.json -e SCENARIO=seed -e "SEED_PRODUCTS=$SEED_PRODUCTS" || { log "seeding failed"; exit 5; }
}

LIST=""
n=1
reset_est=$RESET_ESTIMATE
while [ "$n" -le "$RUNS" ]; do
  now=$(date +%s)
  if [ $((now - START + reset_est + WARMUP + DURATION)) -gt "$MAX_SECONDS" ]; then
    log "run $n would end after ${MAX_SECONDS}s: stopping with $((n - 1)) runs"
    break
  fi
  log "run $n of $RUNS"
  t0=$(date +%s)
  reset_and_seed
  reset_est=$(($(date +%s) - t0 + 5))
  f=summary-$n.json
  if ! k6 "$f" -e "SCENARIO=$SCENARIO" -e "RUN_ID=r$n"; then log "run $n: k6 failed"; fi
  [ -s "$WORK/$f" ] || printf '{"requests":0,"errors":0}' > "$WORK/$f"
  LIST="$LIST $WORK/$f"
  n=$((n + 1))
done

ELAPSED=$(($(date +%s) - START))
cpu=$(sysctl -n machdep.cpu.brand_string 2>/dev/null || sed -n 's/^model name[^:]*: //p;s/^Model[^:]*: //p' /proc/cpuinfo 2>/dev/null | head -n 1 || true)
{
  echo "app=$APP"
  echo "scenario=$SCENARIO"
  echo "mode=$MODE"
  echo "round=$ROUND"
  echo "order=$(python3 -I benchmarks/judge.py order "$ROUND")"
  echo "sha=$APP_SHA"
  echo "image=$APP_IMAGE"
  echo "image_id=$(bounded 10 docker image inspect --format '{{.Id}}' "$APP_IMAGE" 2>/dev/null || echo unknown)"
  echo "spec_sha=$(git rev-parse HEAD 2>/dev/null || echo unknown)"
  echo "finished_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "elapsed_seconds=$ELAPSED"
  echo "load.rate_per_second=$RATE"
  echo "load.virtual_users=$VUS"
  echo "load.warmup_seconds=$WARMUP"
  echo "load.duration_seconds=$DURATION"
  echo "load.runs=$RUNS"
  echo "limits.api_cpus=$API_CPUS"
  echo "limits.api_memory=$API_MEMORY"
  echo "limits.db_cpus=$DB_CPUS"
  echo "limits.db_memory=$DB_MEMORY"
  echo "limits.k6_cpus=$K6_CPUS"
  echo "limits.db_pool_size=$POOL_SIZE"
  echo "versions.postgres_image=$POSTGRES_IMAGE"
  echo "versions.k6_image=$K6_IMAGE"
  echo "versions.k6=$(bounded 30 docker run --rm "$K6_IMAGE" version 2>/dev/null | head -n 1 || echo unknown)"
  echo "versions.docker=$(bounded 10 docker version --format '{{.Server.Version}}' 2>/dev/null || echo unknown)"
  echo "hardware.os=$(uname -srm)"
  echo "hardware.cpu=${cpu:-unknown}"
  echo "hardware.docker_cpus=$(bounded 10 docker info --format '{{.NCPU}}' 2>/dev/null || echo unknown)"
  echo "hardware.docker_memory_bytes=$(bounded 10 docker info --format '{{.MemTotal}}' 2>/dev/null || echo unknown)"
} > "$WORK/meta"

mkdir -p "$RESULTS_DIR"
OUT=$RESULTS_DIR/$APP-$SCENARIO-$MODE-r$ROUND.json
set +e
# shellcheck disable=SC2086
python3 -I benchmarks/judge.py judge "$METRIC" "$WORK/meta" $LIST > "$OUT.tmp"
rc=$?
set -e
[ -s "$OUT.tmp" ] || { rm -f "$OUT.tmp"; log "the judge produced no result"; exit 5; }
mv "$OUT.tmp" "$OUT"
log "wrote $OUT (${ELAPSED}s)"
[ "$ELAPSED" -le "$MAX_SECONDS" ] || { log "the call took ${ELAPSED}s, above ${MAX_SECONDS}s"; exit 4; }
exit $rc
