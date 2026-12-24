# AI FDE Index — Open Standard v1.0

**Status:** Public draft (v1.0.0) · **Published:** 2026-12-24  
**Publisher:** MDHUB (https://mdhub.md), a product from Awareness  
**Canonical page:** https://mdhub.md/ai-fde-index.html  
**Repository:** https://github.com/everest-an/ai-fde-index  
**License:** MIT + NO CLAUDE License (MITNC-1.0)

> A 0–100% open standard for how deeply AI is forward-deployed inside an organization: from chat assistance (1%) to replacing one employee (50%), to developing new products and winning markets (80%), to replacing the boss's decision loop (100%).

---

## 1. Purpose

The AI FDE Index gives founders, operators, teams and investors a common language for **AI deployment depth**. Most "AI adoption" claims measure licenses, prompts or enthusiasm. The AI FDE Index measures what changed in real work, output, products and decisions.

**FDE** stands for **Forward-Deployed Execution**: AI is placed inside the work with context, tools and accountability, rather than left as a standalone chat window. The term is independent of any job title or vendor program.

**What it measures:** the depth of AI deployment in one defined unit (team, business unit or company) over a stated period.

**What it does not measure:** model quality, funding, valuation, headcount, hype, or the legal personhood of an AI system.

**Status:** v1.0 is an open draft published by MDHUB for public comment. It is not a certification. At publication, no company is certified under this standard.

---

## 2. The four anchors

| Score | Stage | Definition |
|---|---|---|
| **0%** | Baseline | No systematic AI use in the scoped unit. |
| **1%** | Assisted | Employees use AI chat software to help ask questions and assist with everyday work. AI recommends; humans still do the work. |
| **50%** | One employee replaced | AI replaces one full employee role (one FTE function). AI completes the role's recurring deliverables end to end; the role is reorganized around AI, not merely sped up. |
| **80%** | New product & market | AI develops a new product and gains external market. AI performs the majority of product creation and go-to-market work; the product reaches external paying customers or revenue through a repeatable channel. |
| **100%** | Boss replaced | AI runs the top decision loop of the boss — strategy, priorities, capital/budget and key people — under a written charter, with auditable decisions and measurable business outcomes. Humans retain legal and fiduciary responsibility. |

**Percentages are stage anchors, not the share of employees replaced.** Replacing one employee is 50%. Replacing ten employees does not by itself reach 80% — 80% requires evidence of new product and market creation.

---

## 3. Gates and evidence

All conditions in a gate must be met. Evidence must cover the stated window ending on the assessment date.

### 1% — Assisted
**Gate**
- At least one person in scope uses AI chat software for real, recurring work (not only experiments or demos).
- AI provides suggestions, drafts or answers; a human reviews and completes the work.
- Sustained for **≥ 30 consecutive days**.

**Evidence:** tool usage records, sample work outputs, a short description of the workflow, and a self-declaration.

### 50% — One employee replaced
**Gate**
- AI completes **≥ 80% of a full-time role's recurring deliverables end to end** — including execution, not just drafting suggestions.
- Output is reviewed and accepted by **one accountable human reviewer**; acceptance is documented.
- The scope is a genuine full-time-equivalent (FTE) role that would otherwise require an employee — not a single task or occasional productivity boost.
- The role's workflow is reorganized around AI and sustained for **≥ 90 consecutive days**.

**Evidence:** role scope and baseline, before/after workflow, output and acceptance log, time period, and cost/ownership records.

### 80% — New product & market
**Gate**
- AI performs **≥ 50% of the end-to-end creation workflow** for a new product (for example research, design, build, content and QA) and plays a material role in go-to-market execution.
- The product is live and has **external paying customers or revenue** — not an internal demo, a waitlist without payment, or pure cost savings.
- There is a repeatable acquisition channel or market evidence, sustained for **≥ 90 consecutive days**.

**Evidence:** product build logs and artifacts, launch and go-to-market records, invoices or paying-customer list, acquisition channel data, and the market window.

### 100% — Boss replaced
**Gate**
- AI holds decision authority for the **top operating loop** of the scoped business or unit for **≥ 180 consecutive days**: setting strategy and priorities, allocating budget/capital, and hiring/firing or equivalent people decisions.
- AI operates under a **written, revocable, human-approved charter**.
- Decisions and outcomes are **logged and auditable**; business results (P&L or equivalent operating outcomes) can be attributed to the period.
- A human owner or board keeps **legal and fiduciary responsibility** and the ability to override.

"Boss" means the top operating decision-maker (founder, CEO, owner) or the equivalent decision role of the scoped unit. 100% describes an operating arrangement; it does not claim that AI becomes a legal person.

**Evidence:** charter, decision log, P&L or operating outcome data, override records, audit trail, and the 180-day window.

---

## 4. Scoring rules

1. **Anchors only.** Report **0%, 1%, 50%, 80% or 100%**. Do not average or interpolate into arbitrary numbers such as 73%.
2. **Sequential gates.** Pass every requirement of an anchor. Skip no gate. If a gate is partially met, report the last fully passed anchor and describe progress separately.
3. **Scope.** Score one defined scope: a legal entity, business unit or operating team. Always disclose the scope; a subsidiary's score does not automatically equal the group's score.
4. **Window.** Use a rolling window ending on the assessment date: **30 days** for 1%, **90 days** for 50% and 80%, **180 days** for 100%.
5. **Evidence label.** Use **Self-declared** (founder/team claim without independent review) or **Verified** (an independent reviewer checked the evidence). Do not call a self-declared score "certified".
6. **Re-assessment.** If a gate stops being met, the score moves down at the next assessment. Do not keep a stale score.

---

## 5. Assessment protocol

1. **Define scope and period** — legal entity / business unit / team; start and end dates.
2. **Collect evidence per gate** — logs, outputs, reviews, customer receipts, decision records.
3. **Score in order** — start at 0% and test each anchor gate; stop at the first gate not fully met.
4. **Label and disclose** — score, scope, window, evidence level, assessment date and limitations.
5. **Publish and re-assess** — update the score when the evidence changes.

---

## 6. Reporting format

A public report should contain:

```text
AI FDE Index: 50%
Scope: [company / business unit]
Window: 2026-09-01 to 2026-12-01
Evidence: Self-declared
Gate: AI completes 82% of [role] deliverables end to end; 92 consecutive days; human reviewer accepted 47/48 outputs.
Links: [evidence pack] [workflow notes]
Assessed by: [name / team] · Date: 2026-12-01
```

Machine-readable anchors and gates are in [`rubric.json`](./rubric.json).

---

## 7. Limitations and responsible use

- This is an open standard, not a certification, audit opinion or legal advice. There is no certification body for v1.0.
- "Replaced" describes the role's output being performed by AI; it does not require terminating an employee. Follow applicable labor law and keep human oversight where needed.
- 100% describes AI operating the boss's decision loop under a human-approved charter. AI does not become a legal person; humans remain accountable.
- Keep human review, security controls and audit logs. Watch for automation bias.
- Self-reported evidence can be incomplete or gamed. Independent verification should inspect logs, outputs and financial records rather than accept summaries.

---

## 8. Governance and versioning

- The standard is maintained in the public GitHub repository. Propose changes via Issues or Pull Requests.
- Versioning: `major.minor.patch`. The four anchors (1 / 50 / 80 / 100) are stable within v1.x. Clarifications are minor releases; changes to anchors or gates require a new major version.
- English is the canonical text; Chinese translation is provided for reference.
- Contact: e@awareness.market

---

## 9. Citation

Cite as:

> MDHUB (2026). *AI FDE Index — Open Standard v1.0*. https://mdhub.md/ai-fde-index.html

---

## 10. FAQ

**What is the AI FDE Index?**  
A 0–100% open standard for measuring how deeply AI is deployed in a company: chat assistance (1%), replacing one employee (50%), developing new products and gaining market (80%), and replacing the boss's decision loop (100%).

**What does FDE stand for?**  
Forward-Deployed Execution: AI placed inside real work with context, tools and accountability.

**Why 1%, 50%, 80% and 100%?**  
They mark four qualitative jumps in deployment depth: assisted work, replaced employee role, new product and market creation, and replaced top decision loop. They are stage anchors, not a percentage of staff replaced.

**Does 50% mean replacing half the company?**  
No. 50% means AI replaces one full employee role (one FTE function).

**Is 100% a claim that AI becomes a legal boss?**  
No. It means AI runs the boss's decision loop under a written, revocable, human-approved charter; legal and fiduciary responsibility stays with humans.

**Is this an official certification?**  
No. v1.0 is an open draft published by MDHUB. No certification body exists at publication.

**Can I use it for my company?**  
Yes. Define the scope, collect evidence, report the highest anchor whose gate is fully met, and label the evidence level.
