#!/bin/sh
# Acceptance checks for ARS-23: the published comparison, its links and its tables against the result files.
. "$(dirname "$0")/lib.sh"
c=docs/comparison.md
for f in $c benchmarks/report.sh benchmarks/results/metrics.txt; do need_file $f; done
need_str README.md "(docs/comparison.md)"
need_str $c "## Decisions by layer" "## Measurements" "## Limits of the measurement" "no winner" "no overall ranking" \
  "(adr/0003-benchmark-method.md)" "(../benchmarks/report.sh)"

# every layer row and every app has a link; each app column links its ADRs
for layer in "Layout and layer rule" "Controller" "DTO and validation" "Service" "Repository and data access" \
  "Audit trail" "Queue and worker" "Tokens" "Errors"; do
  line=$(grep -F "| $layer" $c | head -n 1 || true)
  [ -n "$line" ] || { fail "$c lacks the layer row: $layer"; continue; }
  n=$(printf '%s\n' "$line" | grep -o '](https://github.com/dcardenasl/api-reference-[a-z]*/blob/v0.2.0/[^)]*)' | wc -l | tr -d ' ')
  [ "$n" -ge 3 ] || fail "layer row '$layer' has $n links to the apps, expected 3"
done
for app in springboot nestjs laravel; do
  grep -Fq "api-reference-$app/blob/v0.2.0/docs/adr/" $c || fail "$c has no ADR link to $app"
done

# relative links resolve
grep -o ']([^)#]*)' $c | sed 's/^](//; s/)$//' | grep -v '^https\?:' | sort -u | while IFS= read -r l; do
  [ -e "docs/$l" ] || { echo "acceptance: broken link in $c: $l" >&2; exit 1; }
done || bad=1

# no winner is declared
if grep -Eiq '\b(fastest|slowest|winner is|the winner|best (choice|framework)|outperform|wins?\b|recommended framework)' $c; then
  fail "$c names a winner or ranks the frameworks"
fi

# the tables are the output of report.sh, byte for byte
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
sh benchmarks/report.sh > $tmp/report.md || fail "report.sh failed"
awk '/^<!-- report:begin -->$/ { on = 1; next } /^<!-- report:end -->$/ { on = 0 } on' $c > $tmp/doc.md
[ -s $tmp/doc.md ] || fail "$c has no report block between the report markers"
cmp -s $tmp/report.md $tmp/doc.md || { fail "tables of $c differ from benchmarks/report.sh"; diff $tmp/report.md $tmp/doc.md >&2 || true; }

# report.sh itself agrees with the result files (independent recomputation of cells)
cat > $tmp/check.py <<'PY'
import glob, json, sys
text = open(sys.argv[1]).read()
bad = []
names = {"springboot": 0, "nestjs": 1, "laravel": 2}
rows = {l.split("|")[1].strip(): [c.strip() for c in l.split("|")[2:-1]] for l in text.splitlines() if l.startswith("| ")}
for app, i in names.items():
    for scenario, label in (("health", "Health"), ("products", "Product list"), ("create", "Product creation"), ("login", "Login")):
        (p,) = glob.glob(f"benchmarks/results/{app}-{scenario}-concurrency-r*.json")
        r = json.load(open(p))
        cell = rows[label][i]
        if r["status"] == "ok":
            if not cell.endswith(f"(CV {r['cv'] * 100:.0f}%)") or abs(float(cell.split()[0]) - r["median"]) > 0.006 * max(r["median"], 1):
                bad.append(f"{app} {scenario} throughput: {cell}")
        elif not cell.startswith("inconclusive"):
            bad.append(f"{app} {scenario} throughput: {cell}")
        (p,) = glob.glob(f"benchmarks/results/{app}-{scenario}-rate-r*.json")
        r = json.load(open(p))
        cell = [v for k, v in rows.items() if k.startswith(label + " (")][0][i]
        if (r["status"] == "ok") == cell.startswith("inconclusive"):
            bad.append(f"{app} {scenario} latency: {cell}")
    x = json.load(open(f"benchmarks/results/{app}-extras.json"))
    if rows["Image size (MB)"][i] != f"{x['image_size_bytes'] / 1e6:.0f}":
        bad.append(f"{app} image size")
    if not rows["Cold start (s)"][i].startswith(f"{x['cold_start_seconds']['median']:.2f}"):
        bad.append(f"{app} cold start")
labels = {"app_lines": "Application lines", "test_lines": "Test lines", "test_count": "Tests",
          "direct_dependencies": "Direct dependencies", "quality_gates": "Quality gates"}
seen = set()
for line in open("benchmarks/results/metrics.txt"):
    if not line.strip():
        continue
    k, v = line.strip().split("=", 1)
    app, name = k.split(".", 1)
    seen.add(k)
    if name not in labels or app not in names:
        bad.append(f"metric {k}: unknown key")
    elif rows.get(labels[name], [None] * 3)[names[app]] != v:
        bad.append(f"metric {k}: expected {v} in row '{labels[name]}', column {app}, got {rows.get(labels[name])}")
missing = [f"{a}.{n}" for a in names for n in labels if f"{a}.{n}" not in seen]
bad += [f"metric {m}: absent from metrics.txt" for m in missing]
print("\n".join(bad))
sys.exit(1 if bad else 0)
PY
python3 -I $tmp/check.py $tmp/report.md || fail "report.sh disagrees with the result files"
# the metric check must reject misassigned values: swap two columns of the first metrics row and expect a failure
awk '/^\| Application lines \|/ { print "| Application lines | " $7 " | " $5 " | " $9 " |"; next } { print }' $tmp/report.md > $tmp/mutated.md
if python3 -I $tmp/check.py $tmp/mutated.md >/dev/null 2>&1; then fail "the metric check accepted swapped columns"; fi
sed '/^| Tests |/d' $tmp/report.md > $tmp/missing.md
if python3 -I $tmp/check.py $tmp/missing.md >/dev/null 2>&1; then fail "the metric check accepted a missing row"; fi
done_checks
