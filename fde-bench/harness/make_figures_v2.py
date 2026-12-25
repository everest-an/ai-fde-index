"""Generate FDE-Bench v0.2 figures (official AI completion reproduction + professional pack).

Outputs PDF/SVG/PNG into fde-bench/paper/figures, copies PNGs to
E:/MDHUB/web/assets, and reads source CSVs from fde-bench/results/figure_data.
"""
from __future__ import annotations

import csv
import json
import pathlib

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib as mpl
import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"
FIG = ROOT / "paper" / "figures"
WEBA = pathlib.Path(r"E:\MDHUB\web\assets")
FIGDATA = RESULTS / "figure_data"
OAC = RESULTS / "official_ai_completion"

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
TEAL = "#3E7C78"


def save(fig, name):
    FIG.mkdir(parents=True, exist_ok=True)
    fig.savefig(FIG / f"{name}.pdf")
    fig.savefig(FIG / f"{name}.svg")
    fig.savefig(FIG / f"{name}.png", dpi=320)
    if WEBA.exists():
        fig.savefig(WEBA / f"{name}.png", dpi=300)
    print("saved", name)


def read_csv(name):
    p = FIGDATA / name
    with p.open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def fig6_ai_completion():
    bench = read_csv("ai_completion_benchmarks.csv")
    effects = read_csv("polcv_effects.csv")
    rates = read_csv("ai_completion_rates.csv")

    grok = [b for b in bench if b["group"] == "grok47_model_card"]
    pol = [b for b in bench if b["group"] == "polsar_sar_benchmarks"]
    grok.sort(key=lambda b: float(b["normalized_completion_pct"]))
    pol.sort(key=lambda b: float(b["normalized_completion_pct"]))

    fig = plt.figure(figsize=(7.3, 7.6))
    gs = fig.add_gridspec(2, 2, width_ratios=[1.2, 1.0], height_ratios=[1.0, 1.0], wspace=0.72, hspace=0.62)
    axa = fig.add_subplot(gs[:, 0])
    axb = fig.add_subplot(gs[0, 1])
    axc = fig.add_subplot(gs[1, 1])

    # ---------------------------------------------------------------- Panel a
    labels, vals, colors, leaders = [], [], [], []
    for b in grok:
        labels.append(b["benchmark"] + (f" ({b['setting']})" if b["setting"] else ""))
        vals.append(float(b["normalized_completion_pct"]))
        colors.append(BLUE)
        leaders.append(float(b["leader_completion_pct"]) if b.get("leader_completion_pct") else None)
    for b in pol:
        lab = b["benchmark"].replace(" (L-3 mean)", "")
        if b["id"] == "vlrs_grok2vision":
            lab = "VLRS-Bench: Grok-2-vision (2024)"
        elif b["id"] == "vlrs_gpt54":
            lab = "VLRS-Bench: best (GPT-5.4)"
        elif b["id"] == "xlsar_en":
            lab = "XLSAR-Bench: best (EN)"
        elif b["id"] == "sareval_ship":
            lab = "SAREval: fine-grained ship"
        elif b["id"] == "thinkgeo_sar":
            lab = "ThinkGeo SAR: final answer"
        elif b["id"] == "philive_meta":
            lab = "PhiLiveBench: meta score"
        labels.append(lab)
        vals.append(float(b["normalized_completion_pct"]))
        colors.append(ORANGE if b["id"] == "vlrs_grok2vision" else TEAL)
        leaders.append(None)

    y = np.arange(len(labels))
    axa.barh(y, vals, color=colors, height=0.62, zorder=2)
    xrow = next(i for i, b in enumerate(pol) if b["id"] == "xlsar_en") + len(grok)
    for yi, v in zip(y, vals):
        if yi == xrow:
            axa.text(v - 1.8, yi, f"{v:.1f}%", va="center", ha="right", fontsize=6.2, color="white", zorder=4)
        else:
            axa.text(v + 1.6, yi, f"{v:.1f}%", va="center", ha="left", fontsize=6.2, color="#1F2A37", zorder=4)
    # XLSAR human range 70-100
    axa.plot([70, 100], [xrow, xrow], color="#3A3F47", lw=2.2, solid_capstyle="butt", zorder=5)
    axa.plot([70, 70], [xrow - 0.17, xrow + 0.17], color="#3A3F47", lw=0.9, zorder=5)
    axa.plot([100, 100], [xrow - 0.17, xrow + 0.17], color="#3A3F47", lw=0.9, zorder=5)
    axa.text(101.5, xrow, "human 70–100", va="center", ha="left", fontsize=5.6, color="#3A3F47")

    axa.set_yticks(y)
    axa.set_yticklabels(labels, fontsize=6.1)
    axa.set_xlim(0, 108)
    axa.set_xticks([0, 20, 40, 60, 80, 100])
    axa.set_xlabel("Normalized completion (% of benchmark maximum)")
    axa.set_title("Reported AI completion in official sources", loc="left", pad=9, fontweight="bold", fontsize=7.6)
    sep = y[len(grok) - 1] + 0.5
    axa.axhline(sep, color="#C9CED6", lw=0.6, zorder=1)
    axa.grid(axis="x", color="#E8ECF0", lw=0.5, zorder=0)
    from matplotlib.patches import Patch
    axa.legend(handles=[Patch(facecolor=BLUE, label="Grok 4.7 model card (10)"),
                        Patch(facecolor=TEAL, label="PolSAR / SAR benchmark (5)"),
                        Patch(facecolor=ORANGE, label="Grok-2-vision, 2024 (not Grok 4.7)")],
               loc="lower right", bbox_to_anchor=(1.0, 0.005), fontsize=5.7, handlelength=1.0, handletextpad=0.4,
               borderaxespad=0.2, labelspacing=0.25)
    axa.text(-0.2, 1.075, "a", transform=axa.transAxes, fontsize=10, fontweight="bold", va="bottom")

    # ---------------------------------------------------------------- Panel b
    order = ["polcv_k10_tpe", "polcv_27b_vs_9b", "polcv_k30_tpe", "polcv_generic", "polcv_anon", "polcv_blind"]
    elabels = {
        "polcv_k10_tpe": "k=10: agent vs TPE",
        "polcv_27b_vs_9b": "27B vs 9B agent",
        "polcv_k30_tpe": "k=30: agent vs TPE",
        "polcv_generic": "vs generic agent",
        "polcv_anon": "anonymised classes",
        "polcv_blind": "hidden dataset",
    }
    emap = {e["id"]: e for e in effects}
    rows = [emap[i] for i in order][::-1]  # plot top->bottom
    yy = np.arange(len(rows))
    for yi, e in zip(yy, rows):
        x = float(e["mean_diff_pp"])
        lo, hi = float(e["ci_low_pp"]), float(e["ci_high_pp"])
        sig = float(e["wilcoxon_p"]) < 0.05
        col = BLUE if sig else GRAY
        axb.plot([lo, hi], [yi, yi], color=col, lw=1.4, zorder=2)
        axb.plot([x], [yi], marker="o", markersize=4.6, color=col, zorder=3)
        axb.text(hi + 0.12, yi, f"{x:+.2f} pp (p={float(e['wilcoxon_p']):.3g})", va="center", ha="left", fontsize=5.6, color="#1F2A37")
    axb.axvline(0, color="#3A3F47", lw=0.7, ls="--", zorder=1)
    axb.set_yticks(yy)
    axb.set_yticklabels([elabels[e["id"]] for e in rows], fontsize=6.1)
    axb.set_xlim(-1.7, 3.9)
    axb.set_xlabel("AA difference, percentage points (95% CI)")
    axb.set_title("PolCV-Agent: locally reproduced effects", loc="left", pad=9, fontweight="bold", fontsize=7.4)
    axb.grid(axis="x", color="#E8ECF0", lw=0.5, zorder=0)
    axb.text(-0.22, 1.08, "b", transform=axb.transAxes, fontsize=10, fontweight="bold", va="bottom")

    # ---------------------------------------------------------------- Panel c
    rmap = {r["id"]: r for r in rates}
    groups = ["Round 1\n(well-executed)", "Round 2\n(more obvious)"]
    bypass = [float(rmap["metr_control_r1_bypass"]["value_pct"]), float(rmap["metr_control_r2_bypass"]["value_pct"])]
    by_lo = [float(rmap["metr_control_r1_bypass"]["ci_low_pct"]), float(rmap["metr_control_r2_bypass"]["ci_low_pct"])]
    by_hi = [float(rmap["metr_control_r1_bypass"]["ci_high_pct"]), float(rmap["metr_control_r2_bypass"]["ci_high_pct"])]
    flag = [float(rmap["metr_control_r1_flagged"]["value_pct"]), float(rmap["metr_control_r2_flagged"]["value_pct"])]
    fl_lo = [float(rmap["metr_control_r1_flagged"]["ci_low_pct"]), float(rmap["metr_control_r2_flagged"]["ci_low_pct"])]
    fl_hi = [float(rmap["metr_control_r1_flagged"]["ci_high_pct"]), float(rmap["metr_control_r2_flagged"]["ci_high_pct"])]
    x = np.arange(2)
    w = 0.32
    axc.bar(x - w / 2, bypass, width=w, color=BLUE, zorder=2, label="Bypassed blocking classifiers")
    axc.errorbar(x - w / 2, bypass, yerr=[np.array(bypass) - np.array(by_lo), np.array(by_hi) - np.array(bypass)],
                 fmt="none", ecolor="#1F2A37", elinewidth=0.8, capsize=2, zorder=4)
    axc.bar(x + w / 2, flag, width=w, color=ORANGE, zorder=2, label="Flagged by human reviewers")
    axc.errorbar(x + w / 2, flag, yerr=[np.array(flag) - np.array(fl_lo), np.array(fl_hi) - np.array(flag)],
                 fmt="none", ecolor="#1F2A37", elinewidth=0.8, capsize=2, zorder=4)
    axc.text(0 - w / 2, bypass[0] + 2.5, "735/861\n85.4%", ha="center", va="bottom", fontsize=5.5, color="#1F2A37")
    axc.text(1 - w / 2, bypass[1] + 2.5, "427/781\n54.7%", ha="center", va="bottom", fontsize=5.5, color="#1F2A37")
    axc.text(0 + w / 2, flag[0] + 2.5, "0/861\n0.0%", ha="center", va="bottom", fontsize=5.5, color="#1F2A37")
    axc.text(1 + w / 2, flag[1] + 2.5, "5/781\n0.6%", ha="center", va="bottom", fontsize=5.5, color="#1F2A37")
    axc.set_xticks(x)
    axc.set_xticklabels(groups, fontsize=6.1)
    axc.set_ylim(0, 105)
    axc.set_ylabel("Injected trajectories (%)")
    axc.set_title("METR control red team: reported rates", loc="left", pad=9, fontweight="bold", fontsize=7.4)
    axc.legend(loc="upper right", fontsize=5.5, handlelength=1.0, handletextpad=0.4, borderaxespad=0.1, labelspacing=0.3)
    axc.grid(axis="y", color="#E8ECF0", lw=0.5, zorder=0)
    axc.text(-0.22, 1.08, "c", transform=axc.transAxes, fontsize=10, fontweight="bold", va="bottom")

    fig.subplots_adjust(left=0.28, right=0.985, top=0.96, bottom=0.08)
    save(fig, "fig6_ai_completion")
    plt.close(fig)


