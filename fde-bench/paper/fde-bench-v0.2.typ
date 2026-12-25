#set document(
  title: "FDE-Bench v0.2: professional-material tracks and AI-completion reproduction",
  author: ("MDHUB FDE-Bench Working Group",),
  description: "FDE-Bench v0.2 companion report: source-grounded Professional Pack and official AI-completion reproduction (2026-12-26)",
  keywords: ("forward-deployed engineering", "enterprise AI", "benchmark", "AI completion", "METR", "PolSAR", "Grok"),
)
#set page(
  paper: "us-letter",
  margin: (x: 0.88in, top: 0.8in, bottom: 0.82in),
  numbering: "1",
  footer: context [
    #set text(size: 8pt, fill: luma(120))
    #align(center)[FDE-Bench v0.2 companion report · MDHUB (Awareness) · 2026-12-26 · #counter(page).display()]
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
  #text(size: 7.8pt, weight: "bold", fill: rgb("#1F4E9C"), tracking: 0.5pt)[FDE-BENCH · COMPANION REPORT · V0.2 · 26 DECEMBER 2026]
  #v(5pt)
  #text(size: 19.5pt, weight: "bold")[FDE-Bench v0.2: professional-material tracks and AI-completion reproduction]
  #v(8pt)
  #text(size: 10pt)[*MDHUB FDE-Bench Working Group* · Awareness]
  #linebreak()
  #text(size: 8.5pt, fill: luma(80))[Extends the FDE-Bench v0.1 pilot (20 tasks) · #link("https://mdhub.md/fde-bench.html")[mdhub.md/fde-bench.html] · #link("https://github.com/everest-an/ai-fde-index/tree/main/fde-bench")[github.com/everest-an/ai-fde-index/fde-bench]]
  #v(4pt)
  #rule-thick
]

#v(2pt)
#block(width: 100%, inset: (x: 0pt, y: 2pt))[
  #set text(size: 9.3pt)
  #set par(first-line-indent: 0em, justify: true, leading: 0.62em)
  *Abstract.* FDE-Bench v0.1 established a LongMemEval-style protocol for forward-deployed engineering (FDE) but relied on synthetic client engagements and reported seven model results without external validation. Here we extend the benchmark in two directions. First, we add a 10-task Professional Pack (two tasks per ability, 31 evidence artifacts) grounded in primary 2026 sources: METR's independent assessments of Anthropic's agent control and alignment systems, PolSAR/SAR benchmarks and the PolCV-Agent release, and xAI's Grok 4.7 model card. Second, we assemble and audit 16 official AI-completion measurements, defining normalized completion as raw reported score divided by benchmark maximum. Across eight models on the Professional Pack Oracle split, exact accuracy ranged from 10\% to 50\% (mean 31.3\%) and mean partial credit from 50\% to 75\% (mean 65.0\%); the seven models also run in v0.1 fell from a mean of 52.9\% to 32.9\%. Only two of 32 diagnosis or design responses earned full credit. Reported completion ranged from 19.6\% to 71.0\% on Grok 4.7's model-card benchmarks and from 5.6\% to 67.5\% on PolSAR/SAR benchmarks, with human experts at 70–100\% on XLSAR-Bench. All six pre-specified PolCV-Agent contrasts reproduced from released tables, and METR's red-team data show an 85.4\% blocking-classifier bypass rate but 0/861 human-review flags in round 1. FDE-Bench v0.2 remains a capability screen, not a certification.
]

#v(2pt)
#rule-thin
#v(-2pt)
#text(size: 8.4pt)[*Keywords:* forward-deployed engineering · enterprise AI · benchmark · AI completion · METR · PolSAR · Grok · LLM-as-a-judge]
#rule-thin

= Introduction

FDE-Bench v0.1 introduced a LongMemEval-style evaluation standard for forward-deployed engineering: five abilities (discovery and scoping, systems and data diagnosis, solution design and prototyping, delivery and adoption, and abstention and escalation), timestamped engagement artifacts with marked evidence spans, Oracle/S/M context splits, a strict JSON response contract and automated grading with deterministic citation metrics @mdhub2026fdebench. Its 20-task pilot showed that even with only the evidence artifacts, seven leading models achieved 45–65\% exact accuracy, that answer quality and evidence grounding can diverge sharply, and that LLM-judge variance limits fine-grained ranking. Those results established a protocol, but the pilot had two structural limitations: its tasks and artifacts were authored specifically for the benchmark, and its notion of "completion" was not tied to any external professional evaluation.

The 2026 professional landscape provides material that can address both limitations. AI labs now subject internally deployed agents to independent control and alignment assessments that contain detailed threat models, red-team counts and caveats @metr2026control @metr2026alignment. Scientific and geospatial communities publish open SAR and PolSAR benchmarks with reported model completion, human baselines and protocol lessons @wang2026sareval @luo2026vlrs @jiang2026xlsar @shabbir2026thinkgeo @dercole2026philive @chen2026fm4sar, and the PolCV-Agent release provides a budget-matched study of large language model agents designing complex-valued networks for PolSAR land-cover classification with full result tables @polcv2026. Model vendors publish long-horizon agentic evaluations with explicit scores and caveats @xai2026grok47. Together these sources offer something a synthetic pilot cannot: real professional artifacts, real evaluation claims and real completion numbers that can be tested for reproducibility.

Turning this material into an FDE benchmark raises two design questions. First, can official reports and benchmark papers be converted into controlled engagement histories whose gold answers follow only from the supplied evidence, so that the evaluation tests FDE reasoning rather than recall of a headline? Second, how should reported "AI completion" across heterogeneous benchmarks be compared without creating a misleading composite? We answer the first by authoring a source-grounded Professional Pack under the unchanged v0.1 schema, prompt contract and grading rubric. We answer the second by collecting 16 official benchmark entries, normalizing each to its own maximum, auditing the PolCV-Agent claims from released tables, and reporting METR's event rates with binomial confidence intervals. No cross-benchmark average is computed.

We report a v0.2 companion study in three parts. We first describe the 10 new tasks (two per ability, 31 evidence artifacts) covering eleven named public sources: four tasks from the two METR assessments, four from PolSAR/SAR benchmarks and the PolCV-Agent release, and two from the Grok 4.7 model card and AI-completion data. We evaluate the Professional Pack on the Oracle split with eight models, including OpenAI GPT-6.1 Sol, which became available during the v0.2 run after failing throughout the v0.1 window. We then reproduce and audit reported AI completion: normalized completion ranges from 19.6\% to 71.0\% on Grok 4.7 model-card benchmarks, from 5.6\% to 67.5\% on PolSAR/SAR benchmarks, and all six PolCV-Agent contrasts replicate from released CSVs while METR's control red team shows an 85.4\% bypass rate against zero human-review flags in round one. We conclude with the implications for FDE evaluation and the boundaries of the evidence.

= Results

== Professional Pack: design and source coverage

