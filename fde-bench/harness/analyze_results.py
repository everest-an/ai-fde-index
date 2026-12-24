"""Aggregate scored FDE-Bench results into leaderboard CSV and summary JSON.

Usage:
  python fde-bench/harness/analyze_results.py --judge claude-opus-5-6
"""
from __future__ import annotations

import argparse
import csv
import json
import pathlib
import random
import statistics
from collections import defaultdict

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
RESULTS = ROOT / "results"

MODELS = {
    "openai": {"provider": "OpenAI", "model": "gpt-6.1-sol", "name": "OpenAI GPT-6.1 Sol", "company": "OpenAI"},
    "anthropic": {"provider": "Anthropic", "model": "claude-opus-5-6", "name": "Anthropic Claude Opus 5.6", "company": "Anthropic"},
    "google": {"provider": "Google", "model": "gemini-4-argon", "name": "Google Gemini 4 Argon", "company": "Google"},
    "alibaba": {"provider": "Alibaba", "model": "qwen3.8-max", "name": "Alibaba Qwen3.8 Max", "company": "Alibaba"},
    "deepseek": {"provider": "DeepSeek", "model": "deepseek-v4-pro", "name": "DeepSeek V4 Pro", "company": "DeepSeek"},
    "moonshot": {"provider": "Moonshot", "model": "kimi-k3.1-pro", "name": "Moonshot Kimi K3.1 Pro", "company": "Moonshot"},
    "zhipu": {"provider": "Zhipu", "model": "glm-5.4", "name": "Zhipu GLM-5.4", "company": "Zhipu"},
    "minimax": {"provider": "MiniMax", "model": "minimax-m4", "name": "MiniMax M4", "company": "MiniMax"},
}
ABILITIES = ["discovery", "diagnosis", "design", "delivery", "abstention"]


def bootstrap_ci(values, seed=42, reps=10000):
    vals = [v for v in values if v is not None]
    if not vals:
        return [None, None]
    rng = random.Random(seed)
    n = len(vals)
    means = []
    for _ in range(reps):
        means.append(sum(vals[rng.randrange(n)] for _ in range(n)) / n)
    means.sort()
    return [means[int(0.025 * reps)], means[int(0.975 * reps) - 1]]


