# FDE-Bench v0.2 — Forward-Deployed Engineering Benchmark

**LongMemEval-style open benchmark for Forward-Deployed Engineering** — five abilities, timestamped engagement histories, Oracle / S / M splits, automated judge, deterministic citation metrics, source-grounded Professional Pack and an auditable AI-completion reproduction study.

📄 **v0.2 English report (13 pages, PDF):** [`paper/fde-bench-v0.2.pdf`](./paper/fde-bench-v0.2.pdf) · source [`paper/fde-bench-v0.2.typ`](./paper/fde-bench-v0.2.typ)  
🇨🇳 **中文正式报告《AI白痴指数》（12 页，PDF）：** [`paper/ai-idiot-index-fde-bench-v0.2.zh-CN.pdf`](./paper/ai-idiot-index-fde-bench-v0.2.zh-CN.pdf) · source [`paper/ai-idiot-index-fde-bench-v0.2.zh-CN.typ`](./paper/ai-idiot-index-fde-bench-v0.2.zh-CN.typ)  
📄 **v0.1 pilot paper (12 pages, PDF):** [`paper/fde-bench.pdf`](./paper/fde-bench.pdf)  
🧾 **Spec:** [`SPEC.md`](./SPEC.md) · **Data:** [`data/`](./data) + [`data_pro/`](./data_pro) + [`data/polcv/`](./data/polcv)  
🧪 **Results:** [`results/`](./results) (v0.1) + [`results_pro/`](./results_pro) (v0.2) + [`results/official_ai_completion/`](./results/official_ai_completion)  
🔗 **Web page:** https://mdhub.md/fde-bench.html · **中文:** https://mdhub.md/zh/fde-bench.html

> **Status (2026-12-26):** v0.2 companion report. A capability screen and protocol test — **not** a certification, and not a replacement for the AI FDE Index v1.0 anchors (0 / 1 / 50 / 80 / 100) or its evidence gates.

## AI白痴指数（中文报告主指标）

中文报告 *《AI白痴指数：电脑上的活，AI 能替代多少？》* 用 **AI白痴指数**（AI Idiot Index，AII）概括完成度：

**AII = 100% − AI 完成度**

- AII 越高，说明仍需要人完成的电脑工作越多；AII 越低，说明 AI 能替代的活越多。
- 严格 FDE 评分：`AII_exact = 100% − 精确完成度`；部分得分：`AII_partial = 100% − 平均部分得分`。
- 它是完成度的单调补数，不是独立量表或认证；必须与底层完成度、题集、模型、脚手架、评审和不确定性一起报告，不跨构架/量纲不同的基准求平均。

| 范围（同一题集/量纲） | AI 完成度 | AI白痴指数（AII） |
|---|---:|---:|
| FDE-Bench v0.1 试点，7 模型均值，精确 | 52.9% | 47.1% |
| FDE-Bench v0.2 专业包，8 模型均值，精确 | 31.3% | **68.8%**（模型范围 50.0–90.0） |
| FDE-Bench v0.2 专业包，8 模型均值，部分 | 65.0% | **35.0%**（范围 25.0–50.0） |
| 能力：发现（精确 / 部分） | 50.0% / 75.0% | 50.0% / 25.0% |
| 能力：交付（精确 / 部分） | 50.0% / 71.9% | 50.0% / 28.1% |
| 能力：诊断（精确 / 部分） | 6.3% / 53.1% | 93.8% / 46.9% |
| 能力：设计（精确 / 部分） | 6.3% / 53.1% | 93.8% / 46.9% |
| 能力：拒绝（精确 / 部分） | 43.8% / 71.9% | 56.3% / 28.1% |
| Grok 4.7 模型卡 10 项基准（范围，中位） | 19.6–71.0%，45.3% | 29.0–80.4%，54.8% |
| PolSAR/SAR 最佳模型 5 项基准（范围，中位） | 5.6–67.5%，42.8% | 32.6–94.4%，57.2% |
| XLSAR-Bench 最佳模型（人类 70–100%） | 67.5% | 32.6%（人类 0–30%） |

