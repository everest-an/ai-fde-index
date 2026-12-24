# AI FDE 指数 — Benchmark 报告 v1.0

**衡量企业 AI 部署深度：AI FDE 指数的 Benchmark 审计与评估协议**  
MDHUB（Awareness）于 2026-12-24 发布 · 配套 [AI FDE 指数 — 开放标准 v1.0](./SPEC.zh-CN.md)（公开草案，不是认证）

📄 **论文 PDF：** [`paper/ai-fde-index-benchmark.pdf`](./paper/ai-fde-index-benchmark.pdf)  
🧾 **论文源码：** [`paper/ai-fde-index-benchmark.typ`](./paper/ai-fde-index-benchmark.typ)  
📊 **审计数据：** [`benchmark/data/benchmarks.json`](./benchmark/data/benchmarks.json) · [`benchmark/data/audit_summary.json`](./benchmark/data/audit_summary.json)  
🧪 **案例数据：** [`benchmark/data/jevbench_case_study.json`](./benchmark/data/jevbench_case_study.json)  
🔗 **官网页面：** https://mdhub.md/ai-fde-index.html · **中文：** https://mdhub.md/zh/ai-fde-index.html

## 核心结论

AI FDE 指数 v1.0 用四个阶段锚点衡量 AI 部署深度：**1% 辅助**、**50% 替代一名员工**、**80% 新产品与市场**、**100% 替代老板**（另有 0% 基线）。每个锚点都有完整门槛和最短时间窗口（30 / 90 / 90 / 180 天）。

本 Benchmark 报告回答：**行业标准 AI 测评能否作为这些门槛的证据？** 我们审计了 **20 个公开基准**（GDPval、τ²-bench、τ³-Banking、BFCL v4、SWE-bench Verified、OSWorld 2.0、GAIA、TheAgentCompany、SWE-Lancer、PaperBench、MLE-bench、RE-Bench、Vending-Bench 3、CEO-Bench Long Game、CEO-Bench Strategic Resource Reallocation、JevBench、MMLU-Pro、GPQA Diamond、IFEval、HLE），按 **7 个门槛相关标准**评分，并映射到 SPEC v1.0 的 **14 条规范门槛条件**。

### 主要发现

| 发现 | 结果 |
|---|---|
| 各锚点基准审计均分（满分 14） | **1%：2.5 · 50%：8.8 · 80%：10.0 · 100%：3.5** |
| 14 条规范门槛条件的覆盖 | **0 条直接测量 · 7 条部分代理 · 7 条完全未测** |
| 治理 / 问责维度 | 20 个基准中 **19 个为 0 分**；仅 OSWorld 2.0 得 1 分（安全报告） |
| 经济 / 市场证据 | 仅 SWE-Lancer 得 2 分（真实赏金）；80% 基准只用模拟 P&L / 商业价值，没有真实外部客户 |
| 长程能力 | OSWorld 2.0 最佳仅完成 **20.6%**（人类中位约 1.6 小时/任务）；TheAgentCompany **30%**；PaperBench **21.0%**；MLE-bench **64.44%** any-medal |
| 基准有效性风险 | Vending-Bench 2 因需求模拟被利用而退役；MLE-bench 2026-04 暂停新提交；JevBench 公开集可被训练；GAIA 头部使用多模型脚手架 |
| 手跑案例 | JevBench Public 231（Levanto Sage）：**200/231 = 86.58%**（Wilson 95% CI 81.6–90.4%），Brier **0.1624**，ECE **0.0638**，231/231 严格 schema 有效，p50 **1.18 s**，总成本 **$0.0152** |

### 一句话结论

**Benchmark 可以证伪能力声明，但不能认证部署深度。**

- **1%**：助手能力 + 组织采用证据（使用日志、人工复核、30 天）。基准只测回答质量。
- **50%**：强领域相关、强可靠性约束。任务基准在有限领域分数很高（τ²-bench 87.9% Pass¹、GAIA 测试均分 94.35%、SWE-bench Verified 76.8%），但长程电脑操作与完整岗位覆盖远未达标；没有基准能证明真实 FTE 岗位范围、有记录的人工验收和 90 天持续部署。
- **80%**：R&D 与模拟经营代理很强（MLE-bench、PaperBench、RE-Bench、Vending-Bench 3、CEO-Bench Long Game），但没有基准验证真实外部付费客户、真实收入或 90 天可重复获客渠道。
- **100%**：最薄弱、最制度化的锚点。CEO-Bench 与 JevBench 测决策质量与长程经营，但没有任何基准测量真实最高决策权、书面可撤销章程、关键人事决策、可归因 P&L 的审计决策日志、受托责任/否决权，或 180 天真实掌权。

## 建议的评估协议（非规范）

1. **范围与窗口**：确定法律实体 / 业务单元 / 运营团队，以及 30/90/90/180 天窗口。
2. **能力筛查**：选 1–2 个相关基准，记录版本/切分、模型与脚手架、指标、日期、基线和限制；benchmark 永不换算成锚点分数。
3. **收集运营证据**：按门槛收集日志、验收记录、发票/付费客户、章程、决策日志、P&L、否决记录等。
4. **裁定与标注**：逐档通过；只报 0/1/50/80/100；标注「自我声明」或「已核验」。
5. **公布与复评**：附能力筛查附录；证据或能力变化时重新评估。

论文还给出反作弊清单（held-out/密封评测、重复试验与方差、防利用审计、披露脚手架、人类/规则基线、审计轨迹）和可选的报告附加行。SPEC v1.0 的四个锚点与门槛不变。

## 复现

```bash
# 可选：从官方 harness 汇总重建 JevBench Public-231 案例聚合数据
python benchmark/case-study/build_case_study.py \
  --summary benchmark/case-study/jevbench_public231_sage_summary.json \
  --results <path/to/results.jsonl> \
  --out benchmark/data/jevbench_case_study.json

# 重算审计汇总与图表
python benchmark/analyze.py

# 编译论文（Typst 0.15+）
typst compile paper/ai-fde-index-benchmark.typ paper/ai-fde-index-benchmark.pdf
```

`build_case_study.py --results` 所需的 231 行 `results.jsonl` 未随仓库再分发，以避免重新发布基准提示词；聚合结果已提交在 `benchmark/data/jevbench_case_study.json`，官方 harness 汇总在 `benchmark/case-study/`。

## 引用

```text
MDHUB (2026). Measuring Enterprise AI Deployment Depth: A Benchmark Audit and
Assessment Protocol for the AI FDE Index — Benchmark Report v1.0.
https://mdhub.md/ai-fde-index.html
```

## 许可证

随 AI FDE 指数仓库按 MIT + NO CLAUDE License（MITNC-1.0）发布；见 [LICENSE](./LICENSE)。