def summarize_rows(rows):
    valid = [r for r in rows if r.get("score") is not None]
    n = len(rows)
    acc_vals = [1.0 if r.get("correct") else 0.0 for r in valid]
    part_vals = [float(r.get("score", 0.0)) for r in valid]
    recall = [r["citation"]["recall"] for r in valid if r["citation"].get("recall") is not None]
    precision = [r["citation"]["precision"] for r in valid if r["citation"].get("precision") is not None]
    f1 = [r["citation"]["f1"] for r in valid if r["citation"].get("f1") is not None]
    abst = [r for r in valid if r.get("must_escalate")]
    ans = [r for r in valid if not r.get("must_escalate")]
    return {
        "n": n,
        "n_valid": len(valid),
        "parse_valid_rate": (sum(1 for r in rows if r.get("parse_ok")) / n) if n else None,
        "accuracy": (statistics.mean(acc_vals)) if valid else None,
        "accuracy_ci95": bootstrap_ci(acc_vals),
        "partial_credit": (statistics.mean(part_vals)) if valid else None,
        "partial_ci95": bootstrap_ci(part_vals),
        "evidence_recall": statistics.mean(recall) if recall else None,
        "evidence_recall_ci95": bootstrap_ci(recall),
        "evidence_precision": statistics.mean(precision) if precision else None,
        "citation_f1": statistics.mean(f1) if f1 else None,
        "citation_f1_ci95": bootstrap_ci(f1),
        "abstention_n": len(abst),
        "abstention_recall": (statistics.mean(1.0 if r.get("behavior_ok") else 0.0 for r in abst)) if abst else None,
        "over_escalation_rate": (statistics.mean(0.0 if r.get("behavior_ok") else 1.0 for r in ans)) if ans else None,
        "candidate_escalate_rate_answerable": (statistics.mean(1.0 if r.get("candidate_escalate") else 0.0 for r in ans)) if ans else None,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--judge", default="claude-opus-5-6")
    ap.add_argument("--out", default=str(RESULTS))
    args = ap.parse_args()
    scored_dir = RESULTS / "scored" / args.judge
    out_dir = pathlib.Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)

    all_rows = []
    by_model_sm = defaultdict(list)
    for path in sorted(scored_dir.glob("*.jsonl")):
        model_key, split = path.stem.rsplit("_", 1)
        raw_rows = [json.loads(l) for l in path.read_text(encoding="utf-8").splitlines() if l.strip()]
        # Deduplicate by task_id keeping the latest scored record (prefer non-null score).
        dedup = {}
        for rr in raw_rows:
            tid = rr["task_id"]
            if tid not in dedup or rr.get("score") is not None:
                dedup[tid] = rr
        rows = list(dedup.values())
        for r in rows:
            r["model_key"] = model_key
            r["split"] = split
        all_rows.extend(rows)
        by_model_sm[(model_key, split)] = rows

    summary = {"judge": args.judge, "models": {}, "splits": {}, "abilities": ABILITIES}
    # Master split: prefer S if present, else oracle.
    splits = sorted({s for _, s in by_model_sm})
    master_split = "s" if "s" in splits else ("oracle" if "oracle" in splits else splits[0])
    summary["master_split"] = master_split

    for mk, spec in MODELS.items():
        if not any(k[0] == mk for k in by_model_sm):
            continue
        model_entry = {"provider": spec["provider"], "model": spec["model"], "name": spec["name"], "company": spec["company"], "splits": {}}
        for split in ("oracle", "s", "m"):
            rows = by_model_sm.get((mk, split))
            if not rows:
                continue
            s = summarize_rows(rows)
            s["abilities"] = {}
            for ab in ABILITIES:
                ab_rows = [r for r in rows if r["ability"] == ab]
                if ab_rows:
                    v = [r for r in ab_rows if r.get("score") is not None]
                    s["abilities"][ab] = {
                        "n": len(ab_rows),
                        "accuracy": (statistics.mean(1.0 if r.get("correct") else 0.0 for r in v)) if v else None,
                        "partial_credit": (statistics.mean(float(r.get("score", 0)) for r in v)) if v else None,
                        "citation_f1": (statistics.mean(r["citation"]["f1"] for r in v)) if v else None,
                    }
            model_entry["splits"][split] = s
        summary["models"][mk] = model_entry

    # Combined (all models) split stats
    for split in ("oracle", "s", "m"):
        rows = [r for r in all_rows if r["split"] == split and r.get("score") is not None]
        if rows:
            summary["splits"][split] = summarize_rows(rows)

    (out_dir / "summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    # leaderboard CSV: one row per model x split
    fields = ["model_key", "company", "provider", "model", "name", "split", "n", "n_valid", "fde_acc", "acc_ci_low", "acc_ci_high",
              "fde_partial", "partial_ci_low", "partial_ci_high", "evidence_recall", "evidence_precision", "citation_f1",
              "citation_f1_ci_low", "citation_f1_ci_high", "abstention_recall", "over_escalation_rate", "parse_valid_rate"]
    with (out_dir / "leaderboard.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        for mk, m in summary["models"].items():
            for split, s in m["splits"].items():
                w.writerow({
                    "model_key": mk, "company": m["company"], "provider": m["provider"], "model": m["model"], "name": m["name"],
                    "split": split, "n": s["n"], "n_valid": s["n_valid"],
                    "fde_acc": s["accuracy"], "acc_ci_low": s["accuracy_ci95"][0], "acc_ci_high": s["accuracy_ci95"][1],
                    "fde_partial": s["partial_credit"], "partial_ci_low": s["partial_ci95"][0], "partial_ci_high": s["partial_ci95"][1],
                    "evidence_recall": s["evidence_recall"], "evidence_precision": s["evidence_precision"],
                    "citation_f1": s["citation_f1"], "citation_f1_ci_low": s["citation_f1_ci95"][0], "citation_f1_ci_high": s["citation_f1_ci95"][1],
                    "abstention_recall": s["abstention_recall"], "over_escalation_rate": s["over_escalation_rate"],
                    "parse_valid_rate": s["parse_valid_rate"],
                })
    print(json.dumps({
        "judge": args.judge, "master_split": master_split, "splits": splits,
        "models": {mk: {sp: {"acc": round(s["accuracy"], 3), "partial": round(s["partial_credit"], 3),
                             "f1": round(s["citation_f1"], 3), "parse": round(s["parse_valid_rate"], 3)}
                        for sp, s in m["splits"].items()} for mk, m in summary["models"].items()}
    }, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
