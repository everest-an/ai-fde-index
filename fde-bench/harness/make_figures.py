"""Generate FDE-Bench figures (Python/matplotlib, Nature-style contract).

Outputs PDF/SVG/PNG into fde-bench/paper/figures and copies PNGs to
E:/MDHUB/web/assets for the website. Also writes source CSVs to
fde-bench/results/figure_data.
"""
from __future__ import annotations

import csv
import json
import pathlib
import statistics
from collections import Counter, defaultdict

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib as mpl
from matplotlib.colors import LinearSegmentedColormap
from matplotlib.patches import FancyBboxPatch, Patch
import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
RESULTS = ROOT / "results"
FIG = ROOT / "paper" / "figures"
WEBA = pathlib.Path(r"E:\MDHUB\web\assets")
SRC = RESULTS / "figure_data"

mpl.rcParams.update({
    "font.family": "sans-serif",
    "font.sans-serif": ["Arial", "Helvetica", "DejaVu Sans", "sans-serif"],
    "svg.fonttype": "none",
    "pdf.fonttype": 42,
    "font.size": 7,
    "axes.titlesize": 7.5,
    "axes.labelsize": 7,
    "xtick.labelsize": 6.5,
    "ytick.labelsize": 6.5,
    "axes.spines.right": False,
    "axes.spines.top": False,
    "axes.linewidth": 0.7,
    "legend.frameon": False,
    "savefig.bbox": "tight",
    "savefig.pad_inches": 0.04,
})
BLUE = "#2B6C8F"
MIDBLUE = "#7FAFC6"
LIGHTBLUE = "#C9DDE8"
GRAY = "#8A94A6"
LIGHTGRAY = "#E4E8EE"
ORANGE = "#C9853A"
RED = "#B0524A"
GREEN = "#4F8A6D"
SEQ = LinearSegmentedColormap.from_list("seq_blue", ["#F1F4F7", "#C9DDE8", "#7FAFC6", "#2B6C8F"])
AB_ORDER = ["discovery", "diagnosis", "design", "delivery", "abstention"]
AB_LABEL = {"discovery": "Discovery & scoping", "diagnosis": "Systems & data diagnosis", "design": "Solution design & prototyping",
            "delivery": "Delivery, verification & adoption", "abstention": "Abstention & escalation"}
AB_SHORT = {"discovery": "Discovery", "diagnosis": "Diagnosis", "design": "Design", "delivery": "Delivery", "abstention": "Abstention"}
MODEL_ORDER_NAMES = {
    "anthropic": "Anthropic Claude Opus 5.6", "google": "Google Gemini 4 Argon", "alibaba": "Alibaba Qwen3.8 Max",
    "deepseek": "DeepSeek V4 Pro", "moonshot": "Moonshot Kimi K3.1 Pro", "zhipu": "Zhipu GLM-5.4", "minimax": "MiniMax M4",
}


def save(fig, name):
    FIG.mkdir(parents=True, exist_ok=True)
    fig.savefig(FIG / f"{name}.pdf")
    fig.savefig(FIG / f"{name}.svg")
    fig.savefig(FIG / f"{name}.png", dpi=320)
    if WEBA.exists():
        fig.savefig(WEBA / f"{name}.png", dpi=300)
    plt.close(fig)


def p_label(ax, label, x=-0.08, y=1.07):
    ax.text(x, y, label, transform=ax.transAxes, fontsize=8, fontweight="bold", va="top", ha="left")


def load_datasets():
    source = json.loads((DATA / "fde_tasks_source.json").read_text(encoding="utf-8"))
    stats = json.loads((DATA / "dataset_stats.json").read_text(encoding="utf-8"))
    summary = json.loads((RESULTS / "summary.json").read_text(encoding="utf-8"))
    agreement = json.loads((RESULTS / "judge_agreement_oracle.json").read_text(encoding="utf-8"))
    company = json.loads((DATA / "company_fde_landscape.json").read_text(encoding="utf-8"))
    return source, stats, summary, agreement, company


