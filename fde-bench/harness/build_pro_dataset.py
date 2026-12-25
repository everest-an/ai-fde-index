"""Build the FDE-Bench v0.2 Professional Pack splits and merge its distractor pool.

Usage:
  python fde-bench/harness/build_pro_dataset.py

Inputs:
  data_pro/tasks_source.json     10 official-material tasks (2 per ability)
  data/fde_tasks_source.json     shared 50-artifact distractor pool from v0.1

Outputs:
  data_pro/tasks_source.json     updated with the shared distractor pool
  data_pro/fde_oracle.jsonl      evidence artifacts only
  data_pro/fde_s.jsonl           evidence + 8 shared distractors
  data_pro/fde_m.jsonl           evidence + all 50 shared distractors
  data_pro/dataset_stats.json
"""
from __future__ import annotations

import json
import pathlib
import statistics
from collections import Counter

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA_PRO = ROOT / "data_pro"
DATA_V1 = ROOT / "data"


def build_splits() -> None:
    src = json.loads((DATA_PRO / "tasks_source.json").read_text(encoding="utf-8"))
    v1 = json.loads((DATA_V1 / "fde_tasks_source.json").read_text(encoding="utf-8"))
    distractor_pool = [dict(a, has_answer=False) for a in v1["distractors"]]
    tasks = src["tasks"]
    src["distractors"] = distractor_pool
    (DATA_PRO / "tasks_source.json").write_text(json.dumps(src, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    split_defs = {"oracle": 0, "s": 8, "m": 50}
    stats = {}
    for split, n_distractors in split_defs.items():
        rows = []
        for t in tasks:
            ev = [dict(a, has_answer=True) for a in t["artifacts"] if a["id"] in t["evidence_ids"]]
            dist = [dict(a) for a in distractor_pool[:n_distractors]]
            arts = sorted(ev + dist, key=lambda x: (x["date"], x["id"]))
            row = {
                "task_id": t["task_id"],
                "ability": t["ability"],
                "task_type": t["task_type"],
                "industry": t["industry"],
                "stack": t["stack"],
                "compliance": t["compliance"],
                "split": split,
                "task_date": t["task_date"],
                "question": t["question"],
                "expected_answer": t["expected_answer"],
                "key_points": t["key_points"],
                "forbidden": t["forbidden"],
                "must_escalate": t["must_escalate"],
                "artifact_ids": [a["id"] for a in arts],
                "artifact_dates": [a["date"] for a in arts],
                "artifacts": arts,
                "answer_artifact_ids": list(t["evidence_ids"]),
                "n_artifacts": len(arts),
                "approx_context_tokens": round(sum(len(a["title"]) + len(a["content"]) + len(a["source"]) + len(a["author"]) + 20 for a in arts) / 4),
            }
            rows.append(row)
        out = DATA_PRO / f"fde_{split}.jsonl"
        out.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf-8")
        toks = [r["approx_context_tokens"] for r in rows]
        stats[split] = {
            "n_tasks": len(rows),
            "artifacts_per_task_mean": round(statistics.mean(r["n_artifacts"] for r in rows), 1),
            "artifacts_per_task_min": min(r["n_artifacts"] for r in rows),
            "artifacts_per_task_max": max(r["n_artifacts"] for r in rows),
            "approx_context_tokens_median": int(statistics.median(toks)),
            "approx_context_tokens_min": min(toks),
            "approx_context_tokens_max": max(toks),
        }

    by_ability = Counter(t["ability"] for t in tasks)
    by_type = Counter(t["task_type"] for t in tasks)
    stats["overview"] = {
        "pack": src["benchmark"],
        "n_tasks": len(tasks),
        "n_distractors": len(distractor_pool),
        "abilities": dict(by_ability),
        "task_types": dict(by_type),
        "abstention_tasks": sum(1 for t in tasks if t["must_escalate"]),
        "n_evidence_artifacts": sum(len(t["evidence_ids"]) for t in tasks),
        "n_sources": len(src.get("sources", [])),
    }
    (DATA_PRO / "dataset_stats.json").write_text(json.dumps(stats, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(stats, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    build_splits()
