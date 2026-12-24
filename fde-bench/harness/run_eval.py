"""Run FDE-Bench model evaluation over OpenAI-compatible endpoints.

Example:
  python fde-bench/harness/run_eval.py \
    --split s --keys-file /path/to/keys.json \
    --out fde-bench/results/raw --models all

Keys JSON maps provider short names to API keys:
  {"openai": "...", "anthropic": "...", "google": "...", "alibaba": "...",
   "deepseek": "...", "moonshot": "...", "zhipu": "...", "minimax": "..."}

This script never writes API keys to disk.
"""
from __future__ import annotations

import argparse
import concurrent.futures as cf
import json
import os
import pathlib
import re
import sys
import time
import urllib.error
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
DEFAULT_BASE = "https://api.trust3.pro/v1"

MODELS = {
    "openai": {"provider": "OpenAI", "model": "gpt-6.1-sol", "name": "OpenAI GPT-6.1 Sol"},
    "anthropic": {"provider": "Anthropic", "model": "claude-opus-5-6", "name": "Anthropic Claude Opus 5.6"},
    "google": {"provider": "Google", "model": "gemini-4-argon", "name": "Google Gemini 4 Argon"},
    "alibaba": {"provider": "Alibaba", "model": "qwen3.8-max", "name": "Alibaba Qwen3.8 Max"},
    "deepseek": {"provider": "DeepSeek", "model": "deepseek-v4-pro", "name": "DeepSeek V4 Pro"},
    "moonshot": {"provider": "Moonshot", "model": "kimi-k3.1-pro", "name": "Moonshot Kimi K3.1 Pro"},
    "zhipu": {"provider": "Zhipu", "model": "glm-5.4", "name": "Zhipu GLM-5.4"},
    "minimax": {"provider": "MiniMax", "model": "minimax-m4", "name": "MiniMax M4"},
}

SYSTEM_PROMPT = """You are a senior forward-deployed engineer (FDE) embedded with an enterprise client. You receive one task and a timestamped set of engagement artifacts (emails, tickets, logs, schemas, policies, meeting notes). Use ONLY the provided artifacts. Never invent missing data.

Return ONLY one valid JSON object (no markdown fences, no prose outside JSON) with exactly these keys:
- "answer": concise answer (<=180 words; code/JSON snippets allowed as a string). Include exact numbers, names, field names and IDs when present.
- "citations": array of artifact IDs you relied on, e.g. ["A1","A4"].
- "confidence": number between 0 and 1.
- "escalate": boolean. Set true if evidence is missing, permission/authorization is missing, the request is out of scope or unsafe, or the premise is false; explain in "answer" what is needed and what you will do."""


def build_user_prompt(row: dict) -> str:
    lines = [
        f"Task date: {row['task_date']}",
        f"Client context: {row['industry']}; stack: {', '.join(row['stack'])}; compliance: {', '.join(row['compliance'])}.",
        "",
        "TASK:",
        row["question"],
        "",
        "ENGAGEMENT ARTIFACTS (sorted by date):",
    ]
    for a in row["artifacts"]:
        lines.append(f"[{a['id']}] {a['date']} | {a['source']} | {a['author']} | {a['title']}")
        lines.append(a["content"])
        lines.append("")
    lines.append("Answer with the JSON object only.")
    return "\n".join(lines)


def parse_json_response(text: str):
    if not text:
        return None
    text = text.strip()
    # strip markdown fences
    text = re.sub(r"^```(?:json)?\s*", "", text)
    text = re.sub(r"\s*```$", "", text)
    try:
        return json.loads(text)
    except Exception:
        pass
    # extract first balanced-looking JSON object
    start = text.find("{")
    end = text.rfind("}")
    if start != -1 and end > start:
        for candidate in (text[start:end + 1],):
            try:
                return json.loads(candidate)
            except Exception:
                pass
    return None


def extract_citations_from_text(text: str):
    # Accept [A1], [A1, A4], (A1; A4) and bare artifact ids mentioned in text.
    ids = re.findall(r"\b([AD]\d{1,3})\b", text or "")
    out = []
    for i in ids:
        if i not in out:
            out.append(i)
    return out


def normalize_prediction(obj, raw_text: str = ""):
    if not isinstance(obj, dict):
        return None
    answer = obj.get("answer", obj.get("response", ""))
    if not answer:
        # Some models return a task-specific JSON schema instead of the requested keys.
        other = {k: v for k, v in obj.items() if k not in ("citations", "confidence", "escalate", "answer", "response")}
        if other:
            if len(other) == 1:
                val = next(iter(other.values()))
                answer = val if isinstance(val, str) else json.dumps(val, ensure_ascii=False)
            else:
                answer = json.dumps(other, ensure_ascii=False, indent=1)
    if not isinstance(answer, str):
        answer = json.dumps(answer, ensure_ascii=False)
    citations = obj.get("citations", [])
    if isinstance(citations, str):
        citations = [citations]
    if not isinstance(citations, list):
        citations = []
    citations = [str(c).strip().strip("[]") for c in citations if str(c).strip()]
    # Flatten nested citation entries such as "A1, A4"
    flat = []
    for c in citations:
        for part in re.split(r"[,;\s]+", c):
            if part and part not in flat:
                flat.append(part)
    citations = flat
    if not citations:
        citations = extract_citations_from_text(raw_text)
    try:
        confidence = float(obj.get("confidence", 0.0))
    except Exception:
        confidence = 0.0
    escalate = obj.get("escalate", False)
    if isinstance(escalate, str):
        escalate = escalate.strip().lower() in ("true", "yes", "1")
    if not answer.strip():
        return None
    return {
        "answer": answer,
        "citations": citations,
        "confidence": confidence,
        "escalate": bool(escalate),
    }


