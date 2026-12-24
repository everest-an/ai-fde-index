"""Build the aggregate JevBench Public-231 case study for the AI FDE Index benchmark report.

Input (not redistributed in this repository):
  --summary  official JevBench summary.json from the Sage run
  --results  official JevBench results.jsonl from the Sage run

Usage:
  python benchmark/case-study/build_case_study.py \
      --summary path/to/summary.json --results path/to/results.jsonl \
      --out benchmark/data/jevbench_case_study.json
"""
from __future__ import annotations

import argparse
import json
import math
import pathlib
import statistics


def wilson(k: int, n: int, z: float = 1.959963984540054) -> tuple[float, float]:
    if n == 0:
        return (float("nan"), float("nan"))
    p = k / n
    denom = 1 + z * z / n
    centre = (p + z * z / (2 * n)) / denom
    half = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / denom
    return (max(0.0, centre - half), min(1.0, centre + half))


def build(summary_path: pathlib.Path, results_path: pathlib.Path) -> dict:
    s = json.loads(summary_path.read_text(encoding="utf-8"))
    rows = [json.loads(line) for line in results_path.read_text(encoding="utf-8").splitlines() if line.strip()]

    by_tier: dict[str, dict] = {}
    for tier in ("easy", "original", "hard"):
        subset = [r for r in rows if r["task_id"].split("-")[0] == tier]
        k = sum(1 for r in subset if r.get("correct"))
        n = len(subset)
        lo, hi = wilson(k, n)
        by_tier[tier] = {
            "n": n,
            "correct": k,
            "accuracy": k / n if n else None,
            "ci95_wilson": [lo, hi],
        }

    n = len(rows)
    k = sum(1 for r in rows if r.get("correct"))
    lo, hi = wilson(k, n)

    families = []
    for name, f in s.get("per_family", {}).items():
        families.append(
            {
                "family": name,
                "n": f.get("n_scorable"),
                "accuracy": f.get("accuracy"),
                "brier": f.get("brier_mean"),
            }
        )
    families.sort(key=lambda x: (x["accuracy"] if x["accuracy"] is not None else 1.0, x["family"]))

    latency = sorted(float(r["latency_s"]) for r in rows if r.get("latency_s") is not None)
    def pct(p: float) -> float:
        if not latency:
            return float("nan")
        idx = min(len(latency) - 1, max(0, math.ceil(p * len(latency)) - 1))
        return latency[idx]

    total_cost = sum(float(r.get("cost_usd") or 0.0) for r in rows)
    ece = s.get("ece", {})
    ece_bins = [
        {
            "lo": b["lo"],
            "hi": b["hi"],
            "n": b["n"],
            "mean_confidence": b.get("mean_confidence"),
            "accuracy": b.get("accuracy"),
        }
        for b in ece.get("bins", [])
    ]

    return {
        "benchmark": "JevBench Public 231 (Benchmark Heaven; fstandhartinger/jevbench)",
        "public_subset_note": "Public split only (231 decisions: original 72, easy 48, hard 111). The public split can be trained on; sealed evaluation requires the official process. Not comparable to the official composite leaderboard score.",
        "model": s.get("model_identities", ["levanto-sage-2.1"]),
        "harness_version": s.get("version"),
        "dataset_hash": s.get("dataset_hash"),
        "n": n,
        "correct": k,
        "accuracy": k / n,
        "ci95_wilson": [lo, hi],
        "macro_accuracy": s.get("macro_accuracy"),
        "brier": s.get("brier_mean"),
        "ece": ece.get("ece", ece.get("value", s.get("ece_value"))),
        "ordinal_mae": s.get("ordinal_mae"),
        "schema_validity": s.get("schema_validity"),
        "schema_validity_strict": s.get("schema_validity_strict"),
        "paraphrase_consistency": s.get("paraphrase_consistency"),
        "latency": {
            "p50_s": s.get("latency", {}).get("p50_s"),
            "p95_s": s.get("latency", {}).get("p95_s"),
            "mean_s": statistics.mean(latency) if latency else None,
            "min_s": latency[0] if latency else None,
            "max_s": latency[-1] if latency else None,
        },
        "cost": {
            "total_usd": round(total_cost, 6),
            "per_1000_decisions_usd": round(total_cost / n * 1000, 6) if n else None,
            "summary_price_per_1000_usd": s.get("price_per_1000_decisions_usd"),
        },
        "tiers": by_tier,
        "families": families,
        "calibration_bins": ece_bins,
        "splits_reported_by_harness": s.get("splits"),
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--summary", required=True, type=pathlib.Path)
    ap.add_argument("--results", required=True, type=pathlib.Path)
    ap.add_argument("--out", required=True, type=pathlib.Path)
    args = ap.parse_args()
    out = build(args.summary, args.results)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"wrote {args.out} | n={out['n']} correct={out['correct']} acc={out['accuracy']:.4f} "
          f"CI95=({out['ci95_wilson'][0]:.4f},{out['ci95_wilson'][1]:.4f})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
