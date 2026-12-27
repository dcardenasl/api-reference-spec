#!/bin/sh
# Figures outside the load scenarios, one app per call: image size, cold start, memory and export duration.
# Usage: APP_IMAGE=<image> sh benchmarks/extras.sh APP
# Same limits as run.sh. Writes benchmarks/results/APP-extras.json and ends within 10 minutes.
# Cold start: from `docker run` of a new container, against an already migrated database, to the first 200 of /health.
# Memory: `docker stats` samples of the API container at rest and under the products load at MEMORY_RATE requests per
# second, a rate that every app sustains. Median, minimum and maximum of each.
# Export: server side created_at to finished_at of an export of the seeded catalogue.
set -eu
cd "$(dirname "$0")/.."
HERE=$(pwd)
APP=${1:-}
case $APP in springboot|nestjs|laravel) ;; *) echo "usage: extras.sh springboot|nestjs|laravel" >&2; exit 2 ;; esac
: "${APP_IMAGE:?set APP_IMAGE to the production image of the app}"
SAMPLES=${SAMPLES:-5}; SEED_PRODUCTS=${SEED_PRODUCTS:-1000}; POOL_SIZE=${POOL_SIZE:-10}; MEMORY_RATE=${MEMORY_RATE:-40}
ADMIN_EMAIL=admin@example.test; ADMIN_PASSWORD=Bench-Admin-1234
JWT_SECRET=benchmark-secret-benchmark-secret-0123456789
NET=ars-extras-$$; DB=$NET-db; API=$NET-api; K6C=$NET-k6
WORK=$(mktemp -d); LOAD_PID=""
bounded() { perl "$HERE/benchmarks/bounded.pl" "$@"; }
cleanup() {
  [ -z "$LOAD_PID" ] || wait "$LOAD_PID" 2>/dev/null || true
  bounded 30 docker rm -f -v "$API" "$DB" "$K6C" >/dev/null 2>&1 || true
  bounded 30 docker network rm "$NET" >/dev/null 2>&1 || true
  rm -rf "$WORK"
}
trap cleanup EXIT
trap 'exit 130' INT TERM
log() { echo "extras: $*" >&2; }
now() { perl -MTime::HiRes=time -e 'printf "%.3f\n", time'; }
case $APP in
  springboot) DATABASE_URL="jdbc:postgresql://db:5432/bench?user=bench&password=bench" ;;
  *) DATABASE_URL="postgres://bench:bench@db:5432/bench" ;;
esac
POOL_EXTRA=""
[ "$APP" != springboot ] || POOL_EXTRA="-e SPRING_DATASOURCE_HIKARI_MAXIMUM_POOL_SIZE=$POOL_SIZE"

start_api() {
  # shellcheck disable=SC2086
  bounded 60 docker run -d --name "$API" --network "$NET" --network-alias api --cpus 2 --memory 1g \
    -p 127.0.0.1::8080 -e "DATABASE_URL=$DATABASE_URL" -e "JWT_SECRET=$JWT_SECRET" \
    -e "ADMIN_EMAIL=$ADMIN_EMAIL" -e "ADMIN_PASSWORD=$ADMIN_PASSWORD" -e "DB_POOL_SIZE=$POOL_SIZE" \
    $POOL_EXTRA "$APP_IMAGE" >/dev/null
  PORT=$(bounded 10 docker port "$API" 8080/tcp | head -n 1 | sed 's/.*://')
  BASE=http://127.0.0.1:$PORT/api/v1
}
wait_health() {
  i=0
  until curl -fsS --max-time 2 -o /dev/null "$BASE/health" 2>/dev/null; do
    i=$((i + 1)); [ $i -le 900 ] || { log "the API did not become healthy"; exit 5; }
    sleep 0.1
  done
}
# Laravel's worker is a separate role of its image: it runs inside the API container to share its limits.
start_worker() {
  [ "$APP" != laravel ] || bounded 30 docker exec -d "$API" /app/scripts/docker-entrypoint.sh worker
}
k6() { # SUMMARY SCENARIO
  bounded 300 docker run --rm --name "$K6C" --network "$NET" --cpus 1 --user "$(id -u):$(id -g)" \
    -v "$HERE/benchmarks/k6:/k6:ro" -v "$WORK:/out" -e BASE_URL=http://api:8080 \
    -e "ADMIN_EMAIL=$ADMIN_EMAIL" -e "ADMIN_PASSWORD=$ADMIN_PASSWORD" -e "SUMMARY_FILE=/out/$1" -e "SCENARIO=$2" \
    -e MODE=rate -e "RATE=$MEMORY_RATE" -e WARMUP=5s -e DURATION=60s -e "SEED_PRODUCTS=$SEED_PRODUCTS" \
    grafana/k6:latest run --quiet /k6/scenarios.js
}
memory_mib() {
  bounded 30 docker stats --no-stream --format '{{.MemUsage}}' "$API" |
    awk '{ v = $1; u = v; sub(/[0-9.]+/, "", u); sub(/[A-Za-z]+/, "", v)
           if (u == "GiB") v *= 1024; if (u == "KiB") v /= 1024; printf "%.1f\n", v }'
}

