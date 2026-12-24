"""Analyze the AI FDE Index benchmark audit and build paper/web figures.

Usage:
  python benchmark/analyze.py
"""
from __future__ import annotations

import json
import pathlib
from collections import OrderedDict

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.colors import ListedColormap
from matplotlib.patches import FancyBboxPatch, Patch
import numpy as np

ROOT = pathlib.Path(__file__).resolve().parent
DATA_DIR = ROOT / "data"
FIG_DIR = ROOT.parent / "paper" / "figures"
WEB_FIG_DIR = pathlib.Path(r"E:\MDHUB\web\assets")

ANCHORS = ["1%", "50%", "80%", "100%"]
ANCHOR_NAMES = {"1%": "Assisted", "50%": "One employee replaced", "80%": "New product & market", "100%": "Boss replaced"}
ANCHOR_COLORS = {"1%": "#6C8EBF", "50%": "#2E8B8B", "80%": "#D98E2B", "100%": "#B23A48"}
CRITERIA = ["deliverable", "tooling", "horizon", "economic", "human_baseline", "reproducibility", "governance"]
CRITERIA_LABELS = ["End-to-end\ndeliverable", "Tooling &\nenvironment", "Horizon &\nreliability", "Economic /\nmarket", "Human\nbaseline", "Reproducible\ninfra", "Governance &\naccountability"]
SCORE_CMAP = ListedColormap(["#F0F2F5", "#A9C6E8", "#2C5E9E"])
SCORE_CMAP.set_bad("#FFFFFF")

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 8.5,
    "axes.titlesize": 10,
    "axes.labelsize": 8.5,
    "xtick.labelsize": 7.5,
    "ytick.labelsize": 7.5,
    "pdf.fonttype": 42,
    "ps.fonttype": 42,
    "savefig.bbox": "tight",
    "savefig.pad_inches": 0.06,
})


def save(fig, name: str) -> None:
    FIG_DIR.mkdir(parents=True, exist_ok=True)
    fig.savefig(FIG_DIR / f"{name}.pdf")
    fig.savefig(FIG_DIR / f"{name}.png", dpi=220)
    if WEB_FIG_DIR.exists():
        fig.savefig(WEB_FIG_DIR / f"{name}.png", dpi=180)
    plt.close(fig)


def load_data():
    data = json.loads((DATA_DIR / "benchmarks.json").read_text(encoding="utf-8"))
    case = json.loads((DATA_DIR / "jevbench_case_study.json").read_text(encoding="utf-8"))
    return data, case