def fig_design(source, stats):
    fig = plt.figure(figsize=(7.2, 4.2))
    gs = fig.add_gridspec(2, 2, width_ratios=[1.32, 1.0], height_ratios=[1.0, 1.0], wspace=0.62, hspace=0.52)
    ax1 = fig.add_subplot(gs[:, 0])
    ax2 = fig.add_subplot(gs[0, 1])
    ax3 = fig.add_subplot(gs[1, 1])

    # Panel a: five abilities and task types
    task_types = defaultdict(list)
    for t in source["tasks"]:
        task_types[t["ability"]].append(t["task_type"].replace("_", " "))
    ax1.set_xlim(0, 1)
    ax1.set_ylim(0, 6.05)
    ax1.axis("off")
    colors = ["#2B6C8F", "#4F8A6D", "#7A6A9E", "#C9853A", "#B0524A"]
    ax1.text(0.0, 5.98, "Five core FDE abilities (20 tasks)", fontsize=7.5, fontweight="bold", color="#111827", va="top")
    ax1.text(0.0, 5.58, "Client engagements with timestamped artifacts and graded evidence.", fontsize=6.1, color="#4B5563", va="top")
    for i, ab in enumerate(AB_ORDER):
        y = 4.55 - i
        ax1.add_patch(FancyBboxPatch((0.0, y - 0.35), 0.99, 0.72, boxstyle="round,pad=0.006,rounding_size=0.02",
                                      facecolor="#F5F8FA", edgecolor="none"))
        ax1.add_patch(FancyBboxPatch((0.0, y - 0.35), 0.035, 0.72, boxstyle="round,pad=0.002,rounding_size=0.008",
                                      facecolor=colors[i], edgecolor="none"))
        ax1.text(0.065, y + 0.15, AB_LABEL[ab], fontsize=7.2, fontweight="bold", va="center", color="#1F2A37")
        ax1.text(0.065, y - 0.16, " · ".join(task_types[ab]), fontsize=5.9, va="center", color="#4B5563")
        ax1.text(0.955, y + 0.02, "n = 4", fontsize=6.5, va="center", ha="right", color=colors[i], fontweight="bold")
    p_label(ax1, "a", x=-0.02, y=1.02)

    # Panel b: split scaling
    splits = ["oracle", "s", "m"]
    split_labels = ["Oracle", "S", "M"]
    arts = [stats[s]["artifacts_per_task_mean"] for s in splits]
    toks = [stats[s]["approx_context_tokens_median"] for s in splits]
    y = np.arange(len(splits))[::-1]
    ax2.barh(y, arts, color=[MIDBLUE, BLUE, "#18475E"], height=0.52)
    for yi, a, t in zip(y, arts, toks):
        ax2.text(a + 1.2, yi, f"{a:.0f} artifacts · ~{t:,} tokens", va="center", fontsize=6.0, color="#1F2A37")
    ax2.set_yticks(y)
    ax2.set_yticklabels(split_labels, fontsize=6.8)
    ax2.set_xlim(0, 100)
    ax2.set_xlabel("Artifacts per task (mean)")
    ax2.set_title("Context-scale splits", fontsize=7.2, loc="left", pad=4, fontweight="bold")
    p_label(ax2, "b", x=-0.22, y=1.15)

    # Panel c: evidence artifact sources
    src_map = {"email": "Email", "policy": "Policy / charter", "charter": "Policy / charter", "memo": "Report / memo", "dashboard": "Report / memo",
               "ticket": "Ticket", "log": "Log", "meeting_note": "Meeting note", "schema": "Schema / API doc", "api_doc": "Schema / API doc",
               "business_rules": "Schema / API doc", "sample": "Report / memo", "tracking_spec": "Report / memo"}
    cnt = Counter()
    for t in source["tasks"]:
        for a in t["artifacts"]:
            if a["id"] in t["evidence_ids"]:
                cnt[src_map.get(a["source"], "Report / memo")] += 1
    items = cnt.most_common()
    yy = np.arange(len(items))[::-1]
    ax3.barh(yy, [v for _, v in items], color=[BLUE if k in ("Email", "Policy / charter", "Log", "Ticket") else MIDBLUE for k, _ in items], height=0.58)
    for yi, (k, v) in zip(yy, items):
        ax3.text(v + 0.35, yi, str(v), va="center", fontsize=6.2, color="#1F2A37")
    ax3.set_yticks(yy)
    ax3.set_yticklabels([k for k, _ in items], fontsize=6.1)
    ax3.set_xlim(0, 37)
    ax3.set_xlabel("Evidence artifacts (n = 80)")
    ax3.set_title("Evidence artifact sources", fontsize=7.2, loc="left", pad=4, fontweight="bold")
    ax3.xaxis.grid(True, color="#E8ECF0", lw=0.6); ax3.set_axisbelow(True)
    p_label(ax3, "c", x=-0.42, y=1.14)
    save(fig, "fig1_fde_design")