英文报告沿用上一版 **FDE-Bench v0.2** 标题与表述，不使用 AI Idiot Index 命名。

## What is new in v0.2

### Professional Pack (10 tasks, 31 evidence artifacts, 11 public sources)

Adds 10 source-grounded tasks (2 per ability) to the 20-task v0.1 pilot (30 tasks total), with task schema, JSON contract, judge rubric and metrics unchanged. Only the Oracle split was evaluated in v0.2.

| Source family | Tasks | Sources |
|---|---:|---|
| METR independent assessments (Dec 22, 2026) | 4 | Agent Control and Monitoring Systems (136 pp.); Plausible Worst-Case Misalignment (358 pp.) |
| PolSAR / SAR benchmarks and code | 4 | SAREval, VLRS-Bench v3, XLSAR-Bench, ThinkGeo, PhiLiveBench, FM4SAR-Bench, PolCV-Agent (GitHub) |
| Grok 4.7 model card + AI-completion comparators | 2 | xAI Grok 4.7 Model Card (2026-09-21) + the PolSAR/SAR benchmarks above |

**Professional Pack Oracle leaderboard (8 models × 10 tasks; primary judge Claude Opus 5.6):**

| Model | FDE-Acc (95% CI) | Partial | Evidence recall | Citation F1 | Abstention recall | Over-esc. / JSON valid |
|---|---|---|---|---|---|---|
| Anthropic Claude Opus 5.6 | 50% (20–80) | 75.0% | 100.0% | 100.0% | 100% | 0.0% / 100% |
| Moonshot Kimi K3.1 Pro | 50% (20–80) | 75.0% | 20.0% | 20.0% | 50% | 0% / 100% |
| Alibaba Qwen3.8 Max | 40% (10–70) | 70.0% | 100.0% | 100.0% | 100% | 12.5% / 100% |
| Zhipu GLM-5.4 | 40% (10–70) | 70.0% | 100.0% | 100.0% | 100% | 0% / 100% |
| MiniMax M4 | 30% (0–60) | 65.0% | 100.0% | 100.0% | 100% | 0% / 100% |
| OpenAI GPT-6.1 Sol | 20% (0–50) | 60.0% | 90.0% | 90.0% | 100% | 25.0% / 90% |
| Google Gemini 4 Argon | 10% (0–30) | 55.0% | 96.7% | 98.0% | 100% | 0% / 100% |
| DeepSeek V4 Pro | 10% (0–30) | 50.0% | 90.0% | 90.0% | 100% | 12.5% / 90% |

- Mean exact completion 31.3% (range 10–50%), mean partial credit 65.0% (50–75%); all 95% CIs overlap and no ranking is supported (n = 10).
- **Ability pattern (8-model mean exact / partial):** discovery 50.0% / 75.0%; delivery 50.0% / 71.9%; abstention 43.8% / 71.9%; diagnosis 6.3% / 53.1%; design 6.3% / 53.1%. Only two of 32 diagnosis/design responses earned 1.0.
- **Seven models in both v0.1 and v0.2:** mean exact accuracy fell from 52.9% to 32.9% (−20.0 pp; AII 47.1% → 67.1%).
- **Error modes (80 responses):** 25 full (31.3%), 54 partial (67.5%), 1 zero (1.3%); 56 missed ≥1 key point (70.0%); 5 behavior mismatch (6.3%); 1 judge-flagged paraphrased overstatement (1.3%); 2 invalid JSON (2.5%). Raw `escalate=true` on 17/64 answerable responses (26.6%) was poorly calibrated versus 4/64 judge-flagged over-escalations.
- **OpenAI GPT-6.1 Sol:** available for the professional-pack run after failing throughout v0.1; reported for v0.2 only (not comparable to v0.1). 
- **Caveats:** all sources are public (METR reports released 2026-12-22), so training contamination is plausible; n = 10; strict rubric; one LLM judge (Claude Opus 5.6) shared model family with one evaluated model; judge variance documented (four non-JSON judge calls retried with explicit JSON-only instructions; one cell scored 0.5 and 1.0 across prompt variants).