def summarize(data):
    benchmarks = data["benchmarks"]
    for b in benchmarks:
        b["total"] = sum(b["scores"][c] for c in CRITERIA)
    by_anchor = OrderedDict((a, [b for b in benchmarks if b["primary_anchor"] == a]) for a in ANCHORS)
    anchor_stats = {}
    for a in ANCHORS:
        rows = by_anchor[a]
        means = {c: float(np.mean([b["scores"][c] for b in rows])) for c in CRITERIA}
        anchor_stats[a] = {
            "n": len(rows),
            "mean_total": float(np.mean([b["total"] for b in rows])),
            "criteria_means": means,
            "benchmarks": [b["id"] for b in rows],
        }
    coverage = OrderedDict((a, {"direct": 0, "partial": 0, "none": 0, "conditions": []}) for a in ANCHORS)
    for g in data["gate_coverage"]:
        coverage[g["anchor"]][g["coverage"]] += 1
        coverage[g["anchor"]]["conditions"].append(g)
    summary = {
        "snapshot_date": data["snapshot_date"],
        "n_benchmarks": len(benchmarks),
        "n_criteria": len(CRITERIA),
        "criterion_max_total": 2 * len(CRITERIA),
        "anchor_stats": anchor_stats,
        "gate_coverage": coverage,
        "gate_coverage_totals": {k: sum(coverage[a][k] for a in ANCHORS) for k in ("direct", "partial", "none")},
        "total_gate_conditions": len(data["gate_coverage"]),
    }
    (DATA_DIR / "audit_summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return benchmarks, by_anchor, anchor_stats, coverage, summary


def _wrap(text: str, width: int):
    words, lines, cur = text.split(" "), [], ""
    for word in words:
        test = (cur + " " + word).strip()
        if len(test) > width and cur:
            lines.append(cur)
            cur = word
        else:
            cur = test
    if cur:
        lines.append(cur)
    return lines


def fig_anchors(data):
    fig, ax = plt.subplots(figsize=(7.6, 3.1))
    ax.set_xlim(0, 100)
    ax.set_ylim(0, 100)
    ax.axis("off")
    cards = [
        ("1%", "Assisted", "AI chat in real recurring work; a human still completes the work.", "≥ 30 days", ANCHOR_COLORS["1%"]),
        ("50%", "One employee replaced", "AI completes ≥ 80% of one FTE role end-to-end; one human reviewer accepts.", "≥ 90 days", ANCHOR_COLORS["50%"]),
        ("80%", "New product & market", "AI performs ≥ 50% of product creation and GTM; external paying customers or revenue.", "≥ 90 days", ANCHOR_COLORS["80%"]),
        ("100%", "Boss replaced", "AI runs the top decision loop under a written, revocable charter; humans keep legal and fiduciary duty.", "≥ 180 days", ANCHOR_COLORS["100%"]),
    ]
    x0, gap, w = 2.0, 2.6, 22.6
    y, h, head = 23, 64, 15
    ax.text(2.0, 96, "Four qualitative jumps — report only 0, 1, 50, 80 or 100; pass every gate in order",
            fontsize=8.6, fontweight="bold", color="#1F2933", va="top")
    for i, (score, title, desc, window, color) in enumerate(cards):
        x = x0 + i * (w + gap)
        ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.25,rounding_size=1.3",
                                    linewidth=1.1, edgecolor=color, facecolor="#FFFFFF"))
        ax.add_patch(FancyBboxPatch((x, y + h - head), w, head, boxstyle="round,pad=0.25,rounding_size=1.3",
                                    linewidth=0, facecolor=color, alpha=0.97))
        ax.text(x + 1.2, y + h - head / 2, score, color="white", fontsize=13.5, fontweight="bold", va="center")
        ax.text(x + w - 1.1, y + h - head / 2, window, color="white", fontsize=6.6, ha="right", va="center")
        ax.text(x + 1.1, y + h - head - 5.5, title, color="#1F2933", fontsize=6.75, fontweight="bold", va="top")
        lines = _wrap(desc, 26)
        ax.text(x + 1.2, y + h - head - 15.5, "\n".join(lines[:5]), color="#4B5563", fontsize=6.15,
                va="top", linespacing=1.45)
        if i < len(cards) - 1:
            ax.annotate("", xy=(x + w + gap - 0.15, y + h / 2), xytext=(x + w + 0.2, y + h / 2),
                        arrowprops=dict(arrowstyle="-|>", color="#9AA5B1", lw=1.1, mutation_scale=8))
    ax.text(2.0, 13.5, "0% Baseline: no systematic AI use. Percentages are stage anchors, not the share of employees replaced.",
            fontsize=6.5, color="#374151", fontweight="bold", va="center")
    ax.text(2.0, 5.0, "Source: AI FDE Index — Open Standard v1.0 (MDHUB, 2026). Gate wording abridged; full conditions in SPEC.md §3.",
            fontsize=5.9, color="#6B7280", va="center")
    save(fig, "fig1_anchors")


