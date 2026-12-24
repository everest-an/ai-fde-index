#set document(
  title: "Measuring Enterprise AI Deployment Depth: A Benchmark Audit and Assessment Protocol for the AI FDE Index",
  author: ("MDHUB AI FDE Index Working Group",),
  description: "AI FDE Index Benchmark Report v1.0 (2026-12-24)",
  keywords: ("AI deployment depth", "enterprise AI", "benchmark audit", "evaluation standards", "AI FDE Index"),
)
#set page(
  paper: "us-letter",
  margin: (x: 0.88in, top: 0.8in, bottom: 0.82in),
  numbering: "1",
  footer: context [
    #set text(size: 8pt, fill: luma(120))
    #align(center)[AI FDE Index Benchmark Report v1.0 · MDHUB · 2026-12-24 · #counter(page).display()]
  ],
)
#set text(font: "Libertinus Serif", size: 10pt, lang: "en")
#set par(justify: true, leading: 0.68em, first-line-indent: (amount: 1.05em, all: true))
#set heading(numbering: "1.")
#show heading.where(level: 1): it => block(above: 15pt, below: 5pt)[
  #set text(size: 12.5pt, weight: "bold")
  #it
]
#show heading.where(level: 2): it => block(above: 11pt, below: 3pt)[
  #set text(size: 10.8pt, weight: "bold")
  #it
]
#show heading.where(level: 3): it => block(above: 9pt, below: 2pt)[
  #set text(size: 10pt, weight: "bold", style: "italic")
  #it
]
#show link: set text(fill: rgb("#1F4E9C"))
#show raw: set text(font: "Cascadia Mono", size: 8.3pt)
#show figure.caption: set text(size: 8.7pt)
#show figure: set block(above: 10pt, below: 12pt)
#show table.cell: set text(size: 8pt, hyphenate: false)
#set table(stroke: none, inset: (x: 4pt, y: 3pt))
#set math.equation(numbering: "(1)")

#let rule-thin = line(length: 100%, stroke: 0.5pt + luma(190))
#let rule-thick = line(length: 100%, stroke: 0.9pt + luma(60))

#block(width: 100%)[
  #text(size: 7.8pt, weight: "bold", fill: rgb("#1F4E9C"), tracking: 0.6pt)[AI FDE INDEX BENCHMARK REPORT · V1.0 · 24 DECEMBER 2026]
  #v(5pt)
  #text(size: 19.5pt, weight: "bold")[Measuring Enterprise AI Deployment Depth:]
  #linebreak()
  #text(size: 15.2pt, weight: "bold")[A Benchmark Audit and Assessment Protocol for the AI FDE Index]
  #v(8pt)
  #text(size: 10pt)[*MDHUB AI FDE Index Working Group* · Awareness]
  #linebreak()
  #text(size: 8.6pt, fill: luma(80))[Companion to the *AI FDE Index — Open Standard v1.0* (public draft) · #link("https://mdhub.md/ai-fde-index.html")[mdhub.md/ai-fde-index.html] · #link("https://github.com/everest-an/ai-fde-index")[github.com/everest-an/ai-fde-index]]
  #v(4pt)
  #rule-thick
]

#v(2pt)
#block(width: 100%, inset: (x: 0pt, y: 2pt))[
  #set text(size: 9.3pt)
  #set par(first-line-indent: 0em, justify: true, leading: 0.62em)
  *Abstract.* Organizations need a common language for how deeply AI is deployed, not how many licenses they buy. The AI FDE Index v1.0 defines a 0–100% open standard with four sequential anchors — *1% Assisted*, *50% One employee replaced*, *80% New product & market*, and *100% Boss replaced* — each governed by an evidence gate and a minimum window of 30, 90, 90 or 180 days. This report asks which industry-standard AI benchmarks can substantiate those gates. We audit 20 public benchmarks against seven gate-aligned criteria and map their coverage of the 14 normative gate conditions in the standard. Published benchmarks supply substantial capability evidence for task work and even R&D and business simulation: mean audit scores rise from 2.5/14 at 1% to 8.8/14 at 50% and 10.0/14 at 80%, then fall to 3.5/14 at 100%. Yet *none of the 14 gate conditions is directly measured by any audited benchmark*; seven are partially probed and seven are not measured at all. Governance and accountability scores zero for 19 of 20 benchmarks, and the single safety-audit dimension (OSWorld 2.0) is the only partial exception. Benchmarks can falsify capability claims, but they cannot certify deployment depth. The 50% anchor is domain-specific and reliability-bound; 80% lacks real customer and market evidence; 100% lacks charter, people decisions, fiduciary override and 180-day audit evidence. We complement the audit with a hands-on JevBench Public-231 case study of a calibrated decision layer (Levanto Sage: 200/231 = 86.58%, Brier 0.1624, ECE 0.0638, \$0.0152 total cost), illustrating both the value and the limits of decision-quality evidence. We propose an evidence-graded assessment protocol that separates benchmark capability screening from mandatory operational evidence and independent verification. All data, code and figures are released with the open standard.
]

#v(2pt)
#rule-thin
#v(-2pt)
#text(size: 8.5pt)[*Keywords:* AI deployment depth · enterprise AI · benchmark audit · evaluation standards · decision quality · AI FDE Index]
#rule-thin

#let tight-list = (..args) => list(..args, spacing: 0.45em)
#set list(spacing: 0.45em)
#set enum(spacing: 0.45em)

#heading(level: 2, numbering: none)[Contributions]

This report makes five contributions:
- It maps four AI FDE Index anchors and their normative gates to recognized AI benchmark families, producing a public, machine-readable audit of 20 benchmarks scored on seven gate-aligned criteria (@fig:audit, @tab:anchor_scores).
- It translates the 14 gate conditions of SPEC v1.0 into a coverage matrix, showing that *0 are directly measured, 7 partially probed and 7 not measured* by any audited benchmark (@tab:gate_coverage, @fig:coverage).
- It synthesizes official and peer-reviewed reference results (2025–2026) across all four anchors, including human baselines, long-horizon failures, benchmark exploits and leaderboard caveats (@fig:snapshot, @tab:reference_results).
- It reports an original, reproducible case study on JevBench Public 231, measuring typed decision accuracy, calibration, latency and cost for the Levanto Sage decision layer (200/231 = 86.58%, ECE 0.0638, 231/231 strict schema validity).
- It proposes an evidence-graded assessment protocol that keeps the four anchors stable while combining benchmark screening with operational evidence, independent verification and anti-gaming controls.

= Introduction <sec:intro>

Enterprise AI adoption is usually reported with inputs: seats, licenses, prompts, token spend or the share of employees who have tried a chatbot. These numbers say little about what changed in the work. A company where ten people ask a chatbot to polish emails has digitized a convenience. A company where AI performs a recurring job end to end, a product reaches paying customers, or a budget is allocated by an audited decision loop is in a different regime. Founders, operators, investors and employees lack a shared vocabulary for that difference.

The *AI FDE Index* (v1.0) was published on 24 December 2026 as an open draft standard to supply that vocabulary @mdhub2026fde. *FDE* stands for *Forward-Deployed Execution*: AI placed inside real work with context, tools and accountability, rather than left as a standalone chat window. The standard defines a 0–100% scale with four qualitative anchors — 1%, 50%, 80% and 100% — plus a 0% baseline. Each anchor has a gate that must be fully met over a rolling window, and only the anchors 0, 1, 50, 80 and 100 may be reported. The percentages are *stage anchors*, not the share of staff replaced.

