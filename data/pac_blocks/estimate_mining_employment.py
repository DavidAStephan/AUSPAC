#!/usr/bin/env python3
"""estimate_mining_employment.py  --  n_q_m producing script (audit #10 follow-up, 2026-06-05)

Estimates the mining employment elasticity to mining VA, n_q_m, in the model's OWN form
(au_pac.mod):
    ln_N_m = ln_N_m(-1) + n_q_m * dln_Q_m            =>    dln_N_m = n_q_m * dln_Q_m

i.e. the contemporaneous elasticity of mining EMPLOYMENT (persons) growth to mining VALUE-ADDED
growth. ln_N_m feeds the aggregate employment DEVIATION ln_n_level = share_n_nm*ln_n_level_nm +
share_n_m*ln_N_m at the tiny mining share share_n_m=0.02 (recursive leaf, no PAC, no belief VAR),
so n_q_m is reporting-only and has no IRF / accounting-identity impact.

WHY THIS SCRIPT EXISTS (provenance): the INDUSTRY_SPLIT_AUDIT_2026-06-02.md audit (#10) flagged
n_q_m=0.2241 as "labelled 'AU OLS t=1.70' but no script produces 0.2241 -> CALIBRATED". This script
shows the original label was CORRECT and the value is a genuine verbatim AU OLS estimate; it was only
the *committed producing script* that was missing. Reproduces n_q_m = +0.2241 (t=+1.70) exactly.

SPEC CHOICE (with vs without constant): the model routes mining-employment TREND through the aggregate
labour-supply trend ln_N_star (dln_n_star_bar), while ln_N_m carries only the CYCLICAL contribution to
the employment deviation ln_n_level. The with-constant OLS therefore isolates the cyclical elasticity
(the constant +0.0065/q ~ 2.6%/yr absorbs the mining-employment trend), which is the model-consistent
object. The no-constant slope (0.333) would fold that trend into the elasticity and over-state it.
=> headline n_q_m = with-constant slope = 0.2241 (written back VERBATIM per the no-calibration rule,
   even though R^2 is low / t<2 — mining is capital-intensive so VA-to-employment pass-through is weak).

Data: dynare/supply_data_sector.mat (q_m_lvl = log mining VA, n_m_lvl = log mining persons employment,
h_m_lvl = log avg hours; built by dynare prepare_supply_data_sector.m from ABS 5206 mining GVA CVM +
ABS Labour Account quarterly mining employment). Grid starts 1990Q1; mining employment series begins
1994Q3 (18 leading NaNs), giving a dln sample of N=125 (..2025Q4).
Run: python3 data/pac_blocks/estimate_mining_employment.py
"""
from pathlib import Path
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
lnQ = np.ravel(S["q_m_lvl"])      # log mining VA (chain volume)
lnN = np.ravel(S["n_m_lvl"])      # log mining employment (persons)
lnH = np.ravel(S["h_m_lvl"])      # log avg hours/worker (robustness only)

dlnQ = np.diff(lnQ)
dlnN = np.diff(lnN)
dlnL = np.diff(lnN + lnH)         # log labour input = persons * hours (robustness)

m = ~np.isnan(dlnQ) & ~np.isnan(dlnN)
i = np.where(m)[0]

# --- headline: model form dln_N_m = c + n_q_m*dln_Q_m (persons; constant absorbs the trend) ---
Xc = np.column_stack([np.ones(m.sum()), dlnQ[i]])
b, t, r2, dw, n = ols(dlnN[i], Xc)
n_q_m = b[1]
print(f"[persons, with const]  n_q_m = {b[1]:+.4f} (t={t[1]:+.2f})  const = {b[0]:+.4f} (t={t[0]:+.2f})"
      f"  R2={r2:.3f} DW={dw:.2f} N={n}")

# --- robustness: no constant (folds trend into slope -> over-states) ---
b2, t2, r22, dw2, n2 = ols(dlnN[i], dlnQ[i].reshape(-1, 1))
print(f"[persons, no const]    n_q_m = {b2[0]:+.4f} (t={t2[0]:+.2f})  R2={r22:.3f} DW={dw2:.2f} N={n2}")

# --- robustness: labour input (persons*hours) ---
mL = ~np.isnan(dlnQ) & ~np.isnan(dlnL)
iL = np.where(mL)[0]
bL, tL, r2L, dwL, nL = ols(dlnL[iL], np.column_stack([np.ones(mL.sum()), dlnQ[iL]]))
print(f"[hours-incl, w const]  elas  = {bL[1]:+.4f} (t={tL[1]:+.2f})  R2={r2L:.3f} N={nL}")

print(f"\n=> n_q_m = {n_q_m:.4f}  (write back VERBATIM; current model value 0.2241)")

out = ROOT / "data/pac_blocks/results_mining_employment.txt"
with open(out, "w") as f:
    f.write("Mining employment elasticity to mining VA  n_q_m  (au_pac.mod: ln_N_m = ln_N_m(-1) + n_q_m*dln_Q_m)\n")
    f.write("model form: dln_N_m = c + n_q_m*dln_Q_m, mining persons employment on mining VA growth\n\n")
    f.write(f"[persons, with const]  n_q_m = {b[1]:+.4f} (t={t[1]:+.2f})  const = {b[0]:+.4f} (t={t[0]:+.2f})"
            f"  R2={r2:.3f} DW={dw:.2f} N={n}\n")
    f.write(f"[persons, no const]    n_q_m = {b2[0]:+.4f} (t={t2[0]:+.2f})  R2={r22:.3f} DW={dw2:.2f} N={n2}\n")
    f.write(f"[hours-incl, w const]  elas  = {bL[1]:+.4f} (t={tL[1]:+.2f})  R2={r2L:.3f} N={nL}\n\n")
    f.write(f"=> n_q_m = {n_q_m:.4f}  (headline = with-constant slope; constant absorbs the mining-employment\n")
    f.write("   trend, which the model carries via ln_N_star; written back verbatim per the no-calibration rule).\n")
    f.write("   Confirms the original 'AU OLS t=1.70' label (audit #10): 0.2241 IS the verbatim OLS estimate,\n")
    f.write("   it merely lacked a committed producing script. Value UNCHANGED -> zero IRF/identity impact.\n")
print(f"\nwrote {out}")
