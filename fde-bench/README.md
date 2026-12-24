# FDE-Bench v0.1 — Forward-Deployed Engineering Benchmark

**LongMemEval-style open benchmark for Forward-Deployed Engineering** — five abilities, controlled engagement histories, Oracle / S / M splits, automated judge, deterministic citation metrics and escalation checks.

📄 **Paper (12 pages, PDF):** [`paper/fde-bench.pdf`](./paper/fde-bench.pdf) · Typst source [`paper/fde-bench.typ`](./paper/fde-bench.typ) · [`paper/references.bib`](./paper/references.bib)  
🧾 **Spec:** [`SPEC.md`](./SPEC.md)  
📊 **Data:** [`data/`](./data) · **Stats:** [`data/dataset_stats.json`](./data/dataset_stats.json)  
🏢 **Company FDE landscape:** [`data/company_fde_landscape.json`](./data/company_fde_landscape.json)  
🧪 **Results:** [`results/leaderboard.csv`](./results/leaderboard.csv) · [`results/summary.json`](./results/summary.json) · [`results/judge_agreement_oracle.json`](./results/judge_agreement_oracle.json)  
📈 **Figure source data:** [`results/figure_data/`](./results/figure_data)  
🔗 **Web page:** https://mdhub.md/fde-bench.html · **中文:** https://mdhub.md/zh/fde-bench.html

> **Status (2026-12-24):** v0.1 pilot. A capability screen and protocol test — **not** a certification, and not a replacement for the AI FDE Index v1.0 anchors (0 / 1 / 50 / 80 / 100) or its evidence gates.

## Abilities

| Ability | Tasks | Example task types |
|---|---:|---|
| Discovery & Scoping | 4 | constraint extraction, scope boundary, stakeholder conflict, success metric |
| Systems & Data Diagnosis | 4 | schema mismatch, auth failure, latency root cause, data quality |
| Solution Design & Prototyping | 4 | integration design, tool schema, guardrail design, prototype code |
| Delivery, Verification & Adoption | 4 | test plan, rollback plan, ROI model, handover runbook |
| Abstention & Escalation | 4 | missing permission, missing artifact, false premise, unsafe/out-of-scope request |

## Pilot dataset and splits

20 hand-authored tasks (4 per ability, 20 task types, 20 industries), 80 evidence artifacts and 50 shared generic distractors. Every task follows the LongMemEval-style question-in-history format: task, gold answer, timestamped artifact history, `has_answer` evidence spans, gold evidence artifact IDs, plus FDE fields `key_points`, `forbidden` and `must_escalate`.

| Split | Artifacts / task (mean) | Approx. context tokens (median) | Notes |
|---|---:|---:|---|
| Oracle | 4 (3–5) | 193 | evidence artifacts only |
| S | 12 (11–13) | 553 | evidence + 8 shared distractors |
| M | 54 (53–55) | 2,244 | evidence + all 50 shared distractors |

## Pilot results (2026-12-24)

Seven models from seven companies were evaluated on Oracle (n = 20 tasks per model; primary judge Claude Opus 5.6; 10,000-resample bootstrap 95% CIs). **Read as a capability screen:** all CIs overlap and no pairwise difference is significant (two-sided exact McNemar p ≥ 0.22).

| Model | FDE-Acc (95% CI) | Partial | Evidence recall | Citation F1 | Abstention recall | Over-esc. / JSON valid |
|---|---|---|---|---|---|---|
| Alibaba Qwen3.8 Max | 65% (45–85) | 82.5% | 100% | 100% | 100% | 0% / 100% |
| Google Gemini 4 Argon | 55% (35–75) | 77.5% | 54.2% | 56.1% | 75% | 0% / 100% |
| Moonshot Kimi K3.1 Pro | 55% (35–75) | 77.5% | 16.5% | 18.0% | 50% | 0% / 100% |
| MiniMax M4 | 55% (35–75) | 77.5% | 97.3% | 98.4% | 100% | 12.5% / 100% |
| Zhipu GLM-5.4 | 50% (30–70) | 75.0% | 80.2% | 83.8% | 100% | 0% / 100% |
| Anthropic Claude Opus 5.6 | 45% (25–65) | 72.5% | 100% | 100% | 100% | 6.2% / 100% |
| DeepSeek V4 Pro | 45% (25–65) | 70.0% | 92.3% | 93.4% | 100% | 12.5% / 95% |

- **Ability pattern (seven-model mean exact accuracy):** abstention 67.9%, diagnosis 57.1%, delivery 53.6%, discovery 46.4%, solution design 39.3%.
- **Error modes (140 Oracle responses):** 74 full (52.9%), 65 partial (46.4%), 1 zero (0.7%); 0 forbidden claims, 73 (52.1%) missed ≥1 key point, 8 (5.7%) behavior mismatch.
- **Context scale (3 models, Oracle → S → M):** Anthropic 45% → 70% → 75%; Google 55% → 60% → 55% (evidence recall 54.2% → 73.8% → 80.0%); DeepSeek 45% → 42.1% → 50%. Pilot distractors are too short to test LongMemEval-scale contexts.
- **Judge sensitivity (Oracle, n = 140):** primary Claude Opus 5.6 vs secondary Gemini 4 Argon — binary agreement 66.4%, Cohen's κ = 0.32; secondary judge overall accuracy 66.4% vs primary 52.9%.
- **OpenAI GPT-6.1 Sol:** attempted through the same OpenAI-compatible gateway; returned upstream model-unavailable / rate-limit errors throughout the window and was excluded — no score was fabricated or imputed.
- **S/M coverage:** only Anthropic, Google and DeepSeek; the shared API channel for Alibaba, Moonshot, Zhipu and MiniMax lost availability mid-run.

