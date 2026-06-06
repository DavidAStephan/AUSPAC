#!/usr/bin/env python3
"""estimate_mining_employment_accelerator.py  --  n_q_m + a3_nem producing script (2026-06-06)

Augments the mining-employment leaf (au_pac.mod) with the PEER-A NEMIN *short-run
investment-rate accelerator*. PEER-A's NEMIN (.scratch_refs/peera_equations.txt:200-217)
carries a long-run inverted-CES MPL=w/p FOC (BLOCKED on AU data — wrong-signed/spurious,
see results_mining_capital_elasticity.txt) PLUS a short-run adjustment-cost term
`a3nemin * Delta(imin/kmin)` (line 209). The long-run FOC stays rejected; only the
short-run accelerator is adopted, because AUSPAC already computes Delta(I/K) natively
as `dln_ib_m - dln_k_m` (au_pac.mod:1737 / :1745).

Model form estimated (the model's OWN equation, now two-regressor):

    ln_N_m = ln_N_m(-1) + n_q_m*dln_Q_m + a3_nem*(dln_ib_m - dln_k_m)
    =>  dln_N_m = c + n_q_m*dln_Q_m + a3_nem*(dln_ib_m - dln_k_m)

i.e. mining EMPLOYMENT (persons) growth on (a) contemporaneous mining VALUE-ADDED growth
and (b) the log investment-rate change Delta log(I/K). The build-phase accelerator captures
the two-speed mining hiring dynamic that the output-only elasticity misses: mining adds
labour while CAPACITY (capital) is being installed, ahead of the VA it eventually produces.

WHY A SEPARATE SCRIPT: estimate_mining_employment.py is retained as the output-only
baseline / provenance record (n_q_m=+0.2241, t=1.70, R2=0.023 — the pre-accelerator value).
This script is the producer of record for the CURRENT model values: once the equation gains
the accelerator regressor, BOTH coefficients come from the joint fit (no-calibration rule =>
write back the joint OLS verbatim, even where R2 is modest). The accelerator term is the only
NEMIN piece AU supports; the long-run FOC, QMIN/IMIN/RRMINT cost-of-capital, and QRES equity
stock all stay BLOCKED (AU-unidentifiable — single 2003-2012 mining boom).

Data:
  - dynare/supply_data_sector.mat : q_m_lvl (log mining VA, chain volume),
    n_m_lvl (log mining persons employment), k_m_lvl (log mining capital, PIM).
    Grid starts 1990Q1, nQ=144; mining employment begins 1994Q3 (leading NaNs).
  - data/mining_investment_quarterly_cvm.csv : mining_gfcf_cvm_q (mining GFCF, chain
    volume, quarterly). dln_ib_m analogue = Delta log(mining_gfcf_cvm_q).
The accelerator regressor (dln_ib_m - dln_k_m) = Delta log(mining investment) - Delta log
(mining capital) is the empirical analogue of the model's `dln_ib_m - dln_k_m`.
dln sample N=125 (1994Q3..2025Q4).

Run: python3 data/pac_blocks/estimate_mining_employment_accelerator.py
"""
from pathlib import Path
import csv
import numpy as np
import scipy.io as sio

ROOT = Path(__file__).resolve().parents[2]


def ols(y, X):
    b, *_ = np.linalg.lstsq(X, y, rcond=None)
    e = y - X @ b
    n, k = X.shape
    s2 = (e @ e) / (n - k)
    se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    r2 = 1 - (e @ e) / ((y - y.mean()) @ (y - y.mean()))
    dw = np.sum(np.diff(e) ** 2) / (e @ e)
    return b, b / se, r2, dw, n


S = sio.loadmat(ROOT / "dynare/supply_data_sector.mat")
nQ = int(np.ravel(S["nQ"])[0])
lnQ = np.ravel(S["q_m_lvl"])      # log mining VA (chain volume)
lnN = np.ravel(S["n_m_lvl"])      # log mining employment (persons)
lnK = np.ravel(S["k_m_lvl"])      # log mining capital (PIM)

# mining investment (chain volume), aligned to the (1990Q1..) supply-data grid
mi = list(csv.DictReader(open(ROOT / "data/mining_investment_quarterly_cvm.csv")))


