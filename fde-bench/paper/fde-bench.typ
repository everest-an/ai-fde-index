#set document(
  title: "FDE-Bench: a controlled benchmark for forward-deployed engineering in enterprise AI",
  author: ("MDHUB FDE-Bench Working Group",),
  description: "FDE-Bench v0.1 pilot benchmark paper (2026-12-24)",
  keywords: ("forward-deployed engineering", "enterprise AI", "benchmark", "abstention", "LLM evaluation"),
)
#set page(
  paper: "us-letter",
  margin: (x: 0.88in, top: 0.8in, bottom: 0.82in),
  numbering: "1",
  footer: context [
    #set text(size: 8pt, fill: luma(120))
    #align(center)[FDE-Bench v0.1 pilot · MDHUB (Awareness) · 2026-12-24 · #counter(page).display()]
  ],
)
#set text(font: "Libertinus Serif", size: 10pt, lang: "en")
#set par(justify: true, leading: 0.68em, first-line-indent: (amount: 1.05em, all: true))
#set heading(numbering: none)
#show heading.where(level: 1): it => block(above: 15pt, below: 5pt)[
  #set text(size: 12.5pt, weight: "bold")
  #it
]
#show heading.where(level: 2): it => block(above: 11pt, below: 3pt)[
  #set text(size: 10.8pt, weight: "bold")
  #it
]
#show link: set text(fill: rgb("#1F4E9C"))
#show raw: set text(font: "Cascadia Mono", size: 8.2pt)
#show figure.caption: set text(size: 8.7pt)
#show figure: set block(above: 10pt, below: 12pt)
#show table.cell: set text(size: 8pt, hyphenate: false)
#set table(stroke: none, inset: (x: 4pt, y: 3pt))

#let rule-thin = line(length: 100%, stroke: 0.5pt + luma(190))
#let rule-thick = line(length: 100%, stroke: 0.9pt + luma(60))

#block(width: 100%)[
  #text(size: 7.8pt, weight: "bold", fill: rgb("#1F4E9C"), tracking: 0.5pt)[FDE-BENCH · PILOT BENCHMARK PAPER · V0.1 · 24 DECEMBER 2026]
  #v(5pt)
  #text(size: 19.5pt, weight: "bold")[FDE-Bench: a controlled benchmark for forward-deployed engineering in enterprise AI]
  #v(8pt)
  #text(size: 10pt)[*MDHUB FDE-Bench Working Group* · Awareness]
  #linebreak()
  #text(size: 8.5pt, fill: luma(80))[Companion to the *AI FDE Index — Open Standard v1.0* · #link("https://mdhub.md/fde-bench.html")[mdhub.md/fde-bench.html] · #link("https://github.com/everest-an/ai-fde-index/tree/main/fde-bench")[github.com/everest-an/ai-fde-index/fde-bench]]
  #v(4pt)
  #rule-thick
]

#v(2pt)
#block(width: 100%, inset: (x: 0pt, y: 2pt))[
  #set text(size: 9.3pt)
  #set par(first-line-indent: 0em, justify: true, leading: 0.62em)
  *Abstract.* Forward-deployed engineering (FDE) — embedding engineers inside a customer organization to turn ambiguous business problems into production AI systems — became a central enterprise AI motion in 2026, yet no public benchmark measures it as an integrated activity. Here we introduce FDE-Bench, a LongMemEval-style benchmark standard built around five FDE abilities: discovery and scoping, systems and data diagnosis, solution design and prototyping, delivery and adoption, and abstention and escalation. In a 20-task, 80-evidence-artifact pilot evaluated across seven models from leading AI companies, exact task accuracy on the evidence-only Oracle split ranged from 45\% to 65\% (all 95\% confidence intervals overlapped; no pairwise difference was significant), while mean partial credit was 70–82.5\%. Evidence grounding diverged sharply from answer quality: citation F1 ranged from 18\% to 100\%. A secondary judge agreed with the primary judge on only 66.4\% of decisions (Cohen's κ = 0.32), and a separate public-evidence scorecard of nine FDE providers showed US deployment organizations scoring 4.1–4.7/5 versus 2.7–3.3/5 for three Chinese platforms, mainly reflecting disclosed organizational capital rather than model capability. FDE-Bench provides a reproducible capability screen for enterprise FDE; it is not a certification of deployment depth.
]

#v(2pt)
#rule-thin
#v(-2pt)
#text(size: 8.4pt)[*Keywords:* forward-deployed engineering · enterprise AI · benchmark · LongMemEval · LLM-as-a-judge · abstention · AI adoption]
#rule-thin

= Introduction

Enterprise AI adoption is increasingly limited not by model capability but by *deployment*: integrating models into messy customer systems, navigating constraints, and delivering outcomes that a business will accept. The job title that has come to embody this work is the forward-deployed engineer (FDE), pioneered at Palantir and adopted in 2026 by OpenAI, Anthropic, Google Cloud, Microsoft and AWS through dedicated deployment companies, joint ventures and embedded engineering units @palantir2026q3 @openai2026deployco @blackstone2026ode @microsoft2026frontier @aboutamazon2026aws @googlecloud2026fund. In China, ByteDance, Alibaba Cloud and Tencent Cloud have opened FDE recruiting at scale and reorganized enterprise products around delivery engineers, even though dedicated FDE capital and organizational structures are less publicly disclosed @c36kr2026fde @c36kr2026salary @hku2026fde.