def fig_heatmap(benchmarks, by_anchor):
    ordered = [b for a in ANCHORS for b in by_anchor[a]]
    mat = np.array([[b["scores"][c] for c in CRITERIA] for b in ordered])
    totals = [b["total"] for b in ordered]
    n = len(ordered)
    short = {"Berkeley Function Calling Leaderboard (BFCL) v4": "BFCL v4 (Berkeley Function Calling)",
             "CEO-Bench (Strategic Resource Reallocation)": "CEO-Bench (Strategic Reallocation)"}

    fig = plt.figure(figsize=(7.7, 8.7))
    gs = fig.add_gridspec(1, 4, width_ratios=[0.42, 2.05, 4.35, 0.42], wspace=0.025)
    ax_a = fig.add_subplot(gs[0, 0])
    ax_lab = fig.add_subplot(gs[0, 1])
    ax = fig.add_subplot(gs[0, 2])
    ax_t = fig.add_subplot(gs[0, 3])

    im = ax.imshow(mat, cmap=SCORE_CMAP, vmin=-0.5, vmax=2.5, aspect="auto")
    ax.set_xticks(range(len(CRITERIA)))
    ax.set_xticklabels(["Deliverable", "Tooling", "Horizon", "Economic", "Human\nbaseline", "Reproducible", "Governance"], fontsize=6.8)
    ax.tick_params(axis="x", length=0, pad=4)
    ax.set_yticks([])
    for spine in ax.spines.values():
        spine.set_visible(False)
    ax.set_xticks(np.arange(-0.5, len(CRITERIA), 1), minor=True)
    ax.set_yticks(np.arange(-0.5, n, 1), minor=True)
    ax.grid(which="minor", color="white", linewidth=1.6)
    ax.tick_params(which="minor", length=0)
    for i in range(n):
        for j in range(len(CRITERIA)):
            v = mat[i, j]
            ax.text(j, i, str(v), ha="center", va="center", fontsize=7.0,
                    color="white" if v == 2 else "#1F2933", fontweight="bold" if v == 2 else "normal")

    ax_lab.set_xlim(0, 1)
    ax_lab.set_ylim(n - 0.5, -0.5)
    ax_lab.axis("off")
    for i, b in enumerate(ordered):
        ax_lab.text(0.97, i, short.get(b["name"], b["name"]), ha="right", va="center", fontsize=7.1, color="#1F2933")

    ax_a.set_xlim(0, 1)
    ax_a.set_ylim(n - 0.5, -0.5)
    ax_a.axis("off")
    start = 0
    for a in ANCHORS:
        count = len(by_anchor[a])
        color = ANCHOR_COLORS[a]
        ax_a.add_patch(FancyBboxPatch((0.06, start - 0.30), 0.88, count - 0.40, boxstyle="round,pad=0.02,rounding_size=0.07",
                                      facecolor=color, edgecolor="none", alpha=0.95))
        ax_a.text(0.5, start + count / 2 - 0.5, a, ha="center", va="center", color="white",
                  fontsize=6.6 if a != "100%" else 6.0, fontweight="bold")
        if start > 0:
            ax.axhline(start - 0.5, color="#1F2933", linewidth=1.2)
        start += count

    ax_t.set_xlim(0, 1)
    ax_t.set_ylim(n - 0.5, -0.5)
    ax_t.axis("off")
    ax_t.set_title("Σ/14", fontsize=6.6, color="#374151", pad=5, fontweight="bold")
    for i, t in enumerate(totals):
        ax_t.text(0.5, i, f"{t}", ha="center", va="center", fontsize=7.3, color="#1F2933",
                  fontweight="bold" if t >= 10 else "normal")

    fig.text(0.02, 0.985, "Benchmark audit: 20 industry benchmarks × 7 gate-aligned criteria",
             ha="left", va="top", fontsize=10.2, fontweight="bold", color="#111827")
    fig.text(0.02, 0.962, "Score 0 = not measured · 1 = partial proxy · 2 = directly measured. Rows grouped by primary AI FDE Index anchor.",
             ha="left", va="top", fontsize=7.1, color="#4B5563")
    fig.text(0.02, 0.006, "Source: MDHUB AI FDE Index Benchmark Audit 2026 (snapshot 2026-12-24) · github.com/everest-an/ai-fde-index",
             ha="left", va="bottom", fontsize=6.2, color="#6B7280")
    fig.subplots_adjust(top=0.905, bottom=0.072, left=0.025, right=0.985)
    save(fig, "fig2_audit_heatmap")


