# Changelog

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
