#!/bin/sh
# Prints the metric and benchmark tables of docs/comparison.md from the result files. Usage: sh benchmarks/report.sh
# Reads benchmarks/results/*.json and benchmarks/results/metrics.txt (the output of benchmarks/metrics.sh run on the three
# published tags). Pure function of those files: no dates, no network. Nothing is copied by hand.
set -eu
cd "$(dirname "$0")/.."
exec python3 -I - <<'PY'
import glob, json

APPS = (("springboot", "Spring Boot"), ("nestjs", "NestJS"), ("laravel", "Laravel"))
R = "benchmarks/results/"


def row(label, cells):
    return "| " + " | ".join([label] + cells) + " |"


def table(head, rows):
    out = [row(head[0], head[1:]), "|" + "---|" * len(head)]
    out += [row(r[0], r[1:]) for r in rows]
    return out


def num(x):
    if x >= 100:
        return f"{x:.0f}"
    if x >= 10:
        return f"{x:.1f}"
    return f"{x:.2f}"


def cell(r, unit=""):
    cv = f"{r['cv'] * 100:.0f}%"
    if r["status"] != "ok":
        return f"inconclusive (CV {cv})"
    return f"{num(r['median'])}{unit} (CV {cv})"


def result(app, scenario, mode):
    (path,) = glob.glob(f"{R}{app}-{scenario}-{mode}-r*.json")
    return json.load(open(path))


extras = {a: json.load(open(f"{R}{a}-extras.json")) for a, _ in APPS}
metrics = {}
for line in open(R + "metrics.txt"):
    line = line.strip()
    if line:
        key, value = line.split("=", 1)
        app, name = key.split(".", 1)
        metrics.setdefault(app, {})[name] = value
names = [n for _, n in APPS]
out = []

out.append("#### What was measured")
out.append("")
rows = []
for a, n in APPS:
    r = result(a, "health", "rate")
    rows.append([n, f"`{r['image'].split(':')[1]}`", f"`{r['sha']}`"])
out += table(["App", "Tag", "Commit"], rows)
r = result("springboot", "health", "rate")
h, l, v = r["hardware"], r["limits"], r["versions"]
out += [
    "",
    f"Machine: {h['cpu']}, {h['os']}, Docker {v['docker']} with {h['docker_cpus']} CPUs and "
    f"{h['docker_memory_bytes'] / 2**30:.1f} GiB. {v['k6']}, {v['postgres_image']}. "
    f"Limits per run: API {l['api_cpus']} CPUs and {l['api_memory'].upper()}, database {l['db_cpus']} CPU and "
    f"{l['db_memory'].upper()}, load generator {l['k6_cpus']} CPU, pool size {l['db_pool_size']} "
    "(not applicable to Laravel). "
    f"Each scenario: {r['load']['runs']} runs, {r['load']['warmup_seconds']} s warm-up and "
    f"{r['load']['duration_seconds']} s measured, {r['load']['virtual_users']} virtual users.",
    "",
]

out.append("#### Static metrics")
out.append("")
labels = (("app_lines", "Application lines"), ("test_lines", "Test lines"), ("test_count", "Tests"),
          ("direct_dependencies", "Direct dependencies"), ("quality_gates", "Quality gates"))
out += table(["Metric"] + names, [[t] + [metrics[a][k] for a, _ in APPS] for k, t in labels])
out.append("")

out.append("#### Throughput at fixed concurrency (requests per second, median)")
out.append("")
scenarios = (("health", "Health"), ("products", "Product list"), ("create", "Product creation"), ("login", "Login"))
out += table(["Scenario"] + names, [[t] + [cell(result(a, s, "concurrency")) for a, _ in APPS] for s, t in scenarios])
out.append("")

out.append("#### Latency at fixed rate (p95 in ms, median)")
out.append("")
rows = []
for s, t in scenarios:
    rate = result("springboot", s, "rate")["load"]["rate_per_second"]
    rows.append([f"{t} ({rate} requests/s)"] + [cell(result(a, s, "rate")) for a, _ in APPS])
out += table(["Scenario"] + names, rows)
out.append("")


def spread(series, digits):
    f = f"{{:.{digits}f}}"
    return f"{f.format(series['median'])} ({f.format(series['min'])} to {f.format(series['max'])})"


out.append("#### Other figures (median, with minimum and maximum)")
out.append("")
rows = [
    ["Image size (MB)"] + [f"{extras[a]['image_size_bytes'] / 1e6:.0f}" for a, _ in APPS],
    ["Cold start (s)"] + [spread(extras[a]["cold_start_seconds"], 2) for a, _ in APPS],
    ["Memory at rest (MiB)"] + [spread(extras[a]["memory_mib"]["idle"], 0) for a, _ in APPS],
    ["Memory under load (MiB)"] + [spread(extras[a]["memory_mib"]["under_load"], 0) for a, _ in APPS],
    ["Export of 1000 products (s)"] + [spread(extras[a]["export"]["seconds"], 2) for a, _ in APPS],
]
out += table(["Figure"] + names, rows)
print("\n".join(out))
PY
