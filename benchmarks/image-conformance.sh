#!/bin/sh
# Runs the conformance suite against the production image of one app and records the output and the exit code.
# Usage: APP_IMAGE=<image> sh benchmarks/image-conformance.sh APP   (needs hurl)
set -eu
cd "$(dirname "$0")/.."
APP=${1:-}
case $APP in
  springboot) DATABASE_URL="jdbc:postgresql://db:5432/bench?user=bench&password=bench" ;;
  nestjs|laravel) DATABASE_URL="postgres://bench:bench@db:5432/bench" ;;
  *) echo "usage: image-conformance.sh springboot|nestjs|laravel" >&2; exit 2 ;;
esac
: "${APP_IMAGE:?set APP_IMAGE to the production image of the app}"
NET=ars-conf-$$; DB=$NET-db; API=$NET-api
bounded() { perl benchmarks/bounded.pl "$@"; }
cleanup() { bounded 30 docker rm -f -v "$API" "$DB" >/dev/null 2>&1 || true; bounded 30 docker network rm "$NET" >/dev/null 2>&1 || true; }
trap cleanup EXIT
trap 'exit 130' INT TERM
export ADMIN_EMAIL=admin@example.test ADMIN_PASSWORD=Bench-Admin-1234
bounded 30 docker network create "$NET" >/dev/null
bounded 60 docker run -d --name "$DB" --network "$NET" --network-alias db \
  -e POSTGRES_USER=bench -e POSTGRES_PASSWORD=bench -e POSTGRES_DB=bench postgres:19 >/dev/null
i=0; until bounded 10 docker exec "$DB" pg_isready -h 127.0.0.1 -U bench -d bench >/dev/null 2>&1; do
  i=$((i + 1)); [ $i -le 60 ] || exit 5; sleep 1; done
bounded 60 docker run -d --name "$API" --network "$NET" -p 127.0.0.1::8080 -e "DATABASE_URL=$DATABASE_URL" \
  -e JWT_SECRET=benchmark-secret-benchmark-secret-0123456789 -e "ADMIN_EMAIL=$ADMIN_EMAIL" \
  -e "ADMIN_PASSWORD=$ADMIN_PASSWORD" "$APP_IMAGE" >/dev/null
PORT=$(bounded 10 docker port "$API" 8080/tcp | head -n 1 | sed 's/.*://')
if [ "$APP" = laravel ]; then
  # The queue worker is a separate role of the same image (see the Dockerfile.prod of the app).
  i=0; until curl -fsS --max-time 2 -o /dev/null "http://127.0.0.1:$PORT/api/v1/health" 2>/dev/null; do
    i=$((i + 1)); [ $i -le 60 ] || exit 4; sleep 1; done
  bounded 30 docker exec -d "$API" /app/scripts/docker-entrypoint.sh worker
fi
mkdir -p docs/verification/v0.2
out=docs/verification/v0.2/conformance-image-$APP.txt
rc=0
bounded 500 sh conformance/run.sh "http://127.0.0.1:$PORT" > "$out.tmp" 2>&1 || rc=$?
{
  echo "app=$APP"
  echo "image=$APP_IMAGE"
  echo "sha=$(bounded 10 docker image inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$APP_IMAGE")"
  echo "spec_sha=$(git rev-parse HEAD)"
  echo
  cat "$out.tmp"
  echo "exit_code=$rc"
} > "$out"
rm "$out.tmp"
echo "image-conformance: $APP exit $rc ($out)"
exit $rc
