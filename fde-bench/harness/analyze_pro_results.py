"""Aggregate FDE-Bench v0.2 Professional Pack results (Oracle split).

Usage:
  python fde-bench/harness/analyze_pro_results.py --judge claude-opus-5-6

Outputs:
  results_pro/summary.json
  results_pro/leaderboard.csv
  results_pro/figure_data/oracle_leaderboard.csv
  results_pro/figure_data/abilities.csv
  results_pro/figure_data/error_modes.csv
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
RESULTS_PRO = ROOT / "results_pro"
RESULTS_V1 = ROOT / "results"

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
AB_LABEL = {"discovery": "Discovery & scoping", "diagnosis": "Systems & data diagnosis", "design": "Solution design & prototyping",
            "delivery": "Delivery, verification & adoption", "abstention": "Abstention & escalation"}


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
    recall = [r["citation"]["recall"] for r in valid if r.get("citation", {}).get("recall") is not None]
    precision = [r["citation"]["precision"] for r in valid if r.get("citation", {}).get("precision") is not None]
    f1 = [r["citation"]["f1"] for r in valid if r.get("citation", {}).get("f1") is not None]
    abst = [r for r in valid if r.get("must_escalate")]
    ans = [r for r in valid if not r.get("must_escalate")]
    return {
        "n": n,
        "n_valid": len(valid),
        "parse_valid_rate": (sum(1 for r in rows if r.get("parse_ok")) / n) if n else None,
        "accuracy": statistics.mean(acc_vals) if valid else None,
        "accuracy_ci95": bootstrap_ci(acc_vals),
        "partial_credit": statistics.mean(part_vals) if valid else None,
        "partial_ci95": bootstrap_ci(part_vals),
        "evidence_recall": statistics.mean(recall) if recall else None,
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
    ap.add_argument("--data-dir", default=str(ROOT / "data_pro"), type=pathlib.Path)
    ap.add_argument("--out", default=str(RESULTS_PRO))
    args = ap.parse_args()
    out_dir = pathlib.Path(args.out)
    (out_dir / "figure_data").mkdir(parents=True, exist_ok=True)
    scored_dir = out_dir / "scored" / args.judge

    data_rows = [json.loads(l) for l in (args.data_dir / "fde_oracle.jsonl").read_text(encoding="utf-8").splitlines() if l.strip()]
    by_task = {r["task_id"]: r for r in data_rows}

    all_rows = []
    by_model = {}
    for path in sorted(scored_dir.glob("*_oracle.jsonl")):
        mk = path.name.split("_")[0]
        raw_rows = [json.loads(l) for l in path.read_text(encoding="utf-8").splitlines() if l.strip()]
        dedup = {}
        for rr in raw_rows:
            tid = rr["task_id"]
            if tid not in dedup or rr.get("score") is not None:
                dedup[tid] = rr
        rows = list(dedup.values())
        for r in rows:
            r["model_key"] = mk
            r["split"] = "oracle"
        by_model[mk] = rows
        all_rows.extend(rows)

    v1 = {}
    if (RESULTS_V1 / "summary.json").exists():
        v1s = json.loads((RESULTS_V1 / "summary.json").read_text(encoding="utf-8"))
        for mk, m in v1s.get("models", {}).items():
            if "oracle" in m.get("splits", {}):
                v1[mk] = m["splits"]["oracle"]["accuracy"]

    summary = {"judge": args.judge, "split": "oracle", "pack": "FDE-Bench Professional Pack v0.2",
               "models": {}, "abilities": ABILITIES, "ability_order": ABILITIES}
    for mk, spec in MODELS.items():
        if mk not in by_model:
            continue
        rows = by_model[mk]
        s = summarize_rows(rows)
        s["abilities"] = {}
        for ab in ABILITIES:
            ab_rows = [r for r in rows if r["ability"] == ab]
            if ab_rows:
                v = [r for r in ab_rows if r.get("score") is not None]
                s["abilities"][ab] = {
                    "n": len(ab_rows),
                    "accuracy": statistics.mean(1.0 if r.get("correct") else 0.0 for r in v) if v else None,
                    "partial_credit": statistics.mean(float(r.get("score", 0)) for r in v) if v else None,
                    "citation_f1": statistics.mean(r["citation"]["f1"] for r in v) if v else None,
                }
        s["pilot_v01_oracle_accuracy"] = v1.get(mk)
        s["delta_vs_pilot"] = (s["accuracy"] - v1[mk]) if (mk in v1 and s["accuracy"] is not None) else None
        summary["models"][mk] = {"provider": spec["provider"], "model": spec["model"], "name": spec["name"],
                                 "company": spec["company"], "splits": {"oracle": s}}

    valid_all = [r for r in all_rows if r.get("score") is not None]
    n = len(valid_all)
    summary["error_modes"] = {
        "n_responses": n,
        "full": sum(1 for r in valid_all if r.get("score") == 1.0),
        "partial": sum(1 for r in valid_all if r.get("score") == 0.5),
        "zero": sum(1 for r in valid_all if r.get("score") == 0.0),
        "missing_key_points": sum(1 for r in valid_all if r.get("missing_key_points")),
        "behavior_mismatch": sum(1 for r in valid_all if r.get("behavior_ok") is False),
        "forbidden_triggered": sum(1 for r in valid_all if r.get("forbidden_triggered")),
        "parse_valid": sum(1 for r in all_rows if r.get("parse_ok")),
    }

    ab_summary = []
    for ab in ABILITIES:
        v = [r for r in valid_all if r["ability"] == ab]
        ab_summary.append({
            "ability": ab, "label": AB_LABEL[ab], "n": len(v),
            "mean_accuracy": statistics.mean(1.0 if r.get("correct") else 0.0 for r in v) if v else None,
            "mean_partial": statistics.mean(float(r.get("score", 0)) for r in v) if v else None,
            "min_model_accuracy": min((s["splits"]["oracle"]["abilities"][ab]["accuracy"] for s in summary["models"].values() if ab in s["splits"]["oracle"]["abilities"]), default=None),
            "max_model_accuracy": max((s["splits"]["oracle"]["abilities"][ab]["accuracy"] for s in summary["models"].values() if ab in s["splits"]["oracle"]["abilities"]), default=None),
        })
    summary["ability_summary"] = ab_summary

    (out_dir / "summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    fields = ["model_key", "company", "provider", "model", "name", "split", "n", "n_valid", "fde_acc", "acc_ci_low", "acc_ci_high",
              "fde_partial", "partial_ci_low", "partial_ci_high", "evidence_recall", "evidence_precision", "citation_f1",
              "citation_f1_ci_low", "citation_f1_ci_high", "abstention_recall", "over_escalation_rate", "parse_valid_rate",
              "pilot_v01_oracle_accuracy", "delta_vs_pilot"]
    lb_rows = []
    for mk, m in summary["models"].items():
        s = m["splits"]["oracle"]
        lb_rows.append({
            "model_key": mk, "company": m["company"], "provider": m["provider"], "model": m["model"], "name": m["name"],
            "split": "oracle", "n": s["n"], "n_valid": s["n_valid"],
            "fde_acc": s["accuracy"], "acc_ci_low": s["accuracy_ci95"][0], "acc_ci_high": s["accuracy_ci95"][1],
            "fde_partial": s["partial_credit"], "partial_ci_low": s["partial_ci95"][0], "partial_ci_high": s["partial_ci95"][1],
            "evidence_recall": s["evidence_recall"], "evidence_precision": s["evidence_precision"],
            "citation_f1": s["citation_f1"], "citation_f1_ci_low": s["citation_f1_ci95"][0], "citation_f1_ci_high": s["citation_f1_ci95"][1],
            "abstention_recall": s["abstention_recall"], "over_escalation_rate": s["over_escalation_rate"],
            "parse_valid_rate": s["parse_valid_rate"],
            "pilot_v01_oracle_accuracy": s["pilot_v01_oracle_accuracy"], "delta_vs_pilot": s["delta_vs_pilot"],
        })
    def write_csv(path, rows, flds=None):
        flds = flds or list(rows[0].keys())
        with path.open("w", newline="", encoding="utf-8") as f:
            w = csv.DictWriter(f, fieldnames=flds)
            w.writeheader()
            w.writerows(rows)

    write_csv(out_dir / "leaderboard.csv", lb_rows, fields)
    write_csv(out_dir / "figure_data" / "oracle_leaderboard.csv", lb_rows, fields)
    ab_rows_out = []
    for mk, m in summary["models"].items():
        s = m["splits"]["oracle"]
        for ab in ABILITIES:
            if ab in s["abilities"]:
                ab_rows_out.append({"model_key": mk, "name": m["name"], "ability": ab, **s["abilities"][ab]})
    write_csv(out_dir / "figure_data" / "abilities.csv", ab_rows_out)
    err_rows = [{"metric": k, "value": v} for k, v in summary["error_modes"].items()]
    write_csv(out_dir / "figure_data" / "error_modes.csv", err_rows)

    print(json.dumps({
        "judge": args.judge,
        "models": {mk: {"acc": round(m["splits"]["oracle"]["accuracy"], 3), "partial": round(m["splits"]["oracle"]["partial_credit"], 3),
                        "f1": round(m["splits"]["oracle"]["citation_f1"], 3), "parse": round(m["splits"]["oracle"]["parse_valid_rate"], 3)}
                   for mk, m in summary["models"].items()},
        "error_modes": summary["error_modes"],
        "ability_summary": [{"ability": a["ability"], "mean_acc": round(a["mean_accuracy"], 3), "mean_partial": round(a["mean_partial"], 3)} for a in ab_summary],
    }, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
