#!/bin/sh
# Acceptance checks for ARS-21: static metrics script, run against synthetic fixture repositories.
. "$(dirname "$0")/lib.sh"
m=benchmarks/metrics.sh
need_file $m
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
R=$tmp/repos
s=$R/api-reference-springboot; n=$R/api-reference-nestjs; l=$R/api-reference-laravel
mkdir -p $s/src/main/java/a $s/src/test/java/a $n/src/x $n/test $l/app/Http $l/tests/Feature
printf 'class A {\n\n  int x;\n}\n' > $s/src/main/java/a/A.java
printf 'class T {\n  @Test\n  void a() {}\n  @ParameterizedTest\n  void b() {}\n}\n' > $s/src/test/java/a/T.java
cat > $s/pom.xml <<'X'
<project>
  <dependencyManagement><dependencies><dependency><artifactId>bom</artifactId></dependency></dependencies></dependencyManagement>
  <dependencies>
    <dependency><artifactId>web</artifactId></dependency>
    <dependency><artifactId>jpa</artifactId></dependency>
  </dependencies>
  <plugin>checkstyle</plugin><plugin>jacoco</plugin>
</project>
X
printf 'export class S {}\n\nexport const a = 1;\n' > $n/src/x/s.ts
printf 'it("a", () => {});\ntest("b", () => {});\n' > $n/src/x/s.spec.ts
printf 'it("e2e", () => {});\n' > $n/test/app.e2e-spec.ts
cat > $n/package.json <<'X'
{
  "name": "n",
  "scripts": { "lint": "eslint ." },
  "dependencies": {
    "@nestjs/core": "1",
    "rxjs": "7"
  },
  "devDependencies": {
    "eslint": "9",
    "jest": "29"
  }
}
X
printf '<?php\nclass C {}\n\n' > $l/app/Http/C.php
printf '<?php\nclass T {\n  public function test_a() {}\n  #[Test]\n  public function b() {}\n}\n' > $l/tests/Feature/T.php
cat > $l/composer.json <<'X'
{
  "require": {
    "php": "^8.3",
    "ext-json": "*",
    "laravel/framework": "^12"
  },
  "require-dev": {
    "laravel/pint": "1",
    "larastan/larastan": "3"
  }
}
X
out1=$(REPOS_DIR=$R sh $m) || fail "metrics.sh failed on fixtures"
out2=$(REPOS_DIR=$R sh $m) || fail "metrics.sh failed on second run"
[ "$out1" = "$out2" ] || fail "two runs differ"
want='laravel.app_lines=2
laravel.direct_dependencies=1
laravel.quality_gates=pint,larastan
laravel.test_count=2
laravel.test_lines=6
nestjs.app_lines=2
nestjs.direct_dependencies=2
nestjs.quality_gates=eslint
nestjs.test_count=3
nestjs.test_lines=3
springboot.app_lines=3
springboot.direct_dependencies=2
springboot.quality_gates=checkstyle,jacoco
springboot.test_count=2
springboot.test_lines=6'
[ "$out1" = "$want" ] || { fail "unexpected output"; printf '%s\n' "$out1" | diff - "$(printf '%s\n' "$want" | { f=$tmp/w; cat > $f; echo $f; })" >&2 || true; }
for k in app_lines test_lines test_count direct_dependencies quality_gates; do
  [ "$(printf '%s\n' "$out1" | grep -c "\.$k=")" = 3 ] || fail "metric $k not reported for the three apps"
done
rm -rf $l
REPOS_DIR=$R sh $m >/dev/null 2>&1 && fail "a missing repository must fail"
done_checks