bounded 30 docker network create "$NET" >/dev/null
bounded 60 docker run -d --name "$DB" --network "$NET" --network-alias db --cpus 1 --memory 1g \
  -e POSTGRES_USER=bench -e POSTGRES_PASSWORD=bench -e POSTGRES_DB=bench postgres:19 >/dev/null
i=0; until bounded 10 docker exec "$DB" pg_isready -h 127.0.0.1 -U bench -d bench >/dev/null 2>&1; do
  i=$((i + 1)); [ $i -le 60 ] || { log "PostgreSQL did not become ready"; exit 5; }; sleep 1; done

log "first start (migrates the database)"
start_api; wait_health; start_worker
COLD=""
n=1
while [ "$n" -le "$SAMPLES" ]; do
  bounded 60 docker rm -f "$API" >/dev/null
  t0=$(now); start_api; wait_health; t1=$(now)
  start_worker
  COLD="$COLD $(echo "$t0 $t1" | awk '{ printf "%.3f", $2 - $1 }')"
  n=$((n + 1))
done
log "cold start:$COLD"
sleep 30
IDLE=""
i=0
while [ $i -lt 5 ]; do IDLE="$IDLE $(memory_mib)"; sleep 2; i=$((i + 1)); done
log "seeding $SEED_PRODUCTS products"
k6 seed.json seed || { log "seeding failed"; exit 5; }
log "memory under load"
k6 load.json products >/dev/null & LOAD_PID=$!
LOADED=""; sleep 10
i=0
while [ $i -lt 8 ]; do LOADED="$LOADED $(memory_mib)"; sleep 3; i=$((i + 1)); done
wait "$LOAD_PID" || { log "load failed"; exit 5; }
LOAD_PID=""

log "exports"
TOKEN=$(curl -fsS --max-time 30 -H 'Content-Type: application/json' \
  -d "{\"email\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASSWORD\"}" "$BASE/auth/login" |
  python3 -I -c 'import json,sys; print(json.load(sys.stdin)["access_token"])')
EXPORTS=""
n=1
while [ "$n" -le "$SAMPLES" ]; do
  id=$(curl -fsS --max-time 30 -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' -d '{}' \
    "$BASE/products/exports" | python3 -I -c 'import json,sys; print(json.load(sys.stdin)["id"])')
  i=0
  while :; do
    curl -fsS --max-time 30 -H "Authorization: Bearer $TOKEN" "$BASE/jobs/$id" > "$WORK/job.json"
    st=$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["status"])' "$WORK/job.json")
    [ "$st" != succeeded ] || break
    [ "$st" != failed ] || { log "export failed"; exit 3; }
    i=$((i + 1)); [ $i -le 300 ] || { log "export did not finish"; exit 3; }
    sleep 0.2
  done
  rows=$(curl -fsS --max-time 60 -H "Authorization: Bearer $TOKEN" "$BASE/jobs/$id/result" | python3 -I -c 'import csv,sys; print(sum(1 for _ in csv.reader(sys.stdin)) - 1)')
  [ "$rows" = "$SEED_PRODUCTS" ] || { log "export has $rows rows"; exit 3; }
  EXPORTS="$EXPORTS $(python3 -I -c '
import json, sys, datetime as d
j = json.load(open(sys.argv[1]))
p = lambda s: d.datetime.fromisoformat(s.replace("Z", "+00:00"))
print("%.3f" % (p(j["finished_at"]) - p(j["created_at"])).total_seconds())' "$WORK/job.json")"
  n=$((n + 1))
done

mkdir -p benchmarks/results
python3 -I - "$APP" \
  "$(bounded 10 docker image inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$APP_IMAGE")" \
  "$APP_IMAGE" "$(bounded 10 docker image inspect --format '{{.Size}}' "$APP_IMAGE")" "$COLD" "$IDLE" "$LOADED" \
  "$EXPORTS" "$SEED_PRODUCTS" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$(git rev-parse HEAD)" \
  "$(uname -srm)" "$(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo unknown)" \
  "$(bounded 10 docker version --format '{{.Server.Version}}')" \
  "$(bounded 30 docker run --rm grafana/k6:latest version | head -n 1)" "$MEMORY_RATE" > "benchmarks/results/$APP-extras.json" <<'PY'
import json, statistics, sys
app, sha, image, size, cold, idle, loaded, exports, products, at, spec, os_, cpu, docker, k6, rate = sys.argv[1:]
def series(text):
    v = [float(x) for x in text.split()]
    return {"samples": v, "median": statistics.median(v), "min": min(v), "max": max(v)}
print(json.dumps({"app": app, "sha": sha, "image": image, "spec_sha": spec, "finished_at": at,
    "hardware": {"os": os_, "cpu": cpu}, "versions": {"docker": docker, "postgres_image": "postgres:19", "k6": k6},
    "image_size_bytes": int(size), "cold_start_seconds": series(cold),
    "memory_mib": {"idle": series(idle), "under_load": series(loaded), "load_requests_per_second": int(rate)},
    "export": {"products": int(products), "seconds": series(exports)}}, indent=2))
PY
log "wrote benchmarks/results/$APP-extras.json"
