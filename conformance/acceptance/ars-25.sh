#!/bin/sh
# Acceptance checks for ARS-25: every quality gate is reported and the q difference is declared.
. "$(dirname "$0")/lib.sh"
m=benchmarks/metrics.sh; c=docs/comparison.md; t=benchmarks/results/metrics.txt
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
for app in springboot nestjs laravel; do mkdir -p "$tmp/api-reference-$app"; done
echo '<artifactId>archunit-junit5</artifactId> spotless' > "$tmp/api-reference-springboot/pom.xml"
printf '{"devDependencies": {"oxlint": "1", "dependency-cruiser": "1"}}\n' > "$tmp/api-reference-nestjs/package.json"
printf '{"require-dev": {"deptrac/deptrac": "1"}}\n' > "$tmp/api-reference-laravel/composer.json"
REPOS_DIR=$tmp sh $m > "$tmp/out" || fail "metrics.sh failed on the fixtures"
for want in springboot.quality_gates=spotless,archunit nestjs.quality_gates=oxlint,dependency-cruiser \
  laravel.quality_gates=deptrac; do
  grep -Fxq "$want" "$tmp/out" || fail "metrics.sh did not report $want"
done
need_str $t "springboot.quality_gates=spotless,archunit" "nestjs.quality_gates=oxlint,dependency-cruiser,prettier,tsc" \
  "laravel.quality_gates=pint,phpstan,larastan,deptrac"
need_str $c "| Quality gates | spotless,archunit | oxlint,dependency-cruiser,prettier,tsc | pint,phpstan,larastan,deptrac |" \
  "NestJS trims the spaces around \`q\`" "Spring Boot and Laravel use it as received" "suite does not test it"
sh benchmarks/report.sh > "$tmp/report.md" || fail "report.sh failed"
awk '/^<!-- report:begin -->$/ { on = 1; next } /^<!-- report:end -->$/ { on = 0 } on' $c > "$tmp/doc.md"
cmp -s "$tmp/report.md" "$tmp/doc.md" || fail "tables of $c differ from benchmarks/report.sh"
done_checks