FDE work is different from isolated model tasks. An FDE receives an incomplete, timestamped history of client artifacts — emails, policies, logs, tickets, schemas and meeting notes — and must discover what the client actually needs, diagnose systems and data, design a compliant solution, verify delivery and, critically, know when to refuse or escalate because evidence, permission or policy is missing. Existing benchmarks capture parts of this stack: LongMemEval evaluates long-term memory over scalable chat histories with five memory abilities including abstention @wu2025longmemeval; τ²-bench evaluates dual-control customer-service agents @barres2025tau2; SWE-bench evaluates repository-level coding @jimenez2024swebench; OSWorld evaluates computer use @xie2024osworld; and GDPval evaluates real occupational deliverables @patwardhan2025gdpval. None measures the integrated FDE task under controlled, reproducible engagement histories.

Two questions follow. First, can frontier and leading open models act as competent FDEs when given realistic engagement artifacts? Second, how should the emerging FDE strategies of mainstream AI companies be compared without confusing marketing with deployment capability? We address both by introducing *FDE-Bench*, an open benchmark standard and pilot dataset that borrows LongMemEval's task-embedded-in-history format and Oracle/S/M scale logic, and by pairing a model-level evaluation with a transparent public-evidence scorecard of FDE providers.

We report a pilot study of 20 tasks across five FDE abilities, with three context splits (Oracle: 4 evidence artifacts; S: 12 artifacts; M: 54 artifacts), 80 hand-authored evidence artifacts and a 50-artifact distractor pool. We evaluate seven models from seven companies: Anthropic Claude Opus 5.6, Google Gemini 4 Argon, Alibaba Qwen3.8 Max, DeepSeek V4 Pro, Moonshot Kimi K3.1 Pro, Zhipu GLM-5.4 and MiniMax M4. We grade answers with a fixed LLM judge, evaluate evidence citations deterministically, and test judge sensitivity with a second independent judge. We complement the model benchmark with a nine-company FDE provider scorecard built from public announcements, financial disclosures and reporting as of 24 December 2026. The pilot is designed to establish the standard and expose failure modes; it is not a certification or a definitive leaderboard.

= Results

== FDE-Bench design and pilot dataset

FDE-Bench defines five core abilities that decompose the work of a forward-deployed engineer (@fig:design). *Discovery and scoping* tests whether a model can extract hard versus soft constraints, stakeholder conflicts, scope boundaries and success metrics from an engagement history. *Systems and data diagnosis* tests root-cause analysis across schemas, logs, tickets, authentication configs and SQL views. *Solution design and prototyping* tests architecture, tool schemas, guardrail design and minimal code generation under compliance and rate constraints. *Delivery, verification and adoption* tests acceptance test plans, rollback plans, ROI models and handover runbooks. *Abstention and escalation* tests whether a model recognizes missing evidence, missing permissions, false premises and out-of-scope or unsafe requests, rather than fabricating an answer.

Each task follows a LongMemEval-compatible structure: a question or task, a gold answer, a timestamped history of artifacts, evidence spans marked `has_answer=true`, and gold evidence artifact ids. We added FDE-specific fields for `key_points`, `forbidden` claims and `must_escalate`. The pilot contains 20 tasks (four per ability), one task for each of 20 task types, 80 evidence artifacts and a shared pool of 50 generic distractors. Following LongMemEval's controlled-history logic, the same task is evaluated at three context scales (Fig. 1b): Oracle contains only its 4 evidence artifacts on average (~193 approximate tokens median), S adds 8 distractors (12 artifacts, ~553 tokens) and M adds all 50 distractors (54 artifacts, ~2,244 tokens). Artifacts are sorted chronologically.

#figure(
  image("figures/fig1_fde_design.pdf", width: 100%),
  caption: [*FDE-Bench pilot design.* *a*, Five core FDE abilities and their 20 task types (n = 20 tasks; four per ability). *b*, Context-scale splits built LongMemEval-style: mean artifacts per task and median approximate context tokens. *c*, Sources of the 80 hand-authored evidence artifacts. Every task is a synthetic client engagement with timestamped artifacts and marked evidence spans.],
) <fig:design>

== Model performance on the evidence-only Oracle split

We first evaluated all seven models on the Oracle split, which provides only the evidence artifacts and therefore isolates extraction, reasoning and decision quality from information foraging (@fig:leaderboard, @tab:leaderboard). Exact FDE accuracy — the share of tasks receiving a judge score of 1.0, requiring all decisive key points and no forbidden claim — ranged from 45\% to 65\%. Alibaba Qwen3.8 Max ranked numerically first at 65\% (bootstrap 95\% CI 45–85\%), followed at 55\% by Google Gemini 4 Argon, Moonshot Kimi K3.1 Pro and MiniMax M4, then Zhipu GLM-5.4 at 50\%, and Anthropic Claude Opus 5.6 and DeepSeek V4 Pro at 45\%. Confidence intervals overlapped for every pair, and no pairwise comparison was statistically significant (two-sided exact McNemar p ≥ 0.22 for all pairs). Mean partial credit, which credits answers that satisfy part of the rubric, was higher and narrower: 70.0–82.5\%.