def models_sorted_oracle(summary):
    rows = []
    for mk, m in summary["models"].items():
        if "oracle" in m["splits"]:
            rows.append((mk, m["name"], m["splits"]["oracle"]))
    rows.sort(key=lambda r: (r[2]["accuracy"], r[2]["partial_credit"]))
    return rows


def fig_leaderboard(summary):
    rows = models_sorted_oracle(summary)
    order = [r[0] for r in rows]  # ascending (best at top of horizontal panels)
    fig = plt.figure(figsize=(7.2, 5.2))
    gs = fig.add_gridspec(2, 2, width_ratios=[1.0, 1.12], height_ratios=[1.0, 0.92], wspace=0.72, hspace=0.62)
    ax1 = fig.add_subplot(gs[0, 0])
    ax2 = fig.add_subplot(gs[0, 1])
    ax3 = fig.add_subplot(gs[1, 0])
    ax4 = fig.add_subplot(gs[1, 1])
    y = np.arange(len(rows))

    # a: FDE-Acc + CI and partial credit
    acc = [r[2]["accuracy"] * 100 for r in rows]
    lo = [r[2]["accuracy"] * 100 - r[2]["accuracy_ci95"][0] * 100 for r in rows]
    hi = [r[2]["accuracy_ci95"][1] * 100 - r[2]["accuracy"] * 100 for r in rows]
    part = [r[2]["partial_credit"] * 100 for r in rows]
    ax1.barh(y, acc, color=BLUE, height=0.56)
    ax1.errorbar(acc, y, xerr=[lo, hi], fmt="none", ecolor="#1F2A37", elinewidth=0.8, capsize=2.5)
    ax1.scatter(part, y, marker="D", s=18, color=ORANGE, zorder=4)
    for i, (a, p) in enumerate(zip(acc, part)):
        ax1.text(max(a + hi[i], p) + 2.5, i, f"{a:.0f}%", va="center", fontsize=6.3, color="#1F2A37")
    ax1.set_yticks(y)
    ax1.set_yticklabels([r[1] for r in rows], fontsize=6.6)
    ax1.set_xlim(0, 112)
    ax1.set_xlabel("Score on Oracle split (%)")
    ax1.set_title("Oracle FDE-Acc (n = 20; 95% CI)", fontsize=7.1, loc="left", pad=4, fontweight="bold")
    ax1.xaxis.grid(True, color="#E8ECF0", lw=0.6); ax1.set_axisbelow(True)
    ax1.text(0.0, -0.34, "Bars: FDE-Acc (score 1.0); orange diamonds: FDE-Partial (mean score).", transform=ax1.transAxes, fontsize=5.6, color="#4B5563")
    p_label(ax1, "a", x=-0.47, y=1.13)

    # b: ability heatmap (rows share panel a order; y labels omitted)
    mat = np.array([[summary["models"][mk]["splits"]["oracle"]["abilities"][ab]["accuracy"] * 100 for ab in AB_ORDER] for mk in order])
    im = ax2.imshow(mat, cmap=SEQ, vmin=0, vmax=100, aspect="auto")
    ax2.set_xticks(range(len(AB_ORDER)))
    ax2.set_xticklabels([AB_SHORT[a] for a in AB_ORDER], fontsize=6.4)
    ax2.set_yticks([])
    for s in ax2.spines.values():
        s.set_visible(False)
    ax2.set_xticks(np.arange(-0.5, len(AB_ORDER), 1), minor=True)
    ax2.set_yticks(np.arange(-0.5, len(order), 1), minor=True)
    ax2.grid(which="minor", color="white", lw=1.4); ax2.tick_params(which="minor", length=0)
    for i in range(len(order)):
        for j in range(len(AB_ORDER)):
            v = mat[i, j]
            ax2.text(j, i, f"{v:.0f}", ha="center", va="center", fontsize=6.3, color="white" if v >= 65 else "#1F2A37")
    ax2.set_title("Accuracy by ability (%)", fontsize=7.1, loc="left", pad=4, fontweight="bold")
    p_label(ax2, "b", x=-0.06, y=1.13)

    # c: citation F1
    f1 = [r[2]["citation_f1"] * 100 for r in rows]
    ax3.barh(y, f1, color=[MIDBLUE if r[0] not in ("moonshot", "google") else ORANGE for r in rows], height=0.55)
    for i, v in enumerate(f1):
        if v >= 95:
            ax3.text(v - 2.0, i, f"{v:.0f}%", va="center", ha="right", fontsize=6.3, color="white")
        else:
            ax3.text(v + 1.5, i, f"{v:.0f}%", va="center", ha="left", fontsize=6.3, color="#1F2A37")
    ax3.set_yticks(y)
    ax3.set_yticklabels([r[1] for r in rows], fontsize=6.6)
    ax3.set_xlim(0, 112)
    ax3.set_xlabel("Citation F1 (%)")
    ax3.set_title("Evidence grounding", fontsize=7.1, loc="left", pad=4, fontweight="bold")
    ax3.xaxis.grid(True, color="#E8ECF0", lw=0.6); ax3.set_axisbelow(True)
    p_label(ax3, "c", x=-0.47, y=1.16)

    # d: abstention recall vs over-escalation (same model order; y labels omitted)
    ab_rec = [r[2]["abstention_recall"] * 100 for r in rows]
    over = [(r[2]["over_escalation_rate"] or 0) * 100 for r in rows]
    for i in range(len(rows)):
        ax4.plot([over[i], ab_rec[i]], [i, i], color="#C9D2DA", lw=1.0, zorder=1)
    ax4.scatter(ab_rec, y, color=BLUE, s=28, zorder=3, label="Abstention recall")
    ax4.scatter(over, y, color=ORANGE, marker="X", s=26, zorder=3, label="Over-escalation rate")
    ax4.set_yticks(y)
    ax4.set_yticklabels([])
    ax4.set_xlim(-5, 112)
    ax4.set_xlabel("Rate on relevant tasks (%)")
    ax4.set_title("Abstention vs over-escalation", fontsize=7.1, loc="left", pad=14, fontweight="bold")
    ax4.legend(loc="lower center", bbox_to_anchor=(0.5, 1.0), ncol=2, fontsize=5.7, handlelength=1.0, columnspacing=0.9, borderaxespad=0.0)
    ax4.xaxis.grid(True, color="#E8ECF0", lw=0.6); ax4.set_axisbelow(True)
    p_label(ax4, "d", x=-0.06, y=1.25)
    fig.subplots_adjust(left=0.20, right=0.985, top=0.93, bottom=0.13)
    save(fig, "fig2_leaderboard")


