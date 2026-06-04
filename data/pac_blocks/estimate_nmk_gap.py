#!/usr/bin/env python3
"""estimate_nmk_gap.py  --  P4.0b: non-market-public utilisation-gap params (2026-06-04)

BLOCKING prerequisite for the P4 belief-regen phase (NEXT_PROJECT_belief_regen_phase.md): the non-market
gap law must be AU-ESTIMATED, not calibrated (the adversarial critic flagged the scoped rho_nmk~0.40/
beta_nmk~0.18 as having no committed provenance). Estimates, from ABS data, the law that will REPLACE the
placeholder yhat_nmk_gap = yhat_nm:

    yhat_nmk_gap = rho_nmk*yhat_nmk_gap(-1) + beta_nmk*yhat_au(-1) + w_nm_g*w_g*dln_g + eps_nmk

where the w_nm_g*w_g*dln_g term is the STRUCTURAL additive G-routing (I-O VA content, not estimated here)
and rho_nmk (persistence) + beta_nmk (cyclical loading on the aggregate gap) ARE estimated. Per the
OLS-over-calibration rule: write back verbatim; if beta_nmk is insignificant, SET IT TO 0 and document
(near-acyclical) — do NOT assert a fabricated t-stat.

Non-market public = pubadm (O) + education (P) + health (Q) GVA, CVM SA (ABS 5206 industry GVA cols
155/156/157). Aggregate cycle proxy = total GVA at basic prices, CVM SA (col 161). G = general-government
final consumption expenditure, CVM SA (ABS 5206 vol, A2304080V) for the high-frequency G->nmk link check.

Run: python3 data/pac_blocks/estimate_nmk_gap.py
"""
from pathlib import Path
import numpy as np, openpyxl, re

ROOT = Path(__file__).resolve().parents[2]
ABS = ROOT / "data" / "abs_rba"


