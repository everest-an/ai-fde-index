# PolCV-Agent result tables (vendored for local reproduction)

These CSV tables are copied from the MIT-licensed release of the PolCV-Agent study:

- Repository: https://github.com/anonymerauthor/polsar-cvnn-llm-agent
- Study: *Do large language model agents need polarimetric physics? A budget-matched study of complex-valued network design for PolSAR land-cover classification.*
- Accessed: 2026-12-25
- License: MIT (see upstream `LICENSE`)

Files:

| File | Contents |
|---|---|
| `paired_tests.csv` | Paired AA contrasts (mean difference, bootstrap CI, Wilcoxon p, n, wins/ties/losses) by dataset, trial budget `k`, and comparator |
| `baselines.csv` | Baseline AA/OA for default, Haensch-style complex MLP, Zhang-style CV-CNN, real-valued twin, and searched models |
| `design_importance.csv` | Design-space variance (eta-squared) and permutation importance |
| `anytime_flevoland.csv` | Anytime AA by trial budget for Flevoland (context only; not used in the headline reproduction) |

`harness/build_ai_completion.py` recomputes the FDE-Bench v0.2 reproduction checks from these files and writes `results/official_ai_completion/`. Values in the upstream README that are not derivable from the released tables are flagged as not independently verified (e.g., the p=0.058 for the real-valued twin gap).
