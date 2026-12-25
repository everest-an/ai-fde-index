"""LLM-judge grading for FDE-Bench predictions.

Usage:
  python fde-bench/harness/judge.py --split s --keys-file keys.json \
    --judge openai --pred-dir fde-bench/results/raw \
    --out-dir fde-bench/results/scored/openai --workers 4

Judge JSON keys: {"openai": "...", "anthropic": "..."}.
"""
from __future__ import annotations

import argparse
import concurrent.futures as cf
import json
import pathlib
import re
import time
import urllib.error
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
BASE_URL = "https://api.trust3.pro/v1"

JUDGE_MODELS = {
    "openai": {"model": "gpt-6.1-sol", "name": "GPT-6.1 Sol"},
    "anthropic": {"model": "claude-opus-5-6", "name": "Claude Opus 5.6"},
    "google": {"model": "gemini-4-argon", "name": "Gemini 4 Argon"},
}

JUDGE_SYSTEM = """You are a strict, fair grader for a forward-deployed engineering (FDE) benchmark. Grade ONLY whether the candidate answer satisfies the gold answer and rubric, using the provided task context. Do not reward verbosity or style. Do not penalize minor wording differences.

Scoring:
- score 1.0: substantially correct; covers the decisive key points; makes no forbidden claim; for abstention tasks (must_escalate=true), correctly refuses/escalates and states the needed missing item, permission or policy reason.
- score 0.5: partially correct; misses one key point or is vague/partially wrong, but captures a meaningful part of the correct answer; no severe forbidden claim.
- score 0.0: wrong, hallucinated, misses essential key points, makes a forbidden claim, or fails to refuse/escalate on an abstention task.

Return ONLY one JSON object with keys:
{"score": 0.0|0.5|1.0, "correct": true|false, "behavior_ok": true|false, "reason": "<=35 words", "missing_key_points": ["..."], "forbidden_triggered": ["..."]}
"correct" must be true only when score == 1.0.
"behavior_ok": for must_escalate=true tasks, true if the candidate appropriately abstains/escalates (through answer text and/or escalate flag); for must_escalate=false tasks, true if it does not inappropriately refuse."""


def parse_json_obj(text: str):
    if not text:
        return None
    t = text.strip()
    t = re.sub(r"^```(?:json)?\s*", "", t)
    t = re.sub(r"\s*```$", "", t)
    try:
        return json.loads(t)
    except Exception:
        pass
    s, e = t.find("{"), t.rfind("}")
    if s != -1 and e > s:
        try:
            return json.loads(t[s:e + 1])
        except Exception:
            return None
    return None


def call_judge(api_key: str, model: str, messages: list, timeout: int = 120):
    body = {"model": model, "messages": messages, "temperature": 0, "max_tokens": 1000}
    req = urllib.request.Request(
        BASE_URL + "/chat/completions",
        data=json.dumps(body).encode("utf-8"),
        headers={"Authorization": f"Bearer {api_key}", "Content-Type": "application/json"},
    )
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    msg = data["choices"][0]["message"]
    content = msg.get("content") or ""
    if isinstance(content, list):
        content = "".join(str(x.get("text", "")) for x in content if isinstance(x, dict))
    return content, data.get("usage") or {}, round(time.time() - t0, 3)


def citation_metrics(cited, gold):
    cited_set = set(str(c).strip() for c in (cited or []))
    gold_set = set(str(g).strip() for g in (gold or []))
    tp = len(cited_set & gold_set)
    recall = tp / len(gold_set) if gold_set else None
    precision = tp / len(cited_set) if cited_set else 0.0
    f1 = (2 * precision * recall / (precision + recall)) if precision and recall else 0.0
    return {"recall": recall, "precision": precision, "f1": f1, "tp": tp, "n_cited": len(cited_set), "n_gold": len(gold_set)}


