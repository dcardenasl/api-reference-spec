#!/bin/sh
# Checks the public documents: README, implementer guide and the two ADRs translated to English and accepted.
. "$(dirname "$0")/lib.sh"

A1=docs/adr/0001-convenciones-del-contrato.md
A2=docs/adr/0002-suite-de-conformidad.md
for f in README.md docs/implementar.md "$A1" "$A2"; do need_file "$f"; done
[ "$bad" = 0 ] || exit 1

need_str README.md 'Spring Boot' NestJS Laravel planned openapi/ conformance/ docs/dominio.md docs/implementar.md \
  run.sh lint.sh coverage.sh MIT '## Status' 'has not yet been run against any implementation'
ops=$(cat openapi/*.yaml | sed -n 's/^ *operationId: *\([A-Za-z0-9]*\).*/\1/p' | sort -u)
for o in $ops; do grep -qw -- "$o" docs/implementar.md || fail "docs/implementar.md lacks operation: $o"; done
need_str docs/implementar.md DATABASE_URL JWT_SECRET ACCESS_TOKEN_TTL_SECONDS REFRESH_TOKEN_TTL_SECONDS \
  ADMIN_EMAIL ADMIN_PASSWORD run.sh Controller DTO Service Repository Audit Queue
for a in "$A1" "$A2"; do
  grep -A2 '^## Status' "$a" | grep -Eq 'Accepted.*20[0-9]{2}-[0-9]{2}-[0-9]{2}' || fail "$a: Status must be Accepted with a date"
  ! grep -Eq ' (de|la|el|los|las|una|que|para) ' "$a" || fail "$a still contains Spanish text"
done
need_str "$A1" ACCESS_TOKEN_TTL_SECONDS REFRESH_TOKEN_TTL_SECONDS JWT_SECRET
for f in README.md docs/implementar.md; do
  [ "$(wc -w <"$f")" -ge 200 ] || fail "$f is shorter than 200 words"
done

done_checks
