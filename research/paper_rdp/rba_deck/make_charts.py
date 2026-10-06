#!/usr/bin/env python3
"""Generate IRF charts for the AU-PAC RBA briefing deck.
Only uses VERIFIED, paper-pinned data:
  - dynare/regime_irf_{VAR,HYBRID,MCE}.csv  (100bp monetary, %; reproduce the pins)
  - pinned peak responses from paper_irf_peaks.txt (REGIME=0 production).
"""
import os
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import MultipleLocator

DYN = "/Users/davidstephan/Documents/AUSPAC/dynare"
OUT = "/Users/davidstephan/Documents/AUSPAC/research/paper_rdp/rba_deck/assets"

# RBA-ish restrained palette
C = {"VAR": "#1f3b73", "HYBRID": "#c1121f", "MCE": "#2a9d8f"}
plt.rcParams.update({
    "font.family": "DejaVu Sans", "font.size": 11,
    "axes.edgecolor": "#444444", "axes.linewidth": 0.8,
    "axes.grid": True, "grid.color": "#e2e2e2", "grid.linewidth": 0.7,
    "axes.axisbelow": True, "figure.dpi": 150,
})

# ---------------------------------------------------------------- Chart 1
# Monetary transmission across the three expectation regimes.
H = 48  # quarters shown
reg = {r: pd.read_csv(f"{DYN}/regime_irf_{r}.csv") for r in ["VAR", "HYBRID", "MCE"]}

panels = [
    ("yhat_au_pct", "Output gap  $\\hat{y}^{au}$", "% deviation"),
    ("lnQ_pct",     "Real GDP  $\\ln Q$",          "% deviation"),
    ("piQ_ann_pp",  "VA-price inflation  $\\pi Q$", "annualised, pp deviation"),
]
labels = {"VAR": "VAR (production default)", "HYBRID": "HYBRID (financial-forward)",
          "MCE": "Full MCE"}
styles = {"VAR": "-", "HYBRID": "--", "MCE": ":"}

fig, axes = plt.subplots(1, 3, figsize=(13.2, 4.1))
for ax, (col, title, ylab) in zip(axes, panels):
    for r in ["VAR", "HYBRID", "MCE"]:
        d = reg[r]
        q = d["quarter"].values[:H]
        y = d[col].values[:H]
        ax.plot(q, y, styles[r], color=C[r], lw=2.0, label=labels[r])
    ax.axhline(0, color="#888888", lw=0.9)
    ax.set_title(title, fontsize=12, pad=8)
    ax.set_xlabel("Quarters after shock")
    ax.set_ylabel(ylab)
    ax.xaxis.set_major_locator(MultipleLocator(12))
    ax.margins(x=0.01)
handles, lg = axes[0].get_legend_handles_labels()
fig.legend(handles, lg, loc="upper center", ncol=3, frameon=False,
           fontsize=10, bbox_to_anchor=(0.5, 0.965))
# annotate output-gap trough depth (deepening across regimes) — placed high-left, clear of curves
tr = {r: float(np.min(reg[r]["yhat_au_pct"].values[:H])) for r in ["VAR", "HYBRID", "MCE"]}
axes[0].text(0.03, 0.06,
             f"trough $\\hat{{y}}^{{au}}$:  VAR {tr['VAR']:.3f}%\n"
             f"MCE {tr['MCE']:.3f}%  ·  HYBRID {tr['HYBRID']:.3f}%",
             transform=axes[0].transAxes, fontsize=8.2, va="bottom", color="#333333")
fig.suptitle("100 bp monetary-policy shock — transmission by expectations regime",
             fontsize=13.5, fontweight="bold", y=1.06)
fig.tight_layout(rect=[0, 0, 1, 0.93])
fig.savefig(f"{OUT}/irf_regime_monetary.png", bbox_inches="tight")
plt.close(fig)
print("wrote irf_regime_monetary.png")

# ---------------------------------------------------------------- Chart 2
# Peak responses across the six structural shocks (REGIME=0 production),
# from paper_irf_peaks.txt (pinned).  yhat = output gap (%), pi_au = CPI infl (%/q).
shocks = [
    ("100 bp\nmonetary",      -0.3394, -0.0582),
    ("10% commodity\nprice",  +0.2338, +0.1119),
    ("1 pp foreign\ndemand",  +0.0356, -0.0060),
    ("1 pp\ncost-push",       +0.0584, +0.6242),
    ("1 pp govt\nspending",   +0.3943, +0.0101),
    ("100 bp term\npremium",  -0.2541, -0.0654),
]
names = [s[0] for s in shocks]
ygap  = np.array([s[1] for s in shocks])
piau  = np.array([s[2] for s in shocks]) * 4.0  # annualise %/q -> pp p.a.
x = np.arange(len(shocks))

fig, ax = plt.subplots(1, 2, figsize=(13.2, 4.3))
def barpanel(a, vals, title, ylab):
    cols = ["#2a9d8f" if v >= 0 else "#c1121f" for v in vals]
    a.bar(x, vals, color=cols, width=0.62, edgecolor="#333333", linewidth=0.5)
    a.axhline(0, color="#333333", lw=1.0)
    a.set_xticks(x); a.set_xticklabels(names, fontsize=8.6)
    a.set_title(title, fontsize=12, pad=8)
    a.set_ylabel(ylab)
    for xi, v in zip(x, vals):
        a.annotate(f"{v:+.2f}", (xi, v), textcoords="offset points",
                   xytext=(0, 4 if v >= 0 else -12), ha="center", fontsize=8.4)
    a.margins(y=0.18)

barpanel(ax[0], ygap, "Peak output-gap response  $\\hat{y}^{au}$", "% deviation")
barpanel(ax[1], piau, "Peak CPI-inflation response  $\\pi^{au}$", "annualised, pp")
fig.suptitle("Peak responses across the six structural shocks (production / VAR regime)",
             fontsize=13.5, fontweight="bold", y=1.02)
fig.tight_layout()
fig.savefig(f"{OUT}/irf_shock_gallery.png", bbox_inches="tight")
plt.close(fig)
print("wrote irf_shock_gallery.png")

# ---------------------------------------------------------------- Chart 3
# Value-added share doughnut of the five-industry supply partition.
blocks = [
    ("Non-mining market\n(ex-agriculture)", 0.583, "#1f3b73"),
    ("Non-market / public", 0.185, "#457b9d"),
    ("Mining", 0.118, "#c1121f"),
    ("Dwellings", 0.093, "#e9a33b"),
    ("Agriculture", 0.021, "#2a9d8f"),
]
fig, ax = plt.subplots(figsize=(6.4, 5.2))
w = [b[1] for b in blocks]
cols = [b[2] for b in blocks]
labs = [f"{b[0]}\n{b[1]*100:.1f}%" for b in blocks]
wedges, _ = ax.pie(w, colors=cols, startangle=90, counterclock=False,
                   wedgeprops=dict(width=0.42, edgecolor="white", linewidth=2))
ax.legend(wedges, labs, loc="center", frameon=False, fontsize=8.3,
          labelspacing=0.75, handlelength=1.1, handletextpad=0.5,
          bbox_to_anchor=(0.5, 0.5))
ax.set_title("Five-way gross-value-added supply partition\n(calibrated I-O weights, $\\Sigma=1$)",
             fontsize=12.5, fontweight="bold", pad=6)
ax.set_aspect("equal")
fig.tight_layout()
fig.savefig(f"{OUT}/industry_shares.png", bbox_inches="tight")
plt.close(fig)
print("wrote industry_shares.png")

print("done")
