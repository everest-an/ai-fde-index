"""Compare two LLM judges on the same predictions (binary correct = score >= 0.75).

Usage: python fde-bench/harness/judge_agreement.py \
  --primary claude-opus-5-6 --secondary gemini-4-argon --split oracle
"""
from __future__ import annotations
import argparse, json, pathlib, statistics

ROOT = pathlib.Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--primary", default="claude-opus-5-6")
    ap.add_argument("--secondary", default="gemini-4-argon")
    ap.add_argument("--split", default="oracle")
    args = ap.parse_args()
    pdir, sdir = RESULTS / "scored" / args.primary, RESULTS / "scored" / args.secondary
    out = {"primary": args.primary, "secondary": args.secondary, "split": args.split, "models": {}}
    all_pairs = []
    for sp in sorted(sdir.glob(f"*_{args.split}.jsonl")):
        mk = sp.name.split("_")[0]
        pp = pdir / sp.name
        if not pp.exists():
            continue
        prim = {}
        for l in pp.read_text(encoding="utf-8").splitlines():
            if l.strip():
                r = json.loads(l)
                if r.get("score") is not None:
                    prim[r["task_id"]] = r
        sec = {}
        for l in sp.read_text(encoding="utf-8").splitlines():
            if l.strip():
                r = json.loads(l)
                if r.get("score") is not None:
                    sec[r["task_id"]] = r
        pairs = []
        for tid, r2 in sec.items():
            r1 = prim.get(tid)
            if not r1:
                continue
            c1 = 1 if r1["score"] >= 0.75 else 0
            c2 = 1 if r2["score"] >= 0.75 else 0
            pairs.append((tid, c1, c2, r1["score"], r2["score"]))
        if not pairs:
            continue
        n = len(pairs)
        agree = sum(1 for _, a, b, _, _ in pairs if a == b) / n
        p1 = sum(a for _, a, _, _, _ in pairs) / n
        p2 = sum(b for _, _, b, _, _ in pairs) / n
        pe = p1 * p2 + (1 - p1) * (1 - p2)
        kappa = (agree - pe) / (1 - pe) if pe < 1 else None
        out["models"][mk] = {
            "n": n, "accuracy_primary": p1, "accuracy_secondary": p2,
            "agreement": agree, "cohen_kappa": kappa,
        }
        all_pairs.extend(pairs)
    n = len(all_pairs)
    agree = sum(1 for _, a, b, _, _ in all_pairs if a == b) / n
    p1 = sum(a for _, a, _, _, _ in all_pairs) / n
    p2 = sum(b for _, _, b, _, _ in all_pairs) / n
    pe = p1 * p2 + (1 - p1) * (1 - p2)
    out["overall"] = {
        "n": n, "accuracy_primary": p1, "accuracy_secondary": p2,
        "agreement": agree, "cohen_kappa": (agree - pe) / (1 - pe) if pe < 1 else None,
    }
    (RESULTS / f"judge_agreement_{args.split}.json").write_text(json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(out["overall"], ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