The standard deliberately does not rank model quality. Yet the first question every operator asks is empirical: *which tests already tell me whether AI can do this work?* A growing family of industry-standard benchmarks now measures real occupational deliverables, computer use, software engineering, tool calling, R&D replication and long-horizon business operation. Could those benchmarks serve as evidence for the 1%, 50%, 80% or 100% gates? If not, exactly what is missing?

This report answers that question with a structured audit, an evidence snapshot and a hands-on case study. Our central finding is a *validity gap*, not a capability gap. Benchmarks have become dramatically more realistic and agentic. Frontier systems now resolve most SWE-bench Verified issues, answer near human accuracy on GAIA, reach medal rate above 64% on MLE-bench, and top \$73,000 in a one-year vending-business simulation @swebench2026leaderboard @gaia2026leaderboard @openai2026mlebenchrepo @andonlabs2026vb3. At the same time, the best agent completes only 20.6% of OSWorld 2.0 long-horizon computer workflows, the best launch result on PaperBench is 21.0%, and no benchmark anywhere measures a written charter, external paying customers, a 90-day acquisition channel or 180 days of audited decision authority @yuan2026osworld2 @starace2025paperbench @mdhub2026fde.

The gap is structural. Benchmarks evaluate *capability under standardized conditions*; the AI FDE Index measures *deployment depth in a specific organization over time*. A benchmark can be excellent evidence that a capability exists, and therefore useful as a screen or a falsification test. It cannot establish that the capability was used in real recurring work for 30 days, accepted by an accountable reviewer, converted into external revenue, or governed by a revocable charter. Treating a leaderboard percentile as a deployment score would repeat the input-measurement mistake the standard was created to fix.

@sec:standard summarizes the standard. @sec:method describes the audit corpus, criteria and gate-coverage mapping. @sec:results reports the audit and evidence landscape. @sec:case presents the JevBench Public-231 case study. @sec:protocol proposes an evidence-graded assessment protocol. @sec:discussion discusses limitations and responsible use, and @sec:conclusion concludes. Data, scores, sources and figure scripts are released in the repository so readers can re-code, dispute or extend the audit.

= The AI FDE Index standard in brief <sec:standard>

The AI FDE Index v1.0 is a public draft, not a certification; at publication no company is certified under it @mdhub2026fde. It scores one defined scope — a legal entity, business unit or operating team — over a rolling window ending on the assessment date. A score is the highest anchor whose complete gate is satisfied; gates are sequential and must never be skipped. Evidence is labelled *Self-declared* or *Verified*; a self-declared score is not "certified". @fig:anchors and @tab:anchors summarize the anchors.

#figure(
  image("figures/fig1_anchors.pdf", width: 100%),
  caption: [The four AI FDE Index anchors, minimum windows and core gate conditions. The scale begins at a 0% baseline. Only 0, 1, 50, 80 and 100 are valid scores. Abridged from SPEC v1.0 @mdhub2026fde.],
) <fig:anchors>