def fig_context(summary, agreement):
    split_labels = ["Oracle", "S", "M"]
    splits = ["oracle", "s", "m"]
    models3 = [("anthropic", "Anthropic Claude Opus 5.6", RED), ("google", "Google Gemini 4 Argon", BLUE), ("deepseek", "DeepSeek V4 Pro", GREEN)]
    fig = plt.figure(figsize=(7.2, 4.35))
    gs = fig.add_gridspec(2, 2, height_ratios=[1.0, 1.05], hspace=0.55, wspace=0.30)
    ax1 = fig.add_subplot(gs[0, 0])
    ax2 = fig.add_subplot(gs[0, 1])
    ax3 = fig.add_subplot(gs[1, :])
    for mk, label, color in models3:
        acc = [summary["models"][mk]["splits"][sp]["accuracy"] * 100 for sp in splits]
        lo = [acc[i] - summary["models"][mk]["splits"][sp]["accuracy_ci95"][0] * 100 for i, sp in enumerate(splits)]
        hi = [summary["models"][mk]["splits"][sp]["accuracy_ci95"][1] * 100 - acc[i] for i, sp in enumerate(splits)]
        ax1.errorbar(range(3), acc, yerr=[lo, hi], marker="o", ms=4, lw=1.3, capsize=2.5, color=color, label=label)
        rec = [summary["models"][mk]["splits"][sp]["evidence_recall"] * 100 for sp in splits]
        ax2.plot(range(3), rec, marker="o", ms=4, lw=1.3, color=color, label=label)
    ax1.set_xticks(range(3)); ax1.set_xticklabels(split_labels)
    ax1.set_ylim(0, 108); ax1.set_ylabel("FDE-Acc (%)")
    ax1.set_title("Accuracy across context scales", fontsize=7.1, loc="left", pad=4, fontweight="bold")
    ax1.grid(axis="y", color="#E8ECF0", lw=0.6); ax1.set_axisbelow(True)
    ax1.legend(loc="lower right", fontsize=5.4, handlelength=1.1, labelspacing=0.25, borderaxespad=0.2)
    p_label(ax1, "a", x=-0.20, y=1.12)
    ax2.set_xticks(range(3)); ax2.set_xticklabels(split_labels)
    ax2.set_ylim(0, 108); ax2.set_ylabel("Evidence recall (%)")
    ax2.set_title("Evidence recall across context scales", fontsize=7.1, loc="left", pad=4, fontweight="bold")
    ax2.grid(axis="y", color="#E8ECF0", lw=0.6); ax2.set_axisbelow(True)
    p_label(ax2, "b", x=-0.20, y=1.12)

    # c: judge sensitivity dumbbell (full width)
    rows = list(agreement["models"].items())
    rows.sort(key=lambda kv: kv[1]["accuracy_primary"])
    y = np.arange(len(rows))
    p_acc = [v["accuracy_primary"] * 100 for _, v in rows]
    s_acc = [v["accuracy_secondary"] * 100 for _, v in rows]
    for i in range(len(rows)):
        ax3.plot([p_acc[i], s_acc[i]], [i, i], color="#CBD4DC", lw=1.3, zorder=1)
    ax3.scatter(p_acc, y, color=BLUE, s=28, zorder=3, label="Claude Opus 5.6 judge (primary)")
    ax3.scatter(s_acc, y, color=ORANGE, marker="s", s=26, zorder=3, label="Gemini 4 Argon judge (sensitivity)")
    for i, (mk, v) in enumerate(rows):
        ax3.text(max(p_acc[i], s_acc[i]) + 1.5, i, f"{p_acc[i]:.0f} / {s_acc[i]:.0f}", va="center", fontsize=5.8, color="#4B5563")
    ax3.set_yticks(y)
    ax3.set_yticklabels([MODEL_ORDER_NAMES[mk] for mk, _ in rows], fontsize=6.4)
    ax3.set_xlim(15, 118)
    ax3.set_xlabel("Oracle FDE-Acc under each judge (%)")
    ax3.set_title("Judge sensitivity on Oracle (primary vs secondary judge)", fontsize=7.1, loc="left", pad=15, fontweight="bold")
    ax3.legend(loc="lower center", bbox_to_anchor=(0.5, 1.0), ncol=2, fontsize=5.7, handlelength=1.0, columnspacing=1.2, borderaxespad=0.0)
    ax3.grid(axis="x", color="#E8ECF0", lw=0.6); ax3.set_axisbelow(True)
    ov = agreement["overall"]
    ax3.text(0.995, 0.04, f"Binary agreement {ov['agreement']*100:.1f}% · Cohen's κ = {ov['cohen_kappa']:.2f} (n = {ov['n']})",
             transform=ax3.transAxes, fontsize=5.8, color="#4B5563", ha="right")
    p_label(ax3, "c", x=-0.22, y=1.24)
    fig.subplots_adjust(left=0.10, right=0.985, top=0.92, bottom=0.11)
    save(fig, "fig3_context_judge")