def fig_anchor_profile(anchor_stats, coverage, summary):
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.6, 3.55), gridspec_kw={"width_ratios": [1.25, 1.0], "wspace": 0.45})
    short = ["Deliverable", "Tooling", "Horizon", "Economic", "Human base", "Reproducible", "Governance"]
    mat = np.array([[anchor_stats[a]["criteria_means"][c] for c in CRITERIA] for a in ANCHORS])
    im = ax1.imshow(mat, cmap=SCORE_CMAP, vmin=0, vmax=2, aspect="auto")
    ax1.set_xticks(range(len(CRITERIA)))
    ax1.set_xticklabels(short, fontsize=6.7, rotation=28, ha="right")
    ax1.set_yticks(range(len(ANCHORS)))
    ax1.set_yticklabels([f"{a}  {ANCHOR_NAMES[a]}" for a in ANCHORS], fontsize=7.0)
    ax1.tick_params(length=0, pad=3)
    for spine in ax1.spines.values():
        spine.set_visible(False)
    ax1.set_xticks(np.arange(-0.5, len(CRITERIA), 1), minor=True)
    ax1.set_yticks(np.arange(-0.5, len(ANCHORS), 1), minor=True)
    ax1.grid(which="minor", color="white", linewidth=1.5)
    ax1.tick_params(which="minor", length=0)
    for i in range(len(ANCHORS)):
        for j in range(len(CRITERIA)):
            v = mat[i, j]
            ax1.text(j, i, f"{v:.1f}", ha="center", va="center", fontsize=6.8,
                     color="white" if v >= 1.35 else "#1F2933", fontweight="bold" if v >= 1.5 else "normal")
    ax1.set_title("(a) Mean criterion score by primary anchor (0–2)", fontsize=8.3, loc="left", pad=8)

    direct = [coverage[a]["direct"] for a in ANCHORS]
    partial = [coverage[a]["partial"] for a in ANCHORS]
    none = [coverage[a]["none"] for a in ANCHORS]
    y = np.arange(len(ANCHORS))
    ax2.barh(y, partial, color="#A9C6E8", edgecolor="white", height=0.56, label="Partial proxy")
    ax2.barh(y, none, left=partial, color="#E5E7EB", edgecolor="white", height=0.56, label="Not measured")
    ax2.barh(y, direct, color="#2C5E9E", edgecolor="white", height=0.56, label="Direct")
    for i, a in enumerate(ANCHORS):
        total = coverage[a]["direct"] + coverage[a]["partial"] + coverage[a]["none"]
        ax2.text(total + 0.10, i, f"0/{total} direct", va="center", fontsize=6.4, color="#B23A48", fontweight="bold")
        if partial[i] > 0:
            ax2.text(partial[i] / 2, i, str(partial[i]), ha="center", va="center", fontsize=6.8, color="#1F2933")
        if none[i] > 0:
            ax2.text(partial[i] + none[i] / 2, i, str(none[i]), ha="center", va="center", fontsize=6.8, color="#4B5563")
    ax2.set_yticks(y)
    ax2.set_yticklabels(ANCHORS, fontsize=7.4, fontweight="bold")
    ax2.invert_yaxis()
    ax2.set_xlim(0, 5.0)
    ax2.set_xticks([])
    ax2.tick_params(length=0)
    for spine in ax2.spines.values():
        spine.set_visible(False)
    ax2.set_title("(b) Coverage of 14 normative gate conditions", fontsize=8.3, loc="left", pad=8)
    ax2.legend(loc="upper center", bbox_to_anchor=(0.5, -0.05), fontsize=6.2, frameon=False, ncol=3,
               handlelength=1.0, columnspacing=1.0, handletextpad=0.4)
    fig.text(0.02, 1.04, "Coverage falls sharply at 100% — and no gate condition is directly measured",
             ha="left", fontsize=9.4, fontweight="bold", color="#111827")
    fig.text(0.02, 0.985, "Mean over primary-anchor benchmarks; across SPEC v1.0: 0 direct, 7 partial, 7 not measured of 14 gate conditions.",
             ha="left", fontsize=6.7, color="#4B5563")
    fig.subplots_adjust(top=0.83, bottom=0.25, left=0.03, right=0.98)
    save(fig, "fig3_anchor_profile")