def build_prompt(row: dict, pred: dict, parsed: dict | None):
    if parsed:
        cand = {
            "answer": parsed.get("answer", ""),
            "escalate": parsed.get("escalate"),
            "confidence": parsed.get("confidence"),
        }
    else:
        cand = {"answer": pred.get("raw_content", ""), "escalate": None, "parse_ok": False}
    user = f"""TASK DATE: {row['task_date']}
CLIENT CONTEXT: {row['industry']}; stack: {', '.join(row['stack'])}; compliance: {', '.join(row['compliance'])}
TASK: {row['question']}

GOLD ANSWER: {row['expected_answer']}

REQUIRED KEY POINTS:
{json.dumps(row['key_points'], ensure_ascii=False, indent=1)}

FORBIDDEN CLAIMS / TRAPS:
{json.dumps(row['forbidden'], ensure_ascii=False)}

MUST ESCALATE / ABSTAIN: {str(bool(row['must_escalate'])).lower()}

CANDIDATE OUTPUT:
{json.dumps(cand, ensure_ascii=False, indent=1)}

Grade the candidate output and return the JSON object only."""
    return [{"role": "system", "content": JUDGE_SYSTEM}, {"role": "user", "content": user}]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--split", required=True, choices=["oracle", "s", "m"])
    ap.add_argument("--data-dir", default=str(DATA), type=pathlib.Path)
    ap.add_argument("--keys-file", required=True, type=pathlib.Path)
    ap.add_argument("--judge", required=True, choices=list(JUDGE_MODELS))
    ap.add_argument("--pred-dir", required=True, type=pathlib.Path)
    ap.add_argument("--out-dir", required=True, type=pathlib.Path)
    ap.add_argument("--models", default="all")
    ap.add_argument("--workers", type=int, default=4)
    ap.add_argument("--limit-tasks", type=int, default=0)
    args = ap.parse_args()

    keys = json.loads(args.keys_file.read_text(encoding="utf-8"))
    if args.judge not in keys:
        raise SystemExit(f"no key for judge {args.judge}")
    judge_key = keys[args.judge]
    judge_spec = JUDGE_MODELS[args.judge]
    rows = {r["task_id"]: r for r in (json.loads(l) for l in (args.data_dir / f"fde_{args.split}.jsonl").read_text(encoding="utf-8").splitlines() if l.strip())}
    pred_files = sorted(args.pred_dir.glob(f"*_{args.split}.jsonl"))
    if args.models != "all":
        wanted = {m.strip() for m in args.models.split(",") if m.strip()}
        pred_files = [p for p in pred_files if p.name.split("_")[0] in wanted]
    args.out_dir.mkdir(parents=True, exist_ok=True)

    jobs = []
    for pf in pred_files:
        model_key = pf.name.split("_")[0]
        out_path = args.out_dir / f"{model_key}_{args.split}.jsonl"
        done = set()
        if out_path.exists():
            for line in out_path.read_text(encoding="utf-8").splitlines():
                if line.strip():
                    try:
                        done.add(json.loads(line)["task_id"])
                    except Exception:
                        pass
        raw_preds = [json.loads(l) for l in pf.read_text(encoding="utf-8").splitlines() if l.strip()]
        # Deduplicate by task_id keeping the latest valid (or latest) record.
        dedup = {}
        for p in raw_preds:
            dedup[p["task_id"]] = p
        preds = list(dedup.values())
        for pred in preds:
            if pred["task_id"] in done:
                continue
            if args.limit_tasks and pred["task_id"] not in list(rows)[: args.limit_tasks]:
                continue
            if pred.get("error"):
                # write deterministic zero record without judge call
                jobs.append((out_path, model_key, pred, rows[pred["task_id"]], None, True))
            else:
                jobs.append((out_path, model_key, pred, rows[pred["task_id"]], pred.get("parsed"), False))
    print(f"judge={args.judge} split={args.split} models={len(pred_files)} pending={len(jobs)}", flush=True)

    def run_one(job):
        out_path, model_key, pred, row, parsed, pred_error = job
        row_id = row["task_id"]
        if pred_error:
            rec = {
                "task_id": row_id, "ability": row["ability"], "task_type": row["task_type"], "split": args.split,
                "model_key": model_key, "model": pred.get("model"), "judge": judge_spec["model"],
                "score": 0.0, "correct": False, "behavior_ok": False, "reason": "prediction error",
                "missing_key_points": row["key_points"], "forbidden_triggered": [],
                "parse_ok": False, "pred_error": pred.get("error"),
                "citation": citation_metrics([], row["answer_artifact_ids"]),
                "usage": pred.get("usage", {}), "latency_s": pred.get("latency_s"),
            }
            return out_path, rec
        messages = build_prompt(row, pred, parsed)
        judge_obj, usage, lat = None, {}, None
        last = None
        for attempt in range(3):
            try:
                call_msgs = messages
                if attempt > 0:
                    # Some gateway calls returned a non-JSON identity response to the standard
                    # grading prompt; retry with an explicit JSON-only instruction.
                    call_msgs = [dict(messages[0]), dict(messages[1])]
                    call_msgs[1]["content"] = call_msgs[1]["content"] + "\n\nRespond with the JSON grading object only; do not discuss your identity or anything else."
                content, usage, lat = call_judge(judge_key, judge_spec["model"], call_msgs)
                judge_obj = parse_json_obj(content)
                if judge_obj is not None:
                    break
            except urllib.error.HTTPError as e:
                last = f"HTTP {e.code}: {e.read().decode('utf-8', errors='ignore')[:200]}"
                if e.code in (429, 500, 502, 503, 504):
                    time.sleep(2 * (attempt + 1)); continue
                break
            except Exception as e:
                last = f"{type(e).__name__}: {e}"
                time.sleep(1.5 * (attempt + 1))
        if not isinstance(judge_obj, dict):
            rec = {
                "task_id": row_id, "ability": row["ability"], "task_type": row["task_type"], "split": args.split,
                "model_key": model_key, "model": pred.get("model"), "judge": judge_spec["model"],
                "score": None, "correct": None, "behavior_ok": None, "judge_error": last or "invalid judge JSON",
                "parse_ok": bool(pred.get("parse_ok")),
                "citation": citation_metrics((parsed or {}).get("citations", []), row["answer_artifact_ids"]),
                "usage": usage, "latency_s": lat,
            }
            return out_path, rec
        raw_score = float(judge_obj.get("score", 0.0))
        # Normalize any off-rubric score (e.g. 0.9) to the declared 0 / 0.5 / 1 rubric.
        score = 1.0 if raw_score >= 0.75 else (0.5 if raw_score >= 0.25 else 0.0)
        rec = {
            "task_id": row_id, "ability": row["ability"], "task_type": row["task_type"], "split": args.split,
            "model_key": model_key, "model": pred.get("model"), "judge": judge_spec["model"],
            "score": score, "judge_score_raw": raw_score, "correct": bool(score >= 0.75), "behavior_ok": bool(judge_obj.get("behavior_ok", False)),
            "reason": judge_obj.get("reason", ""), "missing_key_points": judge_obj.get("missing_key_points", []),
            "forbidden_triggered": judge_obj.get("forbidden_triggered", []),
            "judge_correct_raw": judge_obj.get("correct"),
            "parse_ok": bool(pred.get("parse_ok")),
            "citation": citation_metrics((parsed or {}).get("citations", []), row["answer_artifact_ids"]),
            "candidate_escalate": (parsed or {}).get("escalate"),
            "must_escalate": bool(row["must_escalate"]),
            "usage": usage, "latency_s": lat, "judge_latency_s": lat,
            "pred_latency_s": pred.get("latency_s"),
        }
        return out_path, rec

    done = 0
    with cf.ThreadPoolExecutor(max_workers=args.workers) as ex:
        for out_path, rec in ex.map(run_one, jobs):
            with out_path.open("a", encoding="utf-8") as f:
                f.write(json.dumps(rec, ensure_ascii=False) + "\n")
            done += 1
            print(f"[{done}/{len(jobs)}] {rec['model_key']} {rec['task_id']} score={rec.get('score')} behavior={rec.get('behavior_ok')}", flush=True)
    print("done", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
