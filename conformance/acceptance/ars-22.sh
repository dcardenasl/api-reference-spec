#!/bin/sh
# Acceptance checks for ARS-22: the recorded measurements of the three references and their conformance output.
. "$(dirname "$0")/lib.sh"
for f in benchmarks/extras.sh benchmarks/image-conformance.sh; do need_file $f; done
python3 -I - <<'PY' || fail "results are incomplete"
import json, sys
tags = {"springboot": "33c994bc2ed7ec1b2006965e6f81995b7663880b",
        "nestjs": "8ecb8afbb7b1523866a0f535035fdc5f548c23ec",
        "laravel": "16071bada4ff71a061c9c16ceaf0fcafea1df526"}
bad = []
for app, sha in tags.items():
    for scenario in ("health", "products", "create", "login"):
        for mode in ("rate", "concurrency"):
            name = f"benchmarks/results/{app}-{scenario}-{mode}"
            try:
                import glob
                (path,) = glob.glob(name + "-r*.json")
                r = json.load(open(path))
                assert r["sha"] == sha, "sha"
                assert r["image"] == f"ars/{app}:v0.2.0", "published tag"
                assert r["accepted"] == 5 and r["status"] in ("ok", "inconclusive"), "five accepted runs"
                assert r["cv"] is not None and r["min"] <= r["median"] <= r["max"], "spread"
                assert r["versions"]["docker"] and r["hardware"]["cpu"], "versions and hardware"
            except Exception as e:
                bad.append(f"{name}: {type(e).__name__} {e}")
    try:
        x = json.load(open(f"benchmarks/results/{app}-extras.json"))
        assert x["sha"] == sha and x["image_size_bytes"] > 0, "sha and size"
        assert x["image"] == f"ars/{app}:v0.2.0", "published tag"
        assert x["versions"]["docker"] and x["versions"]["postgres_image"] and x["versions"]["k6"], "versions"
        assert x["hardware"]["os"] and x["hardware"]["cpu"], "hardware"
        memory = x["memory_mib"]
        assert memory["load_requests_per_second"] > 0, "memory load"
        for label, series, least in (("cold start", x["cold_start_seconds"], 5), ("export", x["export"]["seconds"], 5),
                                     ("memory at rest", memory["idle"], 5), ("memory under load", memory["under_load"], 5)):
            assert len(series["samples"]) >= least, f"{label} samples"
            assert 0 < series["min"] <= series["median"] <= series["max"], f"{label} spread"
        out = open(f"docs/verification/v0.2/conformance-image-{app}.txt").read()
        assert f"sha={sha}" in out and out.rstrip().endswith("exit_code=0"), "conformance"
    except Exception as e:
        bad.append(f"{app}: {type(e).__name__} {e}")
print("\n".join(bad))
sys.exit(1 if bad else 0)
PY
done_checks
