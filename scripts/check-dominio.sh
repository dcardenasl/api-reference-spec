#!/bin/sh
# Validates the domain document. Usage: check-dominio.sh [file] (default docs/dominio.md)
f="${1:-docs/dominio.md}"
fail=0
err() { echo "check-dominio: $1" >&2; fail=1; }

[ -f "$f" ] && [ -s "$f" ] || { echo "check-dominio: missing or empty file: $f" >&2; exit 1; }

for s in "Purpose" "Entities" "Roles and permissions" "Business rules" "Audit trail" "Asynchronous export" "Glossary"; do
  grep -q "^## $s\$" "$f" || err "missing section: ## $s"
done

for e in User Category Product AuditEntry Job; do
  grep -q "^### $e\$" "$f" || err "missing entity: ### $e"
done

roles=$(awk '/^## /{p=($0=="## Roles and permissions")} p' "$f")
bt='`'
for r in admin user; do
  needle="${bt}${r}${bt}"
  printf '%s\n' "$roles" | grep -Fq -- "$needle" || err "role $r not in Roles and permissions"
done

for t in price_cents actor_id; do
  grep -Fq -- "$t" "$f" || err "missing field: $t"
done

exit $fail
