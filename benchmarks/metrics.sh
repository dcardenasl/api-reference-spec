#!/bin/sh
# Static code metrics of the three references. Usage: REPOS_DIR=<dir> sh benchmarks/metrics.sh
# REPOS_DIR holds api-reference-springboot, api-reference-nestjs and api-reference-laravel.
# Output: sorted "app.metric=value" lines. Pure function of the files: no dates, no paths, no tool versions.
set -eu
export LC_ALL=C
: "${REPOS_DIR:?set REPOS_DIR to the directory that holds the three repositories}"

# lines DIR NAME_GLOB...  -> non-blank lines in matching files under DIR (0 if none)
lines() {
  d=$1; shift
  [ -d "$d" ] || { echo 0; return; }
  expr=""
  for g in "$@"; do expr="$expr${expr:+ -o }-name $g"; done
  # shellcheck disable=SC2086
  find "$d" -type f \( $expr \) ! -path '*/node_modules/*' ! -path '*/vendor/*' ! -path '*/build/*' ! -path '*/target/*' ! -path '*/dist/*' | sort |
    while IFS= read -r f; do cat "$f"; done | awk 'NF { n++ } END { print n + 0 }'
}

# count_re DIR REGEX NAME_GLOB... -> number of lines matching REGEX in matching files
count_re() {
  d=$1; re=$2; shift 2
  [ -d "$d" ] || { echo 0; return; }
  expr=""
  for g in "$@"; do expr="$expr${expr:+ -o }-name $g"; done
  # shellcheck disable=SC2086
  find "$d" -type f \( $expr \) ! -path '*/node_modules/*' ! -path '*/vendor/*' ! -path '*/build/*' ! -path '*/target/*' | sort |
    while IFS= read -r f; do cat "$f"; done | grep -Ec "$re" || true
}

# gates FILE... -> comma list of the quality tools that appear in the given files, in fixed order
gates() {
  out=""
  for t in checkstyle spotbugs pmd spotless jacoco detekt errorprone archunit eslint oxlint dependency-cruiser prettier tsc jest-coverage husky pint phpstan larastan deptrac psalm rector; do
    case $t in
      jest-coverage) pat='coverageThreshold' ;;
      tsc) pat='tsc --noEmit|"typecheck"' ;;
      *) pat=$t ;;
    esac
    for f in "$@"; do
      [ -f "$f" ] || continue
      if grep -Eiq -- "$pat" "$f"; then out="$out${out:+,}$t"; break; fi
    done
  done
  echo "${out:-none}"
}

# json_keys FILE SECTION -> number of keys in a top-level object section of a formatted JSON file
json_keys() {
  [ -f "$1" ] || { echo 0; return; }
  awk -v s="\"$2\"" '
    $0 ~ "^[ \t]*" s "[ \t]*:[ \t]*\\{" { on = 1; next }
    on && /^[ \t]*\}/ { on = 0 }
    on && /^[ \t]*"[^"]+"[ \t]*:/ { n++ }
    END { print n + 0 }' "$1"
}

emit() { printf '%s.%s=%s\n' "$1" "$2" "$3"; }

springboot() {
  r="$REPOS_DIR/api-reference-springboot"
  [ -d "$r" ] || { echo "metrics: missing repository: $r" >&2; exit 1; }
  emit springboot app_lines "$(lines "$r/src/main" '*.java' '*.kt')"
  emit springboot test_lines "$(lines "$r/src/test" '*.java' '*.kt')"
  emit springboot test_count "$(count_re "$r/src/test" '^[[:space:]]*@(Test|ParameterizedTest|RepeatedTest)\b' '*.java' '*.kt')"
  if [ -f "$r/pom.xml" ]; then
    # direct dependencies: <dependency> blocks outside <dependencyManagement>
    deps=$(awk '/<dependencyManagement>/ { m = 1 } /<\/dependencyManagement>/ { m = 0; next } !m && /<dependency>/ { n++ } END { print n + 0 }' "$r/pom.xml")
    bf="$r/pom.xml"
  else
    bf=$(ls "$r/build.gradle.kts" "$r/build.gradle" 2>/dev/null | head -n 1 || true)
    deps=0
    [ -n "$bf" ] && deps=$(grep -Ec '^[[:space:]]*(implementation|api|runtimeOnly|compileOnly|annotationProcessor|developmentOnly|testImplementation|testRuntimeOnly)[[:space:](]' "$bf" || true)
  fi
  emit springboot direct_dependencies "$deps"
  emit springboot quality_gates "$(gates "$bf")"
}

nestjs() {
  r="$REPOS_DIR/api-reference-nestjs"
  [ -d "$r" ] || { echo "metrics: missing repository: $r" >&2; exit 1; }
  app=$(lines "$r/src" '*.ts')
  spec_src=$(lines "$r/src" '*.spec.ts' '*.test.ts')
  emit nestjs app_lines "$((app - spec_src))"
  emit nestjs test_lines "$((spec_src + $(lines "$r/test" '*.ts')))"
  emit nestjs test_count "$(( $(count_re "$r/src" '^[[:space:]]*(it|test)(\.each[^(]*)?\(' '*.spec.ts' '*.test.ts') + $(count_re "$r/test" '^[[:space:]]*(it|test)(\.each[^(]*)?\(' '*.ts') ))"
  emit nestjs direct_dependencies "$(json_keys "$r/package.json" dependencies)"
  emit nestjs quality_gates "$(gates "$r/package.json" "$r/eslint.config.mjs" "$r/eslint.config.js" "$r/.eslintrc.js" "$r/.prettierrc" "$r/tsconfig.json" "$r/.husky/pre-commit")"
}

laravel() {
  r="$REPOS_DIR/api-reference-laravel"
  [ -d "$r" ] || { echo "metrics: missing repository: $r" >&2; exit 1; }
  emit laravel app_lines "$(lines "$r/app" '*.php')"
  emit laravel test_lines "$(lines "$r/tests" '*.php')"
  emit laravel test_count "$(count_re "$r/tests" '^[[:space:]]*(public[[:space:]]+)?function[[:space:]]+test_|^[[:space:]]*#\[Test\]|^[[:space:]]*(it|test)\(' '*.php')"
  deps=0
  if [ -f "$r/composer.json" ]; then
    deps=$(awk '
      /^[ \t]*"require"[ \t]*:[ \t]*\{/ { on = 1; next }
      on && /^[ \t]*\}/ { on = 0 }
      on && /^[ \t]*"[^"]+"[ \t]*:/ { k = $1; gsub(/[",:]/, "", k); if (k != "php" && k !~ /^ext-/) n++ }
      END { print n + 0 }' "$r/composer.json")
  fi
  emit laravel direct_dependencies "$deps"
  emit laravel quality_gates "$(gates "$r/composer.json" "$r/pint.json" "$r/phpstan.neon" "$r/phpstan.neon.dist" "$r/psalm.xml" "$r/rector.php")"
}

out=$(laravel; nestjs; springboot) || exit 1
printf '%s\n' "$out" | sort