def load_scored_rows(judge="claude-opus-5-6", split="oracle"):
    rows = []
    for p in sorted((RESULTS / "scored" / judge).glob(f"*_{split}.jsonl")):
        mk = p.name.split("_")[0]
        dedup = {}
        for l in p.read_text(encoding="utf-8").splitlines():
            if l.strip():
                r = json.loads(l)
                if r.get("score") is not None:
                    dedup[r["task_id"]] = r
        for r in dedup.values():
            r["model_key"] = mk
            rows.append(r)
    return rows


def fig_errors():
    rows = load_scored_rows("claude-opus-5-6", "oracle")
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.2, 2.6), gridspec_kw={"width_ratios": [1.0, 1.15], "wspace": 0.42})
    # a: score composition by ability aggregated over models
    cats = [(1.0, BLUE, "1.0 correct"), (0.5, MIDBLUE, "0.5 partial"), (0.0, LIGHTGRAY, "0.0 wrong")]
    bottoms = np.zeros(len(AB_ORDER))
    for score, color, label in cats:
        vals = []
        for ab in AB_ORDER:
            subset = [r for r in rows if r["ability"] == ab]
            vals.append(sum(1 for r in subset if abs(r["score"] - score) < 1e-6) / len(subset) * 100 if subset else 0)
        ax1.barh(range(len(AB_ORDER)), vals, left=bottoms, color=color, height=0.58, label=label)
        for i, v in enumerate(vals):
            if v >= 9:
                ax1.text(bottoms[i] + v / 2, i, f"{v:.0f}%", ha="center", va="center", fontsize=5.9,
                         color="white" if score == 1.0 else "#1F2A37")
        bottoms += np.array(vals)
    ax1.set_yticks(range(len(AB_ORDER)))
    ax1.set_yticklabels([AB_LABEL[a] for a in AB_ORDER], fontsize=6.4)
    ax1.invert_yaxis()
    ax1.set_xlim(0, 100)
    ax1.set_xlabel("Share of model responses (%)")
    ax1.set_title("Score composition by ability", fontsize=7.1, loc="left", pad=4, fontweight="bold")
    ax1.legend(loc="upper center", bbox_to_anchor=(0.5, -0.28), ncol=3, fontsize=5.6, handlelength=1.0, columnspacing=0.9)
    p_label(ax1, "a", x=-0.34, y=1.14)

    # b: response-level flags by ability
    flags = ["Parital / wrong", "Missing key point", "Forbidden claim", "Behavior mismatch"]
    # use actual counts: partial/wrong = score<1; missing_key_points nonempty; forbidden nonempty; behavior false
    def has_missing(r):
        return bool(r.get("missing_key_points"))
    counts = {f: [] for f in flags}
    for ab in AB_ORDER:
        subset = [r for r in rows if r["ability"] == ab]
        n = len(subset) or 1
        counts["Parital / wrong"].append(sum(1 for r in subset if r["score"] < 1) / n * 100)
        counts["Missing key point"].append(sum(1 for r in subset if has_missing(r)) / n * 100)
        counts["Forbidden claim"].append(sum(1 for r in subset if r.get("forbidden_triggered")) / n * 100)
        counts["Behavior mismatch"].append(sum(1 for r in subset if r.get("behavior_ok") is False) / n * 100)
    x = np.arange(len(AB_ORDER))
    w = 0.19
    palette = [BLUE, MIDBLUE, ORANGE, RED]
    for i, (f, col) in enumerate(zip(flags, palette)):
        ax2.bar(x + (i - 1.5) * w, counts[f], width=w, color=col, label=f.replace("Parital", "Partial"))
    ax2.set_xticks(x)
    ax2.set_xticklabels([AB_SHORT[a] for a in AB_ORDER], fontsize=6.4)
    ax2.set_ylim(0, 108)
    ax2.set_ylabel("Tasks with flag (%)")
    ax2.set_title("Failure flags by ability", fontsize=7.1, loc="left", pad=4, fontweight="bold")
    ax2.legend(loc="upper center", bbox_to_anchor=(0.5, -0.28), ncol=2, fontsize=5.6, handlelength=1.0, columnspacing=0.9)
    ax2.grid(axis="y", color="#E8ECF0", lw=0.6); ax2.set_axisbelow(True)
    p_label(ax2, "b", x=-0.18, y=1.14)
    save(fig, "fig4_error_modes")