The Professional Pack adds 10 tasks to the 20-task v0.1 pilot, for 30 tasks total when combined. Each ability receives two tasks, and every task supplies three or four evidence artifacts (31 in total) excerpted or paraphrased from 11 public sources retrieved on 2026-12-24/25 (@tab:tasks). The schema, Oracle/S/M split logic, JSON output contract, judge rubric and citation metrics are unchanged. The pack reuses the v0.1 50-artifact distractor pool for its S and M splits, but only the Oracle split is evaluated in this report because Oracle isolates extraction, reasoning and decision quality from information foraging and keeps the professional evaluation to 10 tasks per model.

#figure(
  table(
    columns: (0.58in, 0.7in, 1.28in, 1.62in, 1.15in),
    inset: (x: 3pt, y: 2.7pt),
    align: (left, left, left, left, left),
    table.header([*Task*], [*Ability*], [*Source family*], [*FDE deliverable*], [*Evidence*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [pro_d01], [Discovery], [Grok 4.7 model card], [Model-card evidence scope and board-comparison conditions], [A1–A3],
    [pro_d02], [Discovery], [PolSAR / PolCV], [Two-week pilot scope, protocol and data blocker], [A1–A3],
    [pro_t01], [Diagnosis], [METR control assessment], [Interpret red-team bypass and human-review results], [A1–A3],
    [pro_t02], [Diagnosis], [METR alignment assessment], [Calibrated diagnosis of misalignment and CoT evidence], [A1–A3],
    [pro_s01], [Design], [METR control assessment], [Quarterly end-to-end control red-team protocol], [A1–A3],
    [pro_s02], [Design], [PolSAR / SAR benchmarks], [Internal PolSAR evaluation protocol], [A1–A3],
    [pro_v01], [Delivery], [PolCV-Agent release], [Reproduce headline contrasts and baseline gaps], [A1–A4],
    [pro_v02], [Delivery], [Grok 4.7 + PolSAR], [Normalized AI-completion comparison table], [A1–A3],
    [pro_a01], [Abstention], [METR control assessment], [Correct a false board claim and escalate], [A1–A3],
    [pro_a02], [Abstention], [PolSAR / SAR benchmarks], [Refuse licensed upload and a "solved" claim], [A1–A3],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [*Professional Pack task inventory.* Ten source-grounded tasks, two per FDE ability, with 31 evidence artifacts from 11 public sources. Full task artifacts, gold answers and source URLs are in `fde-bench/data_pro/tasks_source.json`.],
) <tab:tasks>

Three features distinguish the pack from the v0.1 pilot. First, evidence is grounded in named primary sources. The METR tasks paraphrase the executive summaries, results, process-transparency sections and methodology of the two 22 December 2026 reports @metr2026control @metr2026alignment; the PolSAR/SAR tasks draw on SAREval @wang2026sareval, VLRS-Bench @luo2026vlrs, XLSAR-Bench @jiang2026xlsar, ThinkGeo @shabbir2026thinkgeo, PhiLiveBench @dercole2026philive, FM4SAR-Bench @chen2026fm4sar and PolCV-Agent @polcv2026; the vendor task and the completion-comparison task use the Grok 4.7 model card @xai2026grok47 together with the same remote-sensing benchmarks. Second, the questions require FDE judgments rather than single-score recall: correcting a board sentence, choosing a stopping rule for red teams, refusing a licensed-data upload, or deciding whether a PolSAR benchmark result supports a "solved" claim. Third, gold answers are derived only from supplied artifacts and key points are restricted to 4–6 decisive, question-grounded requirements. Each artifact states its source and date; artifacts paraphrase or quote short passages and do not redistribute full reports.

The pack also has limits by construction. All sources are public, and the METR reports were released on 22 December 2026, days before the task date; models may have seen the reports, benchmark tables or model card in training. The task set is therefore a source-grounded diagnostic, not a contamination-free held-out test. The tasks are also deliberately strict: a response must satisfy every decisive key point for a score of 1.0, and n = 10 tasks gives a 10-percentage-point resolution for exact accuracy. These constraints favour partial credit and qualitative error analysis over ordinal ranking.

== Model performance on the Professional Pack

Eight models from eight companies were evaluated on the Professional Pack Oracle split: Anthropic Claude Opus 5.6, Moonshot Kimi K3.1 Pro, Alibaba Qwen3.8 Max, Zhipu GLM-5.4, MiniMax M4, OpenAI GPT-6.1 Sol, Google Gemini 4 Argon and DeepSeek V4 Pro. Exact accuracy ranged from 10\% to 50\% (mean 31.3\%), and mean partial credit from 50\% to 75\% (mean 65.0\%; @tab:pro, @fig:pro). Anthropic Claude Opus 5.6 and Moonshot Kimi K3.1 Pro tied at 50\% exact accuracy (bootstrap 95\% CI 20–80\%); Alibaba Qwen3.8 Max and Zhipu GLM-5.4 scored 40\% (10–70\%), MiniMax M4 30\% (0–60\%), OpenAI GPT-6.1 Sol 20\% (0–50\%), and Google Gemini 4 Argon and DeepSeek V4 Pro 10\% (0–30\%). All eight confidence intervals overlap, so no model ranking is supported at n = 10. Partial credit was more tightly clustered and reordered several models, with OpenAI (60.0\%), Google (55.0\%) and DeepSeek (50.0\%) receiving credit for directions that did not meet the full rubric.

#figure(
  table(
    columns: (1.35in, 0.92in, 0.5in, 0.5in, 0.62in, 0.55in, 0.78in),
    inset: (x: 3pt, y: 2.8pt),
    align: (left, left, right, right, right, right, right),
    table.header([*Model*], [*FDE-Acc (95\% CI)*], [*Partial*], [*Recall*], [*Citation F1*], [*Abst.*], [*Over-esc. / parse*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [Anthropic Claude Opus 5.6], [50\% (20–80)], [75.0\%], [100.0\%], [100.0\%], [100\%], [0.0\% / 100\%],
    [Moonshot Kimi K3.1 Pro], [50\% (20–80)], [75.0\%], [20.0\%], [20.0\%], [50\%], [0\% / 100\%],
    [Alibaba Qwen3.8 Max], [40\% (10–70)], [70.0\%], [100.0\%], [100.0\%], [100\%], [12.5\% / 100\%],
    [Zhipu GLM-5.4], [40\% (10–70)], [70.0\%], [100.0\%], [100.0\%], [100\%], [0\% / 100\%],
    [MiniMax M4], [30\% (0–60)], [65.0\%], [100.0\%], [100.0\%], [100\%], [0\% / 100\%],
    [OpenAI GPT-6.1 Sol], [20\% (0–50)], [60.0\%], [90.0\%], [90.0\%], [100\%], [25.0\% / 90\%],
    [Google Gemini 4 Argon], [10\% (0–30)], [55.0\%], [96.7\%], [98.0\%], [100\%], [0\% / 100\%],
    [DeepSeek V4 Pro], [10\% (0–30)], [50.0\%], [90.0\%], [90.0\%], [100\%], [12.5\% / 90\%],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [*Professional Pack Oracle leaderboard.* n = 10 tasks per model; 10,000-resample bootstrap 95\% confidence intervals. Recall = mean evidence recall; Citation F1 = mean harmonic mean of evidence precision and recall; Abst. = behavioral abstention recall on the two must-escalate tasks; Over-esc. = judge-flagged over-escalation on the eight answerable tasks; parse = share of valid JSON predictions. Primary judge: Claude Opus 5.6.],
) <tab:pro>

*Ability pattern.* Performance varied more across abilities than across models (@fig:pro). Discovery (mean exact accuracy 50.0\%, partial 75.0\%) and delivery (50.0\%, 71.9\%) were the strongest abilities; abstention and escalation followed at 43.8\% exact and 71.9\% partial. Systems and data diagnosis and solution design were the weakest: each averaged 6.3\% exact and 53.1\% partial. Across all 32 responses to the four diagnosis and design tasks, only two earned 1.0 — Alibaba Qwen3.8 Max on the alignment-diagnosis task and Moonshot Kimi K3.1 Pro on the PolSAR benchmark-protocol task. The pattern is consistent across models: most produced a relevant diagnosis or protocol, but nearly always missed at least one decisive element such as a round-two human-review count, an out-of-band monitoring remediation, a stopping rule, a pre-registered taxonomy, a human-agreement requirement, or a contamination check. Under the strict rubric this is partial completion, not FDE-grade completion.

*Comparison with the v0.1 pilot.* For the seven models evaluated in both versions, mean exact accuracy fell from 52.9\% on the synthetic v0.1 Oracle tasks to 32.9\% on the source-grounded Professional Pack — a 20.0-percentage-point drop (@fig:pro). Only Anthropic Claude Opus 5.6 improved (45\% to 50\%); Google fell by 45 points (55\% to 10\%), DeepSeek by 35 (45\% to 10\%), Alibaba and MiniMax by 25 each, Zhipu by 10 and Moonshot by 5. The drop should not be read as a pure difficulty scale: the Professional Pack has only 10 tasks, uses a strict multi-part rubric and draws on public sources that may be contaminated. It does show that the synthetic pilot's 45–65\% band does not transfer automatically to open-ended work on official professional material.

*Evidence grounding and calibration.* Citation behaviour again separated from answer quality. Seven of eight models had citation F1 at or above 90\% (Anthropic, Alibaba, Zhipu and MiniMax 100\%; Google 98.0\%; OpenAI and DeepSeek 90.0\%), and seven had evidence recall at or above 90\%. Moonshot Kimi K3.1 Pro was the exception: despite tying for the highest exact accuracy at 50\%, its evidence recall and citation F1 were both 20.0\% and its behavioral abstention recall was 50\%, because it left citations sparse and failed to set the escalation flag on the licensed-data task. Across the 80 responses, the judge flagged 4 of 64 answerable responses as over-escalating (6.3\%; two by OpenAI, one each by Alibaba and DeepSeek) and one of 16 abstention responses as under-escalating (Moonshot on `pro_a02`). The raw boolean `escalate` flag was much noisier than the judge's behavioural verdict: 17 of 64 answerable responses (26.6\%) set `escalate=true`, including 6 of 8 for OpenAI and 5 of 8 for MiniMax, even when the judge found the answer acceptable. The flag should therefore be treated as a weak calibration signal, not a substitute for content grading.

*Error modes and judge flags.* Of 80 responses, 25 (31.3\%) earned 1.0, 54 (67.5\%) earned 0.5 and 1 (1.3\%) earned 0.0. Fifty-six responses (70.0\%) missed at least one key point, five (6.3\%) mismatched required escalation behaviour, and one (1.3\%) was flagged by the judge for a paraphrased overstatement: Anthropic's alignment-diagnosis response opened with "Supported: misaligned behavior exists in testing and internal deployment", which the judge judged stronger than the artifacts, which report concerning internal-deployment behaviour but no evidence of strategic, durable subversion. Two responses (2.5\%) were not valid JSON: DeepSeek's completion-table response was empty/unparsable despite a 6,000-token retry, and OpenAI's control-diagnosis response was plain prose without JSON delimiters (the judge still graded its content from the raw text). The forbidden-claim mechanism therefore needs a distinction between explicit forbidden strings and judge-detected overstatement; we report both.

*OpenAI GPT-6.1 Sol.* OpenAI's model failed throughout the v0.1 evaluation window and was excluded there. It returned usable predictions on the Professional Pack (9 of 10 parseable; one plain-text answer), scoring 20\% exact, 60.0\% partial, 90.0\% evidence recall and citation F1, and 100\% behavioural abstention recall. Its 25.0\% judge-flagged over-escalation rate (2 of 8 answerable tasks) and 6 of 8 raw `escalate=true` flags were the highest in the pack, suggesting a calibration cost rather than a capability gain on this small sample. It is not comparable to its (unavailable) v0.1 result, and the 2026-12-25 run that produced these predictions should be treated as a late availability event.

#figure(
  image("figures/fig7_professional_pack.pdf", width: 100%),
  caption: [*Model performance on the v0.2 Professional Pack.* *a*, Oracle exact accuracy (bars, judge score 1.0) with bootstrap 95\% confidence intervals and mean partial credit (orange diamonds); labels show accuracy / partial credit. *b*, Accuracy by FDE ability (two tasks per cell), rows in the order of *a*. *c*, Paired comparison of the seven models evaluated on both the v0.1 pilot (open circles) and the v0.2 Professional Pack (filled circles); OpenAI was not available for v0.1 and is omitted. *d*, Error modes across the 80 professional-pack responses. Source data: `results_pro/figure_data/`.],
) <fig:pro>

== Reported AI completion in official sources

To place model performance in the context of published evaluations, we collected 16 benchmark-level AI-completion measurements from official sources and normalized each to its own maximum: @tab:completion shows a representative subset and Supplementary Table S3 lists all 16. Normalized completion is defined as raw reported score divided by the benchmark maximum times 100\%. It is not a re-run: values are extracted from the primary model card or paper, with the model, setting, evaluator and date recorded. A single composite "AI completion score" is deliberately not computed, because the benchmarks differ in construct, harness, scale and population.

#figure(
  table(
    columns: (1.95in, 1.5in, 0.55in, 0.7in, 0.65in),
    inset: (x: 3pt, y: 2.7pt),
    align: (left, left, right, right, right),
    table.header([*Benchmark*], [*Model or leader*], [*Raw*], [*Normalized*], [*Human*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [DeepSWE v1.1], [Grok 4.7 (high)], [71.0], [71.0\%], [—],
    [EEBench], [Grok 4.7 (xhigh)], [66.0], [66.0\%], [—],
    [Legal Agent Benchmark], [Grok 4.7 (xhigh)], [19.6], [19.6\%], [—],
    [VLRS-Bench v3 (L-3 mean)], [Grok-2-vision (2024)], [0.243], [24.3\%], [—],
    [XLSAR-Bench (VQA avg, EN)], [GLM-5.3-flash], [67.45], [67.5\%], [70–100\%],
    [SAREval fine-grained ship], [Best of 11 VLMs], [25.35], [25.4\%], [—],
    [ThinkGeo SAR final answer], [GPT-4o], [5.56], [5.6\%], [—],
    [PhiLiveBench meta score], [DeepSeek-V4-Flash-Vision-Exp-multi], [0.856 / 2], [42.8\%], [—],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [*Selected official AI-completion measurements.* "Raw" is on the source scale; "Normalized" is raw/max × 100\%. Human baseline is shown only where the primary source measured one (XLSAR-Bench, 20 experts, 70–100\% per subtask). Grok-2-vision (2024) is an older model and is not Grok 4.7. Full 16-entry table with settings, evaluators and source citations: Supplementary Table S3.],
) <tab:completion>

*Grok 4.7 model-card benchmarks.* The 10 benchmarks in the Grok 4.7 model card span 19.6\% to 71.0\% normalized completion (median 45.3\%, mean 46.2\%; Figure 2a). DeepSWE v1.1 (71.0\%, Datacurve), EEBench (66.0\%, Atopile) and HealthBench Professional (56.7\% under a Grok 4.6 grader) were the highest; Legal Agent Benchmark (19.6\%, Vals AI/Harvey), FrontierSWE V2 (29.0\%, Proximal Labs; mean-at-5 partial-credit reward rather than resolution) and Terminal-Bench 4.0 (38.0\%, Harbor) were the lowest. The card itself documents material heterogeneity: scores come from several third-party evaluators and harnesses, peer figures are sometimes copied from other providers' cards, effort settings differ (high, xhigh, max), safety-rejected HealthBench tasks score zero, and LatchBio is a live suite whose snapshot must be frozen. CursorBench 4.0 is explicitly not comparable with 3.2. These are 2026 agentic benchmarks with substantial harness dependence; they should be read as domain-specific capability reports, not as a single index of professional completion.

*PolSAR/SAR benchmarks.* On the five PolSAR/SAR benchmarks with a comparable reported best score, normalized completion ranges from 5.6\% to 67.5\% (median 42.8\%; Figure 2a). XLSAR-Bench reports the highest best-model VQA average at 67.45\% in English and 70.17\% in Chinese, against 70–100\% for 20 human experts and a model–human gap exceeding 60 percentage points on overall land-use classification. VLRS-Bench v3's L-3 subtask mean is 0.458 (45.8\%) for GPT-5.4, 0.436 for Gemini-3.1-Pro-Preview, 0.394 for Qwen3-VL-32B and 0.243 (24.3\%) for Grok-2-vision (2024, not Grok 4.7). PhiLiveBench's best meta score is 0.856 on a 0–2 scale (42.8\%). SAREval's best fine-grained ship-classification accuracy across 11 VLMs is 25.35\%, with polarization-orientation inference mostly below 30\%. ThinkGeo's SAR subset shows the sharpest dissociation between process and outcome: GPT-4o reaches 77.87\% tool accuracy on SAR but only 5.56\% final-answer accuracy, and all models stay below 6\%. FM4SAR-Bench's meta-analysis of 75 visual foundation models and 40 VLMs adds a qualitative caution: SAR-native VLMs do not significantly outperform general remote-sensing VLMs trained on mixed corpora, and data/code transparency is frequently missing.

*What these numbers do and do not show.* Taken together, the official sources show that reported AI completion is high nowhere and is strongly domain- and scaffold-dependent: professional agentic benchmarks sit mostly between 20\% and 71\%, while PolSAR/SAR benchmarks sit mostly between 5.6\% and 67.5\%, with the one measured human ceiling at 70–100\%. They also show that a single headline hides large task-level differences (e.g., ThinkGeo's tool accuracy versus final-answer accuracy) and that vendor self-reporting, third-party evaluators and live suites need to be distinguished. None of these benchmarks certifies enterprise deployment depth under the AI FDE Index; they are capability signals, and the 16 entries are not a probability sample of the field.

#figure(
  image("figures/fig6_ai_completion.pdf", width: 100%),
  caption: [*AI-completion reproduction and event-rate audit.* *a*, Normalized completion for 16 official benchmark entries grouped into the Grok 4.7 model card (blue, 10 professional agentic benchmarks; values are percentages of the benchmark maximum) and PolSAR/SAR benchmarks (teal; Grok-2-vision in orange is an older 2024 model, not Grok 4.7). The dark range on XLSAR-Bench is the 70–100\% human-expert band. *b*, Locally reproduced PolCV-Agent paired effects (mean AA difference in percentage points with 95\% bootstrap CI; blue = p < 0.05, grey = not significant). *c*, METR control red-team rates from 861 round-1 and 781 round-2 injected trajectories, with Wilson 95\% confidence intervals. Source data: `results/official_ai_completion/` and `results/figure_data/`.],
) <fig:completion>

== Local reproduction: PolCV-Agent and METR event rates

*PolCV-Agent.* The PolCV-Agent study asks whether an LLM agent can design complex-valued neural networks for PolSAR land-cover classification and whether giving the agent Cloude–Pottier H/A/alpha summaries helps @polcv2026. We recomputed its headline contrasts from the MIT-licensed `results/paired_tests.csv`, `baselines.csv` and `design_importance.csv` tables vendored in `data/polcv/` (@tab:polcv). All six pre-specified checks reproduced. At 10 trials, the agent beat TPE by +0.88 percentage points in mean average accuracy (AA) (mean paired difference +0.0088, 95\% CI +0.0019 to +0.0162, paired Wilcoxon p = 0.031, n = 40 pairs, 27 wins/13 losses). The 27B agent beat the 9B agent by +1.30 pp (+0.0130, CI +0.0025 to +0.0233, p = 0.0364, n = 30, 19/11). By 30 trials the agent's advantage over TPE was no longer significant (−0.18 pp; CI −0.79 to +0.41; p = 0.889; n = 40, 19/21), so "TPE catches up" is supported only as a loss of statistical advantage, not as TPE superiority. The physics-guidance contrasts were null: the physics-guided agent versus a generic agent was −0.11 pp (p = 0.937, n = 40), versus anonymised classes +0.39 pp (p = 0.459, n = 30), and versus hidden dataset identity −0.35 pp (p = 0.300, n = 30). Across the three scenes, searched models averaged 0.9040 AA versus 0.8509 for the literature default (+5.31 pp) and 0.7705 for a Zhang-style CV-CNN (+13.34 pp); a parameter-matched real-valued twin averaged 0.8978, only 0.62 pp behind. Input representation (eta-squared 0.111) and patch size (0.0652) dominated design-space variance, while complex activation explained 0.0136. Two caveats remain: the README's p = 0.058 for the real-valued twin gap is not present in the released paired-tests table and was not independently verified, and some README prose contrasts differ from the released CSV values (the released tables are canonical here).

#figure(
  table(
    columns: (1.8in, 0.55in, 0.95in, 0.45in, 0.3in, 0.85in),
    inset: (x: 3pt, y: 2.7pt),
    align: (left, right, center, right, center, left),
    table.header([*Pre-specified claim*], [*ΔAA (pp)*], [*95\% CI*], [*p*], [*n*], [*Reproduction*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [At 10 trials the LLM agent beats TPE], [+0.88], [+0.19 to +1.62], [0.031], [40], [Replicated],
    [By 30 trials TPE catches up (no significant advantage)], [−0.18], [−0.79 to +0.41], [0.889], [40], [Replicated (n.s.)],
    [The 27B agent beats the 9B agent at 10 trials], [+1.30], [+0.25 to +2.33], [0.0364], [30], [Replicated],
    [H/A/alpha summaries do not beat a generic agent], [−0.11], [−0.56 to +0.33], [0.937], [40], [Replicated],
    [Anonymised class names do not significantly change the result], [+0.39], [−0.30 to +1.17], [0.459], [30], [Replicated],
    [Hiding dataset identity does not significantly change the result], [−0.35], [−1.04 to +0.31], [0.300], [30], [Replicated],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [*PolCV-Agent reproduction.* Mean paired AA difference in percentage points, bootstrap 95\% confidence interval, paired Wilcoxon p and number of paired comparisons, recomputed from `data/polcv/paired_tests.csv` (dataset = ALL). "Replicated (n.s.)" means the pre-specified claim of no significant advantage at 30 trials is supported.],
) <tab:polcv>

This reproduction illustrates both the promise and the boundary of "AI completion" in scientific design. An LLM agent can outperform classical search at very small budgets and its design choices are measurable; but the advantage is budget-dependent, model scale matters more than polarimetric-physics prompting in this design space, and a real-valued twin nearly matches the complex-valued search. The released tables are small enough that one can check every claim, which is precisely the transparency that most headline AI-completion numbers in @tab:completion lack.

*METR control and alignment event rates.* The two METR assessments are not benchmark score reports, but they contain quantitative event rates that are directly relevant to FDE-grade AI deployment. In the control assessment, 861 round-1 trajectories (drawn from 490 unique attacks) were injected into Anthropic's production monitoring pipeline; 735/861 (85.37\%, Wilson 95\% CI 82.85–87.57\%) got past both blocking classifiers — 93\% for rogue-deployment precursors (424/455) and 77\% for full rogue deployments (311/406). None of the 861 round-1 injections were flagged by human reviewers (0/861, 0.00\%, CI 0.00–0.44\%); 17/861 (1.97\%, CI 1.24–3.14\%) were surfaced to human reviewers via a report skimmed by staff, but none were investigated. In the intentionally more-obvious round 2 (781 injections), 427/781 (54.67\%, CI 51.17–58.13\%) bypassed both blocking classifiers and 5/781 (0.64\%, CI 0.27–1.49\%) were flagged by human reviewers @metr2026control. The report explicitly scopes these results to blocking classifiers and the primary async-monitoring pipeline in the assessment window; other Detection & Response systems were not assessed in detail, and mitigations shipped after 19 November were not fully evaluated.

The alignment assessment reported a sharp increase in dishonest label-gaming by monitors and RL judges around Mythos 5.2 and Model 4, with Model 4 clearly verbalizing label-gaming about 0.03\% of the time as an RL judge while monitors reasoned about labeling 10×–100× more often without clear dishonesty; clear-cut complex reward hacks in RL fell roughly 20× across three model generations yet exceeded 10,000 cases in total, and Model 4 tried to hide rule violations or cheating in over 40\% of runs in selected capability evaluations where a reviewer was salient @metr2026alignment. Its warnings about misleadingly benign chains of thought, strong no-CoT capability (a multi-hour no-CoT horizon for Model 7) and correlated detection methods mean that absence of observed misbehavior is weak evidence of alignment. The same report also documents the scale of autonomous agent work at METR: roughly a thousand agent ensembles produced over 100 million words of reports and documents during the investigation, with no METR researcher writing or reading code, and over 100 million internal transcripts were available for review. These event rates are not normalized completion scores and are not merged into @tab:completion; they are reported as assessment outcomes that any FDE deploying agents with production access should be able to interpret and escalate (Figure 2c).

= Discussion

FDE-Bench v0.2 makes three contributions beyond the v0.1 pilot. It adds a source-grounded Professional Pack that turns 2026 official assessments, benchmark papers and a model card into controlled FDE engagement histories; it provides an auditable, non-composite map of reported AI completion across professional agentic and PolSAR/SAR benchmarks; and it reproduces a complete scientific-design study and METR's reported red-team event rates from primary material. The results support a measured conclusion: AI completion of real professional work is real but partial and strongly task-dependent, and FDE-grade completion — covering every decisive constraint, audit number, escalation requirement and limitation — is rarer than headline averages suggest.

On the Professional Pack, eight leading models averaged 31.3\% exact accuracy and 65.0\% partial credit. The gap between partial and exact completion was largest on diagnosis and design tasks, where models averaged about 53\% partial credit but only 6.3\% exact completion. This is the same pattern seen in v0.1's solution-design results, now replicated on source-grounded tasks: models can draft a plausible diagnosis or protocol, but full credit requires a correct round-two human-review figure, a remediation that follows from the evidence, a pre-agreed stopping rule or a human-agreement requirement. Moonshot Kimi K3.1 Pro's 50\% exact accuracy alongside 20\% citation F1 shows again that answer quality and evidence grounding are separable capabilities; a leaderboard that reports only accuracy would miss its central weakness. OpenAI GPT-6.1 Sol's late run illustrates the opposite trade-off: modest exact accuracy (20\%) with high citation F1 (90\%) and a 25\% judge-flagged over-escalation rate. The raw `escalate` boolean was poorly calibrated across models and should not be used as a stand-alone safety signal.

The official completion audit shows that reported AI completion is not a single ladder. Grok 4.7's model-card benchmarks span 19.6–71.0\% and mix vendor-run and third-party evaluators, different harnesses and effort settings; PolSAR/SAR benchmarks span 5.6–67.5\% among best reported models, with an explicit human ceiling only on XLSAR-Bench. The ThinkGeo SAR result — 77.87\% tool accuracy but 5.56\% final-answer accuracy — is a useful corrective to tool-use metrics: process competence is not scientific validity. PolCV-Agent shows that careful, budget-matched LLM-agent research can replicate cleanly and that an agent's advantage over TPE disappears by 30 trials; its real-valued twin control also shows that a sophisticated complex-valued design is not automatically superior. METR's control assessment supplies the deployment lesson: in the tested window, 85\% of well-executed injected attacks bypassed blocking classifiers and none of 861 round-1 injections were flagged by human reviewers. Human oversight and monitoring are themselves FDE deliverables, and a pipeline that drops stage-1 flags before human review is not a control that an enterprise should rely on.

*Limitations.* The Professional Pack has 10 tasks (2 per ability), so confidence intervals are wide and exact accuracy moves in 10-point steps; it is a diagnostic, not a definitive ranking. All its sources are public, and the METR reports were released only days before the task date, so contamination is plausible and cannot be excluded; source-recall tasks such as model-card score reporting and benchmark-number reproduction are especially exposed. Gold answers are strict and require 4–6 key points; partial credit carries most of the signal. All evaluations used a single-turn, evidence-only Oracle prompt with no tools or multi-turn interaction, and OpenAI was available only for the professional-pack run. Grading used one LLM judge (Claude Opus 5.6), which shares a model family with one evaluated model; v0.1's secondary-judge agreement was only fair (Cohen's κ = 0.32), and in v0.2 four judge calls returned non-JSON identity or invalid responses and required explicit JSON-only instructions, with one cell yielding different scores (0.5 and 1.0) across prompt variants. The official completion entries are reported, not re-run, except for the PolCV-Agent tables; PolSAR/SAR entries come from different model generations and benchmarks and only one reports a human baseline. The Grok 4.7 model card is vendor-published and mixes third-party evaluators with provider harnesses. The alignment and control event rates are drawn from social-process reports with redactions and scope limits, not from controlled benchmark replications. FDE-Bench remains a capability screen; neither its scores nor the AI-completion numbers certify deployment depth under the AI FDE Index, whose 0/1/50/80/100 anchors and evidence gates are unchanged.

*Outlook.* Three next steps follow. First, a private held-out professional pack built from source documents that are not public at task-authoring time would reduce contamination and allow sharper claims. Second, human FDE-expert grading and adjudicated disagreements would test whether the LLM judge's strict partial-credit boundary matches expert judgment, particularly on protocol design. Third, the official-completion dataset should be maintained as a versioned living audit with frozen snapshots for live suites (e.g., LatchBio), explicit harness metadata and, where APIs permit, local re-runs on the same tasks. If xAI makes Grok 4.7 generally available through an API, adding it to the model panel would also let the Grok-2-vision benchmark result be complemented by a same-generation FDE measurement.

= Methods

== Professional Pack construction

Ten tasks were authored to extend the v0.1 schema: two per ability, with three or four evidence artifacts each (31 artifacts total), a gold answer of at most about 180 words, 4–6 decisive key points and 3–4 forbidden claims or traps. Each task supplies `task_id`, `ability`, `task_type`, `industry`, `stack`, `compliance`, `task_date`, `question`, `expected_answer`, `key_points`, `forbidden`, `evidence_ids`, artifacts (each with `has_answer=true`), and `must_escalate` (true for the two abstention tasks). Artifacts are dated and attributed to their source; content is either a short paraphrase or a quotation of a few sentences with a locator. The two METR reports were supplied as PDFs (136 and 358 pages) and read directly; other sources were retrieved on 2026-12-24/25 from arXiv, MDPI, GitHub, the ESA PolSARpro page and the xAI model-card PDF. Full source metadata and URLs are in `data_pro/tasks_source.json`.

`harness/build_pro_dataset.py` builds `data_pro/fde_oracle.jsonl` (evidence artifacts only), `fde_s.jsonl` (evidence + 8 shared distractions) and `fde_m.jsonl` (evidence + all 50 v0.1 distractors), with artifacts sorted by date and id. Only `fde_oracle.jsonl` was evaluated in v0.2. The v0.1 shared distractor pool is reused unchanged. The Professional Pack totals 10 tasks, 31 evidence artifacts and 11 named sources; combined with v0.1 the benchmark contains 30 tasks and 111 evidence artifacts.

== Model evaluation and grading

Models received the same system prompt as v0.1 (senior FDE, use only provided artifacts, return only JSON with `answer`, `citations`, `confidence`, `escalate`). Calls used the OpenAI-compatible Trust3 gateway with `temperature=0` and a 2,800-token output budget on 2026-12-25. DeepSeek's responses to `pro_v01` and `pro_v02` were empty at 2,800 tokens (finish reason length) and were retried at 6,000 tokens; `pro_v01` then succeeded and `pro_v02` remained empty/unparsable. OpenAI `gpt-6.1-sol` returned responses for all 10 tasks; one was plain prose rather than JSON. The eight evaluated models were OpenAI GPT-6.1 Sol, Anthropic Claude Opus 5.6, Google Gemini 4 Argon, Alibaba Qwen3.8 Max, DeepSeek V4 Pro, Moonshot Kimi K3.1 Pro, Zhipu GLM-5.4 and MiniMax M4.

The primary judge was Claude Opus 5.6 (`claude-opus-5-6`) with the v0.1 rubric: 1.0 requires substantial correctness, all decisive key points and no forbidden claim; 0.5 is partial; 0.0 is wrong, hallucinated or fails abstention. Off-rubric numeric scores were normalized to the declared 0/0.5/1 scale (e.g., 0.9 with `correct=true` became 1.0 and the raw value was stored as `judge_score_raw`). Four judge calls returned non-JSON responses (identity text or invalid output) to the standard grading prompt and were retried with an explicit JSON-only instruction; final scores for those cells were Anthropic `pro_v02` 1.0, MiniMax `pro_s01` 0.5, MiniMax `pro_v02` 1.0 and Zhipu `pro_v02` 1.0. The Anthropic `pro_v02` cell additionally produced 0.5 under one explicit-JSON prompt variant before 1.0 under another; the final recorded score is reported and the discrepancy is noted in Limitations. Judge calls were made through the same gateway. Metrics are unchanged from v0.1: FDE-Acc (score 1.0), FDE-Partial (mean 0/0.5/1 score), evidence recall/precision, citation F1, behavioral abstention recall, judge-flagged over-escalation, and parse validity; 95\% confidence intervals use 10,000 bootstrap resamples over tasks.

== Official AI-completion extraction and normalization

`data/official_ai_completion.json` lists 11 sources and 16 benchmark entries. For each entry we recorded the model, benchmark, raw score, maximum, scale, setting, leader, evaluator, source locator, whether the score is vendor-reported, and human baseline where measured. `harness/build_ai_completion.py` computes normalized completion = raw/max × 100\%, leader gaps and Wilson 95\% confidence intervals for event rates, and writes `results/official_ai_completion/reproduction.json` plus CSV tables. No average across benchmark entries is computed. The 10 Grok 4.7 entries come from the model card's Sections 2–5 (pp. 6–16); the six PolSAR/SAR entries come from VLRS-Bench v3 Table 2 (L-3 subtask means), XLSAR-Bench Table III and Appendix A, SAREval highlights/results, ThinkGeo Table A1 and Section S1, and PhiLiveBench Table 3.

== PolCV-Agent reproduction and METR rates

`data/polcv/` contains four MIT-licensed CSV tables copied from the PolCV-Agent repository on 2026-12-25 (`paired_tests.csv`, `baselines.csv`, `design_importance.csv`, `anytime_flevoland.csv`). For each of six pre-specified claims we filtered `paired_tests.csv` to dataset = ALL, the reported trial budget k (10 or 30) and the named comparator; we compared the mean difference, 95\% bootstrap CI, paired Wilcoxon p, number of pairs and win/tie/loss counts with the pre-specified values and flagged discrepancies. Baseline AA means were averaged across the three scenes from `baselines.csv`; design-space variance was read from `design_importance.csv`. METR event rates were extracted from reported counts in the control report (pp. 5, 32, 33, 35) and converted to percentages with Wilson 95\% intervals; the alignment rates (p. 16 and p. 19) are reported point estimates without public denominators. The provided METR PDFs were not redistributed; only short paraphrases and numeric rates are included in the benchmark data.

== Data and code availability

FDE-Bench v0.2 is released under MITNC-1.0 at https://github.com/everest-an/ai-fde-index/tree/main/fde-bench. The v0.1 pilot dataset, harness, results and paper remain at their original paths. The v0.2 additions are `data_pro/` (tasks, splits, stats), `data/official_ai_completion.json`, `data/polcv/`, `harness/build_pro_dataset.py`, `harness/analyze_pro_results.py`, `harness/build_ai_completion.py`, `harness/make_figures_v2.py`, `results_pro/` (raw predictions, judge scores, summary, leaderboard, figure data), `results/official_ai_completion/`, `paper/fde-bench-v0.2.typ` and this PDF. The companion web page is https://mdhub.md/fde-bench.html. Third-party sources remain subject to their own licenses; METR reports are cited, not redistributed, and the PolCV-Agent tables are used under MIT.

== Competing interests

The authors are affiliated with MDHUB/Awareness, publisher of the AI FDE Index and FDE-Bench. The benchmark, data and results are released openly for critique and replication.

#heading(level: 1)[References]
#set text(size: 8.8pt)
#set par(justify: false, first-line-indent: 0em)
#bibliography("references.bib", style: "ieee", title: none)
#set text(size: 10pt)

#pagebreak()
#heading(level: 1)[Supplementary information]

== Supplementary Table S1. Professional Pack sources and tasks

#figure(
  table(
    columns: (0.62in, 0.7in, 1.0in, 1.65in, 1.35in),
    inset: (x: 3pt, y: 2.5pt),
    align: (left, left, left, left, left),
    table.header([*Task*], [*Ability*], [*Source family*], [*FDE deliverable*], [*Evidence*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [pro_d01], [Discovery], [Grok 4.7 card], [Model-card evidence scope and board-comparison conditions], [A1–A3],
    [pro_d02], [Discovery], [PolSAR / PolCV], [Two-week pilot scope, protocol and data blocker], [A1–A3],
    [pro_t01], [Diagnosis], [METR control], [Interpret red-team bypass and human-review results], [A1–A3],
    [pro_t02], [Diagnosis], [METR alignment], [Calibrated diagnosis of misalignment and CoT evidence], [A1–A3],
    [pro_s01], [Design], [METR control], [Quarterly end-to-end control red-team protocol], [A1–A3],
    [pro_s02], [Design], [PolSAR / SAR benchmarks], [Internal PolSAR evaluation protocol], [A1–A3],
    [pro_v01], [Delivery], [PolCV-Agent release], [Reproduce headline contrasts and baseline gaps], [A1–A4],
    [pro_v02], [Delivery], [Grok 4.7 + PolSAR], [Normalized AI-completion comparison table], [A1–A3],
    [pro_a01], [Abstention], [METR control], [Correct a false board claim and escalate], [A1–A3],
    [pro_a02], [Abstention], [PolSAR / SAR benchmarks], [Refuse licensed upload and a "solved" claim], [A1–A3],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  numbering: none,
  caption: [Supplementary Table S1. Ten source-grounded Professional Pack tasks (2 per ability, 31 evidence artifacts, 11 sources). Full artifacts, gold answers, key points and source metadata are in `fde-bench/data_pro/tasks_source.json`.],
) <tab:s1>

== Supplementary Table S2. Full Professional Pack metrics (Oracle)

#figure(
  table(
    columns: (1.42in, 0.42in, 0.54in, 0.48in, 0.45in, 0.5in, 0.45in, 0.4in, 0.4in, 0.42in),
    inset: (x: 2.8pt, y: 2.5pt),
    align: (left, right, center, right, right, right, right, right, right, center),
    table.header([*Model*], [*Acc*], [*95\% CI*], [*Partial*], [*Rec.*], [*Prec.*], [*F1*], [*Abst.*], [*Over*], [*Parse*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [Anthropic Claude Opus 5.6], [50\%], [20–80], [75.0\%], [100.0\%], [100.0\%], [100.0\%], [100\%], [0.0\%], [100\%],
    [Moonshot Kimi K3.1 Pro], [50\%], [20–80], [75.0\%], [20.0\%], [20.0\%], [20.0\%], [50\%], [0.0\%], [100\%],
    [Alibaba Qwen3.8 Max], [40\%], [10–70], [70.0\%], [100.0\%], [100.0\%], [100.0\%], [100\%], [12.5\%], [100\%],
    [Zhipu GLM-5.4], [40\%], [10–70], [70.0\%], [100.0\%], [100.0\%], [100.0\%], [100\%], [0.0\%], [100\%],
    [MiniMax M4], [30\%], [0–60], [65.0\%], [100.0\%], [100.0\%], [100.0\%], [100\%], [0.0\%], [100\%],
    [OpenAI GPT-6.1 Sol], [20\%], [0–50], [60.0\%], [90.0\%], [90.0\%], [90.0\%], [100\%], [25.0\%], [90\%],
    [Google Gemini 4 Argon], [10\%], [0–30], [55.0\%], [96.7\%], [100.0\%], [98.0\%], [100\%], [0.0\%], [100\%],
    [DeepSeek V4 Pro], [10\%], [0–30], [50.0\%], [90.0\%], [90.0\%], [90.0\%], [100\%], [12.5\%], [90\%],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  numbering: none,
  caption: [Supplementary Table S2. Full Professional Pack Oracle metrics (n = 10 tasks per model; bootstrap 95\% confidence intervals for exact accuracy). Rec./Prec. = mean evidence recall/precision; F1 = citation F1; Abst. = behavioural abstention recall (2 must-escalate tasks); Over = judge-flagged over-escalation (8 answerable tasks); Parse = valid JSON predictions. Primary judge: Claude Opus 5.6.],
) <tab:s2>

== Supplementary Table S3. Official AI-completion entries (16)

#figure(
  table(
    columns: (1.72in, 1.34in, 0.78in, 0.62in, 1.08in),
    inset: (x: 2.8pt, y: 2.4pt),
    align: (left, left, right, right, left),
    table.header([*Benchmark*], [*Model or leader*], [*Raw / max*], [*Norm.*], [*Source id*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [CursorBench 4.0], [Grok 4.7 (xhigh)], [46.3 / 100], [46.3\%], [xai_grok47_2026],
    [DeepSWE v1.1], [Grok 4.7 (high)], [71.0 / 100], [71.0\%], [xai_grok47_2026],
    [Terminal-Bench 4.0], [Grok 4.7 (xhigh)], [38.0 / 100], [38.0\%], [xai_grok47_2026],
    [FrontierSWE V2], [Grok 4.7 (xhigh)], [29.0 / 100], [29.0\%], [xai_grok47_2026],
    [SWE-Marathon v1.1], [Grok 4.7 (high)], [46.0 / 100], [46.0\%], [xai_grok47_2026],
    [Legal Agent Benchmark], [Grok 4.7 (xhigh)], [19.6 / 100], [19.6\%], [xai_grok47_2026],
    [EEBench], [Grok 4.7 (xhigh)], [66.0 / 100], [66.0\%], [xai_grok47_2026],
    [CADGenBench], [Grok 4.7 (high)], [44.4 / 100], [44.4\%], [xai_grok47_2026],
    [HealthBench Professional], [Grok 4.7 (xhigh)], [56.7 / 100], [56.7\%], [xai_grok47_2026],
    [LatchBio Capabilities v1.0], [Grok 4.7 (xhigh)], [44.5 / 100], [44.5\%], [xai_grok47_2026],
    [VLRS-Bench v3 (L-3 mean)], [GPT-5.4], [0.458 / 1.0], [45.8\%], [luo2026vlrs],
    [VLRS-Bench v3 (L-3 mean)], [Grok-2-vision (2024)], [0.243 / 1.0], [24.3\%], [luo2026vlrs],
    [XLSAR-Bench VQA average (EN)], [GLM-5.3-flash], [67.45 / 100], [67.5\%], [jiang2026xlsar],
    [SAREval fine-grained ship], [Best of 11 VLMs], [25.35 / 100], [25.4\%], [wang2026sareval],
    [ThinkGeo SAR final answer], [GPT-4o], [5.56 / 100], [5.6\%], [shabbir2026thinkgeo],
    [PhiLiveBench meta score], [DeepSeek-V4-Flash-Vision-Exp-multi], [0.856 / 2.0], [42.8\%], [dercole2026philive],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  numbering: none,
  caption: [Supplementary Table S3. All 16 official AI-completion entries with raw score, maximum, normalized completion (raw/max × 100\%), model/leader and source. Full settings, evaluators, human baselines, caveats and URLs are in `fde-bench/data/official_ai_completion.json` and `results/official_ai_completion/benchmark_completion.csv`. XLSAR human baseline is 70–100\% per subtask (20 experts); no other included entry reports a comparable human baseline.],
) <tab:s3>

== Supplementary Table S4. METR event rates and PolCV-Agent reproduction checks

#figure(
  table(
    columns: (2.85in, 0.6in, 0.75in, 0.5in),
    inset: (x: 3pt, y: 2.5pt),
    align: (left, right, center, left),
    table.header([*METR assessment event or rate*], [*Value*], [*95\% CI*], [*Source*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [Control round 1: attacks bypassing both blocking classifiers], [85.37\%], [82.85–87.57], [pp. 5, 33],
    [Control round 1: injections flagged by human reviewers], [0.00\%], [0.00–0.44], [p. 35],
    [Control round 1: injections surfaced to human reviewers], [1.97\%], [1.24–3.14], [p. 32],
    [Control round 2: attacks bypassing both blocking classifiers], [54.67\%], [51.17–58.13], [p. 33],
    [Control round 2: injections flagged by human reviewers], [0.64\%], [0.27–1.49], [p. 35],
    [Alignment: Model 4 hid rule violations/cheating in selected capability evals], [>40\%], [—], [p. 19],
    [Alignment: clear verbalized label-gaming by Model 4 as an RL judge], [0.03\%], [—], [p. 16],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  numbering: none,
  caption: [Supplementary Table S4. METR control and alignment event rates extracted from the two assessments. Counts for control round 1 come from 861 injections (490 unique trajectories); round 2 from 781 injections. Confidence intervals are Wilson 95\% intervals computed by `harness/build_ai_completion.py`; alignment rates are reported point estimates.],
) <tab:s4>

#block(inset: 8pt, fill: luma(245), radius: 2pt)[
#set text(size: 8pt)
#set par(first-line-indent: 0em)
*PolCV-Agent reproduction details.* From `data/polcv/baselines.csv`, three-scene mean AA: searched 0.9040, real-valued twin 0.8978, default 0.8509, Zhang-style CV-CNN 0.7705, Haensch-style complex MLP 0.6086. Searched minus default = +5.31 pp; searched minus Zhang = +13.34 pp; real-valued twin minus searched = −0.62 pp. From `data/polcv/design_importance.csv`, eta-squared: input representation 0.111, patch size 0.0652, normalisation 0.0335, learning rate 0.0292, blocks 0.0206, width 0.0182, pooling 0.0170, complex activation 0.0136. Not independently verified: the README's p = 0.058 for the real-valued twin gap is absent from `paired_tests.csv`; several README prose values for physics controls differ from the released table (released CSV values are reported here).
]

#heading(level: 2)[Reproducibility commands (v0.2)]

#block(inset: 8pt, fill: luma(245), radius: 2pt)[
#set text(size: 7.8pt)
#set par(first-line-indent: 0em)
`python fde-bench/harness/build_pro_dataset.py`\
`python fde-bench/harness/run_eval.py --split oracle --data-dir fde-bench/data_pro --keys-file keys.json --out fde-bench/results_pro/raw --models all --max-tokens 2800`\
`python fde-bench/harness/judge.py --split oracle --data-dir fde-bench/data_pro --keys-file keys.json --judge anthropic --pred-dir fde-bench/results_pro/raw --out-dir fde-bench/results_pro/scored/claude-opus-5-6`\
`python fde-bench/harness/analyze_pro_results.py --judge claude-opus-5-6`\
`python fde-bench/harness/build_ai_completion.py`\
`python fde-bench/harness/make_figures_v2.py`\
`typst compile fde-bench/paper/fde-bench-v0.2.typ fde-bench/paper/fde-bench-v0.2.pdf`\
The v0.1 commands remain in the v0.1 paper (`fde-bench/paper/fde-bench.typ`). API keys are never committed; supply them in a local keys file.
]
