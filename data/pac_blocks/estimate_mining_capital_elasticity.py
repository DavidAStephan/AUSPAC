#!/usr/bin/env python3
"""estimate_mining_capital_elasticity.py  --  audit L3 / kappa_qk_m (2026-06-02)

Estimate the mining capacity-ratchet capital elasticity kappa_qk_m for
   dln_y_star_m = kappa_qk_m * dln_k_m(-4)   (currently 1.0 = constant returns to mining capital).

PEER-A-consistent framing (the user's K-augmenting-productivity route, NOT PEER-B's fixed factor): each PEER-A
industry is a CES with CONSTANT returns to scale, capital share ck<ind>, labour share cl<ind>, substitution
cs<ind>, a labour-augmenting efficiency eff<ind> and a CAPITAL-AUGMENTING efficiency eff<ind>c (mining:
ckmin/clmin/csmin/effmin/effminc). Under CRS-CES the OUTPUT ELASTICITY w.r.t. capital ~ the capital share
ck<ind>; mining capacity grows ck*dlnK + cl*dlnL + (capital/labour-augmenting efficiency). So kappa_qk_m
should be the mining capital share (with the residual = labour + a capital-augmenting productivity term),
NOT 1.0.

This script: (1) growth-form & levels production-function estimates of the capital elasticity on AU mining
data (q_m, k_m, n_m, h_m from supply_data_sector.mat), controlling for the commodity/utilisation cycle;
(2) income-share cross-checks — PEER-A lumps resource rent into the CES capital share (=> ~ mining GOS share
alpha_m=0.84), PEER-B splits it out as a fixed factor (=> reproducible-capital share net of rent ~0.4-0.5).
Run: python3 data/pac_blocks/estimate_mining_capital_elasticity.py
"""
from pathlib import Path
from collections import defaultdict
import numpy as np, scipy.io as sio, openpyxl

ROOT = Path(__file__).resolve().parents[2]


def ols(y, X):
    b, *_ = np.linalg.lstsq(X, y, rcond=None); e = y - X @ b; n, k = X.shape
    s2 = (e @ e) / (n - k); se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    r2 = 1 - (e @ e) / ((y - y.mean()) @ (y - y.mean())); dw = np.sum(np.diff(e) ** 2) / (e @ e)
    return b, b / se, r2, dw, n