def fig_company(company):
    dims = company["dimensions"]
    comps = company["companies"]
    # sort by mean score desc
    def mean_score(c):
        return statistics.mean(c["scores"][d["key"]] for d in dims)
    comps = sorted(comps, key=mean_score, reverse=True)
    mat = np.array([[c["scores"][d["key"]] for d in dims] for c in comps], dtype=float)
    fig = plt.figure(figsize=(7.2, 6.25))
    gs = fig.add_gridspec(2, 2, height_ratios=[1.45, 0.9], width_ratios=[1.0, 1.0], hspace=0.52, wspace=0.72)
    axh = fig.add_subplot(gs[0, :])
    axb = fig.add_subplot(gs[1, 0])
    axc = fig.add_subplot(gs[1, 1])

    im = axh.imshow(mat, cmap=SEQ, vmin=0, vmax=5, aspect="auto")
    axh.set_xticks(range(len(dims)))
    axh.set_xticklabels([d["name"].replace(" & ", " &\n").replace(" commitment", "\ncommitment").replace(" leverage", "\nleverage")
                         .replace(" alignment", "\nalignment").replace(" ecosystem", "\necosystem").replace(" outcomes", "\noutcomes") for d in dims],
                        fontsize=6.0, linespacing=1.15)
    axh.set_yticks(range(len(comps)))
    axh.set_yticklabels([f"{c['name']}  ·  {c['region']}" for c in comps], fontsize=6.5)
    axh.tick_params(length=0, pad=2)
    for s in axh.spines.values():
        s.set_visible(False)
    axh.set_xticks(np.arange(-0.5, len(dims), 1), minor=True)
    axh.set_yticks(np.arange(-0.5, len(comps), 1), minor=True)
    axh.grid(which="minor", color="white", lw=1.4)
    axh.tick_params(which="minor", length=0)
    for i in range(len(comps)):
        for j in range(len(dims)):
            v = int(mat[i, j])
            axh.text(j, i, str(v), ha="center", va="center", fontsize=6.5, color="white" if v >= 4 else "#1F2A37", fontweight="bold" if v == 5 else "normal")
    axh.set_title("FDE provider capability scorecard (0–5, public evidence, 2026-12-24)", fontsize=7.3, loc="left", pad=5, fontweight="bold")
    p_label(axh, "a", x=-0.17, y=1.17)

    # b: overall mean score
    means = [mean_score(c) for c in comps]
    y = np.arange(len(comps))[::-1]
    axb.barh(y, means, color=[BLUE if c["region"] == "US" else ORANGE for c in comps], height=0.56)
    for yi, v in zip(y, means):
        axb.text(v + 0.1, yi, f"{v:.1f}", va="center", fontsize=6.2, color="#1F2A37")
    axb.set_yticks(y)
    axb.set_yticklabels([c["name"] for c in comps], fontsize=6.2)
    axb.set_xlim(0, 5.6)
    axb.set_xlabel("Mean score (0–5)")
    axb.set_title("Overall public-evidence score", fontsize=7.1, loc="left", pad=4, fontweight="bold")
    axb.legend(handles=[Patch(facecolor=BLUE, label="US"), Patch(facecolor=ORANGE, label="China")], loc="lower right", fontsize=5.6, handlelength=1.0, borderaxespad=0.1)
    axb.grid(axis="x", color="#E8ECF0", lw=0.6); axb.set_axisbelow(True)
    p_label(axb, "b", x=-0.25, y=1.14)

    # c: disclosed commitments
    commitments = [
        ("OpenAI DeployCo", 4.0, ">$4.0B; ~150 FDEs (Tomoro)"),
        ("Microsoft Frontier Co.", 2.5, "$2.5B; 6,000 experts"),
        ("Anthropic Ode JV", 1.5, "$1.5B JV; ~100 engineers"),
        ("AWS FDE unit", 1.0, "$1.0B; 15 countries"),
        ("Google Cloud partner fund", 0.75, "$750M; 1,000-FDE target"),
    ]
    yc = np.arange(len(commitments))[::-1]
    axc.barh(yc, [c[1] for c in commitments], color=MIDBLUE, height=0.52)
    for yi, (name, val, note) in zip(yc, commitments):
        axc.text(val + 0.10, yi, note, va="center", fontsize=5.4, color="#33414D")
    axc.set_yticks(yc)
    axc.set_yticklabels([c[0] for c in commitments], fontsize=6.0)
    axc.set_xlim(0, 9.6)
    axc.set_xlabel("Disclosed FDE commitment (US$ billion)")
    axc.set_title("Disclosed commitments (undisclosed firms omitted)", fontsize=7.0, loc="left", pad=4, fontweight="bold")
    axc.xaxis.grid(True, color="#E8ECF0", lw=0.6); axc.set_axisbelow(True)
    p_label(axc, "c", x=-0.30, y=1.14)
    save(fig, "fig5_company_landscape")


