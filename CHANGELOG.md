# Changelog

## FDE-Bench v0.2 companion report / AI白痴指数 — 2026-12-26

- Added a 10-task source-grounded Professional Pack (`fde-bench/data_pro/`, `harness/build_pro_dataset.py`): METR December 2026 control and alignment assessments (4 tasks), PolSAR/SAR benchmarks and PolCV-Agent (4 tasks), and xAI Grok 4.7 model card (2 tasks); 31 evidence artifacts from 11 public sources; 30 tasks total with v0.1.
- Evaluated eight models on the Professional Pack Oracle split (OpenAI GPT-6.1 Sol became available for this run) with primary judge Claude Opus 5.6: exact accuracy 10–50% (mean 31.3%), partial credit 50–75% (mean 65.0%), all CIs overlap (n = 10); only two of 32 diagnosis/design responses earned 1.0 (`results_pro/`).
- Added the official AI-completion reproduction dataset and harness (`data/official_ai_completion.json`, `harness/build_ai_completion.py`, `results/official_ai_completion/`): 16 benchmark entries normalized to raw/max with no cross-benchmark average, Wilson CIs for METR event rates, and local reproduction of all six pre-specified PolCV-Agent contrasts from MIT-licensed CSVs (`data/polcv/`).
- Added figures `fig6_ai_completion` and `fig7_professional_pack` (`harness/make_figures_v2.py`), with source CSVs.
- Published the English v0.2 companion report (`fde-bench/paper/fde-bench-v0.2.pdf`, 13 pages), retaining the previous FDE-Bench v0.2 title/framing.
- Published the Chinese report *《AI白痴指数：电脑上的活，AI 能替代多少？》* (`fde-bench/paper/ai-idiot-index-fde-bench-v0.2.zh-CN.pdf`, 12 pages), defining AI白痴指数 (AI Idiot Index, AII = 100% − AI completion): Professional Pack mean AII 68.8% (exact) / 35.0% (partial); seven shared models AII rose from 47.1% (v0.1) to 67.1% (v0.2); official sources AII 29.0–80.4% (Grok 4.7 model card) and 32.6–94.4% (PolSAR/SAR best models).
- Added judge robustness notes: off-rubric scores normalized to 0/0.5/1, explicit JSON-only retries for non-JSON judge responses, and documented one cell scoring 0.5/1.0 across prompt variants.
- Updated the EN/ZH FDE-Bench pages (https://mdhub.md/fde-bench.html, https://mdhub.md/zh/fde-bench.html) and AI FDE Index callouts.
- Caveats preserved: public sources (contamination plausible), n = 10, strict LLM rubric, single judge shared family with one evaluated model, OpenAI only on the Professional Pack, official entries reported not re-run (except PolCV-Agent). Not a certification; AI FDE Index anchors and gates unchanged.

## FDE-Bench v0.1 pilot — 2026-12-24

- Added FDE-Bench, a LongMemEval-style open benchmark for forward-deployed engineering (`fde-bench/SPEC.md`): five abilities (discovery, diagnosis, design, delivery, abstention/escalation), 20 hand-authored tasks, 80 evidence artifacts, 50 shared distractors and Oracle / S / M context splits.
- Added the pilot dataset and build script (`fde-bench/data/`, `fde-bench/harness/build_dataset.py`), model runner, fixed LLM judge, judge-agreement analysis, aggregation and figure-generation harness (`fde-bench/harness/`).
- Completed Oracle evaluations for seven models (Anthropic Claude Opus 5.6, Google Gemini 4 Argon, Alibaba Qwen3.8 Max, DeepSeek V4 Pro, Moonshot Kimi K3.1 Pro, Zhipu GLM-5.4, MiniMax M4) and S/M context-scale evaluations for Anthropic, Google and DeepSeek; ran a secondary-judge sensitivity analysis (binary agreement 66.4%, Cohen's κ = 0.32).
- Added a public-evidence FDE provider scorecard for nine companies (`fde-bench/data/company_fde_landscape.json`).
- Published the Nature-style pilot paper *FDE-Bench: a controlled benchmark for forward-deployed engineering in enterprise AI* (`fde-bench/paper/fde-bench.pdf`, Typst source, BibTeX) with five figures, source-data CSVs and supplementary tables.
- Added EN/ZH web pages at https://mdhub.md/fde-bench.html and https://mdhub.md/zh/fde-bench.html.
- Documented availability limits: OpenAI GPT-6.1 Sol was unavailable throughout and excluded (not imputed); S/M splits cover only the three models whose API channels remained available. FDE-Bench is a capability screen; the AI FDE Index v1.0 anchors (0 / 1 / 50 / 80 / 100) and gates are unchanged.

## Benchmark Report v1.0 — 2026-12-24

- Added companion paper *Measuring Enterprise AI Deployment Depth: A Benchmark Audit and Assessment Protocol for the AI FDE Index* (`paper/ai-fde-index-benchmark.pdf`, Typst source and BibTeX).
- Audited 20 industry-standard benchmarks across seven gate-aligned criteria and mapped them to the 14 normative gate conditions of SPEC v1.0 (`benchmark/data/benchmarks.json`, `benchmark/data/audit_summary.json`, `benchmark/analyze.py`).
- Added the JevBench Public-231 case study aggregate for Levanto Sage (`benchmark/data/jevbench_case_study.json`, `benchmark/case-study/`).
- Added English and Chinese benchmark summaries (`BENCHMARK.md`, `BENCHMARK.zh-CN.md`).
- Proposed a non-normative evidence-graded assessment protocol; anchors, gates and scoring rules of the open standard v1.0 are unchanged.

## v1.0.0 — 2026-12-24

- Initial public draft of the AI FDE Index.
- Defines four anchors: 1% Assisted, 50% One employee replaced, 80% New product & market, 100% Boss replaced, plus the 0% baseline.
- Adds gates, minimum windows (30 / 90 / 90 / 180 days), evidence requirements, scoring rules, reporting format, limitations and governance.
- Published in English and Simplified Chinese with a machine-readable rubric (`rubric.json`).
- Canonical web page: https://mdhub.md/ai-fde-index.html