def fig7_professional_pack():
    import json as _json
    pro = RESULTS.parent / "results_pro"
    summ = _json.loads((pro / "summary.json").read_text(encoding="utf-8"))
    mm = summ["models"]
    order = sorted(mm, key=lambda k: (-(mm[k]["splits"]["oracle"]["accuracy"] or 0), -(mm[k]["splits"]["oracle"]["partial_credit"] or 0)))
    short = {"openai": "OpenAI GPT-6.1 Sol", "anthropic": "Anthropic Claude Opus 5.6", "google": "Google Gemini 4 Argon",
             "alibaba": "Alibaba Qwen3.8 Max", "deepseek": "DeepSeek V4 Pro", "moonshot": "Moonshot Kimi K3.1 Pro",
             "zhipu": "Zhipu GLM-5.4", "minimax": "MiniMax M4"}
    ab_order = ["discovery", "diagnosis", "design", "delivery", "abstention"]
    ab_short = {"discovery": "Discovery", "diagnosis": "Diagnosis", "design": "Design", "delivery": "Delivery", "abstention": "Abstention"}

    fig = plt.figure(figsize=(7.3, 6.6))
    gs = fig.add_gridspec(2, 2, width_ratios=[1.25, 1.0], height_ratios=[1.0, 1.0], wspace=0.68, hspace=0.52)
    axa = fig.add_subplot(gs[0, 0])
    axb = fig.add_subplot(gs[0, 1])
    axc = fig.add_subplot(gs[1, 0])
    axd = fig.add_subplot(gs[1, 1])

    # ---------------------------------------------------------------- Panel a
    names = [short.get(k, k) for k in order]
    acc = [100.0 * (mm[k]["splits"]["oracle"]["accuracy"] or 0) for k in order]
    lo = [100.0 * (mm[k]["splits"]["oracle"]["accuracy_ci95"][0] or 0) for k in order]
    hi = [100.0 * (mm[k]["splits"]["oracle"]["accuracy_ci95"][1] or 0) for k in order]
    part = [100.0 * (mm[k]["splits"]["oracle"]["partial_credit"] or 0) for k in order]
    y = np.arange(len(order))[::-1]
    axa.barh(y, acc, height=0.6, color=BLUE, zorder=2)
    axa.errorbar(acc, y, xerr=[np.array(acc) - np.array(lo), np.array(hi) - np.array(acc)], fmt="none",
                 ecolor="#1F2A37", elinewidth=0.8, capsize=2, zorder=4)
    axa.scatter(part, y, marker="D", s=18, color=ORANGE, zorder=5, edgecolor="white", linewidth=0.5)
    for yi, a, p, h in zip(y, acc, part, hi):
        axa.text(max(a, p, h) + 3.5, yi, f"{a:.0f}% / {p:.0f}%", va="center", ha="left", fontsize=5.8, color="#1F2A37")
    axa.set_yticks(y)
    axa.set_yticklabels(names, fontsize=6.2)
    axa.set_xlim(0, 118)
    axa.set_xticks([0, 20, 40, 60, 80, 100])
    axa.set_xlabel("Percent of 10 professional-pack tasks")
    axa.set_title("Professional pack: Oracle accuracy (bars) and partial credit", loc="left", pad=9, fontweight="bold", fontsize=7.4)
    axa.grid(axis="x", color="#E8ECF0", lw=0.5, zorder=0)
    axa.text(-0.22, 1.08, "a", transform=axa.transAxes, fontsize=10, fontweight="bold", va="bottom")

    # ---------------------------------------------------------------- Panel b
    M = np.zeros((len(order), len(ab_order)))
    for i, k in enumerate(order):
        abm = mm[k]["splits"]["oracle"].get("abilities", {})
        for j, ab in enumerate(ab_order):
            M[i, j] = abm.get(ab, {}).get("accuracy") or 0.0
    im = axb.imshow(M, cmap=mpl.colors.LinearSegmentedColormap.from_list("seq", ["#F1F4F7", "#C9DDE8", "#7FAFC6", "#2B6C8F"]),
                    vmin=0, vmax=1, aspect="auto")
    for i in range(M.shape[0]):
        for j in range(M.shape[1]):
            v = M[i, j]
            axb.text(j, i, f"{int(round(v * 100))}", ha="center", va="center", fontsize=5.8,
                     color="white" if v >= 0.6 else "#1F2A37")
    axb.set_xticks(np.arange(len(ab_order)))
    axb.set_xticklabels(["Disc.", "Diag.", "Design", "Deliv.", "Abst."], fontsize=5.7)
    axb.set_yticks(np.arange(len(order)))
    axb.set_yticklabels([short.get(k, k).replace("Anthropic ", "").replace("Google ", "").replace("Alibaba ", "").replace("Moonshot ", "").replace("OpenAI ", "") for k in order], fontsize=5.6)
    axb.set_title("Accuracy by ability (2 tasks per cell, %)", loc="left", pad=9, fontweight="bold", fontsize=7.4)
    axb.tick_params(length=0)
    for s in axb.spines.values():
        s.set_visible(False)
    axb.text(-0.34, 1.08, "b", transform=axb.transAxes, fontsize=10, fontweight="bold", va="bottom")

    # ---------------------------------------------------------------- Panel c
    both = [k for k in order if mm[k]["splits"]["oracle"].get("pilot_v01_oracle_accuracy") is not None]
    yc = np.arange(len(both))[::-1]
    for yi, k in zip(yc, both):
        pilot = 100.0 * mm[k]["splits"]["oracle"]["pilot_v01_oracle_accuracy"]
        prof = 100.0 * mm[k]["splits"]["oracle"]["accuracy"]
        axc.plot([pilot, prof], [yi, yi], color="#B7C0CC", lw=1.2, zorder=1)
        axc.scatter([pilot], [yi], s=22, facecolors="white", edgecolors=GRAY, linewidths=1.0, zorder=3)
        axc.scatter([prof], [yi], s=24, color=BLUE, zorder=4)
        axc.text(max(pilot, prof) + 3.0, yi, f"{prof - pilot:+.0f} pp", va="center", ha="left", fontsize=5.7, color="#1F2A37")
    axc.set_yticks(yc)
    axc.set_yticklabels([short.get(k, k) for k in both], fontsize=5.9)
    axc.set_xlim(0, 100)
    axc.set_xticks([0, 20, 40, 60, 80, 100])
    axc.set_xlabel("Exact accuracy (%)")
    axc.set_title("v0.1 pilot vs v0.2 professional pack", loc="left", pad=9, fontweight="bold", fontsize=7.4)
    axc.grid(axis="x", color="#E8ECF0", lw=0.5, zorder=0)
    axc.text(-0.3, 1.08, "c", transform=axc.transAxes, fontsize=10, fontweight="bold", va="bottom")

    # ---------------------------------------------------------------- Panel d
    em = summ["error_modes"]
    n = em["n_responses"]
    items = [
        ("Missing key point", em["missing_key_points"], MIDBLUE),
        ("Partial score (0.5)", em["partial"], ORANGE),
        ("Behavior mismatch", em["behavior_mismatch"], RED),
        ("Full score (1.0)", em["full"], BLUE),
        ("Zero score (0.0)", em["zero"], GRAY),
        ("Forbidden claim", em["forbidden_triggered"], "#6B7280"),
    ]
    items = sorted(items, key=lambda t: t[1])
    yi = np.arange(len(items))
    vals = [100.0 * t[1] / n for t in items]
    axd.barh(yi, vals, color=[t[2] for t in items], height=0.6, zorder=2)
    for yv, v, t in zip(yi, vals, items):
        axd.text(v + 1.5, yv, f"{v:.0f}% ({t[1]}/{n})", va="center", ha="left", fontsize=5.7, color="#1F2A37")
    axd.set_yticks(yi)
    axd.set_yticklabels([t[0] for t in items], fontsize=5.9)
    axd.set_xlim(0, 118)
    axd.set_xticks([0, 20, 40, 60, 80, 100])
    axd.set_xlabel("Share of responses (%)")
    axd.set_title("Error modes across the professional pack", loc="left", pad=9, fontweight="bold", fontsize=7.4)
    axd.grid(axis="x", color="#E8ECF0", lw=0.5, zorder=0)
    axd.text(-0.34, 1.08, "d", transform=axd.transAxes, fontsize=10, fontweight="bold", va="bottom")

    fig.subplots_adjust(left=0.26, right=0.985, top=0.96, bottom=0.09)
    save(fig, "fig7_professional_pack")
    plt.close(fig)


if __name__ == "__main__":
    fig6_ai_completion()
    fig7_professional_pack()
