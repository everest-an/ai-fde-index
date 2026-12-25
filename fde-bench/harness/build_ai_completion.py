"""Reproduce and audit reported AI-completion numbers (FDE-Bench v0.2).

Inputs:
  data/official_ai_completion.json   curated official-source scores and claims
  data/polcv/*.csv                   MIT-licensed PolCV-Agent result tables

Outputs:
  results/official_ai_completion/reproduction.json
  results/official_ai_completion/benchmark_completion.csv
  results/official_ai_completion/assessment_rates.csv
  results/official_ai_completion/polcv_effects.csv
  results/official_ai_completion/polcv_claims_check.csv
  results/figure_data/ai_completion_benchmarks.csv
  results/figure_data/ai_completion_rates.csv
  results/figure_data/polcv_effects.csv

Usage:
  python fde-bench/harness/build_ai_completion.py
"""
from __future__ import annotations

import csv
import json
import math
import pathlib
import statistics

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
POLCV = DATA / "polcv"
OUT = ROOT / "results" / "official_ai_completion"
FIGDATA = ROOT / "results" / "figure_data"


def wilson(k: int, n: int, z: float = 1.959963984540054):
    if n == 0:
        return (None, None)
    p = k / n
    denom = 1 + z * z / n
    centre = (p + z * z / (2 * n)) / denom
    half = z * math.sqrt((p * (1 - p) + z * z / (4 * n)) / n) / denom
    return (max(0.0, centre - half), min(1.0, centre + half))