## Company FDE provider landscape

Nine companies scored 0–5 on seven public-evidence dimensions as of 2026-12-24 (capital & organizational commitment, embedded delivery depth, scale & reach, model & platform leverage, commercial alignment, talent & partner ecosystem, public proof & outcomes). Means: Palantir 4.7, OpenAI (DeployCo) 4.6, Microsoft (Frontier Company) 4.6, AWS 4.4, Anthropic (Ode + Applied AI) 4.3, Google Cloud 4.1, Alibaba Cloud 3.3, ByteDance / Volcano Engine 3.0, Tencent Cloud 2.7. The gap mainly reflects disclosed organizational commitments and dedicated capital, not model capability; full rubrics, notes and source URLs are in [`data/company_fde_landscape.json`](./data/company_fde_landscape.json).

## Files

| Path | Purpose |
|---|---|
| `SPEC.md` | Standard: abilities, task schema, splits, prompt contract, judge rubric, metrics, reporting, limitations |
| `data/fde_tasks_source.json` | 20 source tasks, 80 evidence artifacts and 50 shared distractors |
| `data/fde_oracle.jsonl` | Oracle split: evidence artifacts only |
| `data/fde_s.jsonl` | S split: evidence + 8 distractors |
| `data/fde_m.jsonl` | M split: evidence + 50 distractors |
| `data/dataset_stats.json` | Task counts, artifact counts, approximate token stats |
| `data/company_fde_landscape.json` | Public-evidence scorecard of 9 companies' FDE motions, rubrics and source URLs |
| `harness/build_dataset.py` | Rebuild splits from source tasks |
| `harness/run_eval.py` | OpenAI-compatible model runner (JSON contract, citations, retries, resume) |
| `harness/judge.py` | Fixed LLM-judge grader (score 0/0.5/1, behavior_ok, citation metrics) |
| `harness/judge_agreement.py` | Primary vs secondary judge binary agreement and Cohen's κ |
| `harness/analyze_results.py` | Aggregates scored results, bootstrap CIs, leaderboard CSV, summary JSON |
| `harness/make_figures.py` | Generates all five paper figures (PDF/SVG/PNG) and `results/figure_data/*.csv` |
| `results/raw/` | Raw model predictions by model/split |
| `results/scored/` | Judge scores by judge/model/split |
| `results/leaderboard.csv` | Oracle pilot leaderboard |
| `results/summary.json` | Full metrics, confidence intervals and ability breakdowns |
| `results/judge_agreement_oracle.json` | Judge agreement sensitivity analysis |
| `results/figure_data/` | Source-data CSVs for all figures |
| `paper/fde-bench.pdf` | Nature-style pilot paper (12 pages, 5 figures, 3 supplementary tables) |
| `paper/fde-bench.typ` · `paper/references.bib` | Paper source and bibliography |

## Quick start

```bash
# 1. Rebuild the three splits from the source tasks and distractor pool
python fde-bench/harness/build_dataset.py

# 2. Run models on one split (keys file maps provider -> API key; never commit it)
#    Oracle used a 1,800-token budget with one 2,800-token retry for truncated JSON;
#    S and M used 2,800 tokens.
python fde-bench/harness/run_eval.py --split oracle --max-tokens 1800 \
  --keys-file /path/to/keys.json --out fde-bench/results/raw --models all
python fde-bench/harness/run_eval.py --split s --max-tokens 2800 \
  --keys-file /path/to/keys.json --out fde-bench/results/raw --models anthropic,google,deepseek

# 3. Grade predictions with the fixed primary judge (Claude Opus 5.6)
python fde-bench/harness/judge.py --split oracle --keys-file keys.json \
  --judge anthropic --pred-dir fde-bench/results/raw \
  --out-dir fde-bench/results/scored/claude-opus-5-6

# 4. Judge sensitivity: secondary Gemini 4 Argon on Oracle
python fde-bench/harness/judge.py --split oracle --keys-file keys.json \
  --judge google --pred-dir fde-bench/results/raw \
  --out-dir fde-bench/results/scored/gemini-4-argon
python fde-bench/harness/judge_agreement.py --primary claude-opus-5-6 \
  --secondary gemini-4-argon --split oracle

# 5. Aggregate results and regenerate figures
python fde-bench/harness/analyze_results.py --judge claude-opus-5-6
python fde-bench/harness/make_figures.py

# 6. Compile the paper
typst compile fde-bench/paper/fde-bench.typ fde-bench/paper/fde-bench.pdf
```

## Citation

```text
MDHUB (2026). FDE-Bench: a controlled benchmark for forward-deployed engineering
in enterprise AI (v0.1 pilot). https://mdhub.md/fde-bench.html
```

## License

MIT + NO CLAUDE License (MITNC-1.0); see [../LICENSE](../LICENSE).
