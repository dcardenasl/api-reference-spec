#!/usr/bin/env python3
"""Judge the runs of one benchmark call (ADR 0003). Pure Python 3 standard library; needs no Docker.

  judge.py judge METRIC META SUMMARY.json...  -> result JSON on stdout (META is a key=value file, dots nest);
                                                 exit 0 ok/inconclusive, 3 rejected
  judge.py order ROUND                    -> the three apps in the rotated order of that round
  judge.py self-test                      -> checks the rules on built-in data

A run is rejected when it has HTTP errors or no requests. The call is rejected when fewer than MIN_RUNS runs are
accepted. Over the accepted runs it reports the median and the coefficient of variation (sample standard deviation
over the mean); above 15% the result is inconclusive.
"""
import json
import statistics
import sys

MIN_RUNS = 5
MAX_CV = 0.15
APPS = ["springboot", "nestjs", "laravel"]
METRICS = {"p95_ms": "lower is better", "rps": "higher is better"}


def judge(runs, metric):
    """runs: list of summary dicts with requests, errors and the metric. Returns the verdict dict."""
    rows = []
    for i, r in enumerate(runs, 1):
        reason = None
        if not r.get("requests"):
            reason = "no requests"
        elif r.get("errors", 0) > 0:
            reason = f"{r['errors']} unexpected HTTP errors"
        elif metric not in r:
            reason = f"missing {metric}"
        rows.append({"run": i, "accepted": reason is None, "reason": reason, **{k: r.get(k) for k in ("requests", "errors", "rps", "p50_ms", "p95_ms", "p99_ms")}})
    values = [r[metric] for r, row in zip(runs, rows) if row["accepted"]]
    out = {"metric": metric, "runs": rows, "accepted": len(values), "median": None, "cv": None}
    if len(values) < MIN_RUNS:
        out["status"] = "rejected"
        out["reason"] = f"{len(values)} accepted runs, {MIN_RUNS} required"
        return out
    mean = statistics.mean(values)
    cv = statistics.stdev(values) / mean if mean else float("inf")
    out.update(median=statistics.median(values), min=min(values), max=max(values), cv=round(cv, 4))
    out["status"] = "inconclusive" if cv > MAX_CV else "ok"
    if out["status"] == "inconclusive":
        out["reason"] = f"coefficient of variation {cv:.1%} is above {MAX_CV:.0%}"
    return out


def read_meta(path):
    meta = {}
    with open(path) as f:
        for line in f:
            line = line.rstrip("\n")
            if not line or "=" not in line:
                continue
            key, value = line.split("=", 1)
            node = meta
            parts = key.split(".")
            for part in parts[:-1]:
                node = node.setdefault(part, {})
            node[parts[-1]] = int(value) if value.isdigit() else value
    return meta


def order(round_no):
    k = round_no % len(APPS)
    return APPS[k:] + APPS[:k]


def self_test():
    ok = lambda p95: {"requests": 1000, "errors": 0, "p95_ms": p95, "rps": 100.0}
    v = judge([ok(10), ok(10.5), ok(9.8), ok(10.2), ok(10.1)], "p95_ms")
    assert v["status"] == "ok" and v["median"] == 10.1, v
    bad = [ok(10), ok(10), ok(10), ok(10), dict(ok(10), errors=3)]
    v = judge(bad, "p95_ms")
    assert v["status"] == "rejected" and v["runs"][4]["accepted"] is False and v["accepted"] == 4, v
    v = judge([ok(10), ok(20), ok(10), ok(30), ok(10)], "p95_ms")
    assert v["status"] == "inconclusive" and v["cv"] > MAX_CV, v
    assert judge([ok(10), ok(10), ok(10)], "p95_ms")["status"] == "rejected"
    for pos in range(3):
        assert len({order(r)[pos] for r in range(3)}) == 3, "each app must take each position"
    print("judge self-test: ok")


def main(argv):
    if argv[:1] == ["self-test"]:
        self_test()
    elif argv[:1] == ["order"] and len(argv) == 2:
        print(" ".join(order(int(argv[1]))))
    elif argv[:1] == ["judge"] and len(argv) >= 3 and argv[1] in METRICS:
        runs = []
        for path in argv[3:]:
            with open(path) as f:
                runs.append(json.load(f))
        verdict = judge(runs, argv[1])
        print(json.dumps({**read_meta(argv[2]), **verdict}, indent=2))
        return 3 if verdict["status"] == "rejected" else 0
    else:
        print(__doc__, file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