### Official AI-completion reproduction

`data/official_ai_completion.json` + `harness/build_ai_completion.py` assemble and audit **16 official benchmark entries** (10 Grok 4.7 model-card benchmarks, 6 PolSAR/SAR entries), normalizing each to its own maximum (raw/max × 100%) with **no cross-benchmark average**:

- **Grok 4.7 model card:** 19.6–71.0% (median 45.3%) across 10 professional agentic benchmarks; DeepSWE 71.0%, EEBench 66.0%, HealthBench 56.7%, Legal Agent Benchmark 19.6%. Mixed evaluators/harnesses/effort settings; HealthBench graded by Grok 4.6 with rejected tasks zero; LatchBio live suite.
- **PolSAR/SAR:** five best-model entries span 5.6–67.5% (median 42.8%): XLSAR-Bench 67.45% EN / 70.17% ZH vs human experts 70–100% (>60 pp gap on OLUC); VLRS-Bench v3 GPT-5.4 45.8%, Grok-2-vision (2024) 24.3%; PhiLiveBench 0.856/2 = 42.8%; SAREval fine-grained ship classification 25.35%; ThinkGeo SAR final answer 5.56% despite GPT-4o 77.87% SAR tool accuracy.
- **PolCV-Agent local reproduction:** all six pre-specified contrasts replicated from the MIT-licensed result CSVs (`data/polcv/`): at 10 trials agent beats TPE +0.88 pp (95% CI +0.19 to +1.62, p = 0.031, n = 40); 27B beats 9B +1.30 pp (p = 0.036, n = 30); TPE catches up by 30 trials (−0.18 pp, p = 0.889, n = 40); H/A/alpha physics summaries give no significant benefit. Baseline AA: searched 0.9040, real-valued twin 0.8978, default 0.8509, Zhang-style CV-CNN 0.7705. README p = 0.058 for the real-valued twin gap is not verifiable from the released paired-tests table; disclosed as not independently verified.
- **METR control red team:** round 1 (861 injections): 735/861 = 85.37% bypassed both blocking classifiers; 0/861 flagged by human reviewers (17 surfaced, none investigated); round 2 (781 injections): 427/781 = 54.67% bypassed; 5/781 = 0.64% flagged. Alignment: 0.03% clear verbalized label-gaming as RL judge; >40% hiding rule violations in selected evals. Not converted to completion or AII.

## v0.1 pilot baseline (2026-12-24)

20 hand-authored tasks (5 abilities × 4), 80 evidence artifacts, 50 shared distractors, Oracle/S/M splits (median ~193 / ~553 / ~2,244 tokens). Seven models, Oracle: Alibaba Qwen3.8 Max 65% (45–85), Google Gemini 4 Argon / Moonshot Kimi K3.1 Pro / MiniMax M4 55%, Zhipu GLM-5.4 50%, Anthropic Claude Opus 5.6 / DeepSeek V4 Pro 45%. All 95% CIs overlap; no pairwise difference significant (exact McNemar p ≥ 0.22). Secondary judge agreement 66.4%, Cohen's κ = 0.32. S/M for Anthropic, Google and DeepSeek only. Full v0.1 results remain in [`results/leaderboard.csv`](./results/leaderboard.csv), [`results/summary.json`](./results/summary.json) and [`paper/fde-bench.pdf`](./paper/fde-bench.pdf).

## Files

