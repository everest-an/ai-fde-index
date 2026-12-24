# AI FDE Index — Open Standard v1.0

[![Standard](https://img.shields.io/badge/AI%20FDE%20Index-v1.0-2f7bff)](https://mdhub.md/ai-fde-index.html)
[![Status](https://img.shields.io/badge/status-public%20draft%20%C2%B7%20open%20for%20comment-8ab4ff)](https://github.com/everest-an/ai-fde-index/issues)
[![License: MITNC-1.0](https://img.shields.io/badge/license-MITNC--1.0-111111)](./LICENSE)

**How deeply is AI actually deployed in your company?**

The AI FDE Index is a 0–100% open standard for measuring AI deployment depth — from employees using AI chat to ask questions, to replacing an employee, to developing new products and winning markets, to replacing the boss's decision loop.

**Web page:** https://mdhub.md/ai-fde-index.html · **中文:** https://mdhub.md/zh/ai-fde-index.html  
**Spec:** [English](./SPEC.md) · [中文](./SPEC.zh-CN.md) · [rubric.json](./rubric.json)  
**Benchmark report v1.0:** [Paper PDF](./paper/ai-fde-index-benchmark.pdf) · [English summary](./BENCHMARK.md) · [中文摘要](./BENCHMARK.zh-CN.md) · [audit data](./benchmark/data/benchmarks.json)

> **Status:** v1.0 is a public draft published by [MDHUB](https://mdhub.md) for public comment. It is not a certification; no company is certified under this standard at publication.

## The four anchors

| Score | Stage | What it means |
|---:|---|---|
| **0%** | Baseline | No systematic AI use. |
| **1%** | Assisted | Employees use AI chat software to help ask questions. AI suggests; humans still do the work. |
| **50%** | One employee replaced | AI replaces one full employee role (one FTE function) end to end, accepted by a human reviewer, sustained ≥ 90 days. |
| **80%** | New product & market | AI develops a new product and gains external market: paying customers or revenue through a repeatable channel, sustained ≥ 90 days. |
| **100%** | Boss replaced | AI runs the top decision loop — strategy, budget, priorities and key people — under a written, revocable charter, auditable for ≥ 180 days. Humans keep legal and fiduciary responsibility. |

**Percentages are stage anchors, not the share of employees replaced.** Replacing one employee is 50%; replacing ten employees does not by itself reach 80%.

## How scoring works

- Report only **0, 1, 50, 80 or 100**. No averaging or interpolation.
- Pass every gate in order; never skip a level.
- Declare the scope (company / business unit / team) and time window.
- Label claims **Self-declared** or **Verified**. A self-declared score is not "certified".

## Why this standard

Most "AI adoption" claims count licenses or prompts. The AI FDE Index asks what actually changed: whose work does AI do, what new value does it create, and who makes the final decisions. **FDE** stands for **Forward-Deployed Execution**: AI placed inside real work with context, tools and accountability — not just a chat window.

## Benchmark report v1.0 (2026-12-24)

The companion report, *Measuring Enterprise AI Deployment Depth: A Benchmark Audit and Assessment Protocol for the AI FDE Index*, audits 20 industry-standard benchmarks against seven gate-aligned criteria and maps them to the 14 normative gate conditions in SPEC v1.0.

- **Headline result:** mean audit scores rise from 2.5/14 at 1% to 8.8/14 at 50% and 10.0/14 at 80%, then fall to 3.5/14 at 100% — but **0 of 14 gate conditions are directly measured** by any audited benchmark (7 partial, 7 none).
- **Central conclusion:** benchmarks can falsify a capability claim, but they cannot certify deployment depth. Governance and accountability score zero for 19 of 20 benchmarks; no benchmark verifies external paying customers, a 90-day acquisition channel, a written charter, people decisions, or fiduciary override.
- **Hands-on case study:** JevBench Public 231 with Levanto Sage — 200/231 = 86.58% (Wilson 95% CI 81.6–90.4%), Brier 0.1624, ECE 0.0638, 231/231 strict schema valid, p50 1.18 s, $0.0152 total cost.
- **Deliverables:** [paper PDF](./paper/ai-fde-index-benchmark.pdf) · [paper source](./paper/ai-fde-index-benchmark.typ) · [BENCHMARK.md](./BENCHMARK.md) · [BENCHMARK.zh-CN.md](./BENCHMARK.zh-CN.md) · [benchmark/](./benchmark/README.md).
- **Assessment protocol (non-normative):** benchmark capability screening is separated from mandatory operational evidence and independent verification. The four anchors and gates of v1.0 are unchanged.

## Use and cite

```text
AI FDE Index: 50%
Scope: [company / business unit]
Window: 2026-09-01 to 2026-12-01
Evidence: Self-declared
```

Cite as: **MDHUB (2026). *AI FDE Index — Open Standard v1.0*. https://mdhub.md/ai-fde-index.html**

## Discuss and contribute

Open an [issue](https://github.com/everest-an/ai-fde-index/issues) or pull request to propose clarifications, translations or case methodology. See [CONTRIBUTING.md](./CONTRIBUTING.md) and [CHANGELOG.md](./CHANGELOG.md).

## License

MIT + NO CLAUDE License (MITNC-1.0). See [LICENSE](./LICENSE).