def fig_evidence_snapshot(case):
    rows = [
        ("50%", "τ²-bench (Pass¹ overall, 2026)", 87.9),
        ("50%", "SWE-bench Verified (% resolved, 2026)", 76.8),
        ("50%", "τ³-Banking (Pass¹, 2026)", 55.2),
        ("50%", "GDPval (wins+ties vs experts, 2025)", 47.6),
        ("50%", "SWE-Lancer (earn rate, 2025 launch)", 40.3),
        ("50%", "TheAgentCompany (% autonomous, 2025)", 30.0),
        ("50%", "OSWorld 2.0 (binary completion, 2026)", 20.6),
        ("50%", "GAIA (test avg, 2026 leaderboard)", 94.35),
        ("80%", "MLE-bench (any medal, 2026)", 64.44),
        ("80%", "PaperBench (replication score, 2025 launch)", 21.0),
        ("100%", "JevBench Public 231 (Sage accuracy, this report)", 86.58),
    ]
    order = {a: i for i, a in enumerate(ANCHORS)}
    rows.sort(key=lambda r: (order[r[0]], r[2]), reverse=False)
    # custom sort: anchor ascending, value descending within anchor
    rows.sort(key=lambda r: (order[r[0]], -r[2]))
    fig, ax = plt.subplots(figsize=(7.6, 4.45))
    y = np.arange(len(rows))
    colors = [ANCHOR_COLORS[a] for a, _, _ in rows]
    ax.barh(y, [v for _, _, v in rows], color=colors, height=0.62, alpha=0.92)
    ax.set_yticks(y)
    ax.set_yticklabels([label for _, label, _ in rows], fontsize=7.2)
    ax.invert_yaxis()
    ax.set_xlim(0, 108)
    ax.set_xlabel("Reported primary metric on each benchmark’s own protocol (%) — not comparable across benchmarks")
    for i, (_, _, v) in enumerate(rows):
        ax.text(v + 1.0, i, f"{v:.1f}", va="center", fontsize=6.8, color="#1F2933")
    ax.axvline(80, color="#6B7280", linestyle=(0, (4, 3)), linewidth=1.0)
    ax.text(81.2, 8.55, "80% reference line\n(illustrative only)", fontsize=6.0, color="#4B5563", ha="left", va="center")
    ax.xaxis.grid(True, color="#E5E7EB", linewidth=0.7)
    ax.set_axisbelow(True)
    for spine in ["top", "right", "left"]:
        ax.spines[spine].set_visible(False)
    handles = [Patch(facecolor=ANCHOR_COLORS[a], label=f"{a} {ANCHOR_NAMES[a]}") for a in ("50%", "80%", "100%")]
    ax.legend(handles=handles, loc="lower right", bbox_to_anchor=(1.0, 1.005), ncol=3, fontsize=6.3,
              frameon=False, handlelength=1.1, columnspacing=1.2)
    fig.suptitle("Published results show strong task capability — but not deployment evidence",
                 x=0.02, y=1.04, ha="left", fontsize=9.8, fontweight="bold", color="#111827")
    fig.text(0.02, 0.985, "Selected official or peer-reviewed reference results (2025–2026); models, scaffolds and protocols differ by benchmark. See Table 5 for sources and dates.",
             ha="left", va="top", fontsize=6.5, color="#4B5563")
    fig.subplots_adjust(top=0.83, bottom=0.13, left=0.36, right=0.985)
    save(fig, "fig4_evidence_snapshot")


