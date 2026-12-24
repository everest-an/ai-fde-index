# AI FDE Index — Benchmark Report v1.0

**Measuring Enterprise AI Deployment Depth: A Benchmark Audit and Assessment Protocol for the AI FDE Index**  
Published 2026-12-24 by MDHUB (Awareness) · Companion to [AI FDE Index — Open Standard v1.0](./SPEC.md) (public draft, not a certification)

📄 **Paper (PDF):** [`paper/ai-fde-index-benchmark.pdf`](./paper/ai-fde-index-benchmark.pdf)  
🧾 **Paper source:** [`paper/ai-fde-index-benchmark.typ`](./paper/ai-fde-index-benchmark.typ) · [`paper/references.bib`](./paper/references.bib)  
📊 **Audit data:** [`benchmark/data/benchmarks.json`](./benchmark/data/benchmarks.json) · [`benchmark/data/audit_summary.json`](./benchmark/data/audit_summary.json)  
🧪 **Case study data:** [`benchmark/data/jevbench_case_study.json`](./benchmark/data/jevbench_case_study.json)  
🔗 **Web page:** https://mdhub.md/ai-fde-index.html · **中文:** https://mdhub.md/zh/ai-fde-index.html

## Executive summary

The AI FDE Index v1.0 defines a 0–100% open standard for AI deployment depth with four sequential anchors: **1% Assisted**, **50% One employee replaced**, **80% New product & market**, and **100% Boss replaced**, plus a 0% baseline. Each anchor has a normative gate and a minimum window of 30, 90, 90 or 180 days.

This benchmark report asks which **industry-standard AI benchmarks** can substantiate those gates. We audit **20 public benchmarks** (GDPval, τ²-bench, τ³-Banking, BFCL v4, SWE-bench Verified, OSWorld 2.0, GAIA, TheAgentCompany, SWE-Lancer, PaperBench, MLE-bench, RE-Bench, Vending-Bench 3, CEO-Bench Long Game, CEO-Bench Strategic Resource Reallocation, JevBench, MMLU-Pro, GPQA Diamond, IFEval, HLE) against **7 gate-aligned criteria** and map them to the **14 normative gate conditions** in SPEC v1.0.

### Key findings

| Finding | Result |
|---|---|
| Mean benchmark audit score by primary anchor (0–14) | **2.5** at 1% · **8.8** at 50% · **10.0** at 80% · **3.5** at 100% |
| Coverage of the 14 normative gate conditions | **0 direct · 7 partial · 7 not measured** by any audited benchmark |
| Governance / accountability criterion | **0** for 19 of 20 benchmarks; only OSWorld 2.0 scores 1 (safety reports) |
| Economic / market evidence | Only SWE-Lancer scores 2 (real payouts); 80% benchmarks simulate P&L/business value but observe no real external customers |
| Long-horizon capability | Best agent completes **20.6%** of OSWorld 2.0 tasks (human median ~1.6 h/task); **30%** autonomous on TheAgentCompany; **21.0%** replication on PaperBench; **64.44%** any-medal on MLE-bench |
| Benchmark validity risks | Vending-Bench 2 retired after demand-simulation exploit; MLE-bench paused new submissions for fairness review (Apr 2026); JevBench public split can be trained on; GAIA top entries use multi-model scaffolds |
| Hands-on case study | JevBench Public 231 with Levanto Sage: **200/231 = 86.58%** accuracy (Wilson 95% CI 81.6–90.4%), Brier **0.1624**, ECE **0.0638**, 231/231 strict schema valid, p50 **1.18 s**, total cost **$0.0152** |

### Central conclusion

**Benchmarks can falsify a capability claim; they cannot certify deployment depth.**

- **1%** is assistant capability plus organizational adoption evidence (usage logs, human review, 30 days). Benchmarks only test answer quality.
- **50%** is domain-specific and reliability-bound. Task benchmarks reach high scores in bounded domains (τ²-bench 87.9% Pass¹, GAIA 94.35% test average, SWE-bench Verified 76.8% resolved), but long-horizon computer use and full-role coverage remain far below the gate; no benchmark establishes an FTE scope, documented reviewer acceptance, or a 90-day deployment.
- **80%** has strong R&D and simulated-business proxies (MLE-bench, PaperBench, RE-Bench, Vending-Bench 3, CEO-Bench Long Game), but no benchmark verifies live external paying customers, real revenue, or a repeatable 90-day acquisition channel.
- **100%** is the thinnest and most institutional anchor. CEO-Bench and JevBench probe decision quality and long-horizon operation, but none measures real top-loop decision authority, a written revocable charter, people decisions, audited P&L attribution, fiduciary override, or 180 days of real authority.

## Proposed assessment protocol (non-normative)

1. **Scope and window** — define legal entity / business unit / operating team and 30/90/90/180-day window.
2. **Capability screen** — select one or two relevant benchmarks; record version/split, model + scaffold, metric, date, baseline and caveats. Benchmarks never convert into an anchor score.
3. **Operational evidence** — collect the evidence required by the gate (logs, acceptance, invoices/customers, charter, decision log, P&L, override records).
4. **Adjudicate and label** — sequential gates, report only 0/1/50/80/100, label Self-declared or Verified.
5. **Publish and re-assess** — include a capability-screen appendix and re-assess when evidence or capability changes.

The paper adds an anti-gaming checklist (held-out/sealed evaluation, repeated trials and variance, exploit audits, scaffold disclosure, human/rule baselines, audit trail) and a proposed optional reporting line. The four anchors and gates of SPEC v1.0 remain unchanged.

## Reproduce the audit

```bash
# Optional: rebuild the JevBench Public-231 case study aggregate from the official harness files
python benchmark/case-study/build_case_study.py \
  --summary benchmark/case-study/jevbench_public231_sage_summary.json \
  --results <path/to/results.jsonl> \
  --out benchmark/data/jevbench_case_study.json

# Recompute audit summaries and figures
python benchmark/analyze.py

# Compile the paper (Typst 0.15+)
typst compile paper/ai-fde-index-benchmark.typ paper/ai-fde-index-benchmark.pdf
```

For `build_case_study.py --results`, the 231-line `results.jsonl` is not redistributed to avoid republishing benchmark prompts; the aggregate output is already committed at `benchmark/data/jevbench_case_study.json`. The official harness summary is in `benchmark/case-study/`.

## Data and coding notes

- Snapshot date: **2026-12-24**. Reference results are official/peer-reviewed values on each benchmark's own primary metric and are **not comparable across benchmarks**.
- Each benchmark is scored 0/1/2 on seven criteria: deliverable, tooling & environment, horizon & reliability, economic/market evidence, human baseline, reproducible infrastructure, governance & accountability.
- Primary-anchor assignment is used for aggregation; secondary anchors are recorded in `benchmarks.json` where relevant (SWE-Lancer, Vending-Bench 3, CEO-Bench Long Game).
- Audit limitations: single working-group coding, ordinal scores, English/prominent benchmark bias, rapidly changing leaderboards, mixed verified/lab-reported results, public-split-only JevBench case study. See §7 of the paper.

## Citation

```text
MDHUB (2026). Measuring Enterprise AI Deployment Depth: A Benchmark Audit and
Assessment Protocol for the AI FDE Index — Benchmark Report v1.0.
https://mdhub.md/ai-fde-index.html
```

## License

Released with the AI FDE Index repository under the MIT + NO CLAUDE License (MITNC-1.0). See [LICENSE](./LICENSE).
