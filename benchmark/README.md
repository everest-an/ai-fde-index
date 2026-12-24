# AI FDE Index Benchmark Audit 2026

Data and scripts for the benchmark report [`../BENCHMARK.md`](../BENCHMARK.md) and paper
[`../paper/ai-fde-index-benchmark.pdf`](../paper/ai-fde-index-benchmark.pdf).

## Files

| Path | Contents |
|---|---|
| `data/benchmarks.json` | 20 benchmarks, anchors, scale/metric, reference result, 7-criterion scores (0–2), sources, 14 gate-coverage ratings and the coding rubric |
| `data/audit_summary.json` | Computed anchor means and gate-coverage totals |
| `data/jevbench_case_study.json` | Aggregated JevBench Public-231 case study (accuracy + Wilson CI, tiers, calibration bins, latency, cost) |
| `case-study/build_case_study.py` | Derives `jevbench_case_study.json` from the official JevBench harness summary + results |
| `case-study/jevbench_public231_sage_summary.json` | Official JevBench `summary.json` from the Sage run (public split) |
| `analyze.py` | Validates/aggregates the audit and generates `paper/figures/fig1`–`fig5` (PDF + PNG) |

## Run

```bash
# Recompute audit summary and figures (requires Python 3.11+, numpy, matplotlib)
python benchmark/analyze.py

# Rebuild case study aggregate from the official JevBench harness output
python benchmark/case-study/build_case_study.py \
  --summary benchmark/case-study/jevbench_public231_sage_summary.json \
  --results <path/to/results.jsonl> \
  --out benchmark/data/jevbench_case_study.json
```

## Scoring rubric (summary)

Each benchmark is scored 0/1/2 on seven criteria: end-to-end deliverable, tooling & environment,
horizon & reliability, economic/market evidence, human baseline, reproducible infrastructure,
governance & accountability. Total = 0–14. See `data/benchmarks.json` for the full definitions.

Gate coverage maps the 14 normative conditions of SPEC v1.0 / `rubric.json` to `direct`, `partial` or
`none`. Snapshot date: **2026-12-24**. Results are ordinal, single-working-group coding and will be
revised through issues and pull requests.