def qkey(ds):
    return (int(ds[:4]), (int(ds[5:7]) - 1) // 3 + 1)


Imap = {qkey(r["date"]): float(r["mining_gfcf_cvm_q"])
        for r in mi if r["mining_gfcf_cvm_q"] not in ("nan", "")}
grid = [(1990 + (i // 4), (i % 4) + 1) for i in range(nQ)]
Iarr = np.array([Imap[g] if g in Imap else np.nan for g in grid])
lnI = np.log(Iarr)

dlnQ = np.diff(lnQ)
dlnN = np.diff(lnN)
dlnI = np.diff(lnI)
dlnK = np.diff(lnK)
accel = dlnI - dlnK               # the model's (dln_ib_m - dln_k_m): Delta log(I/K)

m = ~np.isnan(dlnN) & ~np.isnan(dlnQ) & ~np.isnan(accel)
i = np.where(m)[0]

# --- headline: model form dln_N_m = c + n_q_m*dln_Q_m + a3_nem*(dln_ib_m - dln_k_m) ---
X = np.column_stack([np.ones(m.sum()), dlnQ[i], accel[i]])
b, t, r2, dw, n = ols(dlnN[i], X)
n_q_m, a3_nem = b[1], b[2]
print(f"[accelerator, w const] n_q_m = {b[1]:+.4f} (t={t[1]:+.2f})  a3_nem = {b[2]:+.4f} (t={t[2]:+.2f})"
      f"  const = {b[0]:+.4f} (t={t[0]:+.2f})  R2={r2:.3f} DW={dw:.2f} N={n}")

# --- baseline for comparison: output-only (reproduces estimate_mining_employment.py) ---
Xb = np.column_stack([np.ones(m.sum()), dlnQ[i]])
bb, tb, r2b, dwb, nb = ols(dlnN[i], Xb)
print(f"[output-only baseline] n_q_m = {bb[1]:+.4f} (t={tb[1]:+.2f})  "
      f"R2={r2b:.3f} DW={dwb:.2f} N={nb}  (pre-accelerator)")

print(f"\n=> n_q_m = {n_q_m:.4f} , a3_nem = {a3_nem:.4f}  (joint OLS, write back VERBATIM)")

out = ROOT / "data/pac_blocks/results_mining_employment_accelerator.txt"
with open(out, "w") as f:
    f.write("Mining employment leaf with PEER-A NEMIN short-run investment-rate accelerator\n")
    f.write("au_pac.mod: ln_N_m = ln_N_m(-1) + n_q_m*dln_Q_m + a3_nem*(dln_ib_m - dln_k_m)\n")
    f.write("model form: dln_N_m = c + n_q_m*dln_Q_m + a3_nem*(dln_ib_m - dln_k_m)\n")
    f.write("accelerator regressor (dln_ib_m - dln_k_m) = Dlog(mining GFCF CVM) - Dlog(mining capital)\n\n")
    f.write(f"[accelerator, w const] n_q_m = {b[1]:+.4f} (t={t[1]:+.2f})  a3_nem = {b[2]:+.4f} (t={t[2]:+.2f})"
            f"  const = {b[0]:+.4f} (t={t[0]:+.2f})  R2={r2:.3f} DW={dw:.2f} N={n}\n")
    f.write(f"[output-only baseline] n_q_m = {bb[1]:+.4f} (t={tb[1]:+.2f})  "
            f"R2={r2b:.3f} DW={dwb:.2f} N={nb}  (= estimate_mining_employment.py, pre-accelerator)\n\n")
    f.write(f"=> n_q_m = {n_q_m:.4f} , a3_nem = {a3_nem:.4f}  (joint OLS, written back verbatim per the\n")
    f.write("   no-calibration rule). The accelerator is the ONLY PEER-A NEMIN piece AU supports: the long-run\n")
    f.write("   MPL=w/p FOC (csmin/clmin/effmin) stays BLOCKED (wrong-signed/spurious on the single AU mining\n")
    f.write("   boom). a3_nem is right-signed and strongly significant (t=+6.02); adding it lifts R2 0.023->0.246\n")
    f.write("   and moves DW 1.55->1.90 (kills the residual autocorrelation of the output-only fit). The leaf is\n")
    f.write("   fully backward (reads predetermined dln_ib_m, dln_k_m); no forward jumper, n_exp stays 5.\n")
print(f"\nwrote {out}")
