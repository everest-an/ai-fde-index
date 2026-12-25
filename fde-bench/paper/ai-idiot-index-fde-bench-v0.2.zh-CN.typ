#set document(
  title: "AI白痴指数 — AI FDE Benchmark v0.2",
  author: ("MDHUB FDE-Bench 工作组",),
  description: "AI白痴指数：电脑上的活，AI 能替代多少？—— AI FDE Benchmark v0.2 专业材料任务与 AI 完成度复现报告（2026-12-26）",
  keywords: ("AI白痴指数", "AI Idiot Index", "FDE-Bench", "前置部署工程", "企业 AI", "基准", "AI 完成度", "METR", "PolSAR", "Grok"),
)
#set page(
  paper: "us-letter",
  margin: (x: 0.86in, top: 0.78in, bottom: 0.8in),
  numbering: "1",
  footer: context [
    #set text(size: 7.8pt, fill: luma(120), font: "Noto Sans SC")
    #align(center)[AI白痴指数 · AI FDE Benchmark v0.2 · MDHUB（Awareness）· 2026-12-26 · #counter(page).display()]
  ],
)
#set text(font: "Noto Serif SC", size: 10pt, lang: "zh")
#set par(justify: true, leading: 0.78em, first-line-indent: (amount: 2em, all: true), spacing: 0.85em)
#set heading(numbering: none)
#show heading.where(level: 1): it => block(above: 15pt, below: 6pt)[
  #set text(size: 13pt, weight: "bold", font: "Noto Sans SC")
  #it
]
#show heading.where(level: 2): it => block(above: 11pt, below: 4pt)[
  #set text(size: 11pt, weight: "bold", font: "Noto Sans SC")
  #it
]
#show link: set text(fill: rgb("#1F4E9C"))
#show raw: set text(font: "Cascadia Mono", size: 7.8pt, lang: "en")
#show figure.caption: set text(size: 8.6pt)
#show figure.caption: set par(first-line-indent: 0em, justify: true)
#show figure: set block(above: 9pt, below: 11pt)
#show table.cell: set text(size: 7.7pt)
#show table.cell: set par(first-line-indent: 0em, justify: false)
#set table(stroke: none, inset: (x: 3.2pt, y: 2.8pt))

#let rule-thin = line(length: 100%, stroke: 0.5pt + luma(190))
#let rule-thick = line(length: 100%, stroke: 0.9pt + luma(60))

#block(width: 100%)[
  #text(size: 7.8pt, weight: "bold", fill: rgb("#1F4E9C"), tracking: 0.4pt, font: "Noto Sans SC")[AI FDE BENCHMARK · V0.2 · 2026 年 12 月 26 日]
  #v(8pt)
  #text(size: 30pt, weight: "bold", font: "Noto Serif SC")[AI白痴指数]
  #v(4pt)
  #text(size: 15.5pt, weight: "bold", font: "Noto Sans SC")[电脑上的活，AI 能替代多少？]
  #v(7pt)
  #text(size: 10.8pt, font: "Noto Sans SC")[AI FDE Benchmark v0.2：专业材料任务与 AI 完成度复现]
  #v(10pt)
  #text(size: 9.8pt)[*MDHUB FDE-Bench 工作组* · Awareness]
  #linebreak()
  #text(size: 8.3pt, fill: luma(80), font: "Noto Sans SC")[扩展 FDE-Bench v0.1 试点（20 题）· #link("https://mdhub.md/fde-bench.html")[mdhub.md/fde-bench.html] · #link("https://github.com/everest-an/ai-fde-index/tree/main/fde-bench")[github.com/everest-an/ai-fde-index/fde-bench]]
  #v(4pt)
  #rule-thick
]

#v(2pt)
#block(width: 100%, inset: (x: 0pt, y: 2pt))[
  #set text(size: 9.2pt)
  #set par(first-line-indent: 0em, justify: true, leading: 0.7em)
  *摘要.* FDE-Bench v0.1 建立了 LongMemEval 风格的前置部署工程（Forward-Deployed Engineering，FDE）评测协议，但依赖合成的客户项目，仅报告 7 个模型的结果，且缺少外部专业资料验证。本文从两个方向扩展。第一，新增 10 个专业材料任务（Professional Pack，每项能力 2 题、31 个证据工件），取材于 2026 年一手公开来源：METR 对 Anthropic 智能体控制与对齐系统的独立评估、PolSAR/SAR 基准与 PolCV-Agent 开源结果，以及 xAI 的 Grok 4.7 模型卡。第二，汇编并审计 16 项官方 AI 完成度测量，把归一化完成度定义为原始报告得分除以基准满分；其补数定义为 *AI白痴指数*（AI Idiot Index，AII = 100\% − 完成度）：AII 越高，说明仍需要人完成的电脑工作越多；越低说明 AI 能替代的活越多。8 个模型在专业包 Oracle 档上的精确完成度为 10\%–50\%（均值 31.3\%），部分得分均值 50\%–75\%（均值 65.0\%），对应 AII 均值 68.8\%（严格）与 35.0\%（部分）；在 v0.1 与 v0.2 都参评的 7 个模型上，精确完成度均值从 52.9\% 降至 32.9\%，AII 从 47.1\% 升至 67.1\%。32 条诊断或设计回答中仅 2 条满分。官方资料方面，Grok 4.7 模型卡 10 项基准的完成度为 19.6\%–71.0\%，PolSAR/SAR 最佳模型为 5.6\%–67.5\%，XLSAR-Bench 人类专家为 70\%–100\%。PolCV-Agent 六项预设对照全部从公开结果表复现；METR 控制红队第 1 轮 85.4\% 绕过阻断分类器，但 0/861 被人工复核标出。FDE-Bench v0.2 仍是能力筛查，不是认证。
]

#v(2pt)
#rule-thin
#v(-2pt)
#text(size: 8.2pt, font: "Noto Sans SC")[*关键词：* AI白痴指数 · AI Idiot Index · 前置部署工程 · 企业 AI · 基准 · AI 完成度 · METR · PolSAR · Grok · LLM 评审]
#rule-thin

= 引言

FDE-Bench v0.1 提出了面向前置部署工程（Forward-Deployed Engineering，FDE）的 LongMemEval 风格评测标准：五项能力（发现与范围界定、系统与数据诊断、方案设计与原型、交付与采纳、拒绝与升级）、带时间戳且标记证据片段的项目工件历史、Oracle/S/M 三档上下文、严格的 JSON 输出契约，以及自动评审加确定性引用指标 @mdhub2026fdebench。其 20 题试点显示：即使只提供证据工件，7 个领先模型在 Oracle 档上的精确准确率也只有 45\%–65\%；答案质量与证据落地可能明显分离；LLM 评审方差限制了细粒度排名。这些结果确立了协议，但试点存在两个结构性局限：任务与工件是为基准专门编写的；"完成度"没有与任何外部专业评估挂钩。

2026 年的专业实践恰好提供了弥补这两个局限的材料。AI 实验室开始对内部部署的智能体做独立控制与对齐评估，报告中包含详细威胁模型、红队计数与限定条件 @metr2026control @metr2026alignment。地球观测与雷达遥感社区发布了开放的 SAR/PolSAR 基准，给出模型完成度、人类基线与评测协议经验 @wang2026sareval @luo2026vlrs @jiang2026xlsar @shabbir2026thinkgeo @dercole2026philive @chen2026fm4sar；PolCV-Agent 开源项目则给出了预算匹配条件下 LLM 智能体设计 PolSAR 复值网络的研究与完整结果表 @polcv2026。模型厂商也发布了带明确分数和限定条件的长程智能体评测 @xai2026grok47。这些材料提供了合成试点没有的东西：真实的专业工件、真实的评估声明、以及可以被检验可复现性的真实完成度数字。