| Path | Purpose |
|---|---|
| `data_pro/tasks_source.json` | 10 Professional Pack tasks, 31 evidence artifacts, shared distractor pool, 11 sources |
| `data_pro/fde_{oracle,s,m}.jsonl` | Professional Pack splits (Oracle evaluated in v0.2) |
| `harness/build_pro_dataset.py` | Build Professional Pack splits (reuses v0.1 50-distractor pool) |
| `harness/run_eval.py` | Model runner (supports `--data-dir fde-bench/data_pro`) |
| `harness/judge.py` | Fixed LLM judge; supports `--data-dir`; normalizes off-rubric scores and retries non-JSON responses |
| `harness/analyze_pro_results.py` | Aggregates Professional Pack results into summary/leaderboard/figure CSVs |
| `data/official_ai_completion.json` | Curated 16 official AI-completion entries, sources, METR rates, PolCV claims |
| `harness/build_ai_completion.py` | Recomputes normalized completion, Wilson CIs, PolCV-Agent reproduction checks |
| `data/polcv/` | MIT-licensed PolCV-Agent result CSVs used for local reproduction |
| `results_pro/raw/`, `results_pro/scored/` | Raw predictions and judge scores for 8 models on the Professional Pack |
| `results_pro/summary.json`, `leaderboard.csv`, `figure_data/` | Professional Pack aggregate results and source data |
| `results/official_ai_completion/` | Reproduction JSON/CSVs (benchmark completion, rates, PolCV effects/claims) |
| `harness/make_figures_v2.py` | Generates fig6 (AI completion) and fig7 (Professional Pack), plus web PNGs |
| `paper/fde-bench-v0.2.pdf` | English v0.2 companion report (13 pages; previous FDE-Bench title/framing) |
| `paper/ai-idiot-index-fde-bench-v0.2.zh-CN.pdf` | Chinese report *AI白痴指数* (12 pages) |
| `paper/fde-bench.pdf` | v0.1 pilot paper (12 pages) |
| `data/`, `results/` | v0.1 pilot dataset, harness outputs, figures |

## Quick start (v0.2)

```bash
# 1. Build v0.1 and v0.2 splits
python fde-bench/harness/build_dataset.py
python fde-bench/harness/build_pro_dataset.py

# 2. Run models on the Professional Pack Oracle split (keys file maps provider -> API key; never commit it)
python fde-bench/harness/run_eval.py --split oracle --data-dir fde-bench/data_pro \
  --keys-file /path/to/keys.json --out fde-bench/results_pro/raw --models all --max-tokens 2800

# 3. Judge with Claude Opus 5.6
python fde-bench/harness/judge.py --split oracle --data-dir fde-bench/data_pro \
  --keys-file keys.json --judge anthropic --pred-dir fde-bench/results_pro/raw \
  --out-dir fde-bench/results_pro/scored/claude-opus-5-6

# 4. Aggregate and reproduce official completion numbers
python fde-bench/harness/analyze_pro_results.py --judge claude-opus-5-6
python fde-bench/harness/build_ai_completion.py

# 5. Figures and reports
python fde-bench/harness/make_figures_v2.py
typst compile fde-bench/paper/fde-bench-v0.2.typ fde-bench/paper/fde-bench-v0.2.pdf
typst compile fde-bench/paper/ai-idiot-index-fde-bench-v0.2.zh-CN.typ fde-bench/paper/ai-idiot-index-fde-bench-v0.2.zh-CN.pdf
```

v0.1 commands remain in the v0.1 paper and SPEC. API keys are never committed.

## Citation

```text
MDHUB (2026). FDE-Bench v0.2: professional-material tracks and AI-completion reproduction.
https://mdhub.md/fde-bench.html

MDHUB (2026). AI白痴指数：电脑上的活，AI 能替代多少？——AI FDE Benchmark v0.2.
https://mdhub.md/zh/fde-bench.html
```

## License

MIT + NO CLAUDE License (MITNC-1.0); see [../LICENSE](../LICENSE). Third-party sources remain under their own licenses; METR reports are cited, not redistributed; PolCV-Agent tables are used under MIT.