S = sio.loadmat(ROOT / "dynare/supply_data_sector.mat")
lnQ = np.ravel(S["q_m_lvl"]); lnK = np.ravel(S["k_m_lvl"]); lnN = np.ravel(S["n_m_lvl"]); lnH = np.ravel(S["h_m_lvl"])
# datenum -> year/quarter (supply_data_sector dates are MATLAB datenums or datetime; reconstruct index)
nQ = int(np.ravel(S["nQ"])[0])
# commodity (rba i02) annual/quarterly avg, log -- align by simple quarterly index over the 1990Q1+ grid
wb = openpyxl.load_workbook(ROOT / "data/abs_rba/rba_i02_commodity.xlsx", read_only=True, data_only=True)
cacc = defaultdict(list)
for r in wb["Data"].iter_rows(values_only=True):
    if hasattr(r[0], "year") and isinstance(r[1], (int, float)): cacc[(r[0].year, (r[0].month - 1) // 3 + 1)].append(r[1])
com_q = {k: np.log(np.mean(v)) for k, v in cacc.items()}
# supply_data_sector grid starts 1990Q1 (per prepare_supply_data_sector.m)
grid = [(1990 + (i // 4), (i % 4) + 1) for i in range(nQ)]
lncom = np.array([com_q.get(g, np.nan) for g in grid])

ln_lab = lnN + lnH  # labour input (persons * hours/worker)
mask = ~np.isnan(lnQ) & ~np.isnan(lnK) & ~np.isnan(ln_lab) & ~np.isnan(lncom)
print(f"sample n={mask.sum()} (of {nQ})")

# commodity HP-gap (utilisation control)
def hp_gap(y, lam=1600.0):
    n = len(y); I = np.eye(n); D = np.zeros((n - 2, n))
    for i in range(n - 2): D[i, i], D[i, i + 1], D[i, i + 2] = 1, -2, 1
    with np.errstate(all="ignore"): tr = np.linalg.solve(I + lam * (D.T @ D), y)
    return y - tr
comgap = np.full(len(lncom), np.nan); v = ~np.isnan(lncom); comgap[v] = hp_gap(lncom[v])

# ---------- LEVELS (cointegrating) production fn: lnQ = a + kK*lnK + kL*lnL + commod-cycle + trend ----------
idx = np.where(mask)[0]; t = (idx - idx[0]) / 4.0
Xl = np.column_stack([np.ones(len(idx)), lnK[idx], ln_lab[idx], comgap[idx], t])
bl, tl, r2l, dwl, nl = ols(lnQ[idx], Xl)
print("\n[levels] lnQ_m = a + kK*lnK + kL*lnL + b*comgap + g*t")
for nm, b, tt in zip(["const", "kK (capital)", "kL (labour)", "comgap", "trend"], bl, tl):
    print(f"   {nm:14s} = {b:+.3f} (t={tt:+.2f})")
print(f"   R2={r2l:.3f} DW={dwl:.2f}  kK+kL={bl[1]+bl[2]:+.3f}")

# ---------- GROWTH form: dlnQ = kK*dlnK + kL*dlnL + b*dcomgap + c ----------
dlnQ = np.diff(lnQ); dlnK = np.diff(lnK); dlnL = np.diff(ln_lab); dcom = np.diff(comgap)
m2 = mask[1:] & mask[:-1]
i2 = np.where(m2)[0]
Xg = np.column_stack([np.ones(len(i2)), dlnK[i2], dlnL[i2], dcom[i2]])
bg, tg, r2g, dwg, ng = ols(dlnQ[i2], Xg)
print("\n[growth] dlnQ_m = c + kK*dlnK + kL*dlnL + b*d(comgap)")
for nm, b, tt in zip(["const", "kK (capital)", "kL (labour)", "d_comgap"], bg, tg):
    print(f"   {nm:14s} = {b:+.3f} (t={tt:+.2f})")
print(f"   R2={r2g:.3f} DW={dwg:.2f}")

# ---------- income-share anchors ----------
print("\n[income-share cross-check]")
print("   PEER-A (CRS-CES, rent lumped into capital): kappa ~ ck_min = mining GOS/VA = alpha_m = 0.84")
print("   PEER-B  (rent as a separate FIXED FACTOR):   kappa ~ reproducible-capital share = 0.84 - rent_share")
print("         AU mining resource rent ~ 0.3-0.5 of GOS  => reproducible-capital elasticity ~ 0.42-0.59")
print("\nNote: VA-based estimates are utilisation/cycle-contaminated and small-sample (annual K interpolated);")
print("the structural anchor (PEER-A marginal-product / capital share) is more reliable than the direct slope.")

out = ROOT / "data/pac_blocks/results_mining_capital_elasticity.txt"
with open(out, "w") as f:
    f.write("Mining capacity capital elasticity kappa_qk_m (audit L3)\n\n")
    f.write(f"[levels]  kK={bl[1]:+.3f} (t={tl[1]:+.2f}) kL={bl[2]:+.3f} (t={tl[2]:+.2f}) R2={r2l:.3f} DW={dwl:.2f}\n")
    f.write(f"[growth]  kK={bg[1]:+.3f} (t={tg[1]:+.2f}) kL={bg[2]:+.3f} (t={tg[2]:+.2f}) R2={r2g:.3f} DW={dwg:.2f}\n\n")
    f.write("PEER-A anchor (CRS-CES capital share, rent lumped in): kappa ~ alpha_m = 0.84\n")
    f.write("PEER-B anchor (rent as fixed factor): reproducible-capital ~ 0.42-0.59\n")
    f.write("Direct VA slopes are cycle/small-sample-contaminated; use the structural capital-share anchor.\n")
print(f"\nwrote {out}")