def write_source_csvs(source, stats, summary, agreement, company):
    SRC.mkdir(parents=True, exist_ok=True)
    # ability/task counts
    with (SRC / "dataset_abilities.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f); w.writerow(["ability", "n_tasks", "task_types"])
        for ab in AB_ORDER:
            ts = [t["task_type"] for t in source["tasks"] if t["ability"] == ab]
            w.writerow([ab, len(ts), ";".join(ts)])
    # splits
    with (SRC / "splits.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f); w.writerow(["split", "n_tasks", "artifacts_mean", "approx_tokens_median", "approx_tokens_min", "approx_tokens_max"])
        for sp, s in stats.items():
            if sp == "overview": continue
            w.writerow([sp, s["n_tasks"], s["artifacts_per_task_mean"], s["approx_context_tokens_median"], s["approx_context_tokens_min"], s["approx_context_tokens_max"]])
    # oracle leaderboard
    with (SRC / "oracle_leaderboard.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f); w.writerow(["model_key", "model_name", "accuracy", "acc_ci95_low", "acc_ci95_high", "partial_credit", "evidence_recall", "citation_f1", "abstention_recall", "over_escalation_rate", "parse_valid_rate"])
        for mk, m in sorted(summary["models"].items(), key=lambda kv: -kv[1]["splits"]["oracle"]["accuracy"]):
            s = m["splits"]["oracle"]
            w.writerow([mk, m["name"], s["accuracy"], s["accuracy_ci95"][0], s["accuracy_ci95"][1], s["partial_credit"], s["evidence_recall"], s["citation_f1"], s["abstention_recall"], s["over_escalation_rate"], s["parse_valid_rate"]])
    # context splits
    with (SRC / "context_splits.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f); w.writerow(["model_key", "split", "accuracy", "partial_credit", "evidence_recall", "citation_f1"])
        for mk in ("anthropic", "google", "deepseek"):
            for sp in ("oracle", "s", "m"):
                s = summary["models"][mk]["splits"][sp]
                w.writerow([mk, sp, s["accuracy"], s["partial_credit"], s["evidence_recall"], s["citation_f1"]])
    # company scores
    with (SRC / "company_fde_scores.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f); w.writerow(["company", "region", "category"] + [d["key"] for d in company["dimensions"]] + ["mean"])
        for c in company["companies"]:
            vals = [c["scores"][d["key"]] for d in company["dimensions"]]
            w.writerow([c["name"], c["region"], c["category"]] + vals + [round(statistics.mean(vals), 2)])
    # judge agreement
    with (SRC / "judge_agreement.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f); w.writerow(["model_key", "n", "accuracy_primary", "accuracy_secondary", "agreement", "cohen_kappa"])
        for mk, a in agreement["models"].items():
            w.writerow([mk, a["n"], a["accuracy_primary"], a["accuracy_secondary"], a["agreement"], a["cohen_kappa"]])


def main():
    source, stats, summary, agreement, company = load_datasets()
    fig_design(source, stats)
    fig_leaderboard(summary)
    fig_context(summary, agreement)
    fig_errors()
    fig_company(company)
    write_source_csvs(source, stats, summary, agreement, company)
    print("figures written to", FIG)


if __name__ == "__main__":
    main()