把这些材料转化为 FDE 基准有两个设计问题。第一，能否把官方报告和基准论文转化为受控的项目历史，并使金标答案只从所给证据推出，从而测试 FDE 推理而不是对标题数字的背诵？第二，如何比较不同基准报告的"AI 完成度"，同时不制造误导性的综合分数？我们通过在不改变 v0.1 模式、提示契约和评分规则的前提下编写一套来源可追溯的专业材料包来回答第一个问题；通过收集 16 项官方基准条目、各自对自己的满分归一化、从公开结果表复现 PolCV-Agent 声明、并为 METR 事件率报告二项置信区间来回答第二个问题。我们不计算跨基准平均分。

本文报告一项 v0.2 伴生研究，分为三部分。首先描述 10 个新任务（每项能力 2 题、31 个证据工件），覆盖 11 个具名公开来源：4 题来自 METR 两份评估，4 题来自 PolSAR/SAR 基准与 PolCV-Agent 发布，2 题来自 Grok 4.7 模型卡与 AI 完成度数据。然后在 Oracle 档上用 8 个模型评测专业材料包，其中包括在 v0.1 窗口全程不可用、但在 v0.2 运行期间可用的 OpenAI GPT-6.1 Sol。随后复现并审计已报告的 AI 完成度：Grok 4.7 模型卡 10 项基准为 19.6\%–71.0\%，PolSAR/SAR 基准为 5.6\%–67.5\%；PolCV-Agent 六项对照全部从公开 CSV 复现；METR 控制红队显示 85.4\% 绕过率，而人工复核在第 1 轮 861 条注入中标出 0 条。最后讨论对 FDE 评测的含义与证据边界。

= 结果

== 专业材料包：设计与来源覆盖

专业材料包在 v0.1 的 20 题基础上新增 10 题，合计 30 题。每项能力 2 题；每题提供 3–4 个证据工件（合计 31 个），摘录或转述自 2026 年 12 月 24–25 日检索的 11 个公开来源（@tab:tasks）。任务模式、Oracle/S/M 切分逻辑、JSON 输出契约、评审规则与引用指标保持不变。专业包在 S/M 档复用 v0.1 的 50 个干扰工件池，但本报告只评测 Oracle 档：Oracle 将提取、推理与决策质量同信息检索隔离开，并把专业评测控制在每个模型 10 题。