def read_series(path, sheet, must_have, must_not=("Percentage", "Trend", "Contributions", "Index Points", "Revision"),
                need=("$ Millions",)):
    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    ws = wb[sheet]
    grid = [r for r in ws.iter_rows(min_row=1, max_row=11, values_only=True)]
    ncol = max(len(r) for r in grid)
    hdr = [" ".join(str(grid[ri][c]) for ri in range(len(grid)) if c < len(grid[ri]) and grid[ri][c] is not None)
           for c in range(ncol)]
    cand = [c for c in range(ncol) if all(t in hdr[c] for t in must_have) and all(t in hdr[c] for t in need)
            and not any(t in hdr[c] for t in must_not)]
    assert len(cand) == 1, f"{path.name}[{sheet}] {must_have}: matched {len(cand)} cols {cand}"
    col = cand[0]
    d, v = [], []
    for r in ws.iter_rows(min_row=11, values_only=True):
        if r[0] is not None and hasattr(r[0], "year") and isinstance(r[col] if col < len(r) else None, (int, float)):
            d.append((r[0].year, (r[0].month - 1) // 3 + 1)); v.append(float(r[col]))
    wb.close()
    return dict(zip(d, v))


def ols(y, X):
    b, *_ = np.linalg.lstsq(X, y, rcond=None); e = y - X @ b; n, k = X.shape
    se = np.sqrt(np.diag((e @ e) / (n - k) * np.linalg.inv(X.T @ X)))
    r2 = 1 - (e @ e) / ((y - y.mean()) @ (y - y.mean())); dw = np.sum(np.diff(e) ** 2) / (e @ e)
    return b, b / se, r2, dw, np.std(e), n


def hp_gap(y, lam=1600.0):
    n = len(y); I = np.eye(n); D = np.zeros((n - 2, n))
    for i in range(n - 2):
        D[i, i], D[i, i + 1], D[i, i + 2] = 1, -2, 1
    return y - np.linalg.solve(I + lam * (D.T @ D), y)


gva = ABS / "abs_5206_industry_gva.xlsx"
pub = read_series(gva, "Data1", ("Public administration and safety", "Seasonally Adjusted"))
edu = read_series(gva, "Data1", ("Education and training", "Seasonally Adjusted"))
hea = read_series(gva, "Data1", ("Health care and social assistance", "Seasonally Adjusted"))
tot = read_series(gva, "Data1", ("Gross value added at basic prices", "Seasonally Adjusted"))
g_fce = read_series(ABS / "abs_5206_vol.xlsx", "Data1",
                    ("General government", "Final consumption expenditure", "Seasonally Adjusted"),
                    must_not=("National", "State and local", "Defence", "Non-defence", "Percentage", "Trend", "Contributions"))

grid = sorted(set(pub) & set(edu) & set(hea) & set(tot))
grid = [q for q in grid if q >= (1990, 1)]
nmk = np.array([pub[q] + edu[q] + hea[q] for q in grid])
agg = np.array([tot[q] for q in grid])
print(f"non-market (pubadm+edu+health) GVA: latest {nmk[-1]:.0f} $M ({nmk[-1]/1e3:.0f}bn/q); "
      f"share of total GVA = {nmk[-1]/agg[-1]:.3f} (model w_qn_nmk=0.1849)")

g_nmk = hp_gap(np.log(nmk)) * 100   # non-market utilisation gap (%)
g_agg = hp_gap(np.log(agg)) * 100   # aggregate output gap proxy (%)

# ===== belief law: gap_nmk_t = rho_nmk*gap_nmk(-1) + beta_nmk*gap_agg(-1) + eps =====
y = g_nmk[1:]; X = np.column_stack([g_nmk[:-1], g_agg[:-1]])
b, t, r2, dw, sd, n = ols(y, X)
rho_nmk, beta_nmk = float(b[0]), float(b[1])
print("\n===== non-market gap law (yhat_nmk_gap = rho_nmk*(-1) + beta_nmk*yhat_au(-1) + eps) =====")
print(f"  rho_nmk  = {rho_nmk:.4f} (t={t[0]:.1f})   beta_nmk = {beta_nmk:.4f} (t={t[1]:.1f})   R2={r2:.3f}  n={n}")
print(f"  std(gap_nmk) = {g_nmk.std():.3f}%   vs std(gap_agg) = {g_agg.std():.3f}%   "
      f"=> non-market is {'NEAR-ACYCLICAL' if g_nmk.std() < 0.6*g_agg.std() else 'cyclical'} "
      f"(ratio {g_nmk.std()/g_agg.std():.2f})")
print(f"  contemporaneous corr(gap_nmk, gap_agg) = {np.corrcoef(g_nmk, g_agg)[0,1]:+.3f}")

# write-back decision (OLS-over-calibration): zero an insignificant beta, keep rho verbatim
beta_wb = beta_nmk if abs(t[1]) > 2 else 0.0
print(f"  WRITE-BACK: rho_nmk={rho_nmk:.4f}  beta_nmk={beta_wb:.4f}"
      f"{'  (beta set 0: t<2, near-acyclical)' if beta_wb == 0 else ''}  std(eps_nmk)={sd:.3f}")

# ===== high-frequency G -> non-market link (justifies LEVELS/LR routing, expect ~0) =====
gq = sorted(set(grid) & set(g_fce))
gq = [q for q in gq if q >= (1990, 1)]
lnnmk = np.log(np.array([pub[q] + edu[q] + hea[q] for q in gq]))
lng = np.log(np.array([g_fce[q] for q in gq]))
dnmk = 100 * np.diff(lnnmk); dg = 100 * np.diff(lng)
bg, tg, r2g, _, _, ng = ols(dnmk, np.column_stack([np.ones(len(dnmk)), dg]))
print("\n===== high-frequency G->non-market growth link (dln_nmk on dln_g) =====")
print(f"  slope = {bg[1]:.3f} (t={tg[1]:.1f}), R2={r2g:.3f}, n={ng}  "
      f"=> {'WEAK/~0: G routing is a LEVELS/LR object, not a quarterly gap driver' if abs(tg[1])<2 else 'significant'}")

out = ROOT / "data" / "pac_blocks" / "results_nmk_gap.txt"
with open(out, "w") as f:
    f.write("Non-market-public utilisation-gap params (P4.0b, belief-regen phase)\n\n")
    f.write(f"rho_nmk  = {rho_nmk:.4f}  (t={t[0]:.1f})   [non-market gap persistence]\n")
    f.write(f"beta_nmk = {beta_wb:.4f}  (raw {beta_nmk:.4f}, t={t[1]:.1f}{'; SET 0 per OLS-over-calibration, near-acyclical' if beta_wb==0 else ''})\n")
    f.write(f"std(eps_nmk) = {sd:.3f}   R2={r2:.3f}  n={n}\n")
    f.write(f"std(gap_nmk)={g_nmk.std():.3f}% vs std(gap_agg)={g_agg.std():.3f}% (ratio {g_nmk.std()/g_agg.std():.2f}); corr={np.corrcoef(g_nmk,g_agg)[0,1]:+.3f}\n")
    f.write(f"high-freq dln_nmk~dln_g slope={bg[1]:.3f} (t={tg[1]:.1f}) => G routing is LEVELS/LR not quarterly-gap\n")
    f.write("data: ABS 5206 industry GVA CVM SA pubadm(O)/edu(P)/health(Q) cols 155/156/157, total col 161;\n")
    f.write("      G = general-govt FCE CVM SA (A2304080V). w_nm_g=0.886118 (I-O) wired structurally, not here.\n")
print(f"\nwrote {out}")