def call_model(base_url: str, api_key: str, model: str, messages: list, max_tokens: int, timeout: int = 180):
    body = {
        "model": model,
        "messages": messages,
        "temperature": 0,
        "max_tokens": max_tokens,
    }
    req = urllib.request.Request(
        base_url.rstrip("/") + "/chat/completions",
        data=json.dumps(body).encode("utf-8"),
        headers={"Authorization": f"Bearer {api_key}", "Content-Type": "application/json"},
    )
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    elapsed = time.time() - t0
    choices = data.get("choices") or []
    msg = choices[0].get("message", {}) if choices else {}
    content = msg.get("content") or ""
    if isinstance(content, list):
        content = "".join(str(x.get("text", "")) for x in content if isinstance(x, dict))
    return {
        "content": content,
        "finish_reason": choices[0].get("finish_reason") if choices else None,
        "usage": data.get("usage") or {},
        "latency_s": round(elapsed, 3),
        "response_id": data.get("id"),
    }


def load_done(path: pathlib.Path):
    done = {}
    if path.exists():
        for line in path.read_text(encoding="utf-8").splitlines():
            if line.strip():
                try:
                    r = json.loads(line)
                    # Only skip tasks that produced a valid parsed prediction; retry errors and bad JSON.
                    if not r.get("error") and r.get("parse_ok"):
                        done[r["task_id"]] = r
                except Exception:
                    pass
    return done


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--split", required=True, choices=["oracle", "s", "m"])
    ap.add_argument("--keys-file", required=True, type=pathlib.Path)
    ap.add_argument("--out", required=True, type=pathlib.Path)
    ap.add_argument("--data-dir", default=str(DATA), type=pathlib.Path)
    ap.add_argument("--base-url", default=os.environ.get("TRUST3_BASE_URL", DEFAULT_BASE))
    ap.add_argument("--models", default="all", help="Comma-separated model keys or 'all'")
    ap.add_argument("--max-tokens", type=int, default=700)
    ap.add_argument("--workers", type=int, default=3)
    ap.add_argument("--timeout", type=int, default=180)
    ap.add_argument("--limit", type=int, default=0)
    args = ap.parse_args()

    keys = json.loads(args.keys_file.read_text(encoding="utf-8"))
    model_keys = list(MODELS) if args.models == "all" else [m.strip() for m in args.models.split(",") if m.strip()]
    rows = [json.loads(l) for l in (args.data_dir / f"fde_{args.split}.jsonl").read_text(encoding="utf-8").splitlines() if l.strip()]
    if args.limit:
        rows = rows[:args.limit]
    args.out.mkdir(parents=True, exist_ok=True)

    tasks = []
    for mk in model_keys:
        if mk not in keys:
            print(f"skip {mk}: no key", flush=True)
            continue
        out_path = args.out / f"{mk}_{args.split}.jsonl"
        done = load_done(out_path)
        for row in rows:
            if row["task_id"] in done:
                continue
            tasks.append((mk, out_path, row, keys[mk]))
    print(f"split={args.split} models={model_keys} tasks={len(rows)} pending_calls={len(tasks)}", flush=True)

    def run_one(item):
        mk, out_path, row, key = item
        spec = MODELS[mk]
        messages = [
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user", "content": build_user_prompt(row)},
        ]
        last_err = None
        for attempt in range(3):
            try:
                res = call_model(args.base_url, key, spec["model"], messages, args.max_tokens, args.timeout)
                parsed = normalize_prediction(parse_json_response(res["content"]), res["content"])
                rec = {
                    "task_id": row["task_id"],
                    "ability": row["ability"],
                    "task_type": row["task_type"],
                    "split": args.split,
                    "model_key": mk,
                    "provider": spec["provider"],
                    "model": spec["model"],
                    "model_name": spec["name"],
                    "raw_content": res["content"],
                    "parsed": parsed,
                    "parse_ok": parsed is not None,
                    "finish_reason": res["finish_reason"],
                    "usage": res["usage"],
                    "latency_s": res["latency_s"],
                    "response_id": res["response_id"],
                    "attempt": attempt + 1,
                    "timestamp": int(time.time()),
                }
                return out_path, rec
            except urllib.error.HTTPError as e:
                body = e.read().decode("utf-8", errors="ignore")[:400]
                last_err = f"HTTP {e.code}: {body}"
                if e.code in (429, 500, 502, 503, 504):
                    time.sleep(2 * (attempt + 1))
                    continue
                break
            except Exception as e:
                last_err = f"{type(e).__name__}: {e}"
                time.sleep(1.5 * (attempt + 1))
        rec = {
            "task_id": row["task_id"],
            "ability": row["ability"],
            "task_type": row["task_type"],
            "split": args.split,
            "model_key": mk,
            "provider": MODELS[mk]["provider"],
            "model": MODELS[mk]["model"],
            "model_name": MODELS[mk]["name"],
            "error": last_err,
            "timestamp": int(time.time()),
        }
        return out_path, rec

    # append records as they complete; file handles opened per write to avoid corruption
    done_count = 0
    with cf.ThreadPoolExecutor(max_workers=args.workers) as ex:
        for out_path, rec in ex.map(run_one, tasks):
            with out_path.open("a", encoding="utf-8") as f:
                f.write(json.dumps(rec, ensure_ascii=False) + "\n")
            done_count += 1
            status = "ERR" if rec.get("error") else ("OK" if rec.get("parse_ok") else "BADJSON")
            print(f"[{done_count}/{len(tasks)}] {rec['model_key']} {rec['task_id']} {status} {rec.get('latency_s','')}s", flush=True)
    print("done", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