def fig_jev_calibration(case):
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.3, 2.95), gridspec_kw={"width_ratios": [1.05, 1.0], "wspace": 0.35})
    bins = [b for b in case["calibration_bins"] if b["n"]]
    x = [b["mean_confidence"] for b in bins]
    y = [b["accuracy"] for b in bins]
    sizes = [20 + b["n"] * 1.6 for b in bins]
    ax1.plot([0, 1], [0, 1], linestyle=(0, (3, 3)), color="#9CA3AF", linewidth=1)
    ax1.scatter(x, y, s=sizes, color="#2E8B8B", alpha=0.78, edgecolor="white", linewidth=0.9, zorder=3, clip_on=False)
    ax1.set_xlim(0, 1.02)
    ax1.set_ylim(-0.04, 1.06)
    ax1.set_xlabel("Mean predicted confidence")
    ax1.set_ylabel("Empirical accuracy")
    ax1.set_title("(a) Reliability diagram (bubble = bin count)", fontsize=8.4, loc="left")
    ax1.text(0.04, 0.94, f"ECE = {case['ece']:.4f}\nBrier = {case['brier']:.4f}\nBins with n = {sum(b['n'] for b in bins)}", transform=ax1.transAxes,
             fontsize=6.8, va="top", color="#374151")
    ax1.grid(color="#EEF0F3", linewidth=0.6)
    ax1.set_axisbelow(True)

    tiers = ["easy", "original", "hard"]
    vals = [case["tiers"][t]["accuracy"] * 100 for t in tiers]
    cis = [max(0.0, (case["tiers"][t]["accuracy"] - case["tiers"][t]["ci95_wilson"][0]) * 100) for t in tiers]
    his = [max(0.0, (case["tiers"][t]["ci95_wilson"][1] - case["tiers"][t]["accuracy"]) * 100) for t in tiers]
    labels = [f"easy\n(n={case['tiers']['easy']['n']})", f"original\n(n={case['tiers']['original']['n']})", f"hard\n(n={case['tiers']['hard']['n']})"]
    ax2.bar(range(3), vals, color=["#9DB8D9", "#6C8EBF", "#B23A48"], width=0.58)
    ax2.errorbar(range(3), vals, yerr=[cis, his], fmt="none", ecolor="#374151", elinewidth=1, capsize=3)
    for i, v in enumerate(vals):
        ax2.text(i, min(103, v + his[i] + 2.5), f"{v:.1f}%", ha="center", fontsize=6.8, color="#1F2933")
    ax2.axhline(case["accuracy"] * 100, color="#6B7280", linestyle=(0, (4, 3)), linewidth=0.9)
    ax2.text(1.46, case["accuracy"] * 100 + 1.2, f"overall {case['accuracy']*100:.1f}%", fontsize=6.0, color="#4B5563", ha="left")
    ax2.set_xlim(-0.5, 2.62)
    ax2.set_xticks(range(3))
    ax2.set_xticklabels(labels, fontsize=6.9)
    ax2.set_ylim(0, 112)
    ax2.set_ylabel("Accuracy (%)")
    ax2.set_title("(b) Public-231 accuracy by tier (Wilson 95% CI)", fontsize=8.4, loc="left")
    ax2.grid(axis="y", color="#EEF0F3", linewidth=0.6)
    ax2.set_axisbelow(True)
    for spine in ["top", "right"]:
        for ax in (ax1, ax2):
            ax.spines[spine].set_visible(False)
    fig.text(0.02, 1.04, "Case study: calibrated decision layer on JevBench Public 231 (Levanto Sage, 2026-12-24)",
             ha="left", fontsize=9.2, fontweight="bold", color="#111827")
    fig.subplots_adjust(top=0.80, bottom=0.20, left=0.07, right=0.985)
    save(fig, "fig5_jev_calibration")


def main():
    data, case = load_data()
    benchmarks, by_anchor, anchor_stats, coverage, summary = summarize(data)
    fig_anchors(data)
    fig_heatmap(benchmarks, by_anchor)
    fig_anchor_profile(anchor_stats, coverage, summary)
    fig_evidence_snapshot(case)
    fig_jev_calibration(case)
    print(json.dumps({
        "n_benchmarks": summary["n_benchmarks"],
        "anchor_mean_totals": {a: round(anchor_stats[a]["mean_total"], 2) for a in ANCHORS},
        "gate_coverage": {a: {k: coverage[a][k] for k in ("direct", "partial", "none")} for a in ANCHORS},
        "gate_coverage_totals": summary["gate_coverage_totals"],
    }, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