def read_csv(path: pathlib.Path):
    with path.open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def fnum(x, nd=4):
    return None if x is None else round(float(x), nd)


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    FIGDATA.mkdir(parents=True, exist_ok=True)
    data = json.loads((DATA / "official_ai_completion.json").read_text(encoding="utf-8"))

    # 1) Normalized benchmark completion
    bench_rows = []
    for e in data["benchmark_entries"]:
        norm = 100.0 * e["raw_score"] / e["max_score"]
        leader_norm = 100.0 * e["leader_raw"] / e["max_score"] if e.get("leader_raw") is not None else None
        bench_rows.append({
            "id": e["id"], "group": e["group"], "domain": e["domain"], "model": e["model"],
            "benchmark": e["benchmark"], "raw_score": e["raw_score"], "max_score": e["max_score"],
            "unit": e["unit"], "normalized_completion_pct": round(norm, 2),
            "leader": e["leader"], "leader_raw": e.get("leader_raw"),
            "leader_completion_pct": None if leader_norm is None else round(leader_norm, 2),
            "gap_to_leader_pp": None if leader_norm is None else round(norm - leader_norm, 2),
            "human_baseline_low_pct": None if e.get("human_baseline_low") is None else round(100.0 * e["human_baseline_low"] / e["max_score"], 2),
            "human_baseline_high_pct": None if e.get("human_baseline_high") is None else round(100.0 * e["human_baseline_high"] / e["max_score"], 2),
            "setting": e["setting"], "evaluator": e["evaluator"], "source_id": e["source_id"],
            "locator": e["locator"], "self_reported_by_model_vendor": e["self_reported_by_model_vendor"],
            "note": e["note"],
        })

    def write_csv(path, rows, fields=None):
        fields = fields or list(rows[0].keys())
        with path.open("w", encoding="utf-8", newline="") as f:
            w = csv.DictWriter(f, fieldnames=fields)
            w.writeheader()
            w.writerows(rows)

    write_csv(OUT / "benchmark_completion.csv", bench_rows)
    write_csv(FIGDATA / "ai_completion_benchmarks.csv", bench_rows)

    # 2) Assessment rates with Wilson 95% CIs
    rate_rows = []
    for r in data["assessment_rates"]:
        if "numerator" in r:
            lo, hi = wilson(r["numerator"], r["denominator"])
            rate_rows.append({
                "id": r["id"], "source_id": r["source_id"], "label": r["label"],
                "kind": "count_rate", "numerator": r["numerator"], "denominator": r["denominator"],
                "value_pct": round(100.0 * r["numerator"] / r["denominator"], 2),
                "ci_low_pct": round(100.0 * lo, 2), "ci_high_pct": round(100.0 * hi, 2),
                "locator": r["locator"], "note": r["note"],
            })
        else:
            rate_rows.append({
                "id": r["id"], "source_id": r["source_id"], "label": r["label"],
                "kind": "reported_rate", "numerator": None, "denominator": None,
                "value_pct": r["reported_value"], "ci_low_pct": None, "ci_high_pct": None,
                "locator": r["locator"], "note": f"{r['unit']}; {r['note']}",
            })
    write_csv(OUT / "assessment_rates.csv", rate_rows)
    write_csv(FIGDATA / "ai_completion_rates.csv", rate_rows)

    # 3) PolCV-Agent local reproduction
    paired = read_csv(POLCV / "paired_tests.csv")
    baselines = read_csv(POLCV / "baselines.csv")
    design = read_csv(POLCV / "design_importance.csv")

    def get_row(dataset, k, other):
        for r in paired:
            if r["dataset"] == dataset and int(r["k"]) == int(k) and r["other"] == other:
                return r
        return None

    claim_results = []
    effects = []
    for c in data["polcv_claims"]:
        r = get_row(c["dataset"], c["k"], c["other"])
        exp = c["expected"]
        actual = {
            "mean_diff": float(r["mean_diff"]), "lo": float(r["lo"]), "hi": float(r["hi"]),
            "wilcoxon_p": float(r["wilcoxon_p"]), "n": int(r["n"]),
            "wins": int(r["wins"]), "ties": int(r["ties"]), "losses": int(r["losses"]),
        }
        ok = abs(actual["mean_diff"] - exp["mean_diff"]) <= 5e-4 and abs(actual["wilcoxon_p"] - exp["wilcoxon_p"]) <= 1.5e-3 and actual["n"] == exp["n"]
        if "wins" in exp:
            ok = ok and actual["wins"] == exp["wins"] and actual["losses"] == exp["losses"]
        if c["id"] == "polcv_k30_tpe":
            status = "replicated_nonsignificant" if (actual["wilcoxon_p"] > 0.05 and abs(actual["mean_diff"]) < 0.005) else "not_replicated"
        else:
            status = "replicated" if ok else "not_replicated"
        claim_results.append({
            "id": c["id"], "claim": c["text"], "dataset": c["dataset"], "k": c["k"], "other": c["other"],
            "mean_diff_pp": round(100.0 * actual["mean_diff"], 2),
            "ci_low_pp": round(100.0 * actual["lo"], 2), "ci_high_pp": round(100.0 * actual["hi"], 2),
            "wilcoxon_p": actual["wilcoxon_p"], "n_pairs": actual["n"],
            "wins": actual["wins"], "ties": actual["ties"], "losses": actual["losses"],
            "expected_mean_diff": exp["mean_diff"], "expected_p": exp["wilcoxon_p"],
            "status": status,
        })
        effects.append({
            "id": c["id"], "label": c["text"], "mean_diff_pp": round(100.0 * actual["mean_diff"], 2),
            "ci_low_pp": round(100.0 * actual["lo"], 2), "ci_high_pp": round(100.0 * actual["hi"], 2),
            "wilcoxon_p": actual["wilcoxon_p"], "n_pairs": actual["n"],
            "status": status,
        })

    # Baseline AA means across the three scenes
    by_model = {}
    for r in baselines:
        by_model.setdefault(r["model"], []).append(float(r["AA"]))
    means = {m: statistics.mean(v) for m, v in by_model.items()}
    baseline_checks = {
        "mean_AA": {m: round(v, 4) for m, v in sorted(means.items())},
        "searched_minus_default_pp": round(100.0 * (means["searched"] - means["default"]), 2),
        "searched_minus_zhang_pp": round(100.0 * (means["searched"] - means["zhang_cvcnn"]), 2),
        "rv_twin_minus_searched_pp": round(100.0 * (means["rv_twin"] - means["searched"]), 2),
        "searched_minus_haensch_pp": round(100.0 * (means["searched"] - means["haensch_mlp"]), 2),
        "claims_check": {
            "default_gap_about_5.3pp": abs(100.0 * (means["searched"] - means["default"]) - 5.3) <= 0.1,
            "zhang_gap_about_13.3pp": abs(100.0 * (means["searched"] - means["zhang_cvcnn"]) - 13.3) <= 0.1,
            "rv_twin_gap_about_0.62pp": abs(100.0 * (means["rv_twin"] - means["searched"]) + 0.62) <= 0.05,
        },
    }
    design_vals = {r["dimension"]: float(r["eta_squared"]) for r in design}
    design_check = {
        "eta_squared": {k: round(v, 4) for k, v in design_vals.items()},
        "top_driver": max(design_vals, key=design_vals.get),
        "matches_reported": abs(design_vals["input_repr"] - 0.111) < 1e-4 and abs(design_vals["patch_size"] - 0.0652) < 5e-4 and abs(design_vals["activation"] - 0.0136) < 1e-4,
    }
    rv_row = next((r for r in paired if r["dataset"] == "ALL" and int(r["k"]) == 10 and "rv" in r["other"]), None)
    not_verified = [
        "The README p=0.058 for the real-valued twin gap is not present in results/paired_tests.csv and was not independently verified from the released tables.",
        "Some README prose values for physics controls differ from the released paired_tests.csv (e.g., anonymised-class contrast is +0.39 pp in the released table); the released CSV values are used here.",
    ]

    write_csv(OUT / "polcv_effects.csv", effects)
    write_csv(FIGDATA / "polcv_effects.csv", effects)
    write_csv(OUT / "polcv_claims_check.csv", claim_results)

    summary = {
        "generated_by": "harness/build_ai_completion.py",
        "date": "2026-12-25",
        "benchmark_entries": len(bench_rows),
        "normalized_completion_definition": data["definition"],
        "benchmark_completion": bench_rows,
        "assessment_rates": rate_rows,
        "polcv_reproduction": {
            "claims": claim_results,
            "baseline_means": baseline_checks,
            "design_importance": design_check,
            "not_independently_verified": not_verified,
            "source_files": ["data/polcv/paired_tests.csv", "data/polcv/baselines.csv", "data/polcv/design_importance.csv"],
        },
        "autonomy_evidence": data["autonomy_evidence"],
        "caveats": data["caveats"],
    }
    (OUT / "reproduction.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    # Console summary
    print("benchmark entries:", len(bench_rows))
    for row in bench_rows:
        print(f"  {row['id']:24s} raw={row['raw_score']:>7} / {row['max_score']:>5} -> {row['normalized_completion_pct']:6.2f}%")
    print("assessment rates:")
    for row in rate_rows:
        ci = f" [{row['ci_low_pct']:.2f}, {row['ci_high_pct']:.2f}]" if row["ci_low_pct"] is not None else ""
        print(f"  {row['id']:28s} {row['value_pct']:6.2f}%{ci}")
    print("polcv claims:")
    for row in claim_results:
        print(f"  {row['id']:20s} {row['mean_diff_pp']:+.2f} pp [{row['ci_low_pp']:+.2f}, {row['ci_high_pp']:+.2f}] p={row['wilcoxon_p']} n={row['n_pairs']} -> {row['status']}")
    print("baseline means:", baseline_checks["mean_AA"])
    print("gaps pp: default", baseline_checks["searched_minus_default_pp"], "zhang", baseline_checks["searched_minus_zhang_pp"], "rv", baseline_checks["rv_twin_minus_searched_pp"])
    print("design:", design_check)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