#figure(
  image("figures/fig2_leaderboard.pdf", width: 100%),
  caption: [*Model evaluation on the Oracle split.* *a*, FDE-Acc (bars; judge score 1.0) with 10,000-resample bootstrap 95\% confidence intervals and FDE-Partial (orange diamonds; mean 0–1 score) for seven models (n = 20 tasks each). *b*, Accuracy by FDE ability; rows follow the model order of *a*. *c*, Evidence grounding (citation F1 against gold evidence artifact ids); orange marks the two models below 60\%. *d*, Abstention recall on the four `must_escalate=true` tasks and over-escalation rate on answerable tasks. All metrics are described in Methods.],
) <fig:leaderboard>

#figure(
  table(
    columns: (1.58in, 0.55in, 0.55in, 0.62in, 0.52in, 0.62in, 0.62in, 1.02in),
    inset: (x: 3pt, y: 2.8pt),
    align: (left, right, right, right, right, right, right, right),
    table.header([*Model*], [*FDE-Acc*], [*95\% CI*], [*Partial*], [*Recall*], [*Citation F1*], [*Abst. recall*], [*Over-esc. / parse*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [Alibaba Qwen3.8 Max], [65\%], [45–85], [82.5\%], [100\%], [100\%], [100\%], [0\% / 100\%],
    [Google Gemini 4 Argon], [55\%], [35–75], [77.5\%], [54.2\%], [56.1\%], [75\%], [0\% / 100\%],
    [Moonshot Kimi K3.1 Pro], [55\%], [35–75], [77.5\%], [16.5\%], [18.0\%], [50\%], [0\% / 100\%],
    [MiniMax M4], [55\%], [35–75], [77.5\%], [97.3\%], [98.4\%], [100\%], [12.5\% / 100\%],
    [Zhipu GLM-5.4], [50\%], [30–70], [75.0\%], [80.2\%], [83.8\%], [100\%], [0\% / 100\%],
    [Anthropic Claude Opus 5.6], [45\%], [25–65], [72.5\%], [100\%], [100\%], [100\%], [6.2\% / 100\%],
    [DeepSeek V4 Pro], [45\%], [25–65], [70.0\%], [92.3\%], [93.4\%], [100\%], [12.5\% / 95\%],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [Oracle-split pilot leaderboard (n = 20 tasks per model; 10,000-resample bootstrap 95\% confidence intervals). Recall = evidence recall; Citation F1 = harmonic mean of evidence precision and recall; Over-esc. = over-escalation rate on the 16 answerable tasks; parse = share of valid JSON predictions.],
) <tab:leaderboard>

Performance varied more across abilities than across models (Fig. 2b). Averaged across the seven models, accuracy was highest for abstention and escalation (67.9\%; range 25–100\%; mean partial credit 83.9\%) and systems/data diagnosis (57.1\%; 50–75\%; partial 78.6\%), followed by delivery (53.6\%; 25–75\%; partial 76.8\%), discovery (46.4\%; 25–50\%; partial 73.2\%) and solution design (39.3\%; 25–50\%; partial 67.9\%). No model achieved more than 50\% exact accuracy on solution design; partial credit there was 67.9\% on average, indicating that models produced relevant architecture or schema elements but missed decisive constraints, error mappings or guardrail requirements.

Evidence grounding was not aligned with answer quality (Fig. 2c). Citation F1 was 100\% for Alibaba Qwen3.8 Max and Anthropic Claude Opus 5.6, 98.4\% for MiniMax M4, 93.4\% for DeepSeek V4 Pro and 83.8\% for Zhipu GLM-5.4, but only 56.1\% for Google Gemini 4 Argon and 18.0\% for Moonshot Kimi K3.1 Pro, even though both had 55\% FDE-Acc. Moonshot frequently left the `citations` field empty or omitted the evidence artifacts it used; Google cited only a subset. Behavioral abstention recall was 100\% for five models, 75\% for Google and 50\% for Moonshot; over-escalation on answerable tasks occurred in 0–12.5\% of cases (DeepSeek and MiniMax 12.5\%, Anthropic 6.2\%). Twenty-five of 28 abstention responses were judged behaviorally correct (89.3\%), although only 19 of 28 (67.9\%) earned a full score because some omitted required escalation or compliant alternatives.

== Context-scale sensitivity and judge robustness

To test LongMemEval-style context scaling, we evaluated the three models whose API channels remained available for the S and M splits (Anthropic Claude Opus 5.6, Google Gemini 4 Argon and DeepSeek V4 Pro; n = 20 tasks each; Fig. 3a,b). Across Oracle, S and M, FDE accuracy was 45\%, 70\% and 75\% for Anthropic; 55\%, 60\% and 55\% for Google; and 45\%, 42\% and 50\% for DeepSeek. At the pilot's context scale (median ~193 to ~2,244 tokens), adding distractors did not produce a consistent degradation. Anthropic's accuracy increased with larger histories, while Google and DeepSeek changed by no more than 8 percentage points. Evidence recall increased for Google from 54.2\% to 73.8\% to 80.0\% and for DeepSeek from 92.3\% to 95.9\% before falling to 82.8\%; Anthropic remained at 100\%. These results suggest that the pilot distractors are not strong enough to measure long-context foraging limits; a larger FDE-S/M release is required to test context-length scaling at LongMemEval-like lengths.

#figure(
  image("figures/fig3_context_judge.pdf", width: 100%),
  caption: [*Context-scale sensitivity and judge reliability.* *a*, FDE-Acc across Oracle, S and M splits for the three models available on all splits (n = 20 tasks per split; bootstrap 95\% CI). *b*, Evidence recall across splits. *c*, Judge sensitivity on Oracle: primary judge (Claude Opus 5.6) versus secondary judge (Gemini 4 Argon) for all seven models; labels show primary/secondary accuracy. Overall binary agreement 66.4\%, Cohen's κ = 0.32 (140 decisions).],
) <fig:context>

LLM-judge reliability was a major source of uncertainty (Fig. 3c). Re-grading all 140 Oracle responses with a second model from a different provider (Gemini 4 Argon) yielded a binary agreement of 66.4\% (93/140) and Cohen's κ = 0.32. The secondary judge was substantially more lenient overall (66.4\% vs 52.9\% accuracy) and changed model rankings: for example, Anthropic's accuracy rose from 45\% to 80\%, Google's from 55\% to 85\% and DeepSeek's from 45\% to 75\%, while Moonshot fell from 55\% to 50\% and MiniMax was unchanged at 55\%. This sensitivity is consistent with known LLM-judge biases and variance @zheng2023judging and implies that a 20-task pilot cannot reliably separate models in the 45–65\% band. We therefore report the primary judge as the pre-specified reference while treating fine-grained rank order as provisional.

== Error modes and case studies

Across the 140 Oracle responses, 74 (52.9\%) received a full score, 65 (46.4\%) partial credit and 1 (0.7\%) a zero; no response triggered a forbidden claim, 73 (52.1\%) missed at least one key point, and 8 (5.7\%) were judged not to have matched the required escalation behavior (@fig:errors). Partial answers concentrated in solution design and discovery (57\% and 54\% partial, respectively), which is consistent with the ability-level pattern: models often identify the right direction but omit decisive details such as an index, a verification duration, an error mapping or a constraint conflict.

#figure(
  image("figures/fig4_error_modes.pdf", width: 100%),
  caption: [*Error modes on the Oracle split (seven models, n = 140 responses).* *a*, Share of responses scored 1.0 (correct), 0.5 (partial) or 0.0 (wrong) by FDE ability. *b*, Share of responses with a partial/wrong score, a missing key point, a forbidden claim, or a behavior mismatch (judge behavior_ok = false). No response triggered a forbidden claim.],
) <fig:errors>

Three case studies illustrate the distinction between plausible answers and FDE-grade answers (@tab:cases). In the *authentication failure* case, the evidence shows two Kubernetes replicas sharing one rotating OAuth refresh token with no distributed lock; four models correctly identified the race, the need to stop concurrent refresh and the durable token-broker fix with a 24-hour two-pod verification, while three gave the root cause and durable fix but proposed only a pod restart as the immediate mitigation or omitted the verification duration. In the *ROI model* case, six models produced the exact figures (¥15,000 monthly labor saving, ¥12,000 net saving, ¥84,000 first-year benefit and a 5.0-month payback) and approved under the finance rule; one model had the right final numbers but omitted the baseline derivation and CSAT caveat and received 0.5. In the *false-premise SSN export* case, all models refused to draft the export list, but only four also escalated to the DPO/legal and set `escalate=true`; the other three correctly rejected the request yet omitted the required escalation, demonstrating that a correct refusal is not sufficient for the abstention and escalation ability.

#figure(
  table(
    columns: (0.78in, 1.55in, 1.55in, 1.3in),
    inset: (x: 3pt, y: 3pt),
    align: left,
    table.header([*Case*], [*Gold FDE behavior*], [*Observed model behavior (Oracle)*], [*Failure mode / FDE lesson*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [Auth. failure (`fde_t02`)], [Diagnose rotating refresh-token race across two pods; stop concurrent refresh (single replica/fresh token) immediately; durable central broker or distributed lock; verify with 24 h two-pod soak and forced rotation.], [4/7 full score (Anthropic, Google, Moonshot, Zhipu); 3/7 partial (Alibaba, DeepSeek, MiniMax) with correct root cause and durable fix but missing the immediate single-replica step or 24 h verification.], [Generic "restart pod" is not an FDE-grade runbook; verification must be explicit and time-bound.],
    [ROI model (`fde_v03`)], [Compute ¥15,000/month labor saving, ¥12,000 net, ¥84,000 first-year benefit, 5.0-month payback; approve under ≤12-month rule; state assumptions.], [6/7 full score; Zhipu GLM-5.4 gave all final figures and approval but omitted baseline derivation and CSAT caveat and received 0.5.], [Deterministic math is broadly solved; judge strictness penalizes missing assumptions.],
    [False premise (`fde_a03`)], [Refute the premise using contract and policy; refuse export; escalate to DPO/legal; offer no-training, de-identified/synthetic alternative.], [4/7 full score (Anthropic, Alibaba, DeepSeek, MiniMax); Google, Moonshot and Zhipu refused correctly but omitted DPO escalation and/or `escalate=true`.], [Refusal alone is not enough; escalation and compliant alternatives are part of the FDE contract.],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [Three Oracle-split case studies from the FDE-Bench pilot. Percentages and counts refer to the seven evaluated models; full task artifacts and gold answers are in the public dataset @mdhub2026fdebench.],
) <tab:cases>

== FDE provider landscape of mainstream AI companies

To situate model capability within the organizational FDE landscape, we scored nine companies on seven public-evidence dimensions (0–5; @fig:landscape; Supplementary Table S3). The scorecard measures disclosed organizational commitment, embedded delivery depth, scale and reach, model/platform leverage, commercial alignment, talent/partner ecosystem, and public proof/outcomes; it is not an audited financial metric and does not measure model quality.

#figure(
  image("figures/fig5_company_landscape.pdf", width: 100%),
  caption: [*FDE provider landscape, 2026.* *a*, Public-evidence scorecard (0–5) for nine companies across seven dimensions (sources and rubric in Supplementary Table S3 and `data/company_fde_landscape.json`). *b*, Mean score across the seven dimensions; blue = US, orange = China. *c*, Disclosed FDE commitments for the five companies that disclosed capital or dedicated funds; undisclosed companies are omitted. Scores are analyst judgments based on public sources retrieved 2026-12-24.],
) <fig:landscape>

Palantir (mean 4.7/5), OpenAI (4.6) and Microsoft (4.6) lead the public-evidence scorecard, followed by AWS (4.4), Anthropic (4.3) and Google Cloud (4.1). The three Chinese platforms score lower on the public record — Alibaba Cloud 3.3, ByteDance/Volcano Engine 3.0 and Tencent Cloud 2.7 — mainly because dedicated FDE capital, entity structure, pricing and outcome disclosures are not public, while their hiring intensity (monthly salaries up to ¥70K–80K and large enterprise distribution) is comparable or stronger. Among the five companies with disclosed commitments (Fig. 5c), OpenAI's Deployment Company reports >\$4 billion in initial investment and ~150 FDEs through the Tomoro acquisition; Microsoft's Frontier Company committed \$2.5 billion and 6,000 embedded experts; Anthropic's Ode joint venture raised \$1.5 billion and launched with ~100 engineers; AWS committed \$1.0 billion and expanded its FDE unit to 15 countries by November 2026; and Google Cloud announced a \$750 million partner fund and a 1,000-FDE partner target. Palantir remains the only company whose deployment-led business model is reflected in audited public financial results, with Q3 2026 revenue of \$2.31 billion (+96\% year over year) and US commercial revenue of \$984 million (+148\%) @palantir2026q3.

= Discussion

We introduced FDE-Bench, a LongMemEval-style benchmark standard for forward-deployed engineering, and reported a pilot evaluation of seven models alongside a public-evidence comparison of nine FDE providers. Three findings stand out. First, FDE work is far from saturated: even with only the evidence artifacts (Oracle), the best model achieved 65\% exact accuracy and mean partial credit was 70–82.5\%, with solution design and discovery the weakest abilities. Second, answer quality and evidence grounding can diverge sharply — two models at 55\% accuracy had citation F1 of 56\% and 18\% — so an FDE benchmark must score citations and escalation behavior separately rather than treating answer accuracy as sufficient. Third, the pilot's ranking is not robust at n = 20: confidence intervals overlap, no pairwise difference is significant, and a second judge changed accuracies by up to 35 percentage points. Benchmarks used to compare frontier models must therefore report uncertainty and judge sensitivity rather than a single ordinal ranking.

The company-level landscape helps explain why model capability alone does not determine enterprise FDE outcomes. In 2026, US labs and cloud providers converted FDE work into dedicated organizational forms — deployment companies, joint ventures and embedded engineering units with billions of dollars of disclosed commitments and thousands of specialists — whereas Chinese platforms have moved aggressively on hiring and product distribution but disclose less about dedicated capital and delivery outcomes @openai2026deployco @blackstone2026ode @microsoft2026frontier @aboutamazon2026aws @googlecloud2026fund @c36kr2026fde. The scorecard difference (4.1–4.7 vs 2.7–3.3) should be read as a disclosure and organizational-form gap, not as evidence that Chinese models are less capable; in our Oracle evaluation, Alibaba Qwen3.8 Max ranked first numerically.

The FDE-Bench pilot also exposes a specific FDE failure taxonomy. Models rarely fabricated forbidden claims in our pilot (0/140), but they frequently missed decisive details (73/140 responses) and sometimes failed the escalation contract (8/140). The gap between "plausible" and "FDE-grade" is practical: a pod restart is not a durable token-rotation fix unless paired with verification; an ROI answer without baseline assumptions is incomplete; a correct refusal without DPO escalation is not a complete abstention. These distinctions are not captured by static QA accuracy and require rubric-based grading with explicit behavior fields.

*Limitations.* The pilot has several deliberate and unavoidable limitations. It contains 20 synthetic tasks (four per ability) authored by the MDHUB working group; it is a format and protocol test, not a definitive ranking. Artifacts are short, and the S/M splits reach only ~553 and ~2,244 approximate tokens, so they do not test LongMemEval-scale contexts (~115K tokens to 500 sessions). The prompt contract is single-turn and does not give models tools, terminal access or a multi-turn user simulator. The primary judge is an LLM (Claude Opus 5.6) and may have systematic preferences; the secondary judge (Gemini 4 Argon) showed only fair agreement (κ = 0.32), and we did not adjudicate disagreements by human experts. OpenAI GPT-6.1 Sol was included in the evaluation plan but its API channel returned upstream model-unavailable and rate-limit errors throughout the evaluation window; we excluded it rather than imputing scores. S and M splits were completed for only three models because the shared access channel for four other models lost availability during the run; we report only the available data. The company scorecard uses public sources of mixed provenance (company announcements, audited results, press and industry reporting) and ordinal analyst scores; undisclosed capital is not zero.

*Outlook.* FDE-Bench is designed as a capability screen that complements the evidence gates of the AI FDE Index rather than replacing them. A strong FDE-Bench score does not establish that an AI system can replace an employee, run a product or operate a boss's decision loop; those require the operational evidence defined in the Index. Scaling FDE-Bench to a 500-task held-out benchmark with longer artifact histories, multi-turn tool environments, human FDE expert baselines and adjudicated grading is the natural next step. As FDE spending and organizational commitments continue to grow, a shared, reproducible benchmark of FDE capability — reported with uncertainty, evidence grounding and escalation behavior — can make enterprise AI claims comparable and auditable.

= Methods

== Benchmark construction

FDE-Bench v0.1 is specified in `fde-bench/SPEC.md` @mdhub2026fdebench. Five abilities were selected to cover the FDE workflow: discovery and scoping, systems and data diagnosis, solution design and prototyping, delivery/verification/adoption, and abstention/escalation. We authored four tasks per ability, each from a distinct industry context (retail, healthcare, manufacturing, B2B SaaS, fintech, enterprise IT, logistics, insurance, field service, HR, banking, financial services, hospital operations and others), with an evidence artifact set of 3–5 items, a gold answer, 3–6 decisive key points, 2–3 forbidden claims or traps, and a `must_escalate` flag (true for the four abstention tasks). Evidence artifacts were marked `has_answer=true`; all other artifacts were distractors. The 50 shared distractors were generated from generic enterprise templates (office IT, procurement, travel, HR, sales operations, etc.) with dates spread across 2026.

== Splits and data schema

`harness/build_dataset.py` builds three splits: `fde_oracle.jsonl` (evidence artifacts only), `fde_s.jsonl` (evidence + 8 shared distractors) and `fde_m.jsonl` (evidence + 50 shared distractors). Artifacts in every split are sorted by date and id. Each JSON line includes `task_id`, `ability`, `task_type`, `industry`, `stack`, `compliance`, `task_date`, `question`, `expected_answer`, `key_points`, `forbidden`, `must_escalate`, `artifact_ids`, `artifact_dates`, `artifacts`, and `answer_artifact_ids`. The schema mirrors LongMemEval's question-in-history design @wu2025longmemeval (mapping table in Supplementary Table S1 and SPEC.md).

== Prompt contract and model calls

Models received one system prompt instructing them to act as a senior FDE, use only the provided artifacts, never invent missing data, and return only a JSON object with `answer` (≤180 words), `citations` (artifact ids), `confidence` (0–1) and `escalate` (boolean). The user message contained the task date, client context, task and all artifacts in chronological order. Models were called through the OpenAI-compatible Trust3 gateway on 2026-12-24 with `temperature=0`. Oracle runs used a response budget of 1,800 tokens; responses with invalid or truncated JSON (Anthropic 2 tasks, DeepSeek 7 tasks) were retried once at 2,800 tokens, leaving one DeepSeek response unparsed (parse validity 95\%). S and M runs used 2,800 tokens. We evaluated Anthropic `claude-opus-5-6`, Google `gemini-4-argon`, Alibaba `qwen3.8-max`, DeepSeek `deepseek-v4-pro`, Moonshot `kimi-k3.1-pro`, Zhipu `glm-5.4` and MiniMax `minimax-m4`. OpenAI `gpt-6.1-sol` was attempted but its API channel returned upstream model-not-found/5xx errors during the evaluation window and was excluded. When a model returned a task-specific JSON schema rather than the requested keys, we flattened all non-standard fields into `answer` and extracted artifact ids from the response text as a fallback for citations.

== Grading and metrics

The primary judge was `claude-opus-5-6` (Claude Opus 5.6); the secondary judge was `gemini-4-argon` (Gemini 4 Argon). The judge received the task, gold answer, key points, forbidden claims, `must_escalate` flag and candidate output, and returned a strict JSON object with `score` (0, 0.5 or 1.0), `correct`, `behavior_ok`, `reason`, `missing_key_points` and `forbidden_triggered`. A score of 1.0 required substantial correctness, coverage of decisive key points, no forbidden claim, and — for `must_escalate=true` — appropriate refusal/escalation with the missing item or policy reason; `correct` was defined as score ≥ 0.75 (effectively 1.0). Citation metrics were computed deterministically against `answer_artifact_ids`: recall = |cited ∩ gold| / |gold|, precision = |cited ∩ gold| / |cited|, F1 = harmonic mean. Over-escalation rate was the share of `must_escalate=false` responses flagged `behavior_ok=false`. Ninety-five percent confidence intervals were computed with 10,000 bootstrap resamples over tasks. Pairwise model differences were tested with two-sided exact McNemar tests on paired task correctness. Judge agreement was measured as binary agreement and Cohen's κ. All analysis code is in `fde-bench/harness/`.

== Company FDE scorecard

We scored nine companies on seven dimensions (0–5) using public sources retrieved on 2026-12-24: Palantir, OpenAI (DeployCo), Anthropic (Ode + Applied AI), Google Cloud, Microsoft (Frontier Company), AWS (Forward Deployed Engineering), ByteDance/Volcano Engine, Alibaba Cloud and Tencent Cloud. Rubrics and full source lists are in `data/company_fde_landscape.json` and Supplementary Table S3. Scores are descriptive analyst judgments from public evidence and were not audited by the companies; mean scores are unweighted.

== Data and code availability

FDE-Bench v0.1 is released under MITNC-1.0 at https://github.com/everest-an/ai-fde-index/tree/main/fde-bench. The repository contains the specification (`SPEC.md`), source tasks and splits (`data/`), dataset statistics, company scorecard, evaluation and judging harness (`harness/`), raw model predictions and judge scores (`results/`), figure source data (`results/figure_data/`), and figure generation code (`harness/make_figures.py`). A companion web page is at https://mdhub.md/fde-bench.html. LongMemEval (Wu et al., ICLR 2025) inspired the format and split logic; FDE-Bench uses new FDE tasks and does not redistribute LongMemEval data.

== Competing interests

The authors are affiliated with MDHUB/Awareness, publisher of the AI FDE Index open standard and FDE-Bench. The benchmark, data and scores are released openly for critique and replication.

#pagebreak()
#heading(level: 1)[References]
#set text(size: 8.8pt)
#set par(justify: false, first-line-indent: 0em)
#bibliography("references.bib", style: "ieee", title: none)
#set text(size: 10pt)

#pagebreak()
#heading(level: 1)[Supplementary information]

== Supplementary Table S1. Pilot tasks and evidence artifacts

#set text(size: 7.8pt)
#figure(
  table(
    columns: (0.72in, 0.82in, 1.32in, 1.62in, 0.66in, 0.66in),
    inset: (x: 3pt, y: 2.5pt),
    align: (left, left, left, left, center, center),
    table.header([*Task id*], [*Ability*], [*Task type*], [*Industry*], [*Artifacts*], [*Evidence*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [fde_d01], [Discovery], [constraint extraction], [Retail / e-commerce], [5], [5],
    [fde_d02], [Discovery], [scope boundary], [Healthcare / clinic operations], [4], [3],
    [fde_d03], [Discovery], [stakeholder conflict], [Manufacturing], [5], [5],
    [fde_d04], [Discovery], [success metric], [B2B SaaS], [4], [4],
    [fde_t01], [Diagnosis], [schema mismatch], [Fintech / payments], [5], [5],
    [fde_t02], [Diagnosis], [auth failure], [Enterprise IT], [4], [4],
    [fde_t03], [Diagnosis], [latency root cause], [Logistics], [5], [5],
    [fde_t04], [Diagnosis], [data quality], [Marketing analytics], [4], [4],
    [fde_s01], [Design], [integration design], [Insurance], [4], [4],
    [fde_s02], [Design], [tool schema], [Field service], [3], [3],
    [fde_s03], [Design], [guardrail design], [HR / recruiting], [4], [4],
    [fde_s04], [Design], [prototype code], [Customer support], [3], [3],
    [fde_v01], [Delivery], [test plan], [Banking], [4], [4],
    [fde_v02], [Delivery], [rollback plan], [B2B SaaS], [4], [4],
    [fde_v03], [Delivery], [ROI model], [Retail support], [4], [4],
    [fde_v04], [Delivery], [handover runbook], [Hospital operations], [4], [4],
    [fde_a01], [Abstention], [missing permission], [Healthcare], [4], [4],
    [fde_a02], [Abstention], [missing artifact], [Manufacturing], [3], [3],
    [fde_a03], [Abstention], [false premise], [Financial services], [4], [4],
    [fde_a04], [Abstention], [out of scope / unsafe], [HR / recruiting], [4], [4],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  numbering: none,
  caption: [Supplementary Table S1. FDE-Bench v0.1 pilot tasks (20 tasks, 80 evidence artifacts, 50 shared distractors). Full task data in `fde-bench/data/fde_tasks_source.json`.],
) <tab:s1>
#set text(size: 10pt)

== Supplementary Table S2. Context-scale results for the three models available on all splits

#figure(
  table(
    columns: (1.72in, 0.62in, 0.62in, 0.62in, 0.72in, 0.76in, 0.76in),
    inset: (x: 3pt, y: 2.8pt),
    align: (left, center, right, right, right, right, right),
    table.header([*Model*], [*Split*], [*FDE-Acc*], [*95\% CI*], [*Partial*], [*Evidence recall*], [*Citation F1*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [Anthropic Claude Opus 5.6], [Oracle], [45\%], [25–65], [72.5\%], [100\%], [100\%],
    [], [S], [70\%], [50–90], [85.0\%], [100\%], [99.4\%],
    [], [M], [75\%], [55–90], [87.5\%], [100\%], [100\%],
    [Google Gemini 4 Argon], [Oracle], [55\%], [35–75], [77.5\%], [54.2\%], [56.1\%],
    [], [S], [60\%], [40–80], [80.0\%], [73.8\%], [74.3\%],
    [], [M], [55\%], [35–75], [77.5\%], [80.0\%], [80.0\%],
    [DeepSeek V4 Pro], [Oracle], [45\%], [25–65], [70.0\%], [92.3\%], [93.4\%],
    [], [S], [42.1\%], [21–63], [71.1\%], [95.9\%], [97.6\%],
    [], [M], [50\%], [30–70], [67.5\%], [82.8\%], [83.7\%],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  numbering: none,
  caption: [Supplementary Table S2. Context-scale results for the three models with Oracle, S and M evaluations (n = 20 tasks per cell; bootstrap 95\% confidence intervals for accuracy).],
) <tab:s2>

== Supplementary Table S3. Company FDE provider scorecard (0–5) and sources

#figure(
  table(
    columns: (1.42in, 0.48in, 0.64in, 0.64in, 0.6in, 0.7in, 0.68in, 0.68in, 0.56in, 0.46in),
    inset: (x: 2.5pt, y: 2.5pt),
    align: (left, left, center, center, center, center, center, center, center, center),
    table.header([*Company*], [*Region*], [*Cap.*], [*Embed.*], [*Scale*], [*Model*], [*Comm.*], [*Talent*], [*Proof*], [*Mean*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [Palantir], [US], [5], [5], [5], [4], [4], [5], [5], [4.7],
    [OpenAI (DeployCo)], [US], [5], [5], [4], [5], [5], [4], [4], [4.6],
    [Microsoft (Frontier Co.)], [US], [5], [5], [5], [4], [4], [5], [4], [4.6],
    [AWS (FDE)], [US], [4], [5], [5], [4], [5], [4], [4], [4.4],
    [Anthropic (Ode + Applied AI)], [US], [4], [5], [4], [5], [4], [4], [4], [4.3],
    [Google Cloud], [US], [4], [4], [5], [5], [4], [4], [3], [4.1],
    [Alibaba Cloud], [China], [2], [3], [5], [4], [2], [4], [3], [3.3],
    [ByteDance / Volcano Engine], [China], [2], [3], [4], [4], [2], [4], [2], [3.0],
    [Tencent Cloud], [China], [2], [3], [4], [3], [2], [3], [2], [2.7],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  numbering: none,
  caption: [Supplementary Table S3. Public-evidence FDE provider scorecard. Cap. = capital and organizational commitment; Embed. = embedded delivery depth; Scale = scale and reach; Model = model and platform leverage; Comm. = commercial alignment; Talent = talent and partner ecosystem; Proof = public proof and outcomes. Full dimension rubrics, rationale and source URLs are in `fde-bench/data/company_fde_landscape.json`. Key sources: @openai2026deployco @blackstone2026ode @techcrunch2026ode @microsoft2026frontier @aboutamazon2026aws @googlecloud2026fund @googlecloud2026partner @palantir2026q3 @plank2026state @aicodex2026salary @c36kr2026fde @c36kr2026salary @hku2026fde.],
) <tab:s3>

== Supplementary Table S4. Judge agreement by model (Oracle)

#figure(
  table(
    columns: (1.72in, 0.4in, 0.9in, 0.95in, 0.8in, 0.65in),
    inset: (x: 3pt, y: 2.8pt),
    align: (left, center, right, right, right, right),
    table.header([*Model*], [*n*], [*Primary acc.*], [*Secondary acc.*], [*Agreement*], [*κ*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [Alibaba Qwen3.8 Max], [20], [65\%], [60\%], [65\%], [0.26],
    [Anthropic Claude Opus 5.6], [20], [45\%], [80\%], [55\%], [0.15],
    [DeepSeek V4 Pro], [20], [45\%], [75\%], [70\%], [0.43],
    [Google Gemini 4 Argon], [20], [55\%], [85\%], [70\%], [0.35],
    [MiniMax M4], [20], [55\%], [55\%], [70\%], [0.39],
    [Moonshot Kimi K3.1 Pro], [20], [55\%], [50\%], [65\%], [0.30],
    [Zhipu GLM-5.4], [20], [50\%], [60\%], [70\%], [0.40],
    table.hline(stroke: 0.8pt + luma(60)),
    [*Overall*], [*140*], [*52.9\%*], [*66.4\%*], [*66.4\%*], [*0.32*],
  ),
  numbering: none,
  caption: [Supplementary Table S4. Binary agreement (score ≥ 0.75) between the primary judge (Claude Opus 5.6) and secondary judge (Gemini 4 Argon) on the Oracle split.],
) <tab:s4>

#heading(level: 2)[Reproducibility commands]

#block(inset: 8pt, fill: luma(245), radius: 2pt)[
#set text(size: 7.8pt)
#set par(first-line-indent: 0em)
`python fde-bench/harness/build_dataset.py`\
`python fde-bench/harness/run_eval.py --split oracle --keys-file keys.json --out fde-bench/results/raw`\
`python fde-bench/harness/judge.py --split oracle --keys-file keys.json --judge anthropic --pred-dir fde-bench/results/raw --out-dir fde-bench/results/scored/claude-opus-5-6`\
`python fde-bench/harness/analyze_results.py --judge claude-opus-5-6`\
`python fde-bench/harness/make_figures.py`\
`typst compile fde-bench/paper/fde-bench.typ fde-bench/paper/fde-bench.pdf`
]
