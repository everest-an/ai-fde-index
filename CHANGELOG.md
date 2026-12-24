# Changelog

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