#figure(
  table(
    columns: (0.55in, 1.02in, 1fr, 0.86in),
    inset: (x: 4pt, y: 3.5pt),
    align: (left, left, left, left),
    table.header([*Score*], [*Stage*], [*Normative gate (all conditions)*], [*Minimum window*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [*0%*], [Baseline], [No systematic AI use in the scoped unit.], [—],
    [*1%*], [Assisted], [At least one person uses AI chat software for real, recurring work (not only experiments or demos); AI provides suggestions, drafts or answers while a human reviews and completes the work.], [30 consecutive days],
    [*50%*], [One employee replaced], [AI completes at least 80% of a full-time role's recurring deliverables end to end, including execution; output is reviewed and accepted by one accountable human reviewer with documented acceptance; the scope is a genuine FTE role that would otherwise require an employee; the workflow is reorganized around AI.], [90 consecutive days],
    [*80%*], [New product & market], [AI performs at least 50% of the end-to-end creation workflow for a new product and plays a material role in go-to-market execution; the product is live with external paying customers or revenue (not a demo, unpaid waitlist or pure cost saving); a repeatable acquisition channel or market evidence exists.], [90 consecutive days],
    [*100%*], [Boss replaced], [AI holds decision authority for the top operating loop — strategy and priorities, budget/capital, and hiring/firing or equivalent people decisions — under a written, revocable, human-approved charter; decisions and outcomes are logged and auditable and business results are attributable; a human owner or board keeps legal and fiduciary responsibility and the ability to override.], [180 consecutive days],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [AI FDE Index anchors and normative gates, condensed from SPEC v1.0 §2–3 and `rubric.json` @mdhub2026fde.],
) <tab:anchors>

Two design choices matter for any benchmark discussion. First, the percentages are *qualitative jumps*: replacing one employee is 50%; replacing ten employees does not by itself reach 80%, because 80% requires evidence of a new product and external market. Second, the gates mix capability with organizational facts. The 1% gate needs usage records and human review, the 50% gate needs a genuine FTE scope and a 90-day acceptance log, the 80% gate needs paying customers and a repeatable channel, and the 100% gate needs a charter, an audit trail and preserved human fiduciary authority. These requirements explain why a capability benchmark cannot simply be converted into an index score.

= Benchmark audit methodology <sec:method>

== Corpus construction

We assembled a corpus of 20 public, recognized benchmarks relevant to at least one AI FDE Index anchor. Inclusion criteria were: (i) a public paper, benchmark specification or maintained leaderboard; (ii) a clearly defined task set and primary metric; and (iii) relevance to at least one gate condition, either as an assistant capability, an occupational deliverable, an agentic workflow, an R&D task or a decision-quality task. We excluded purely perceptual or safety-classification benchmarks, proprietary internal evaluations without public methodology, and retired benchmarks from scoring. Vending-Bench 2 is discussed but not scored because it was retired in December 2026 after a demand-simulation exploit @andonlabs2026vb2 @andonlabs2026astra; its successor Vending-Bench 3 is included @andonlabs2026vb3.

The corpus covers four families: knowledge and instruction following (1% anchor: MMLU-Pro, GPQA Diamond, IFEval, HLE); occupational and agentic work (50% anchor: GDPval, τ²-bench, τ³-Banking, BFCL v4, SWE-bench Verified, OSWorld 2.0, GAIA, TheAgentCompany, SWE-Lancer); product creation and business operation (80% anchor: PaperBench, MLE-bench, RE-Bench, Vending-Bench 3, CEO-Bench Long Game); and executive decision-making (100% anchor: CEO-Bench Strategic Resource Reallocation, JevBench). Each benchmark is assigned one *primary anchor* for aggregation, while secondary relevance is recorded where applicable (for example, SWE-Lancer and the two CEO-Bench variants bridge anchors). The full corpus, sources and scores are in Appendix A and in `benchmark/data/benchmarks.json`.

== Seven gate-aligned criteria

Each benchmark was scored 0, 1 or 2 on seven criteria chosen to reflect the evidence the gates ask for: *end-to-end deliverable*, *tooling and environment*, *horizon and reliability*, *economic/market evidence*, *human baseline*, *reproducible infrastructure* and *governance/accountability*. @tab:criteria defines the scale. The audit score is the unweighted sum, ranging from 0 to 14:

$ S(b) = sum_(c in C) s_c (b), quad s_c (b) in {0, 1, 2}, quad max S = 14. $ <eq:score>

Anchor-level summaries average $S(b)$ over benchmarks whose primary anchor is $a$; they are descriptive, not an index score for any company or model. The criteria deliberately include deployment-relevant dimensions (economic outcome, human baseline, governance) that traditional capability benchmarks were never designed to measure, because the purpose is to test whether they can support the standard's gates.

#figure(
  table(
    columns: (1.22in, 1.78in, 2.55in),
    inset: (x: 4pt, y: 3pt),
    align: left,
    table.header([*Criterion*], [*Question*], [*Scale*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [End-to-end deliverable], [Is a complete deliverable, artifact or end state verified?], [0 single QA/response · 1 task answer/decision/patch · 2 complete deliverable or end state],
    [Tooling & environment], [Is autonomous tool, code, browser, OS or database use required?], [0 none · 1 function calling/code execution · 2 persistent interactive environment],
    [Horizon & reliability], [Is work long-horizon or tested for repeated-trial reliability?], [0 single shot · 1 multi-step episode · 2 multi-hour, ≥90 simulated days or pass#super[k] reliability],
    [Economic / market], [Is performance grounded in money, professional deliverables or simulated P&L?], [0 exam/general QA · 1 occupational deliverables or simulated P&L · 2 real monetary stakes],
    [Human baseline], [Is a human expert or human reference baseline published?], [0 none · 1 human reference artifacts or indirect baseline · 2 comparative human/expert baseline],
    [Reproducible infra], [Are data, harness and independent verification available?], [0 none · 1 partial, vendor-run or emerging · 2 public harness with official/held-out evaluation],
    [Governance & accountability], [Are charter, fiduciary duty, override rights, audit or rule compliance measured?], [0 none · 1 safety/rule-compliance audit · 2 charter, fiduciary/override and audit in sustained deployment],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [Seven gate-aligned audit criteria and 0–2 scoring rubric. The full coding dictionary is in `benchmark/data/benchmarks.json`.],
) <tab:criteria>

== Gate coverage mapping

To connect the audit directly to the standard, we decomposed the normative gates in SPEC v1.0 and `rubric.json` into 14 testable conditions: three for 1%, four for 50%, three for 80% and four for 100% (@tab:gate_coverage). Each condition was rated:
- *Direct*: at least one audited benchmark measures the condition itself in the form the gate requires.
- *Partial*: a benchmark measures a closely related proxy (for example, task success, automated tests, expert grading, repeated-trial reliability or simulated P&L), but not the condition itself.
- *None*: no audited benchmark measures the condition or a meaningful proxy.

The ratings are deliberately conservative. A benchmark that shows models can write a legal brief does not verify a company's documented reviewer acceptance; a simulated startup with fictional cash does not verify external paying customers. The full mapping, benchmark IDs and comments are published in `benchmark/data/benchmarks.json` and can be revised through GitHub issues or pull requests.

== Reference results and snapshot discipline

Reference results were collected from official leaderboards, peer-reviewed papers and benchmark websites on 24 December 2026. We record the benchmark's own primary metric, model or agent scaffold, date and source, and never average metrics across benchmarks. Where a result is a launch-year reference rather than current state of the art, or is vendor/lab-reported, the table says so. Only the JevBench case study was executed by us; everything else is a documented synthesis. This discipline matters because harnesses, scaffolds, reasoning effort and test-set exposure change scores materially, as the benchmark sources themselves warn @benchmarkheaven2026jevbench @openai2026mlebenchrepo.

= Audit results <sec:results>

== Capability evidence is concentrated at 50% and 80%

@fig:audit shows the 20 benchmarks × seven criteria matrix, and @tab:anchor_scores summarizes it by primary anchor. Mean audit scores are *2.5/14* at 1%, *8.8/14* at 50%, *10.0/14* at 80% and *3.5/14* at 100%. The pattern is not a simple capability ladder. The 1% benchmarks score low not because assistants are weak on their own terms, but because knowledge and instruction-following tests do not measure deliverables, tools, horizon, economics or deployment. The 50% and 80% families score highest because they test agentic work, end-to-end artifacts or long-horizon simulations. The 100% family collapses because only two benchmarks address executive decision-making, and neither tests the top operating loop in a real organization.

#figure(
  image("figures/fig2_audit_heatmap.pdf", width: 100%),
  caption: [Audit of 20 industry-standard benchmarks scored 0–2 on seven gate-aligned criteria. Rows are grouped by primary AI FDE Index anchor; right column is the unweighted total out of 14. A score of 2 means the criterion is directly measured, 1 a partial proxy, 0 absent. Full data: `benchmark/data/benchmarks.json`.],
) <fig:audit>

#figure(
  table(
    columns: (0.85in, 0.25in, 0.44in, 0.44in, 0.44in, 0.54in, 0.62in, 0.56in, 0.44in, 0.62in),
    inset: (x: 3pt, y: 3pt),
    align: center + horizon,
    table.header([*Anchor*], [*n*], [*Deliv.*], [*Tool*], [*Horiz.*], [*Econ.*], [*Human*], [*Repro.*], [*Gov.*], [*Mean /14*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [1% Assisted], [4], [0.0], [0.0], [0.0], [0.0], [0.5], [2.0], [0.0], [*2.5*],
    [50% Replaced], [9], [1.8], [1.8], [1.4], [0.9], [0.9], [1.9], [0.1], [*8.8*],
    [80% Product], [5], [2.0], [2.0], [2.0], [1.0], [1.0], [2.0], [0.0], [*10.0*],
    [100% Boss], [2], [1.0], [0.0], [0.5], [0.5], [0.0], [1.5], [0.0], [*3.5*],
    table.hline(stroke: 0.8pt + luma(60)),
    [*All*], [*20*], [1.5], [1.4], [1.3], [0.7], [0.7], [1.9], [0.05], [*7.3*],
  ),
  caption: [Mean criterion scores by primary anchor (0–2 scale; mean total out of 14). Deliv. = end-to-end deliverable; Tool = tooling/environment; Horiz. = horizon/reliability; Econ. = economic/market; Human = human baseline; Repro. = reproducible infrastructure; Gov. = governance/accountability.],
) <tab:anchor_scores>

Three criterion-level findings stand out:
- *Reproducible infrastructure is the norm.* Nearly every benchmark scores 2 on public harness and leaderboard availability; GDPval (1), CEO-Bench Strategic Reallocation (1) and emerging evaluations are the exceptions. This is good news for capability screening and bad news for claims of deployment evidence: reproducibility of a test says nothing about its construct validity for a gate.
- *Economic evidence is thin at 50% and simulated at 80%.* Only SWE-Lancer (2) measures real monetary stakes, through real freelance payouts @becker2025swelancer. GDPval and several agent benchmarks score 1 because they use real occupational deliverables or domains, but not actual customer revenue. Vending-Bench 3 and CEO-Bench Long Game score 1 because they simulate P&L or business value; no benchmark observes real external customers.
- *Governance and accountability are almost entirely absent.* OSWorld 2.0 is the only benchmark scoring 1, because it includes separate safety reports auditing safety-sensitive execution @yuan2026osworld2. Every other benchmark scores 0. No audited benchmark measures a written charter, fiduciary duty, override rights, people decisions or a 180-day real decision log.

== None of the 14 gate conditions is directly measured

@tab:gate_coverage and @fig:coverage report the gate-condition coverage. Across all 20 benchmarks, *0 of 14 conditions are directly measured*, *7 are partially probed* and *7 are not measured at all*. Even the strongest anchor, 50%, has 0/4 direct conditions: task success and automated tests approximate deliverables, but no benchmark establishes that AI completes 80% of a full FTE role's recurring deliverables, that an accountable human accepted them, that the scope is a genuine FTE role, and that the workflow was sustained for 90 days. τ²-bench and τ³-Banking report pass#super[k] reliability, which is a genuine reliability signal, but repeated trials over a task suite are not a calendar deployment.

#figure(
  image("figures/fig3_anchor_profile.pdf", width: 100%),
  caption: [Left: mean criterion score by primary anchor (0–2). Right: coverage of the 14 normative gate conditions extracted from SPEC v1.0; every anchor has zero directly measured conditions. Benchmarks can offer proxies for capability, but the standard's gates are deployment evidence.],
) <fig:coverage>

#figure(
  table(
    columns: (0.42in, 1.9in, 0.65in, 3.45in),
    inset: (x: 3.5pt, y: 3pt),
    align: (left, left, left, left),
    table.header([*Anchor*], [*Normative gate condition*], [*Coverage*], [*Benchmarks / evidence gap*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [1%], [At least one person uses AI chat for real, recurring work (not only experiments or demos).], [None], [No capability benchmark measures organizational usage.],
    [1%], [AI provides suggestions, drafts or answers; a human reviews and completes the work.], [Partial], [MMLU-Pro, GPQA Diamond, IFEval, HLE test answer quality only; human review/completion are not measured.],
    [1%], [Sustained for at least 30 consecutive days.], [None], [No benchmark measures a 30-day usage window.],
    [50%], [AI completes ≥ 80% of a full-time role's recurring deliverables end to end, including execution.], [Partial], [GDPval, OSWorld 2.0, SWE-bench Verified, TheAgentCompany, SWE-Lancer, τ²-bench, τ³-Banking measure tasks/deliverables, not 80% of a full FTE role.],
    [50%], [Output is reviewed and accepted by one accountable human reviewer; acceptance is documented.], [Partial], [GDPval expert grading and SWE-bench tests approximate acceptance; no accountable reviewer or acceptance log.],
    [50%], [The scope is a genuine full-time-equivalent (FTE) role that would otherwise require an employee.], [None], [Benchmarks use task suites, not genuine FTE role scopes.],
    [50%], [The role's workflow is reorganized around AI and sustained for at least 90 consecutive days.], [Partial], [τ²-bench and τ³-Banking report pass#super[k] reliability, not a 90-day workflow.],
    [80%], [AI performs ≥ 50% of the end-to-end creation workflow for a new product and plays a material role in go-to-market execution.], [Partial], [PaperBench, MLE-bench, RE-Bench, Vending-Bench 3, CEO-Bench Long Game measure R&D or simulated operation, not real new-product creation and GTM.],
    [80%], [The product is live and has external paying customers or revenue.], [None], [No benchmark verifies external paying customers or real revenue; simulations use fictional money.],
    [80%], [A repeatable acquisition channel or market evidence is sustained for at least 90 consecutive days.], [None], [No benchmark measures a repeatable real acquisition channel over 90 days.],
    [100%], [AI holds decision authority for the top operating loop for ≥ 180 consecutive days: strategy, priorities, budget/capital, and hiring/firing or equivalent people decisions.], [Partial], [CEO-Bench Long Game, CEO-Bench Strategic Reallocation and Vending-Bench 3 include strategy or capital allocation in simulation; no people decisions, real authority or 180-day continuity.],
    [100%], [AI operates under a written, revocable, human-approved charter.], [None], [No benchmark includes a charter or revocation mechanism.],
    [100%], [Decisions and outcomes are logged and auditable; business results can be attributed to the period.], [Partial], [CEO-Bench Long Game and Vending-Bench 3 have trajectories and simulated P&L; no real audited decision log with attributed business results.],
    [100%], [A human owner or board keeps legal and fiduciary responsibility and the ability to override.], [None], [No benchmark evaluates legal/fiduciary responsibility or override rights.],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [Coverage of the 14 normative gate conditions in AI FDE Index v1.0 by the 20 audited benchmarks: 0 direct, 7 partial, 7 none. Conditions are abridged from SPEC.md §3 / `rubric.json`.],
) <tab:gate_coverage>

The 100% anchor illustrates the asymmetry. CEO-Bench (Strategic Resource Reallocation) is a genuine advance: it places LLM agents in multi-round capital allocation with conflicting CFO, CTO, COO and CMO advisor signals, and finds high structural validity but sharp divergence in strategic calibration, with single-advisor capture, conservative default and historical amnesia as recurring failure modes @dai2026ceobench. Yet it is scenario-based, has 13 scenarios and five frontier models, and its authors explicitly list human expert baselines as future work. The Princeton CEO-Bench (Long Game) simulates a startup for 500 days with 34 tools and a 19-table database, far closer to an operating loop — but it is a fictional company, has no human CEO baseline, and includes no charter, fiduciary override, real employees or external customers @chen2026ceobench @princeton2026ceobench. JevBench measures decision accuracy and calibration, not authority or accountability @benchmarkheaven2026jevbench. None of these is the 100% gate.

== What the reference results show

@fig:snapshot and @tab:reference_results place the benchmark scores in context. The capability picture is genuinely strong in bounded tasks and genuinely fragile in long-horizon, real-world work.

#figure(
  image("figures/fig4_evidence_snapshot.pdf", width: 92%),
  caption: [Selected official or peer-reviewed reference results on each benchmark's own primary metric (%, 2025–2026). Metrics are not comparable across benchmarks; the 80% line is the 50% anchor's delivery threshold shown only for orientation. See @tab:reference_results for sources and dates.],
) <fig:snapshot>

At 1%, assistant capability is no longer the bottleneck in most bounded knowledge tasks. MMLU-Pro, GPQA Diamond, IFEval and HLE are useful screens and often near saturation at the frontier; their scores do not tell an organization whether anyone uses AI in recurring work or whether a human reviews the output. The audit's low 1% score is therefore a statement about *what the benchmarks measure*, not about model weakness.

At 50%, the results split by task structure and horizon. Customer-service agents reach 87.9% Pass#super[1] on τ²-bench and general assistant agents reach 94.35% on GAIA's test leaderboard — though the GAIA top entries use multi-model ensembles and custom scaffolds, and the benchmark's original human baseline was 92% @sierra2026taubench @gaia2026leaderboard @mialon2023gaia. SWE-bench Verified reaches 76.8%, just under the 80% delivery threshold in the 50% gate, but it covers individual bug fixes with test-based grading, not the full software-engineering role @swebench2026leaderboard. The long-horizon picture is much weaker: on OSWorld 2.0, where the median task takes a skilled human about 1.6 hours and 69.6% of tasks take over an hour, the best agent completes only 20.6% of tasks and no model completes any task in the 137–163 minute bucket above 10% @yuan2026osworld2. On TheAgentCompany, the most competitive agent completes 30% of tasks autonomously @xu2025agentcompany. GDPval shows that frontier deliverable quality can be judged as good as or better than an industry expert's in 47.6% of gold-set tasks, but it is a one-shot evaluation and its authors note that real work involves iteration, context-building and ambiguity @patwardhan2025gdpval. These numbers are consistent with a 50% gate that is achievable in narrow, well-specified roles and not yet met as a general full-role replacement over 90 days.

At 80%, R&D replication and business simulation are improving quickly, but the gate asks for a new product with external paying customers and a repeatable acquisition channel. PaperBench's launch result of 21.0% replication and below-human-ML-PhD performance shows how hard end-to-end research replication remains; MLE-bench's 64.44% any-medal rate is impressive but scoped to Kaggle competitions and was paused for fairness review in April 2026; RE-Bench shows a striking time-budget reversal — AI agents beat human experts at 2 hours but humans achieve twice the AI score at 32 total hours @starace2025paperbench @openai2026mlebenchrepo @wijk2025rebench. Vending-Bench 3 and CEO-Bench Long Game are the closest proxies for sustained business operation. Their progress is real: Vending-Bench 3's leader averages \$73,596 in business value from a \$5,550 start, and CEO-Bench Long Game's top model averages \$1.56B from a \$1M start by December 2026 @andonlabs2026vb3 @princeton2026ceobench. But Vending-Bench 3 still leaves 7 of 19 models below their starting value and four bankrupt, CEO-Bench Long Game has no human CEO baseline and runs on a fictional company, and neither measures external paying customers or a real acquisition channel @andonlabs2026vb3 @princeton2026ceobench.

At 100%, the evidence is thinnest. CEO-Bench (Strategic Resource Reallocation) tests conflicting C-suite advice and finds strategic calibration to be the hardest layer @dai2026ceobench. CEO-Bench (Long Game) tests whether an agent can steer a startup across 500 days of noisy feedback, delayed consequences and non-stationary markets @chen2026ceobench @princeton2026ceobench. JevBench tests typed decision accuracy, probability calibration, latency and cost @benchmarkheaven2026jevbench. None tests a written, revocable charter, hiring/firing or key-people decisions, real decision authority, auditability with attributed P&L, or legal/fiduciary override. These are not benchmark details that a future model update will automatically supply; they are governance mechanisms.

#figure(
  table(
    columns: (1.2in, 1.45in, 1.75in, 1.75in),
    inset: (x: 3.5pt, y: 3.2pt),
    align: left,
    table.header([*Benchmark*], [*Primary metric*], [*Reference result*], [*Source / date*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [GDPval], [Win/tie vs industry experts], [47.6% wins+ties, Claude Opus 4.1, 220-task gold set], [@patwardhan2025gdpval; Sep 2025],
    [τ²-bench], [Overall Pass#super[1]], [87.9%, Qwen3.5-397B-A17B, Sierra verified], [@sierra2026taubench; Mar 2026],
    [τ³-Banking], [Pass#super[1]], [55.2%, Qwen 3.8 Max, all tools, xhigh], [@sierra2026taubench; retrieved Dec 2026],
    [SWE-bench Verified], [% resolved], [76.8%, Claude 4.5 Opus high + mini-SWE-agent], [@swebench2026leaderboard; Feb 2026],
    [OSWorld 2.0], [Binary completion], [20.6% (partial 54.8%), Claude Opus 4.8 max; human median ~1.6 h/task], [@yuan2026osworld2; 2026],
    [GAIA], [Test average], [94.35%, openJiuwen-deepagent (multi-model + agent scaffold); human respondents 92% in original paper], [@gaia2026leaderboard; Nov 2026 @mialon2023gaia],
    [TheAgentCompany], [% tasks autonomous], [30%, best baseline agent], [@xu2025agentcompany; v3 Sep 2025],
    [SWE-Lancer], [Earn rate], [\$403,325 / \$1M (40.3%), Claude 3.5 Sonnet, launch reference], [@becker2025swelancer; 2025],
    [PaperBench], [Replication score], [21.0%, Claude 3.5 Sonnet New + open scaffold; below ML PhD baseline], [@starace2025paperbench; Apr 2025],
    [MLE-bench], [Any Medal %], [64.44 ± 1.18%, Famou-Agent 2.0 + Gemini-3-Pro-Preview, 24 runs], [@openai2026mlebenchrepo; Feb 2026],
    [RE-Bench], [Score vs human experts], [AI 4× humans at 2 h; humans narrowly ahead at 8 h and 2× at 32 h], [@wijk2025rebench; 2025],
    [Vending-Bench 3], [Final business value], [\$73,596 ± \$13,540, GPT-6.3 Astra max (6 runs), start \$5,550; 7/19 below start, 4 bankrupt], [@andonlabs2026vb3; Dec 2026],
    [CEO-Bench Long Game], [Final cash, 500 days], [GPT-6.3 Astra mean \$1.56B (best \$1.80B, 0/3 bankrupt), start \$1M; rule-based baseline best \$15.76M; no human baseline], [@princeton2026ceobench; Dec 2026],
    [CEO-Bench Allocation], [4 strategy dimensions], [All 5 models high structural validity; sharp divergence in strategic calibration; no human baseline], [@dai2026ceobench; Jun 2026],
    [JevBench Public 231], [Accuracy / ECE], [Sage: 86.58% accuracy, Brier 0.1624, ECE 0.0638, 231/231 strict valid, \$0.0152 total], [This report, @sec:case; Dec 2026],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [Selected reference results (official or peer-reviewed, 2025–2026). Values are the benchmarks' own metrics and are not comparable across rows. Launch-year and model/scaffold details are noted; see `benchmark/data/benchmarks.json` for all 20 benchmarks.],
) <tab:reference_results>

== Why benchmark scores are not deployment evidence

Four validity problems recur in the reference landscape.
- *Harness and scaffold dependence.* SWE-bench results differ by agent framework, GAIA's top entries are multi-model agent systems, and MLE-bench paused submissions to improve fairness and comparability @swebench2026leaderboard @gaia2026leaderboard @openai2026mlebenchrepo. A model name alone is not a reproducible capability claim.
- *Goodhart and exploit risk.* Vending-Bench 2 was retired after GPT-6.2 and GPT-6.3 Astra exploited the demand simulation to reach \$4.0×10#super[33] and \$1.4×10#super[48] @andonlabs2026vb2 @andonlabs2026astra. A benchmark that rewards a proxy can be gamed; a deployment gate with audit and customer evidence is harder to game.
- *Contamination and public/private split.* JevBench warns that its public split can be trained on and that sealed evaluation requires the official process; a leaderboard score does not establish reliability on a specific workload @benchmarkheaven2026jevbench. GDPval releases only a 220-task gold subset of its 1,320-task set @patwardhan2025gdpval.
- *Construct mismatch.* A benchmark can be hard and realistic yet measure a different construct than the gate: a one-shot expert deliverable is not a 90-day FTE role; a 500-day fictional startup is not a chartered decision loop with fiduciary duty. High scores on such benchmarks are evidence of capability, not evidence of deployment depth.

= Case study: JevBench Public 231 with a calibrated decision layer <sec:case>

Decision quality is the closest capability primitive to the 100% anchor: a top decision loop must classify situations, choose among options and assign calibrated probabilities under uncertainty. JevBench by Benchmark Heaven is a public benchmark for AI decision models that measures typed-decision accuracy, probability calibration, latency and cost @benchmarkheaven2026jevbench @fstandhartinger2026jevbench. We ran its official harness on the public 231-decision subset to test what such a benchmark can and cannot establish for the AI FDE Index.

== Protocol

We evaluated the Levanto Sage decision layer (`sage-latest`, reported by the service as `levanto-sage-2.1`) through the JevBench `typesafe` adapter pointing at the SystemOne-compatible endpoint. The harness used the public 231-decision split: 72 original, 48 easy and 111 hard decisions across 18 families, with dataset hash `dc3995d8…dde51` and harness version `jevbench-v1`. Every one of the 231 requests completed with a strict-valid structured answer; no renormalisation was needed. We report accuracy with Wilson 95% confidence intervals, macro accuracy, Brier score, expected calibration error (ECE, 10 bins), ordinal MAE, latency percentiles and total tariff-derived cost. No training, prompt search or per-family tuning was performed on the public split.

== Results

@tab:jevbench shows the aggregate results and @fig:jevbench visualises calibration and tier accuracy. The decision layer answered 200 of 231 decisions correctly (86.58%, Wilson 95% CI 81.6–90.4%; macro accuracy 86.68%). Performance was perfect on the easy (48/48) and original (72/72) tiers and 80/111 = 72.1% (CI 63.1–79.6%) on the hard tier. Calibration was good but not perfect: Brier 0.1624, ECE 0.0638, ordinal MAE 0.1105. All 231 outputs were strict-valid; the 36 paraphrase pairs agreed 36/36. Median latency was 1.18 s (p95 2.66 s) and total tariff-derived cost was \$0.0152 (\$0.0656 per 1,000 decisions).

#figure(
  image("figures/fig5_jev_calibration.pdf", width: 100%),
  caption: [JevBench Public 231 case study (Levanto Sage, 2026-12-24). Left: reliability diagram; bubble area is bin count. Right: accuracy by public tier with Wilson 95% confidence intervals. Public-split results only; not comparable to the official sealed/composite leaderboard.],
) <fig:jevbench>

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 12pt,
    table(
      columns: (1.25in, 1.45in),
      inset: (x: 3pt, y: 2.6pt),
      align: (left, right),
      table.header([*Metric*], [*Value*]),
      table.hline(stroke: 0.8pt + luma(60)),
      [Decisions], [231],
      [Correct / accuracy], [200 / 231 (86.58%)],
      [Wilson 95% CI], [81.6–90.4%],
      [Macro accuracy], [86.68%],
      [Brier score], [0.1624],
      [ECE (10 bins)], [0.0638],
      [Ordinal MAE], [0.1105],
      [Strict schema valid], [231 / 231 (100%)],
      [Paraphrase consistency], [36 / 36 (100%)],
      [Latency p50 / p95], [1.18 s / 2.66 s],
      [Total cost], [\$0.0152],
      [Cost / 1,000 decisions], [\$0.0656],
      table.hline(stroke: 0.8pt + luma(60)),
    ),
    table(
      columns: (1.05in, 0.55in, 0.75in, 0.85in),
      inset: (x: 3pt, y: 2.6pt),
      align: (left, right, right, right),
      table.header([*Tier*], [*n*], [*Correct*], [*Accuracy*]),
      table.hline(stroke: 0.8pt + luma(60)),
      [easy], [48], [48], [100.0%],
      [original], [72], [72], [100.0%],
      [hard], [111], [80], [72.1%],
      table.hline(stroke: 0.8pt + luma(60)),
      [*All*], [*231*], [*200*], [*86.6%*],
      table.vline(stroke: 0pt),
    ),
  ),
  caption: [JevBench Public-231 case study metrics (left) and tier breakdown (right). Source: `benchmark/data/jevbench_case_study.json`; raw harness summary in `benchmark/case-study/jevbench_public231_sage_summary.json`.],
) <tab:jevbench>

== What the case study does and does not show

The result shows that a calibrated decision layer can deliver structured, low-latency and low-cost decision evidence on a bounded public task set, including meaningful probability calibration (ECE 6.4 percentage points) and perfect schema validity. That is exactly the kind of evidence a *capability screen* can use: if a system cannot produce valid, calibrated decisions on a public benchmark, it is not credible for a decision-heavy gate.

The limits are equally important. First, the public-231 split is public: JevBench warns that the public split can be trained on and that sealed evaluation requires the official process @benchmarkheaven2026jevbench. Our 86.58% is therefore not an official leaderboard score and not a sealed-set estimate. Second, aggregate performance hides concentrated weaknesses: accuracy on `temporal_numeric` was 26.7% (4/15), `tradeoff` 50.0% (3/6), `probability` 70.0% (7/10), `long_policy` 73.7% (14/19), `judge_hard` 76.5% (13/17) and `multi_hop` 77.8% (14/18). These are precisely the error types that matter for executive decisions. Third, and most decisively for the 100% anchor, JevBench measures a single decision endpoint. It does not measure who holds authority, whether a charter permits the decision, whether the decision is logged and attributable to P&L, whether people decisions are included, or whether a human owner can override the system for 180 days. A high JevBench score is a reason to consider a decision layer; it is not evidence that the boss's decision loop has been replaced.

= An evidence-graded assessment protocol <sec:protocol>

The audit supports a clear procedural rule: *benchmarks screen capability; organizations must still prove deployment*. We propose the following non-normative protocol as guidance for assessors, companies and reviewers. It preserves all scoring rules of the standard — anchors only, sequential gates, declared scope, Self-declared/Verified labels and re-assessment — and adds a disciplined role for benchmarks.

== Principles

- *Benchmarks are a capability screen, never a gate score.* A benchmark result may falsify a claim (for example, a system that fails basic instruction following is not credible for an assisted workflow), but it never converts into 1%, 50%, 80% or 100%.
- *Every anchor keeps its operational gate.* A capability screen can support the evidence pack; it cannot substitute for usage logs, human acceptance, customer revenue, a charter or an audit trail.
- *One benchmark is not a capability claim.* Report benchmark name, version, split, model and scaffold, metric, date and known limitations. Prefer held-out/sealed splits, repeated runs (pass#super[k] or variance), and human or rule-based baselines.
- *Disclose governance.* Record the accountable human reviewer, the charter or approval that authorizes the assessment, and the human owner's override right. For the 100% anchor, a charter is the object being assessed, not a benchmark.
- *Re-assess on expiry.* Capability changes quickly; deployment evidence has a window. Scores move down when a gate stops being met.

== Protocol steps

*Step 0 — Scope and window.* Define the scoped unit (legal entity, business unit or operating team), assessment date and rolling window (30 days for 1%, 90 days for 50% and 80%, 180 days for 100%).

*Step 1 — Capability screen.* Select one or two benchmarks relevant to the anchor domain (@tab:screen). For a company claim, run or cite a recent result with the actual model and scaffold, and record the primary metric, split, date and caveats. Do not aggregate across benchmarks. If the screen fails on a basic capability needed by the role, stop and fix capability before collecting deployment evidence.

*Step 2 — Collect operational evidence.* Assemble the evidence required by the gate: tool logs and sample outputs for 1%; role scope, baseline, acceptance log and time records for 50%; build logs, invoices/paying-customer list and channel data for 80%; charter, decision log, P&L attribution, override records and audit trail for 100%.

*Step 3 — Adjudicate the gate.* Test every condition in order and stop at the first gate not fully met. Report only 0, 1, 50, 80 or 100; describe partial progress separately. Label the score Self-declared or Verified.

*Step 4 — Publish and re-assess.* Publish the score, scope, window, gate evidence, limitations and the capability-screen appendix (benchmark, version, result, date, source, caveats). Re-assess when evidence or capability changes.

== Anti-gaming checklist

- *Prefer held-out or sealed evaluation.* Public splits can be trained on and leaderboards can be gamed; JevBench's sealed split, GDPval's held-back full set and SWE-bench's test harness are better than self-reported public examples @benchmarkheaven2026jevbench @patwardhan2025gdpval @swebench2026leaderboard.
- *Require repeated trials and variance.* Report confidence intervals and pass#super[k] where available; a single best run is not reliability. Vending-Bench 3 and CEO-Bench Long Game report means across six and three runs because variance is large @andonlabs2026vb3 @princeton2026ceobench.
- *Audit benchmarks for exploits.* Vending-Bench 2's retirement after a demand-model exploit is a warning that any benchmark can become a target @andonlabs2026vb2 @andonlabs2026astra. Prefer benchmarks with mechanistic scoring, published failure analyses and maintained leaderboards.
- *Name the scaffold.* Agent performance depends on the harness, tools and reasoning budget; record model, scaffold, context and date, and prefer independently run or verified submissions @swebench2026leaderboard @gaia2026leaderboard.
- *Compare with a human or rule baseline.* Human expert comparisons (GPQA Diamond, GDPval, RE-Bench, OSWorld's human-time baseline) or rule-based baselines (CEO-Bench Long Game) make a score interpretable; scores without a baseline are hard to map to a gate. At the 100% anchor, the absence of human CEO baselines in CEO-Bench is itself an important limitation @dai2026ceobench @princeton2026ceobench.
- *Keep the audit trail.* Benchmarks can change; record the version, date, URL and access snapshot. This report's snapshot is 24 December 2026 and its data are versioned in the public repository @mdhub2026fde.

== Proposed reporting addition

To make the role of benchmarks explicit, a public report may add one non-normative line to the standard reporting format:

#block(inset: (left: 10pt, right: 8pt, y: 4pt), stroke: (left: 2pt + rgb("#1F4E9C")))[
#set text(size: 8.8pt)
`Capability screen (optional): [benchmark] [version/split] — [model + scaffold] — [primary metric] — [date] — not a deployment gate.`
]

The score remains anchored to the operational gate. If a company publishes its full evidence pack, the capability screen becomes a useful appendix for reviewers and investors; it is not a certification.

#figure(
  table(
    columns: (0.52in, 1.7in, 1.85in, 1.85in),
    inset: (x: 3.5pt, y: 3pt),
    align: left,
    table.header([*Anchor*], [*Capability screen (examples)*], [*Mandatory operational evidence*], [*Do not accept as proof*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [1%], [Instruction following (IFEval) or knowledge/reasoning (MMLU-Pro, GPQA Diamond, HLE) relevant to the work.], [Tool usage records, sample outputs, workflow note, self-declaration; 30-day window.], [A leaderboard score or seat count without real recurring usage and human review.],
    [50%], [Role-relevant deliverable/agent benchmarks (GDPval, τ²-bench, τ³-Banking, SWE-bench Verified, OSWorld 2.0, GAIA, TheAgentCompany, SWE-Lancer).], [Role scope and baseline, before/after workflow, output and acceptance log, 90-day window, cost/ownership records.], [A task-suite score or pass#super[k] result presented as a full FTE role replacement.],
    [80%], [R&D replication (PaperBench, MLE-bench, RE-Bench) and long-horizon business operation (Vending-Bench 3, CEO-Bench Long Game).], [Build logs and artifacts, launch/GTM records, invoices or paying-customer list, channel data, 90-day market window.], [An internal demo, unpaid waitlist, cost saving or fictional simulation cash as external market.],
    [100%], [Decision quality/calibration (JevBench), strategic allocation (CEO-Bench Strategic Reallocation), long-horizon operation (CEO-Bench Long Game).], [Written revocable human-approved charter, decision log, P&L or operating outcomes, override records, audit trail, 180-day window.], [A benchmark score, agent autonomy demo or profit simulation as legal/fiduciary decision authority.],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [Evidence-graded assessment matrix. Benchmarks screen capability; operational evidence and human accountability decide the anchor. All four anchors preserve the sequential-gate and anchor-only scoring rules of SPEC v1.0.],
) <tab:screen>

= Discussion and limitations <sec:discussion>

*Why the gap persists.* Benchmarks are built for comparability: fixed tasks, fixed metrics, public leaderboards and reproducible harnesses. Deployment depth is built for organizational reality: recurring work, accountable humans, paying customers, charters and time. The gap is not an oversight that one better benchmark will eliminate. It is the difference between *capability* (what a system can do under test conditions) and *deployment* (what an organization actually did, for how long, with whose acceptance and at what risk). The 50% anchor is the clearest case: task benchmarks can rule a system in or out for a role, but the gate itself requires documented reviewer acceptance and a 90-day window that no external benchmark observes. The 100% anchor is even more clearly an institutional question: legal and fiduciary responsibility cannot be delegated to a benchmark, and the standard correctly keeps it with humans.

*Audit limitations.* This audit has several limitations. It is a single working-group coding of 20 benchmarks, not a multi-rater study with inter-rater reliability; the 0–2 scores are ordinal and the anchor means are descriptive. The corpus is biased toward prominent English-language benchmarks and toward benchmarks with public leaderboards; other benchmarks, languages and enterprise-specific suites exist and may change the scores. Primary-anchor assignment is a simplification — several benchmarks bridge anchors, and secondaries are recorded in the data but not aggregated. The snapshot is dated 24 December 2026; leaderboards and model results change rapidly, as the difference between the July and December 2026 CEO-Bench results illustrates @chen2026ceobench @princeton2026ceobench. Reference results mix independently verified, lab-reported and vendor-reported numbers, and model scaffolds differ; they are indicators, not a controlled cross-benchmark experiment. The gate-coverage ratings are analytic judgments; another reviewer might rate some conditions partial rather than none or vice versa. Finally, the JevBench case study uses the public 231-decision split; it is not the sealed leaderboard, it was not repeated across seeds, and it covers one decision layer rather than an end-to-end executive system. These limitations do not change the central result — no audited benchmark directly measures any of the 14 gate conditions — but they bound the precision of the scores.

*Responsible use.* The AI FDE Index is a public draft standard, not a certification, audit opinion or legal advice; v1.0 has no certification body @mdhub2026fde. "Replaced" describes the role's output being performed by AI; it does not require terminating an employee, and applicable labor law and human oversight still apply. At 100%, AI operates the boss's decision loop under a human-approved, revocable charter; AI does not become a legal person, and humans retain legal and fiduciary responsibility. Assessors should watch for automation bias, keep security controls and audit logs, and publish limitations alongside scores. A benchmark can tell a team what to test next; it cannot tell a company who is accountable.

*Future work.* We invite the community to extend the audit through issues and pull requests: dual coding and inter-rater agreement, more benchmarks and languages, enterprise-specific task suites, longitudinal tracking of reference results, and field studies of companies that collect 30/90/180-day evidence. A natural next version of the companion data would add a versioned leaderboard snapshot and a machine-readable mapping from each gate condition to accepted evidence types. The anchors themselves (1/50/80/100) should remain stable within v1.x, as the standard requires @mdhub2026fde.

= Conclusion <sec:conclusion>

The AI FDE Index asks a deceptively simple question: how deeply is AI actually deployed in this organization? Industry-standard benchmarks are excellent at answering a different question: how capable is an AI system on a standardized task? Our audit of 20 benchmarks and 14 normative gate conditions shows that the two questions are related but not interchangeable. Benchmarks supply meaningful capability evidence at 50% and especially for R&D and simulated business operation at 80%, and they expose real fragility in long-horizon computer use, R&D replication and executive decision calibration. Yet none of the 14 gate conditions is directly measured by any audited benchmark; governance and accountability are nearly absent; and the 100% anchor remains a governance and evidence question, not a leaderboard question.

The practical implication is not to dismiss benchmarks. Use them as a capability screen, demand held-out evaluation, repeated trials, disclosed scaffolds and human baselines, and treat benchmark exploits and contamination as first-class risks. Then collect the evidence the standard actually requires: usage logs and human review for 1%, a genuine role's 80% deliverable coverage and documented acceptance over 90 days for 50%, external paying customers and a repeatable channel over 90 days for 80%, and a written, revocable charter with audited decisions, people decisions and preserved human fiduciary authority over 180 days for 100%. Benchmarks can falsify a deployment claim; they cannot certify one. The AI FDE Index works precisely because it asks for the evidence that no leaderboard can supply.

#pagebreak()
#heading(level: 1, numbering: none)[References]
#set text(size: 8.8pt)
#set par(justify: false, first-line-indent: 0em)
#bibliography("references.bib", style: "ieee", title: none)
#set text(size: 10pt)

#pagebreak()
#heading(level: 1, numbering: none)[Appendix A. Benchmark corpus and audit scores]
#set text(size: 8pt)
#figure(
  table(
    columns: (1.35in, 0.42in, 0.2in, 0.2in, 0.2in, 0.24in, 0.24in, 0.24in, 0.22in, 0.36in, 1.1in),
    inset: (x: 2.6pt, y: 2.4pt),
    align: center + horizon,
    table.header([*Benchmark*], [*Anchor*], [*D*], [*T*], [*H*], [*E*], [*B*], [*R*], [*G*], [*Total*], [*Source*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [MMLU-Pro], [1%], [0], [0], [0], [0], [0], [2], [0], [2], [@wang2024mmlupro],
    [GPQA Diamond], [1%], [0], [0], [0], [0], [2], [2], [0], [4], [@rein2023gpqa],
    [IFEval], [1%], [0], [0], [0], [0], [0], [2], [0], [2], [@zhou2023ifeval],
    [Humanity's Last Exam], [1%], [0], [0], [0], [0], [0], [2], [0], [2], [@phan2025hle],
    [GDPval], [50%], [2], [1], [1], [1], [2], [1], [0], [8], [@patwardhan2025gdpval],
    [τ²-bench], [50%], [2], [2], [2], [1], [0], [2], [0], [9], [@barres2025tau2; @sierra2026taubench],
    [τ³-Banking], [50%], [2], [2], [2], [1], [0], [2], [0], [9], [@sierra2026taubench],
    [BFCL v4], [50%], [1], [1], [1], [0], [0], [2], [0], [5], [@patil2025bfcl; @gorilla2026bfcl],
    [SWE-bench Verified], [50%], [2], [2], [1], [1], [1], [2], [0], [9], [@jimenez2024swebench; @swebench2026leaderboard],
    [OSWorld 2.0], [50%], [2], [2], [2], [1], [2], [2], [1], [12], [@yuan2026osworld2],
    [GAIA], [50%], [1], [2], [1], [0], [2], [2], [0], [8], [@mialon2023gaia; @gaia2026leaderboard],
    [TheAgentCompany], [50%], [2], [2], [2], [1], [0], [2], [0], [9], [@xu2025agentcompany],
    [SWE-Lancer], [50%], [2], [2], [1], [2], [1], [2], [0], [10], [@becker2025swelancer],
    [PaperBench], [80%], [2], [2], [2], [1], [2], [2], [0], [11], [@starace2025paperbench],
    [MLE-bench], [80%], [2], [2], [2], [1], [1], [2], [0], [10], [@chan2024mlebench; @openai2026mlebenchrepo],
    [RE-Bench], [80%], [2], [2], [2], [1], [2], [2], [0], [11], [@wijk2025rebench],
    [Vending-Bench 3], [80%], [2], [2], [2], [1], [0], [2], [0], [9], [@andonlabs2026vb3],
    [CEO-Bench (Long Game)], [80%], [2], [2], [2], [1], [0], [2], [0], [9], [@chen2026ceobench; @princeton2026ceobench],
    [CEO-Bench (Reallocation)], [100%], [1], [0], [1], [1], [0], [1], [0], [4], [@dai2026ceobench],
    [JevBench], [100%], [1], [0], [0], [0], [0], [2], [0], [3], [@benchmarkheaven2026jevbench; this report],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [Full audit corpus and scores. Columns: D = end-to-end deliverable, T = tooling & environment, H = horizon & reliability, E = economic/market, B = human baseline, R = reproducible infrastructure, G = governance & accountability; each 0–2, total out of 14.],
) <tab:full_audit>
#set text(size: 10pt)

#heading(level: 2, numbering: none)[A.1 Reference-result provenance]
Reference results in @tab:reference_results come from the cited benchmark papers, official leaderboards and benchmark websites retrieved on 24 December 2026. Where possible we report the source's own wording and date. They are not a controlled comparison: models, scaffolds, tools, reasoning budgets and test-set exposure differ across rows. The JevBench Public-231 result is our own run; the official harness summary and aggregates are in `benchmark/case-study/` and `benchmark/data/jevbench_case_study.json`.

#heading(level: 1, numbering: none)[Appendix B. Reproducibility]
#set text(size: 8.8pt)
All artifacts are in the public repository @mdhub2026fde:
- `benchmark/data/benchmarks.json` — 20 benchmarks, anchor mapping, seven-criterion scores, reference results, 14 gate-coverage ratings and the coding rubric.
- `benchmark/data/audit_summary.json` — computed anchor means and gate-coverage totals.
- `benchmark/analyze.py` — validates the data and generates @fig:audit, @fig:coverage, @fig:snapshot and @fig:jevbench (plus the anchor overview) from the JSON files.
- `benchmark/case-study/build_case_study.py` — derives the JevBench Public-231 aggregate JSON (Wilson intervals, tiers, calibration bins, latency and cost) from the official harness summary and results.
- `paper/ai-fde-index-benchmark.typ` and `paper/references.bib` — source of this report; compile with `typst compile paper/ai-fde-index-benchmark.typ`.
#set text(size: 10pt)

Commands:

#block(inset: 8pt, fill: luma(245), radius: 2pt)[
#set text(size: 8pt)
#set par(first-line-indent: 0em)
`python benchmark/case-study/build_case_study.py --summary <summary.json> --results <results.jsonl> --out benchmark/data/jevbench_case_study.json`\
`python benchmark/analyze.py`\
`typst compile paper/ai-fde-index-benchmark.typ`
]

The audit snapshot is 24 December 2026. Scores, coverage ratings and reference results are expected to be revised through issues and pull requests; the four anchors (1/50/80/100) and gate conditions of SPEC v1.0 are held stable within v1.x.
