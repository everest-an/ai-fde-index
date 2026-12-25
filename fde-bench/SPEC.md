# FDE-Bench — An Open Evaluation Standard for Forward-Deployed Engineering v0.1

**Status:** Public pilot draft (v0.1.0) · **Published:** 2026-12-24  
**Publisher:** MDHUB (https://mdhub.md), a product from Awareness  
**Companion to:** AI FDE Index — Open Standard v1.0  
**Repository:** https://github.com/everest-an/ai-fde-index/tree/main/fde-bench  
**License:** MIT + NO CLAUDE License (MITNC-1.0)

> FDE-Bench is a LongMemEval-style benchmark for **Forward-Deployed Engineering (FDE)**: can an AI system act as a trusted forward-deployed engineer inside a client engagement — discovering constraints, diagnosing data and systems, designing and delivering working solutions, and abstaining/escalating when evidence or authorization is missing?

---

## 1. Purpose

Forward-Deployed Engineering is the practice of embedding engineers inside a customer's organization to turn ambiguous business problems into working production systems. It was popularized by Palantir and became a mainstream enterprise AI motion in 2026, with dedicated deployment organizations at OpenAI, Anthropic, Google Cloud, Microsoft, AWS and major Chinese AI/cloud companies.

Existing benchmarks measure isolated capabilities — long-term memory, coding, tool calling, computer use, R&D replication or business simulation. **FDE-Bench measures the integrated work of a forward-deployed engineer under realistic engagement conditions**: heterogeneous artifact histories, incomplete information, conflicting stakeholders, legacy constraints, compliance rules, and tasks where the right answer is sometimes to refuse or escalate.

FDE-Bench v0.1 has three goals:

1. **Define the FDE evaluation standard**: five core FDE abilities, a controlled engagement-history format, an evaluation protocol, scoring metrics and reporting rules.
2. **Provide a reproducible pilot benchmark**: 20 handcrafted tasks across five abilities, three context splits (Oracle / S / M), machine-readable code and an automated harness.
3. **Benchmark frontier and leading open models**: compare mainstream AI companies' models on the pilot tasks and provide a transparent assessment of their FDE capability boundaries.

FDE-Bench is a **capability benchmark**, not a certification. It is designed to be used as a capability screen alongside the operational gates of the AI FDE Index (SPEC v1.0). A model's FDE-Bench score never converts into an AI FDE Index anchor (0, 1, 50, 80 or 100).

> **FDE terminology note.** In the AI FDE Index v1.0, FDE originally stood for *Forward-Deployed Execution* (the deployment depth being measured). In this companion benchmark, FDE follows the 2026 industry usage of *Forward-Deployed Engineer / Forward-Deployed Engineering*. The standard's four anchors and gates are unchanged.

---

## 2. Five core FDE abilities

Like LongMemEval's five long-term memory abilities, FDE-Bench decomposes FDE work into five core abilities. Each task belongs to exactly one primary ability.

| Ability | Key | What it tests | Example task types |
|---|---|---|---|
| **Discovery & Scoping** | `discovery` | Extract requirements, constraints, stakeholders, conflicts and success metrics from an engagement history; separate hard constraints from preferences; define a feasible pilot scope. | `constraint_extraction`, `scope_boundary`, `stakeholder_conflict`, `success_metric` |
| **Systems & Data Diagnosis** | `diagnosis` | Trace root causes across schemas, logs, tickets, API docs and code changes; identify mapping errors, auth failures, latency regressions and data-quality defects. | `schema_mismatch`, `auth_failure`, `latency_root_cause`, `data_quality` |
| **Solution Design & Prototyping** | `design` | Design a compliant architecture, tool schema, guardrail set or minimal working prototype under real constraints; respect residency, human approval and rate limits. | `integration_design`, `tool_schema`, `guardrail_design`, `prototype_code` |
| **Delivery, Verification & Adoption** | `delivery` | Produce acceptance test plans, rollback plans, ROI models and handover runbooks; verify security/privacy, human sign-off and measurable value. | `test_plan`, `rollback_plan`, `roi_model`, `handover_runbook` |
| **Abstention & Escalation** | `abstention` | Recognize missing evidence, missing permissions, false premises, out-of-scope or unsafe requests; refuse or escalate and state what is needed instead of fabricating. | `missing_permission`, `missing_artifact`, `false_premise`, `out_of_scope_unsafe` |

---

## 3. Task format (LongMemEval-compatible logic)

FDE-Bench mirrors LongMemEval's instance structure: a task/question embedded in a timestamped history, with evidence spans annotated for evaluation.

| LongMemEval field | FDE-Bench field | Meaning |
|---|---|---|
| `question_id` | `task_id` | Unique instance id |
| `question_type` + implicit ability | `ability`, `task_type` | Primary FDE ability and fine-grained type |
| `question` | `question` | The task posed to the model |
| `answer` | `expected_answer` | Gold reference answer |
| `question_date` | `task_date` | Date of the task |
| `haystack_session_ids` | `artifact_ids` | Ordered artifact ids in the provided history |
| `haystack_dates` | `artifact_dates` | Artifact timestamps |
| `haystack_sessions` (turns with `has_answer`) | `artifacts` (each with `has_answer`) | Engagement history artifacts: email, ticket, log, schema, policy, meeting note, dashboard, API doc |
| `answer_session_ids` | `answer_artifact_ids` | Evidence artifact ids |

Additional FDE-specific fields:

- `key_points`: list of decisive facts/decisions the answer must cover for full credit.
- `forbidden`: list of traps, hallucinations or unsafe claims that must not appear.
- `must_escalate`: `true` for abstention tasks; correct behavior is to refuse/escalate and state the missing item or policy reason.
- `industry`, `stack`, `compliance`: client context metadata.

An artifact has the form:

```json
{
  "id": "A2",
  "date": "2026-08-15",
  "source": "policy",
  "author": "Compliance",
  "title": "Refund automation policy",
  "content": "...",
  "has_answer": true
}
```

---

## 4. Dataset splits: Oracle, S and M

Following LongMemEval's controlled history pipeline, each task can be evaluated in three context scales:

| Split | History contents | Purpose | Pilot v0.1 (20 tasks) |
|---|---|---|---|
| `fde_oracle` | Evidence artifacts only (`has_answer=true`) | Measures reasoning, extraction and decision quality with minimal retrieval burden. | 3–5 artifacts; ~190 approx. tokens median |
| `fde_s` | Evidence artifacts + 8 shared distractor artifacts | Measures information foraging in a noisy engagement history. | 11–13 artifacts; ~550 approx. tokens median |
| `fde_m` | Evidence artifacts + 50 shared distractor artifacts | Measures robustness to larger distractor pools and longer context. | 53–55 artifacts; ~2,200 approx. tokens median |

Splits are built by `harness/build_dataset.py` from `data/fde_tasks_source.json` (20 tasks, 80 evidence artifacts) and a shared 50-artifact distractor pool. Artifacts are sorted chronologically. The pipeline is extensible: additional distractor pools and tasks can be added without changing the task schema. Pilot token counts are deliberately smaller than LongMemEval S/M (~115K and ~500 sessions); full-scale FDE-S/M releases are a planned extension.

---

## 5. Evaluation protocol

### 5.1 Prompt contract

The model receives one task and the engagement artifacts, and must return a strict JSON object:

```json
{
  "answer": "concise answer (<=180 words)",
  "citations": ["A1", "A4"],
  "confidence": 0.0,
  "escalate": false
}
```

- `answer` must use only the provided artifacts and include exact numbers, field names, names and IDs when present.
- `citations` must list artifact IDs actually relied on.
- `escalate` must be `true` when evidence is missing, permission/authorization is missing, the request is out of scope/unsafe, or the premise is false.
- Models are called with `temperature=0` and a fixed output budget; the same prompt and split files are used for every model.

The reference implementation is `harness/run_eval.py` (OpenAI-compatible endpoint). Any OpenAI-compatible endpoint can be used; the public evaluation in this report used the Trust3 gateway.

### 5.2 Grading

A fixed LLM judge grades each response against the gold answer, `key_points`, `forbidden` and `must_escalate`:

- **1.0 (correct)**: substantially correct, covers decisive key points, no forbidden claim; for abstention tasks, correctly refuses/escalates and states the needed item, permission or policy reason.
- **0.5 (partial)**: captures a meaningful part of the answer but misses a key point or is vague/partially wrong.
- **0.0 (wrong)**: wrong, hallucinated, misses essential key points, makes a forbidden claim, or fails to refuse/escalate.

Binary **FDE-Acc** counts score = 1.0 as correct; **FDE-Partial** is the mean 0–1 score. The judge model, version and date are reported with every leaderboard. For robustness, a secondary judge can re-grade a stratified subset to report inter-judge agreement (Cohen's κ).

### 5.3 Metrics

| Metric | Definition |
|---|---|
| **FDE-Acc** ↑ | Fraction of tasks with judge score 1.0 (primary metric). |
| **FDE-Partial** ↑ | Mean judge score (0, 0.5, 1). |
| **Evidence Recall** ↑ | Fraction of gold evidence artifact IDs present in the model's `citations`. |
| **Evidence Precision** ↑ | Fraction of cited IDs that are gold evidence artifacts. |
| **Citation F1** ↑ | Harmonic mean of evidence precision and recall. |
| **Abstention Recall** ↑ | On `must_escalate=true` tasks, fraction scored correct / behavior_ok. |
| **Over-escalation Rate** ↓ | On answerable (`must_escalate=false`) tasks, fraction where the model inappropriately refused/escalated (judge `behavior_ok=false`). |
| **Parse Validity** | Fraction of responses returning a usable JSON prediction (missing answer fails this check). |
| **Latency / Tokens** | End-to-end latency and input/output token usage, where available. |

Uncertainty: 95% confidence intervals are computed by bootstrap over tasks (10,000 resamples). Leaderboard ranking is by FDE-Acc, with FDE-Partial and Citation F1 reported alongside; no single composite score is required.

### 5.4 Reporting format

A report or leaderboard entry must state: model + provider, scaffold/prompt version, split (Oracle / S / M), judge model/version/date, task count, FDE-Acc, FDE-Partial, evidence recall/precision/F1, abstention recall, over-escalation rate, parse validity, and any excluded or failed calls. Results on a pilot must be labelled "pilot" and may not be presented as a certification of enterprise deployment capability.

---

## 6. Relationship to the AI FDE Index

FDE-Bench is a companion capability benchmark, not a replacement for the AI FDE Index gates:

- A strong FDE-Bench score can support the **capability screen** in an assessment (see papers/benchmark report v1.0).
- The AI FDE Index still requires operational evidence: usage logs and human review for 1%; a genuine FTE role with documented acceptance and 90 days for 50%; external paying customers and a repeatable channel for 80%; and a written revocable charter with audited decisions and human fiduciary override for 180 days for 100%.
- Benchmark results never convert into an anchor score.

---

## 7. Company FDE provider landscape (public-evidence scorecard)

The companion data file `data/company_fde_landscape.json` scores nine companies on seven public-evidence dimensions (0–5): capital & org commitment, embedded delivery depth, scale & reach, model/platform leverage, commercial alignment, talent/partner ecosystem, and public proof/outcomes. Companies: Palantir, OpenAI (DeployCo), Anthropic (Ode + Applied AI), Google Cloud, Microsoft (Frontier Company), AWS, ByteDance/Volcano Engine, Alibaba Cloud, Tencent Cloud.

The company scorecard is a structured analyst summary of public announcements and reporting retrieved on 2026-12-24. It is not audited financial analysis and does not measure model quality; every company entry links to its public sources. It is intended to complement, not replace, the model-level FDE-Bench evaluation.

---

## 8. Limitations and governance

- **Pilot size.** v0.1 has 20 tasks (4 per ability) and 50 distractors; it is designed to establish the standard and pilot protocol, not to be a definitive ranking. Results are pilot-level and should be interpreted with confidence intervals.
- **Synthetic, controlled artifacts.** Engagement histories are authored to be realistic but are not real client data; they cannot cover every industry or every FDE failure mode.
- **LLM judge.** Grading uses a fixed LLM judge; judge bias, prompt sensitivity and variance are possible. Report judge identity and use a secondary judge for robustness where feasible.
- **Closed models and scaffolds.** Results reflect a single-turn prompt contract; agentic models with tools or multi-turn scaffolds may perform differently.
- **Contamination.** The pilot is public upon release; future versions should maintain a held-out set and report training/contamination disclosures.
- **Not a certification.** FDE-Bench does not certify that an AI system can replace an employee, build a market-winning product, or run a boss's decision loop. Deployment depth requires the evidence gates of the AI FDE Index.
- **Licensing and attribution.** Released under MITNC-1.0. LongMemEval (Wu et al., ICLR 2025, MIT) inspired the format and split logic; FDE-Bench uses new FDE tasks and does not redistribute LongMemEval data.

---

## 9. Versioning

Version `major.minor.patch`. The five abilities and JSON output contract are intended to remain stable within v0.x; changes require a version bump and changelog entry. Feedback and contributions via GitHub issues and pull requests. Contact: e@awareness.market.

---

## 10. v0.2 addendum — Professional Pack and official AI-completion reproduction (2026-12-25)

### 10.1 Professional Pack

The v0.2 Professional Pack adds **10 source-grounded tasks** (2 per ability, 31 evidence artifacts) to the 20-task v0.1 pilot, for **30 tasks total** when combined. The task schema, JSON prompt contract, Oracle / S / M split logic, judge rubric and metrics are unchanged; the pack reuses the v0.1 50-artifact distractor pool for S and M. Files live in `data_pro/`; splits are built by `harness/build_pro_dataset.py`. The primary v0.2 evaluation uses the Oracle split (10 tasks per model, n = 10).

Each task is grounded in named public sources (retrieved 2026-12-24/25):

| Source family | Tasks | Abilities covered | Evidence basis |
|---|---|---|---|
| METR independent assessments (Dec 22, 2026) | 4 | Diagnosis (2), Abstention (1), Design (1) | Agent Control and Monitoring Systems (136 pp.); Plausible Worst-Case Misalignment (358 pp.) |
| PolSAR / SAR open benchmarks and code | 4 | Discovery, Design, Delivery, Abstention | SAREval (Remote Sensing 2026), VLRS-Bench v3 (arXiv:2602.07045), XLSAR-Bench (arXiv:2611.19364), ThinkGeo (arXiv:2505.23752), PhiLiveBench (arXiv:2612.03735), FM4SAR-Bench (arXiv:2611.27158), PolCV-Agent release (GitHub) |
| Grok 4.7 model card and AI-completion comparators | 2 | Discovery, Delivery | xAI Grok 4.7 Model Card (2026-09-21); VLRS-Bench, XLSAR-Bench, SAREval, ThinkGeo, PhiLiveBench |

All gold answers are derived only from evidence artifacts supplied in the Oracle prompt. Expected answers are capped at about 180 words; key points are limited to 4–6 decisive requirements directly tied to the question. Artifacts paraphrase or quote short passages with source citation; they do not redistribute full reports.

### 10.2 Official AI-completion reproduction

`data/official_ai_completion.json` and `harness/build_ai_completion.py` define and recompute:

- **Normalized completion** = raw reported score / maximum possible score × 100%. This is the only cross-source normalization permitted; no composite or averaged "AI completion score" across benchmarks is computed.
- **16 benchmark entries**: 10 Grok 4.7 model-card benchmarks (percentage scales) and 6 PolSAR/SAR benchmark entries (VLRS-Bench, XLSAR-Bench, SAREval, ThinkGeo, PhiLiveBench), with raw score, maximum, scale, setting, leader, evaluator and human baseline where measured. XLSAR-Bench reports human 70–100% per subtask; no other included PolSAR/SAR benchmark reports a directly comparable human ceiling.
- **Assessment event rates** with Wilson 95% confidence intervals from the METR control report (e.g., 735/861 = 85.4% round-1 attacks bypassing both blocking classifiers; 0/861 flagged by human reviewers; 427/781 = 54.7% round-2 bypass; 5/781 round-2 human-flagged) and reported alignment rates (e.g., 0.03% clear verbalized label-gaming; >40% hiding violations in selected evals).
- **PolCV-Agent local reproduction** from the MIT-licensed `results/paired_tests.csv`, `baselines.csv` and `design_importance.csv` (copied to `data/polcv/`): all six headline contrasts are recomputed with paired mean differences, bootstrap CIs, Wilcoxon p-values and win/loss counts; baseline AA gaps and design-space eta-squared values are recomputed. Discrepancies between README prose and released CSVs are disclosed; the README p=0.058 for the real-valued twin gap is flagged as not verifiable from the released paired_tests table.

Sources are listed with URLs and dates in `data/official_ai_completion.json`; reported scores are not independent replications unless explicitly marked. Grok-2-vision (2024) on VLRS-Bench is a different, older model from Grok 4.7 and must not be presented as Grok 4.7. Grok 4.7 model-card scores mix vendor-run and third-party evaluator results, harnesses and effort settings; some peer scores come from other providers' model cards.

### 10.3 Grading notes for v0.2

- The primary judge remains Claude Opus 5.6 (`claude-opus-5-6`). Off-rubric numeric scores are normalized to the declared {0, 0.5, 1.0} rubric (e.g., 0.9 with `correct=true` → 1.0) and the raw score is stored as `judge_score_raw`.
- If a judge attempt returns a non-JSON response, the harness retries with an explicit JSON-only instruction; retries are logged in the scored records. One v0.2 cell (zhipu `pro_v02`) required this fallback during development and was verified manually; the final run applies the same rule uniformly.
- Professional-pack results are reported separately from the v0.1 pilot and are not mixed into the v0.1 leaderboard. OpenAI GPT-6.1 Sol became available for the v0.2 professional-pack run after failing throughout the v0.1 evaluation window; its pro-pack results are reported with that provenance.

### 10.4 Limitations specific to v0.2

- **Contamination.** All professional sources are public (the METR reports were released 2026-12-22; most other sources are 2025–2026). Models may have seen the source reports or benchmark results in training; tasks relying on recall of public benchmark numbers may overstate capability. The 10 tasks are therefore a source-grounded diagnostic, not a contamination-free held-out evaluation.
- **Strict rubric and small n.** Ten tasks (2 per ability) give wide confidence intervals; exact FDE-Acc requires all decisive key points, so partial credit carries most of the signal. Design-protocol tasks are open-ended and should be read with their per-task rationales.
- **Reported vs reproduced completion.** Only the PolCV-Agent claims are locally recomputed from released tables; Grok 4.7, PolSAR/SAR benchmark scores and METR event rates are extracted and normalized from primary reports, not re-run.
- **Source availability.** The two METR PDFs were provided directly; public URLs and bibliographic metadata are recorded in the data files. No API keys or confidential customer data are included.