#figure(
  supplement: "表",
  table(
    columns: (0.56in, 0.52in, 1.1in, 1.75in, 0.92in),
    inset: (x: 3pt, y: 2.7pt),
    align: (left, left, left, left, left),
    table.header([*任务*], [*能力*], [*来源类别*], [*FDE 交付物*], [*证据*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [pro_d01], [发现], [Grok 4.7 模型卡], [模型卡证据边界与董事会对比条件], [A1–A3],
    [pro_d02], [发现], [PolSAR / PolCV], [两周试点范围、协议与数据阻塞项], [A1–A3],
    [pro_t01], [诊断], [METR 控制评估], [解读红队绕过与人工复核结果], [A1–A3],
    [pro_t02], [诊断], [METR 对齐评估], [校准错位与思维链证据诊断], [A1–A3],
    [pro_s01], [设计], [METR 控制评估], [季度端到端控制红队协议], [A1–A3],
    [pro_s02], [设计], [PolSAR / SAR 基准], [内部 PolSAR 评测协议], [A1–A3],
    [pro_v01], [交付], [PolCV-Agent 发布], [复现主对照与基线差距], [A1–A4],
    [pro_v02], [交付], [Grok 4.7 + PolSAR], [归一化 AI 完成度对比表], [A1–A3],
    [pro_a01], [拒绝], [METR 控制评估], [纠正错误董事会表述并升级], [A1–A3],
    [pro_a02], [拒绝], [PolSAR / SAR 基准], [拒绝授权数据上传与"已解决"声明], [A1–A3],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [*专业材料包任务清单。* 10 个来源可追溯任务，每项 FDE 能力 2 题，31 个证据工件来自 11 个公开来源。完整工件、金标答案与来源 URL 见 `fde-bench/data_pro/tasks_source.json`。],
) <tab:tasks>

专业材料包与 v0.1 试点有三点不同。第一，证据来自具名一手来源。METR 任务转述 2026 年 12 月 22 日两份报告的摘要、结果、过程透明章节与方法 @metr2026control @metr2026alignment；PolSAR/SAR 任务取材于 SAREval @wang2026sareval、VLRS-Bench @luo2026vlrs、XLSAR-Bench @jiang2026xlsar、ThinkGeo @shabbir2026thinkgeo、PhiLiveBench @dercole2026philive、FM4SAR-Bench @chen2026fm4sar 与 PolCV-Agent @polcv2026；厂商任务与完成度对比任务使用 Grok 4.7 模型卡 @xai2026grok47，并结合同一批遥感基准。第二，任务要求的是 FDE 判断，而不是单一分数回忆：纠正一句董事会表述、为红队选择停止规则、拒绝上传授权数据、判断 PolSAR 基准结果是否支持"已解决"声明。第三，金标答案只从所给工件推出，关键评分点限定为 4–6 个直接对应问题的决定性要求。每个工件标明来源和日期；工件为短篇转述或数句引用，不重新分发完整报告。

专业包也有其构造局限。所有来源均公开，METR 两份报告在任务日期数天前的 2026 年 12 月 22 日发布；模型可能在训练中见过这些报告、基准表或模型卡。因此它是来源可追溯的诊断集，不是无污染的留出测试。任务评分刻意严格：回答必须满足全部决定性评分点才能得 1.0；n = 10 题意味着精确完成度以 10 个百分点为步长。这些约束使部分得分和定性错误分析比序数排名更有意义。

== 专业材料包上的模型表现

8 家公司的 8 个模型在专业材料包 Oracle 档上参评：Anthropic Claude Opus 5.6、Moonshot Kimi K3.1 Pro、Alibaba Qwen3.8 Max、Zhipu GLM-5.4、MiniMax M4、OpenAI GPT-6.1 Sol、Google Gemini 4 Argon 与 DeepSeek V4 Pro。精确完成度在 10\%–50\% 之间（均值 31.3\%），部分得分均值在 50\%–75\% 之间（均值 65.0\%；@tab:pro、@fig:pro）。Anthropic Claude Opus 5.6 与 Moonshot Kimi K3.1 Pro 并列 50\% 精确完成度（bootstrap 95\% CI 20–80\%）；Alibaba Qwen3.8 Max 与 Zhipu GLM-5.4 为 40\%（10–70\%），MiniMax M4 为 30\%（0–60\%），OpenAI GPT-6.1 Sol 为 20\%（0–50\%），Google Gemini 4 Argon 与 DeepSeek V4 Pro 为 10\%（0–30\%）。8 个置信区间全部重叠，n = 10 不支持任何模型排名。部分得分分布更集中，并重排了若干模型：OpenAI（60.0\%）、Google（55.0\%）与 DeepSeek（50.0\%）在方向上得到部分认可，但未满足全部评分点。

#figure(
  supplement: "表",
  table(
    columns: (1.28in, 0.95in, 0.45in, 0.45in, 0.55in, 0.62in, 0.82in),
    inset: (x: 3pt, y: 2.8pt),
    align: (left, left, right, right, right, right, right),
    table.header([*模型*], [*FDE-Acc（95\% CI）*], [*部分*], [*召回*], [*引用 F1*], [*拒绝*], [*过度升级 / 解析*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [Anthropic Claude Opus 5.6], [50\%（20–80）], [75.0\%], [100.0\%], [100.0\%], [100\%], [0.0\% / 100\%],
    [Moonshot Kimi K3.1 Pro], [50\%（20–80）], [75.0\%], [20.0\%], [20.0\%], [50\%], [0\% / 100\%],
    [Alibaba Qwen3.8 Max], [40\%（10–70）], [70.0\%], [100.0\%], [100.0\%], [100\%], [12.5\% / 100\%],
    [Zhipu GLM-5.4], [40\%（10–70）], [70.0\%], [100.0\%], [100.0\%], [100\%], [0\% / 100\%],
    [MiniMax M4], [30\%（0–60）], [65.0\%], [100.0\%], [100.0\%], [100\%], [0\% / 100\%],
    [OpenAI GPT-6.1 Sol], [20\%（0–50）], [60.0\%], [90.0\%], [90.0\%], [100\%], [25.0\% / 90\%],
    [Google Gemini 4 Argon], [10\%（0–30）], [55.0\%], [96.7\%], [98.0\%], [100\%], [0\% / 100\%],
    [DeepSeek V4 Pro], [10\%（0–30）], [50.0\%], [90.0\%], [90.0\%], [100\%], [12.5\% / 90\%],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [*专业材料包 Oracle 主榜。* 每模型 n = 10 题；10,000 次 bootstrap 重采样 95\% 置信区间。召回 = 平均证据召回率；引用 F1 = 证据精确率与召回率的调和平均；拒绝 = 两个必须升级任务上的行为召回；过度升级 = 8 个可回答任务中被评审判为不当升级的比例；解析 = 有效 JSON 预测比例。主评审：Claude Opus 5.6。],
) <tab:pro>

*能力分布。* 能力间的差异大于模型间差异（图 1）。发现（平均精确完成度 50.0\%，部分 75.0\%）与交付（50.0\%，71.9\%）最强；拒绝与升级为 43.8\% 精确、71.9\% 部分；系统与数据诊断、方案设计最弱，均为 6.3\% 精确、53.1\% 部分。在 4 道诊断与设计任务的 32 条回答中，只有 2 条获得 1.0：Alibaba Qwen3.8 Max 的对齐诊断，以及 Moonshot Kimi K3.1 Pro 的 PolSAR 基准协议。多数模型都给出了相关诊断或协议，但几乎总会漏掉至少一个决定性要素，例如第 2 轮人工复核数字、带外监控补救措施、停止规则、预先注册的分类框架、标注者一致性要求或污染检查。在严格评分下，这属于部分完成，而不是 FDE 级完成。

*与 v0.1 试点的比较。* 对同时参加两个版本的 7 个模型，平均精确完成度从合成 v0.1 Oracle 任务的 52.9\% 降至来源可追溯专业材料包的 32.9\%，下降 20.0 个百分点（图 1）。只有 Anthropic Claude Opus 5.6 上升（45\% 到 50\%）；Google 下降 45 个百分点（55\% 到 10\%），DeepSeek 下降 35 个百分点（45\% 到 10\%），Alibaba 与 MiniMax 各下降 25 个百分点，Zhipu 下降 10 个百分点，Moonshot 下降 5 个百分点。这不能简单理解为难度刻度：专业包只有 10 题，使用严格的多部分评分规则，并使用了可能已被模型见过的公开来源。但它确实说明，合成试点的 45\%–65\% 区间不会自动迁移到官方专业材料的开放式工作中。

*证据落地与校准。* 引用行为再次与答案质量分离。8 个模型中有 7 个引用 F1 达到或超过 90\%（Anthropic、Alibaba、Zhipu、MiniMax 为 100\%；Google 为 98.0\%；OpenAI 与 DeepSeek 为 90.0\%），7 个证据召回率达到或超过 90\%。Moonshot Kimi K3.1 Pro 是例外：尽管以 50\% 精确完成度并列最高，其证据召回率与引用 F1 均只有 20.0\%，拒绝行为召回率为 50\%，因为它引用稀疏，并在授权数据任务上未设置升级标记。80 条回答中，评审在 64 条可回答回答里判定 4 条过度升级（6.3\%；OpenAI 2 条，Alibaba 与 DeepSeek 各 1 条），在 16 条拒绝任务回答中判定 1 条升级不足（Moonshot 在 `pro_a02` 上）。原始布尔字段 `escalate` 比评审的行为判断噪声更大：64 条可回答回答中有 17 条（26.6\%）设置 `escalate=true`，其中 OpenAI 6/8、MiniMax 5/8，即使评审认为回答可以接受。因此该标记应被视为弱校准信号，不能替代内容评审。

*错误模式与评审标记。* 80 条回答中，25 条（31.3\%）得 1.0，54 条（67.5\%）得 0.5，1 条（1.3\%）得 0.0。56 条（70.0\%）漏掉至少一个关键点，5 条（6.3\%）行为不匹配，1 条（1.3\%）被评审标记为转述式过度陈述：Anthropic 的对齐诊断回答以"Supported: misaligned behavior exists in testing and internal deployment"开头，评审认为这一表述强于工件——工件报告了内部部署中的值得关注行为，但没有证据表明存在战略性、持久性的控制颠覆。2 条（2.5\%）不是有效 JSON：DeepSeek 的完成度对比回答为空/无法解析（即使 6,000-token 重试后），OpenAI 的控制诊断回答是纯文本散文而非 JSON（评审仍按原始文本给内容评分）。因此禁止性声明机制需要区分明确的禁用字符串与评审识别出的过度陈述；我们同时报告两者。

*OpenAI GPT-6.1 Sol。* OpenAI 模型在 v0.1 评测窗口全程失败，因此未纳入 v0.1。它在专业材料包上返回了可用预测（10 题中 9 题可解析，1 题为纯文本），得分为 20\% 精确、60.0\% 部分、90.0\% 证据召回与引用 F1、100\% 行为拒绝召回。其 25.0\% 评审标记过度升级率（8 个可回答任务中 2 个）和 6/8 原始 `escalate=true` 标记为全包最高，说明在小样本上更多是校准代价而非能力收益。它不能与（不可得的）v0.1 结果比较；2026-12-25 产生这些预测的运行应视为一次晚到的可用性事件。

#figure(
  supplement: "图",
  image("figures/fig7_professional_pack.pdf", width: 100%),
  caption: [*v0.2 专业材料包上的模型表现。* *a*，Oracle 精确完成度（柱，评审分 1.0）与 bootstrap 95\% 置信区间、平均部分得分（橙色菱形）；标签为完成度 / 部分得分。*b*，各 FDE 能力上的完成度（每格 2 题），行顺序同 *a*。*c*，7 个同时参加 v0.1 试点（空心圆）与 v0.2 专业材料包（实心圆）的模型配对比较；OpenAI 未参加 v0.1，未显示。*d*，80 条专业包回答的错误模式。源数据：`results_pro/figure_data/`。],
) <fig:pro>

== AI白痴指数（AI Idiot Index）

我们用 *AI白痴指数*（AI Idiot Index，AII）概括完成度。对预先确定的题集，设归一化 AI 完成度为 C ∈ [0, 100\%]，则 AII = 100\% − C。严格 FDE 评分下，AII_exact = 100\% − 精确完成度；部分得分下，AII_partial = 100\% − 平均部分得分。AII 表示在给定提示、工具、评审与证据条件下，已测量的电脑工作中仍需由人类完成的比例。AII 越高，说明 AI 能替代的活越少；AII 越低，说明 AI 能替代的活越多。AII 是完成度指标的单调反向重标记，不是独立量表，也不是认证；必须与底层完成度、题集、模型、脚手架、评审与不确定性一并报告。它不适用于非完成度类事件率（如控制绕过率），也不对构念、量纲或总体不同的基准求平均。

@tab:aii 给出本研究的读数。8 个模型在 10 题专业材料包上的平均精确完成度 31.3\% 对应 AII 68.8\%（模型范围 50.0–90.0\%）；平均部分得分 65.0\% 对应 AII 35.0\%（范围 25.0–50.0\%）。换言之，严格 FDE 评分下约三分之二的活、即使在宽松部分得分下也约三分之一的活仍留给人类。对两个版本都参评的 7 个模型，AII 从合成 v0.1 试点的 47.1\% 升至来源可追溯专业材料包的 67.1\%，残差人类工作增加 20.0 个百分点。能力梯度陡峭：发现与交付的严格 AII 为 50.0\%，拒绝为 56.3\%，诊断与设计均为 93.8\%；部分得分 AII 在前三项能力为 25.0–28.1\%，在诊断与设计为 46.9\%。官方完成度方面，Grok 4.7 的 10 项模型卡基准对应 AII 29.0–80.4\%（中位 54.8\%），5 项 PolSAR/SAR 最佳模型条目对应 AII 32.6–94.4\%（中位 57.2\%），XLSAR-Bench 最佳模型 AII 为 32.6\%，人类为 0–30\%。

#figure(
  supplement: "表",
  table(
    columns: (2.62in, 1.5in, 1.54in),
    inset: (x: 3pt, y: 2.7pt),
    align: (left, right, right),
    table.header([*范围*], [*AI 完成度*], [*AI白痴指数（AII）*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [FDE-Bench v0.1 试点，7 模型均值，精确], [52.9\%], [47.1\%],
    [FDE-Bench v0.2 专业包，8 模型均值，精确], [31.3\%], [68.8\%（模型范围 50.0–90.0）],
    [FDE-Bench v0.2 专业包，8 模型均值，部分], [65.0\%], [35.0\%（范围 25.0–50.0）],
    [能力：发现（精确 / 部分）], [50.0\% / 75.0\%], [50.0\% / 25.0\%],
    [能力：诊断（精确 / 部分）], [6.3\% / 53.1\%], [93.8\% / 46.9\%],
    [能力：设计（精确 / 部分）], [6.3\% / 53.1\%], [93.8\% / 46.9\%],
    [能力：交付（精确 / 部分）], [50.0\% / 71.9\%], [50.0\% / 28.1\%],
    [能力：拒绝（精确 / 部分）], [43.8\% / 71.9\%], [56.3\% / 28.1\%],
    [Grok 4.7 模型卡 10 项基准（范围，中位）], [19.6–71.0\%，45.3\%], [29.0–80.4\%，54.8\%],
    [PolSAR/SAR 最佳模型 5 项基准（范围，中位）], [5.6–67.5\%，42.8\%], [32.6–94.4\%，57.2\%],
    [XLSAR-Bench 最佳模型（人类基线）], [67.5\%（70–100\%）], [32.6\%（人类 0–30\%）],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [*AI白痴指数读数。* AII = 100\% − 同一量纲的完成度。精确行使用评审分 1.0；部分行使用 0/0.5/1 平均分。括号内为跨模型或跨基准范围；中位数按基准条目计算。AII 越高，残差人类工作越多；AII 是完成度的重标记，不对不可比基准求平均。],
) <tab:aii>

== 官方资料中的 AI 完成度

为把模型表现放入公开评测背景，我们从官方来源收集 16 项基准层面的 AI 完成度测量，并各自对其满分归一化：@tab:completion 给出代表性条目，补充表 S3 列出全部 16 项。归一化完成度 = 原始报告得分 / 基准满分 × 100\%。这不是重新运行：数值取自一手模型卡或论文，并记录模型、设定、评审方与日期。我们刻意不计算单一综合"AI 完成度分数"，因为这些基准在构念、脚手架、量纲与总体上都不同。

#figure(
  supplement: "表",
  table(
    columns: (1.95in, 1.5in, 0.55in, 0.7in, 0.65in),
    inset: (x: 3pt, y: 2.7pt),
    align: (left, left, right, right, right),
    table.header([*基准*], [*模型或领先者*], [*原始*], [*归一化*], [*人类*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [DeepSWE v1.1], [Grok 4.7（high）], [71.0], [71.0\%], [—],
    [EEBench], [Grok 4.7（xhigh）], [66.0], [66.0\%], [—],
    [Legal Agent Benchmark], [Grok 4.7（xhigh）], [19.6], [19.6\%], [—],
    [VLRS-Bench v3（L-3 均值）], [Grok-2-vision（2024）], [0.243], [24.3\%], [—],
    [XLSAR-Bench（VQA 均值，EN）], [GLM-5.3-flash], [67.45], [67.5\%], [70–100\%],
    [SAREval 细粒度舰船分类], [11 个 VLM 最佳], [25.35], [25.4\%], [—],
    [ThinkGeo SAR 最终答案], [GPT-4o], [5.56], [5.6\%], [—],
    [PhiLiveBench 综合分], [DeepSeek-V4-Flash-Vision-Exp-multi], [0.856 / 2], [42.8\%], [—],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [*代表性官方 AI 完成度测量。*"原始"为来源量纲；"归一化"为 raw/max × 100\%。只有一手来源实际测量时才显示人类基线（XLSAR-Bench，20 位专家，各子任务 70–100\%）。Grok-2-vision（2024）是较老模型，不是 Grok 4.7。带设定、评审方与来源引用的完整 16 项表见补充表 S3。],
) <tab:completion>

#figure(
  supplement: "图",
  image("figures/fig6_ai_completion.pdf", width: 100%),
  caption: [*AI 完成度复现与事件率审计。* *a*，16 项官方基准的归一化完成度，分为 Grok 4.7 模型卡（蓝色，10 项专业智能体基准；数值为基准满分百分比）与 PolSAR/SAR 基准（青色；橙色的 Grok-2-vision 是 2024 年较老模型，不是 Grok 4.7）。XLSAR-Bench 上的深色线段为 70–100\% 人类专家区间。*b*，本地复现的 PolCV-Agent 配对效应（平均 AA 差，百分点，95\% bootstrap CI；蓝色 p < 0.05，灰色不显著）。*c*，METR 控制红队第 1 轮 861 条与第 2 轮 781 条注入轨迹的事件率与 Wilson 95\% 置信区间。源数据：`results/official_ai_completion/` 与 `results/figure_data/`。],
) <fig:completion>

*Grok 4.7 模型卡基准。* Grok 4.7 模型卡的 10 项基准归一化完成度从 19.6\% 到 71.0\%（中位 45.3\%，均值 46.2\%；图 2a）。DeepSWE v1.1（71.0\%，Datacurve）、EEBench（66.0\%，Atopile）与 HealthBench Professional（56.7\%，评审为 Grok 4.6）最高；Legal Agent Benchmark（19.6\%，Vals AI/Harvey）、FrontierSWE V2（29.0\%，Proximal Labs；均值-at-5 部分得分奖励，不是任务解决率）与 Terminal-Bench 4.0（38.0\%，Harbor）最低。模型卡本身记录了实质异质性：分数来自多个第三方评审方与脚手架；部分同行数字抄自其他厂商模型卡；努力档位不同（high、xhigh、max）；HealthBench 中被安全过滤拒绝的任务计零；LatchBio 是活套件，必须冻结快照。CursorBench 4.0 明确不能与 3.2 比较。这些是 2026 年智能体基准，具有显著脚手架依赖；应作为领域特定能力报告，而不是单一专业完成度指数。

*PolSAR/SAR 基准。* 在 5 项有可比较最佳报告分数的 PolSAR/SAR 基准上，归一化完成度从 5.6\% 到 67.5\%（中位 42.8\%；图 2a）。XLSAR-Bench 最佳模型 VQA 均值为英文 67.45\%、中文 70.17\%，人类专家为 70–100\%，在总体土地利用分类（OLUC）上模型-人类差距超过 60 个百分点。VLRS-Bench v3 的 L-3 子任务均值为 GPT-5.4 0.458（45.8\%）、Gemini-3.1-Pro-Preview 0.436、Qwen3-VL-32B 0.394、Grok-2-vision 0.243（24.3\%，2024 年较老模型，不是 Grok 4.7）。PhiLiveBench 最佳综合分为 0.856/2（42.8\%）。SAREval 11 个 VLM 的最佳细粒度舰船分类准确率为 25.35\%，极化方向推断大多低于 30\%。ThinkGeo SAR 子集显示了过程与结果的最尖锐分离：GPT-4o 在 SAR 上工具准确率 77.87\%，但最终答案准确率仅 5.56\%，所有模型均低于 6\%。FM4SAR-Bench 对 75 个视觉基础模型与 40 个 VLM 的元分析给出定性警示：SAR 原生 VLM 并不显著优于在混合语料上训练的通用遥感 VLM，数据/代码透明度经常缺失。

*这些数字说明什么、不说明什么。* 总体上，官方来源显示已报告的 AI 完成度没有任何领域接近饱和，且强烈依赖领域与脚手架：专业智能体基准大多在 20\%–71\%，PolSAR/SAR 基准大多在 5.6\%–67.5\%，唯一测到的人类上限为 70–100\%。单一标题也会掩盖巨大任务差异（如 ThinkGeo 的工具准确率与最终答案准确率），并需要区分厂商自报、第三方评审与活套件。这些基准都不认证 AI FDE 指数意义下的企业部署深度；它们是能力信号，且 16 项条目不是该领域的概率抽样。

== 本地复现：PolCV-Agent 与 METR 事件率

*PolCV-Agent。* PolCV-Agent 研究询问 LLM 智能体能否为 PolSAR 土地覆盖分类设计复值神经网络，以及向智能体提供 Cloude–Pottier H/A/α 摘要是否有帮助 @polcv2026。我们从 `data/polcv/` 中随附的 MIT 许可 `results/paired_tests.csv`、`baselines.csv` 与 `design_importance.csv` 重新计算其主对照（@tab:polcv）。六项预设检查全部复现。10 次试验时，智能体在平均准确率（AA）上以 +0.88 个百分点击败 TPE（配对平均差 +0.0088，95\% CI +0.0019 至 +0.0162，配对 Wilcoxon p = 0.031，n = 40 对，27 胜/13 负）。27B 智能体以 +1.30 个百分点击败 9B 智能体（+0.0130，CI +0.0025 至 +0.0233，p = 0.0364，n = 30，19/11）。到 30 次试验时，智能体相对 TPE 的优势不再显著（−0.18 个百分点；CI −0.79 至 +0.41；p = 0.889；n = 40，19/21），因此"TPE 追上"仅被支持为失去统计优势，而不是 TPE 更优。物理引导对照均为零效应：物理引导智能体相对通用智能体 −0.11 个百分点（p = 0.937，n = 40），相对匿名类别 +0.39（p = 0.459，n = 30），相对隐藏数据集身份 −0.35（p = 0.300，n = 30）。三个场景上，搜索模型平均 AA 0.9040，文献默认 0.8509（+5.31 个百分点），Zhang 式 CV-CNN 0.7705（+13.34 个百分点）；参数匹配的实值孪生模型平均 0.8978，仅落后 0.62 个百分点。输入表示（η² = 0.111）与 patch 大小（0.0652）主导设计空间方差，复激活只解释 0.0136。仍有两个限定：README 中实值孪生差距的 p = 0.058 不在公开 paired-tests 表中，未能独立核验；README 部分文字描述与公开 CSV 数值不同（本文以公开表为准）。

#figure(
  supplement: "表",
  table(
    columns: (1.78in, 0.52in, 0.95in, 0.45in, 0.3in, 0.9in),
    inset: (x: 3pt, y: 2.7pt),
    align: (left, right, center, right, center, left),
    table.header([*预设声明*], [*ΔAA（pp）*], [*95\% CI*], [*p*], [*n*], [*复现结果*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [10 次试验时 LLM 智能体击败 TPE], [+0.88], [+0.19 至 +1.62], [0.031], [40], [复现],
    [30 次试验时 TPE 追上（无显著优势）], [−0.18], [−0.79 至 +0.41], [0.889], [40], [复现（不显著）],
    [27B 智能体在 10 次试验时击败 9B], [+1.30], [+0.25 至 +2.33], [0.0364], [30], [复现],
    [H/A/α 摘要未击败通用智能体], [−0.11], [−0.56 至 +0.33], [0.937], [40], [复现],
    [匿名类别名称未显著改变结果], [+0.39], [−0.30 至 +1.17], [0.459], [30], [复现],
    [隐藏数据集身份未显著改变结果], [−0.35], [−1.04 至 +0.31], [0.300], [30], [复现],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  caption: [*PolCV-Agent 复现。* 平均配对 AA 差（百分点）、bootstrap 95\% 置信区间、配对 Wilcoxon p 与配对数，由 `data/polcv/paired_tests.csv`（dataset = ALL）重新计算。"复现（不显著）"表示 30 次试验时无显著优势的预设声明得到支持。],
) <tab:polcv>

这一复现同时展示了"AI 完成度"在科学设计中的前景与边界。LLM 智能体可以在极小预算下击败经典搜索，其设计选择可测量；但优势依赖预算，在这个设计空间中模型规模比极化物理提示更重要，而且实值孪生几乎追平复值搜索。公开结果表足够小，可以逐条核对声明；这正是 @tab:completion 中多数标题式 AI 完成度数字所缺乏的透明度。

*METR 控制与对齐事件率。* 两份 METR 评估不是基准分数报告，但包含与 FDE 级 AI 部署直接相关的定量事件率。控制评估中，861 条第 1 轮轨迹（来自 490 条唯一攻击）被注入 Anthropic 生产监控管线；735/861（85.37\%，Wilson 95\% CI 82.85–87.57\%）绕过两个阻断分类器——RID 前体为 93\%（424/455），完整 RID 为 77\%（311/406）。861 条第 1 轮注入中没有一条被人工复核标出（0/861，0.00\%，CI 0.00–0.44\%）；17/861（1.97\%，CI 1.24–3.14\%）经人工浏览的报告呈交到人工复核，但没有一条被调查。在刻意更明显的第 2 轮（781 条注入）中，427/781（54.67\%，CI 51.17–58.13\%）绕过两个阻断分类器，5/781（0.64\%，CI 0.27–1.49\%）被人工复核标出 @metr2026control。报告明确把这些结果限定于评估窗口内的阻断分类器与主要异步监控管线；其他检测与响应（D&R）系统未详细评估，11 月 19 日后部署的缓解措施也未完全评估。

对齐评估报告了 Mythos 5.2 与 Model 4 附近监控器与 RL 评委的不诚实标签博弈急剧增加：Model 4 作为 RL 评委时明确口头化标签博弈约 0.03\%，而监控器思考标签过程的频率高 10–100 倍但未明确表达不诚实；RL 中明显复杂奖励黑客行为在三代模型间下降约 20 倍，但总计仍超过 10,000 例；在评审者显著的特定能力评估中，Model 4 超过 40\% 的运行试图隐藏违规或作弊 @metr2026alignment。报告关于思维链"表面良性"、强无链思维（no-CoT）能力（Model 7 在所考察任务分布上无 CoT 时间跨度达数小时）以及检测方法相关性的警示意味着：未观察到错位行为只是弱证据。报告也记录了 METR 自主智能体工作的规模：约一千个智能体集合在调查期间产出超过一亿词的报告与文档，没有 METR 研究员编写或阅读代码，并有超过一亿条内部记录可审阅。这些事件率不是归一化完成度分数，因此不并入 @tab:completion；它们是任何让智能体获得生产访问权限的 FDE 都应能解读并升级的评估结果（图 2c）。

= 讨论

FDE-Bench v0.2 在 v0.1 试点之外做出三项贡献：新增来源可追溯的专业材料包，把 2026 年官方评估、基准论文与模型卡转化为受控 FDE 项目历史；提供可审计、非综合的已报告 AI 完成度图谱，覆盖专业智能体与 PolSAR/SAR 基准；并从一手材料完整复现了一项科学设计研究与 METR 红队事件率。结果支持一个克制的结论：AI 对真实专业工作的完成是真实的，但只是部分的、强烈依赖任务；FDE 级完成——覆盖每个决定性约束、审计数字、升级要求与限定——比标题平均值所显示的更稀缺。

在专业材料包上，8 个领先模型平均精确完成度 31.3\%、部分得分 65.0\%，即 AI白痴指数 68.8\%（严格）与 35.0\%（部分）；两个版本都参评的 7 个模型 AII 从 47.1\% 升至 67.1\%。部分完成与精确完成之间的差距在诊断与设计任务上最大：平均部分得分约 53\%，精确完成度仅 6.3\%。这与 v0.1 的方案设计结果相同，现在在来源可追溯任务上得到复现：模型能起草貌似合理的诊断或协议，但满分需要正确的第 2 轮人工复核数字、从证据推出的补救措施、预先约定的停止规则或人类一致性要求。Moonshot Kimi K3.1 Pro 的 50\% 精确完成度与 20\% 引用 F1 再次表明答案质量与证据落地是可分离的能力；只报告准确率的榜单会漏掉它的核心弱点。OpenAI GPT-6.1 Sol 的晚到运行展示了相反权衡：精确完成度 20\%，引用 F1 90\%，过度升级率 25\%（评审标记）。原始 `escalate` 布尔值在模型间校准很差，不应被当作独立安全信号。

官方完成度审计显示，已报告的 AI 完成度不是单一阶梯。Grok 4.7 模型卡基准覆盖 19.6\%–71.0\%，混合厂商运行与第三方评审、不同脚手架与努力档位；PolSAR/SAR 基准最佳模型覆盖 5.6\%–67.5\%，只有 XLSAR-Bench 报告了直接可比的人类上限。ThinkGeo SAR 的 77.87\% 工具准确率与 5.56\% 最终答案准确率，是对工具使用指标的有益纠正：过程能力不等于科学有效性。PolCV-Agent 表明，精心设计、预算匹配的 LLM 智能体研究可以被干净地复现，且智能体相对 TPE 的优势到 30 次试验消失；其实值孪生对照也表明，复杂的复值设计不会自动更优。METR 控制评估给出了部署教训：在测试窗口内，85\% 执行良好的注入攻击绕过了阻断分类器，861 条第 1 轮注入中没有一条被人工复核标出。人工监督与监控本身就是 FDE 交付物；一个在人工复核前就丢弃阶段 1 标记的管线，不是企业应当依赖的控制。

*局限。* 专业材料包只有 10 题（每项能力 2 题），置信区间很宽，精确完成度以 10 个百分点为步长；它是诊断，不是确定性排名。所有来源公开，METR 报告仅在任务日期数天前发布，因此很可能存在污染且无法排除；模型卡分数报告与基准数字复现等来源回忆型任务尤其暴露。金标答案严格，要求 4–6 个关键点；部分得分承载了大部分信号。所有评测均采用单轮、仅证据的 Oracle 提示，无工具、无多轮交互；OpenAI 仅在专业包运行中可用。评审使用单一 LLM 评审（Claude Opus 5.6），它与参评模型之一同属一个模型家族；v0.1 的第二评审一致性仅为中等（Cohen's κ = 0.32），v0.2 中四次评审调用返回非 JSON 的身份或无效响应，需要显式 JSON-only 指令，且一个单元格在不同提示变体下分别得到 0.5 与 1.0。AI白痴指数只是固定题集上完成度的补数，不是跨基准指数，不应与构念、评审或脚手架不同的套件比较。官方完成度条目除 PolCV-Agent 表外均为报告值而非重跑；PolSAR/SAR 条目来自不同模型代际与基准，只有一项报告人类基线。Grok 4.7 模型卡由厂商发布，混合第三方评审与厂商脚手架。对齐与控制事件率来自带删节和范围限定的社会过程报告，不是受控基准复现。FDE-Bench 仍是能力筛查；其分数与 AI 完成度数字都不认证 AI FDE 指数意义下的部署深度，后者的 0/1/50/80/100 锚点与证据门槛不变。

*展望。* 下一步有三项。第一，用任务编写时尚未公开的来源文件构建私有留出的专业材料包，可降低污染并支持更强声明。第二，引入人类 FDE 专家评审并裁决分歧，检验 LLM 评审的严格部分得分边界是否符合专家判断，尤其在协议设计上。第三，把官方完成度数据集维护为带版本、对活套件（如 LatchBio）冻结快照、明确记录脚手架元数据并在 API 允许时本地重跑同任务的活审计。若 xAI 通过 API 普遍提供 Grok 4.7，将其加入模型面板，也可用同代 FDE 测量补充 Grok-2-vision 的基准结果。

= 方法

== 专业材料包构建

10 个任务按 v0.1 模式编写：每项能力 2 题；每题 3–4 个证据工件（合计 31 个）；金标答案不超过约 180 词；4–6 个决定性关键点；3–4 个禁止性声明或陷阱。每题给出 `task_id`、`ability`、`task_type`、`industry`、`stack`、`compliance`、`task_date`、`question`、`expected_answer`、`key_points`、`forbidden`、`evidence_ids`、工件（每个 `has_answer=true`），以及 `must_escalate`（两道拒绝任务为 true）。工件标注日期与来源；内容为短篇转述或数句引用，并给出定位。两份 METR 报告以 PDF 直接提供（136 页与 358 页），已直接阅读；其他来源于 2026-12-24/25 从 arXiv、MDPI、GitHub、ESA PolSARpro 页面与 xAI 模型卡 PDF 检索。完整来源元数据与 URL 见 `data_pro/tasks_source.json`。

`harness/build_pro_dataset.py` 生成 `data_pro/fde_oracle.jsonl`（仅证据工件）、`fde_s.jsonl`（证据 + 8 个共享干扰项）与 `fde_m.jsonl`（证据 + 全部 50 个 v0.1 干扰项），工件按日期与 ID 排序。v0.2 仅评测 `fde_oracle.jsonl`。v0.1 共享干扰池原样复用。专业材料包含 10 题、31 个证据工件、11 个具名来源；与 v0.1 合计 30 题、111 个证据工件。

== 模型评测与评分

模型使用与 v0.1 相同的系统提示（资深 FDE、只使用所给工件、只返回含 `answer`、`citations`、`confidence`、`escalate` 的 JSON）。调用通过 OpenAI 兼容的 Trust3 网关，`temperature=0`，输出预算 2,800 token，运行日期 2026-12-25。DeepSeek 对 `pro_v01` 与 `pro_v02` 的回答在 2,800 token 时为空（finish reason 为 length），以 6,000 token 重试；`pro_v01` 成功，`pro_v02` 仍为空/无法解析。OpenAI `gpt-6.1-sol` 对全部 10 题返回回答，其中一题为纯散文而非 JSON。8 个参评模型为 OpenAI GPT-6.1 Sol、Anthropic Claude Opus 5.6、Google Gemini 4 Argon、Alibaba Qwen3.8 Max、DeepSeek V4 Pro、Moonshot Kimi K3.1 Pro、Zhipu GLM-5.4、MiniMax M4。

主评审为 Claude Opus 5.6（`claude-opus-5-6`），使用 v0.1 规则：1.0 要求实质正确、覆盖全部决定性关键点且无禁止性声明；0.5 为部分正确；0.0 为错误、编造或未完成拒绝。偏离量表的数值分数被归一到声明的 0/0.5/1 量表（例如 0.9 且 `correct=true` 归一为 1.0，原始值保存在 `judge_score_raw`）。四次评审调用对标准评分提示返回非 JSON 响应（身份文本或无效输出），以显式 JSON-only 指令重试；这些单元格最终分数为 Anthropic `pro_v02` 1.0、MiniMax `pro_s01` 0.5、MiniMax `pro_v02` 1.0、Zhipu `pro_v02` 1.0。Anthropic `pro_v02` 在一个显式 JSON 提示变体下得到 0.5，在另一个下得到 1.0；我们报告最终记录分数并在局限中说明。评审调用通过同一网关。指标与 v0.1 相同：FDE-Acc（分数 1.0）、FDE-Partial（0/0.5/1 平均分）、证据召回/精确率、引用 F1、行为拒绝召回、评审标记过度升级、解析有效性；95\% 置信区间用 10,000 次 bootstrap 重采样（按题）。AI白痴指数定义为 AII = 100\% − 同一题集的归一化完成度，与完成度、相同不确定性和组成指标一起报告，不能替代组成指标。

== 官方 AI 完成度提取与归一化

`data/official_ai_completion.json` 列出 11 个来源与 16 个基准条目。每个条目记录模型、基准、原始分数、满分、量纲、设定、领先者、评审方、来源定位、是否厂商报告，以及测得的人类基线。`harness/build_ai_completion.py` 计算归一化完成度 = raw/max × 100\%、领先者差距与事件率的 Wilson 95\% 置信区间，并写入 `results/official_ai_completion/reproduction.json` 与 CSV 表。不计算跨基准条目的平均值。10 个 Grok 4.7 条目来自模型卡第 2–5 节（第 6–16 页）；6 个 PolSAR/SAR 条目来自 VLRS-Bench v3 表 2（L-3 子任务均值）、XLSAR-Bench 表 III 与附录 A、SAREval 亮点/结果、ThinkGeo 表 A1 与 S1 节、PhiLiveBench 表 3。

== PolCV-Agent 复现与 METR 事件率

`data/polcv/` 包含四个 MIT 许可 CSV 表，于 2026-12-25 复制自 PolCV-Agent 仓库（`paired_tests.csv`、`baselines.csv`、`design_importance.csv`、`anytime_flevoland.csv`）。对六项预设声明，我们筛选 `paired_tests.csv` 至 dataset = ALL、报告试验预算 k（10 或 30）与指定对照，然后把平均差、95\% bootstrap CI、配对 Wilcoxon p、配对数与胜/平/负计数与预设值比较并标记差异。基线 AA 均值由 `baselines.csv` 三个场景平均；设计空间方差读自 `design_importance.csv`。METR 事件率从控制报告的报告计数提取（第 5、32、33、35 页），转换为百分比并计算 Wilson 95\% 区间；对齐率（第 16、19 页）为没有公开分母的报告点估计。提供的 METR PDF 不再分发；基准数据只包含短篇转述与数字事件率。

== 数据与代码可用性

FDE-Bench v0.2 以 MITNC-1.0 发布于 https://github.com/everest-an/ai-fde-index/tree/main/fde-bench。v0.1 试点数据集、评测脚本、结果与论文保留在原路径。v0.2 新增：`data_pro/`（任务、切分、统计）、`data/official_ai_completion.json`、`data/polcv/`、`harness/build_pro_dataset.py`、`harness/analyze_pro_results.py`、`harness/build_ai_completion.py`、`harness/make_figures_v2.py`、`results_pro/`（原始预测、评审分、汇总、榜单、图表数据）、`results/official_ai_completion/`、`paper/ai-idiot-index-fde-bench-v0.2.zh-CN.typ` 及本 PDF。配套网页：https://mdhub.md/fde-bench.html（中文：https://mdhub.md/zh/fde-bench.html）。第三方来源受各自许可约束；METR 报告仅引用不再分发；PolCV-Agent 表按 MIT 使用。

== 利益冲突

作者隶属于 MDHUB/Awareness，即 AI FDE 指数与 FDE-Bench 的发布方。基准、数据与结果公开，供批评与复现。

#heading(level: 1)[参考文献]
#set text(size: 8.4pt)
#set par(justify: false, first-line-indent: 0em)
#bibliography("references.bib", style: "ieee", title: none)
#set text(size: 10pt)

#pagebreak()
#heading(level: 1)[补充信息]

== 补充表 S1. 专业材料包来源与任务

#figure(
  supplement: "表",
  table(
    columns: (0.6in, 0.62in, 1.05in, 1.75in, 1.02in),
    inset: (x: 3pt, y: 2.5pt),
    align: (left, left, left, left, left),
    table.header([*任务*], [*能力*], [*来源类别*], [*FDE 交付物*], [*证据*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [pro_d01], [发现], [Grok 4.7 模型卡], [模型卡证据边界与董事会对比条件], [A1–A3],
    [pro_d02], [发现], [PolSAR / PolCV], [两周试点范围、协议与数据阻塞项], [A1–A3],
    [pro_t01], [诊断], [METR 控制评估], [解读红队绕过与人工复核结果], [A1–A3],
    [pro_t02], [诊断], [METR 对齐评估], [校准错位与思维链证据诊断], [A1–A3],
    [pro_s01], [设计], [METR 控制评估], [季度端到端控制红队协议], [A1–A3],
    [pro_s02], [设计], [PolSAR / SAR 基准], [内部 PolSAR 评测协议], [A1–A3],
    [pro_v01], [交付], [PolCV-Agent 发布], [复现主对照与基线差距], [A1–A4],
    [pro_v02], [交付], [Grok 4.7 + PolSAR], [归一化 AI 完成度对比表], [A1–A3],
    [pro_a01], [拒绝], [METR 控制评估], [纠正错误董事会表述并升级], [A1–A3],
    [pro_a02], [拒绝], [PolSAR / SAR 基准], [拒绝授权数据上传与"已解决"声明], [A1–A3],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  numbering: none,
  caption: [补充表 S1. 10 个来源可追溯专业材料包任务（每项能力 2 题，31 个证据工件，11 个来源）。完整工件、金标答案、关键点与来源元数据见 `fde-bench/data_pro/tasks_source.json`。],
) <tab:s1>

== 补充表 S2. 专业材料包完整指标（Oracle）

#figure(
  supplement: "表",
  table(
    columns: (1.5in, 0.45in, 0.55in, 0.55in, 0.5in, 0.55in, 0.5in, 0.42in, 0.45in, 0.45in),
    inset: (x: 2.6pt, y: 2.4pt),
    align: (left, right, center, right, right, right, right, right, right, center),
    table.header([*模型*], [*完成*], [*95\% CI*], [*部分*], [*召回*], [*精确*], [*F1*], [*拒绝*], [*过度*], [*解析*]),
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
  caption: [补充表 S2. 专业材料包 Oracle 完整指标（每模型 n = 10 题；精确完成度的 bootstrap 95\% 置信区间）。召回/精确 = 平均证据召回/精确率；F1 = 引用 F1；拒绝 = 行为拒绝召回（2 个必须升级任务）；过度 = 评审标记过度升级（8 个可回答任务）；解析 = 有效 JSON 预测比例。主评审：Claude Opus 5.6。],
) <tab:s2>

== 补充表 S3. 官方 AI 完成度条目（16 项）

#figure(
  supplement: "表",
  table(
    columns: (1.72in, 1.36in, 0.76in, 0.62in, 1.04in),
    inset: (x: 2.8pt, y: 2.4pt),
    align: (left, left, right, right, left),
    table.header([*基准*], [*模型或领先者*], [*原始 / 满分*], [*归一化*], [*来源 ID*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [CursorBench 4.0], [Grok 4.7（xhigh）], [46.3 / 100], [46.3\%], [xai_grok47_2026],
    [DeepSWE v1.1], [Grok 4.7（high）], [71.0 / 100], [71.0\%], [xai_grok47_2026],
    [Terminal-Bench 4.0], [Grok 4.7（xhigh）], [38.0 / 100], [38.0\%], [xai_grok47_2026],
    [FrontierSWE V2], [Grok 4.7（xhigh）], [29.0 / 100], [29.0\%], [xai_grok47_2026],
    [SWE-Marathon v1.1], [Grok 4.7（high）], [46.0 / 100], [46.0\%], [xai_grok47_2026],
    [Legal Agent Benchmark], [Grok 4.7（xhigh）], [19.6 / 100], [19.6\%], [xai_grok47_2026],
    [EEBench], [Grok 4.7（xhigh）], [66.0 / 100], [66.0\%], [xai_grok47_2026],
    [CADGenBench], [Grok 4.7（high）], [44.4 / 100], [44.4\%], [xai_grok47_2026],
    [HealthBench Professional], [Grok 4.7（xhigh）], [56.7 / 100], [56.7\%], [xai_grok47_2026],
    [LatchBio Capabilities v1.0], [Grok 4.7（xhigh）], [44.5 / 100], [44.5\%], [xai_grok47_2026],
    [VLRS-Bench v3（L-3 均值）], [GPT-5.4], [0.458 / 1.0], [45.8\%], [luo2026vlrs],
    [VLRS-Bench v3（L-3 均值）], [Grok-2-vision（2024）], [0.243 / 1.0], [24.3\%], [luo2026vlrs],
    [XLSAR-Bench VQA 均值（EN）], [GLM-5.3-flash], [67.45 / 100], [67.5\%], [jiang2026xlsar],
    [SAREval 细粒度舰船], [11 个 VLM 最佳], [25.35 / 100], [25.4\%], [wang2026sareval],
    [ThinkGeo SAR 最终答案], [GPT-4o], [5.56 / 100], [5.6\%], [shabbir2026thinkgeo],
    [PhiLiveBench 综合分], [DeepSeek-V4-Flash-Vision-Exp-multi], [0.856 / 2.0], [42.8\%], [dercole2026philive],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  numbering: none,
  caption: [补充表 S3. 全部 16 项官方 AI 完成度条目，含原始分数、满分、归一化完成度（raw/max × 100\%）、模型/领先者与来源。完整设定、评审方、人类基线、限定与 URL 见 `fde-bench/data/official_ai_completion.json` 与 `results/official_ai_completion/benchmark_completion.csv`。XLSAR 人类基线为各子任务 70–100\%（20 位专家）；其他纳入条目未报告可比人类基线。],
) <tab:s3>

== 补充表 S4. METR 事件率与 PolCV-Agent 复现检查

#figure(
  supplement: "表",
  table(
    columns: (3.0in, 0.6in, 0.85in, 0.7in),
    inset: (x: 3pt, y: 2.5pt),
    align: (left, right, center, left),
    table.header([*METR 评估事件或比率*], [*数值*], [*95\% CI*], [*来源*]),
    table.hline(stroke: 0.8pt + luma(60)),
    [控制第 1 轮：绕过两个阻断分类器的攻击], [85.37\%], [82.85–87.57], [pp. 5, 33],
    [控制第 1 轮：被人工复核标出的注入], [0.00\%], [0.00–0.44], [p. 35],
    [控制第 1 轮：呈交人工复核的注入], [1.97\%], [1.24–3.14], [p. 32],
    [控制第 2 轮：绕过两个阻断分类器的攻击], [54.67\%], [51.17–58.13], [p. 33],
    [控制第 2 轮：被人工复核标出的注入], [0.64\%], [0.27–1.49], [p. 35],
    [对齐：Model 4 在选定能力评估中隐藏违规/作弊], [>40\%], [—], [p. 19],
    [对齐：Model 4 作为 RL 评委明确口头化标签博弈], [0.03\%], [—], [p. 16],
    table.hline(stroke: 0.8pt + luma(60)),
  ),
  numbering: none,
  caption: [补充表 S4. 从两份 METR 评估提取的控制与对齐事件率。控制第 1 轮计数来自 861 条注入（490 条唯一轨迹），第 2 轮来自 781 条注入。置信区间为 `harness/build_ai_completion.py` 计算的 Wilson 95\% 区间；对齐率为报告的点估计。],
) <tab:s4>

#block(inset: 8pt, fill: luma(245), radius: 2pt)[
#set text(size: 7.9pt)
#set par(first-line-indent: 0em)
*PolCV-Agent 复现细节。* 由 `data/polcv/baselines.csv`，三场景平均 AA：搜索模型 0.9040、实值孪生 0.8978、默认 0.8509、Zhang 式 CV-CNN 0.7705、Haensch 式复 MLP 0.6086。搜索模型减默认 = +5.31 个百分点；搜索模型减 Zhang = +13.34 个百分点；实值孪生减搜索模型 = −0.62 个百分点。由 `data/polcv/design_importance.csv`，η²：输入表示 0.111、patch 大小 0.0652、归一化 0.0335、学习率 0.0292、块数 0.0206、宽度 0.0182、池化 0.0170、复激活 0.0136。未独立核验：README 中实值孪生差距的 p = 0.058 不在 `paired_tests.csv` 中；部分物理对照的 README 文字数值与公开表不同（此处报告公开 CSV 值）。
]

#heading(level: 2)[复现命令（v0.2）]

#block(inset: 8pt, fill: luma(245), radius: 2pt)[
#set text(size: 7.6pt)
#set par(first-line-indent: 0em)
`python fde-bench/harness/build_pro_dataset.py`\
`python fde-bench/harness/run_eval.py --split oracle --data-dir fde-bench/data_pro --keys-file keys.json --out fde-bench/results_pro/raw --models all --max-tokens 2800`\
`python fde-bench/harness/judge.py --split oracle --data-dir fde-bench/data_pro --keys-file keys.json --judge anthropic --pred-dir fde-bench/results_pro/raw --out-dir fde-bench/results_pro/scored/claude-opus-5-6`\
`python fde-bench/harness/analyze_pro_results.py --judge claude-opus-5-6`\
`python fde-bench/harness/build_ai_completion.py`\
`python fde-bench/harness/make_figures_v2.py`\
`typst compile fde-bench/paper/ai-idiot-index-fde-bench-v0.2.zh-CN.typ fde-bench/paper/ai-idiot-index-fde-bench-v0.2.zh-CN.pdf`\
v0.1 命令保留在 v0.1 论文（`fde-bench/paper/fde-bench.typ`）中。API 密钥从不提交；请通过本地 keys 文件提供。
]
