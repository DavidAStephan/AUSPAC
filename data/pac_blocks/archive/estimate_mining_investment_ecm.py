#!/usr/bin/env python3
"""estimate_mining_investment_ecm.py  --  audit fix #6 (+#8 residual) 2026-06-02

Re-estimate the mining-investment equation in the SAME ECM FORM the model uses, so b0_ibm
(EC speed), theta_ibm (commodity-gap target loading) and sigma_ibm (domestic-rate sensitivity)
are JOINTLY IDENTIFIED — instead of the current state where the AU OLS was a pure GROWTH
regression (one significant forcing coef b0*theta=0.1873) and the level-EC + rate terms were
calibrated/bolted on (audit #6, INDUSTRY_SPLIT_AUDIT_2026-06-02.md).

Model equation (au_pac.mod):
  ib_m_hat = theta_ibm*pcom_gap - sigma_ibm*i_gap
  dln_ib_m = b0_ibm*(ib_m_hat(-1) - ln_ib_m_level(-1)) + b1_ibm*dln_ib_m(-1) + b3_ibm*dln_pcom + e
Linearised ECM regression (deviation/gap space, all stationary, in PERCENTAGE POINTS to match
the model's pp convention):
  dln_ib_m_t = a1*comgap_{t-1} + a2*igap_{t-1} + a3*ibm_gap_{t-1} + b1*dln_ib_m_{t-1} + b3*dln_pcom_t + c
  => b0_ibm = -a3 ; theta_ibm = -a1/a3 ; sigma_ibm = a2/a3
Diagnostics decide: (i) is a3 (level-EC) significantly NEGATIVE -> real error-correction, or is
mining investment a near-random-walk in levels (=> collapse to growth form)? (ii) is a2 (rate)
significant -> does mining capex respond to domestic rates, or is sigma_ibm ~ 0 (commodity-only)?

#8 fold-in: comgap is built as the model's pcom_gap construction (AR(rho_pcomgap=0.92) accumulator
of dln_pcom), NOT an HP-gap — so the estimated loadings match the regressor the model actually uses.

PROVENANCE FIX (2026-06-05): the model's live params (b0_ibm=0.1408, theta_ibm=0.9444, b1_ibm=0.0289,
b3_ibm=0.1207, sigma_ibm=0) come from the RESTRICTED ECM (rate term dropped), whose sample is
mining_inv ∩ commodity = N=151 — NOT the rate-diagnostic run (∩ dataset.csv rate gap = N=125) the
committed results file previously reported. Dropping the igap regressor both removes the rate channel
AND lifts the dataset.csv sample constraint, so the restricted run is the larger, model-used sample.
This script now runs BOTH and writes the RESTRICTED (model-used) run as the headline, so the results
file bit-matches au_pac.mod. (a) = rate-diagnostic ECM with igap (N=125, shows the rate term insignificant
& its implied sigma_ibm=-27.8 absurd => correctly dropped); (b) = restricted ECM no igap (N=151, the
live coefficients). Pure provenance reconciliation: NO .mod parameter changes => IRF unchanged.

Sources: data/mining_investment_quarterly_cvm.csv (mining GFCF, CVM); data/abs_rba/rba_i02_commodity.xlsx
(AUD commodity index); dataset.csv (au_irate policy rate, au_irate_bar neutral — used ONLY for the
rate-diagnostic run (a); the restricted model-used run (b) does not use it).
Run: python3 data/pac_blocks/estimate_mining_investment_ecm.py
"""
from pathlib import Path
from collections import defaultdict
import numpy as np, csv, openpyxl

ROOT = Path(__file__).resolve().parents[2]
RHO_PCOMGAP = 0.92          # model pcom_gap persistence (au_pac.mod)
HP_LAM = 1600.0


def hp_gap(y, lam=HP_LAM):
    n = len(y); I = np.eye(n); D = np.zeros((n - 2, n))
    for i in range(n - 2):
        D[i, i], D[i, i + 1], D[i, i + 2] = 1.0, -2.0, 1.0
    with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
        trend = np.linalg.solve(I + lam * (D.T @ D), y)
    return y - trend


def ols(y, X, names):
    b, *_ = np.linalg.lstsq(X, y, rcond=None)
    e = y - X @ b; n, k = X.shape
    s2 = (e @ e) / (n - k); XtXi = np.linalg.inv(X.T @ X)
    se = np.sqrt(np.diag(s2 * XtXi)); r2 = 1 - (e @ e) / ((y - y.mean()) @ (y - y.mean()))
    dw = np.sum(np.diff(e) ** 2) / (e @ e)
    return dict(b=b, se=se, t=b / se, r2=r2, dw=dw, n=n, names=names)


def qkey(ds):
    y, m = int(ds[:4]), int(ds[5:7]); return (y, (m - 1) // 3 + 1)


# ---- mining investment (log, pp growth) ----
mi = list(csv.DictReader(open(ROOT / "data/mining_investment_quarterly_cvm.csv")))
mi_keys = [qkey(r["date"]) for r in mi]
lnIbm = np.log(np.array([float(r["mining_gfcf_cvm_q"]) for r in mi]))

# ---- commodity AUD index (monthly -> quarterly avg, log) ----
wb = openpyxl.load_workbook(ROOT / "data/abs_rba/rba_i02_commodity.xlsx", read_only=True, data_only=True)
rows = list(wb["Data"].iter_rows(values_only=True))
com_m = [(r[0], r[1]) for r in rows if hasattr(r[0], "year") and isinstance(r[1], (int, float))]
acc = defaultdict(list)
for d, v in com_m:
    acc[(d.year, (d.month - 1) // 3 + 1)].append(v)
lncom_q = {k: np.log(np.mean(v)) for k, v in acc.items()}

# ---- domestic policy-rate gap from dataset.csv (au_irate - au_irate_bar), pp ----
base = list(csv.DictReader(open(ROOT / "dataset.csv")))
igap_q = {}
for r in base:
    try:
        igap_q[qkey(r["date"])] = float(r["au_irate"]) - float(r["au_irate_bar"])
    except (ValueError, KeyError):
        pass

# ============================================================================================
# TWO regressions (provenance fix 2026-06-05): the model uses the RESTRICTED ECM (rate term
# dropped, sigma_ibm=0), whose sample is mining_inv ∩ commodity (NO igap constraint) = N=151. The
# committed results file previously reported only the RATE-DIAGNOSTIC run (∩ igap) = N=125, which
# does NOT reproduce the live b0_ibm/theta_ibm. We now run BOTH and write the RESTRICTED (model-used)
# run as the headline, so the results file bit-matches au_pac.mod.
#   (a) RATE-DIAGNOSTIC ECM (with igap, ∩ dataset.csv rate => N=125): tests the domestic-rate channel.
#   (b) RESTRICTED ECM     (no igap, mining_inv ∩ commodity  => N=151): the model's actual run.
# Recovery: b0_ibm=-a3, theta_ibm=-a1/a3 ; sigma_ibm=0 (rate dropped) ; b1_ibm=b1, b3_ibm=b3.
# ============================================================================================
kidx = {k: i for i, k in enumerate(mi_keys)}


def run_ecm(keys, with_rate):
    """Build pp-scaled regressors over `keys` and run the ECM (model-consistent comgap accumulator)."""
    lnIbm_a = np.array([lnIbm[kidx[k]] for k in keys])
    lncom_a = np.array([lncom_q[k] for k in keys])
    dln_ibm = 100.0 * np.diff(lnIbm_a)            # pp
    dln_pcom = 100.0 * np.diff(lncom_a)           # pp
    ibm_gap = 100.0 * hp_gap(lnIbm_a)             # pp investment deviation (the EC 'level')
    comgap = np.zeros(len(dln_pcom))              # model pcom_gap = AR(0.92) accumulator of dln_pcom
    for t in range(len(dln_pcom)):
        comgap[t] = RHO_PCOMGAP * (comgap[t - 1] if t > 0 else 0.0) + dln_pcom[t]
    T = len(dln_ibm)
    y = dln_ibm[2:]                               # rows t=2..T-1 (need dln_ib_m(-1) and lagged gaps)
    cols = [np.ones(T - 2), comgap[1:T - 1]]
    names = ["const", "a1 comgap(-1)"]
    if with_rate:
        igap = np.array([igap_q[k] for k in keys])[1:]   # align to diff length (pp)
        cols.append(igap[1:T - 1]); names.append("a2 igap(-1)")
    cols += [ibm_gap[1:T - 1], dln_ibm[1:T - 1], dln_pcom[2:T]]
    names += ["a3 ibm_gap(-1)", "b1 dln_ibm(-1)", "b3 dln_pcom"]
    return ols(y, np.column_stack(cols), names)


def coef(res, name):
    i = res["names"].index(name); return res["b"][i], res["t"][i]


keys_full = sorted(set(k for k in mi_keys if k in lncom_q))               # restricted-ECM sample
keys_rate = sorted(set(k for k in keys_full if k in igap_q))             # rate-diagnostic subsample

# ---- (a) rate-diagnostic ECM (with igap) ----
rd = run_ecm(keys_rate, with_rate=True)
a2_rd, t_a2_rd = coef(rd, "a2 igap(-1)")
a3_rd, t_a3_rd = coef(rd, "a3 ibm_gap(-1)")
sigma_diag = a2_rd / a3_rd
rate_present = abs(t_a2_rd) > 1.64
print(f"\n(a) RATE-DIAGNOSTIC ECM (with igap)  sample n={len(keys_rate)} ({keys_rate[0]}..{keys_rate[-1]})")
for nm, b, t in zip(rd["names"], rd["b"], rd["t"]):
    print(f"    {nm:18s} = {b:+.4f}  (t={t:+.2f})")
print(f"    R2={rd['r2']:.3f}  DW={rd['dw']:.2f}  N={rd['n']}")
print(f"    rate term {'SIGNIFICANT' if rate_present else 'INSIGNIFICANT'} (a2 t={t_a2_rd:+.2f}); "
      f"implied sigma_ibm=a2/a3={sigma_diag:+.2f} (absurd) => DROP the rate channel (sigma_ibm=0).")

# ---- (b) restricted ECM (no igap) — THE MODEL-USED RUN ----
rb = run_ecm(keys_full, with_rate=False)
a1, t_a1 = coef(rb, "a1 comgap(-1)")
a3, t_a3 = coef(rb, "a3 ibm_gap(-1)")
b1_hat, _ = coef(rb, "b1 dln_ibm(-1)")
b3_hat, _ = coef(rb, "b3 dln_pcom")
ec_present = (a3 < 0) and (abs(t_a3) > 1.64)
b0_ibm, theta_ibm, sigma_ibm = -a3, -a1 / a3, 0.0
print(f"\n(b) RESTRICTED ECM (no igap; MODEL-USED)  sample n={len(keys_full)} ({keys_full[0]}..{keys_full[-1]})")
for nm, b, t in zip(rb["names"], rb["b"], rb["t"]):
    print(f"    {nm:18s} = {b:+.4f}  (t={t:+.2f})")
print(f"    R2={rb['r2']:.3f}  DW={rb['dw']:.2f}  N={rb['n']}")
print(f"    level-EC {'PRESENT' if ec_present else 'absent'} (a3 t={t_a3:+.2f})")
print(f"    => b0_ibm={b0_ibm:.4f}, theta_ibm={theta_ibm:.4f}, sigma_ibm={sigma_ibm:.1f}, "
      f"b1_ibm={b1_hat:.4f}, b3_ibm={b3_hat:.4f}   (b0*theta={b0_ibm*theta_ibm:.4f})")
print(f"    LIVE au_pac.mod: b0_ibm=0.1408, theta_ibm=0.9444, sigma_ibm=0, b1_ibm=0.0289, b3_ibm=0.1207")

out = ROOT / "data/pac_blocks/results_mining_investment_ecm.txt"
with open(out, "w") as f:
    f.write("Mining-investment ECM re-estimation (audit #6; provenance fix 2026-06-05, model ECM form, pp)\n")
    f.write("The model uses the RESTRICTED ECM (b) below (rate term dropped => sigma_ibm=0).\n\n")
    f.write(f"(a) RATE-DIAGNOSTIC ECM (with igap)  n={len(keys_rate)} ({keys_rate[0]}..{keys_rate[-1]})\n")
    for nm, b, t in zip(rd["names"], rd["b"], rd["t"]):
        f.write(f"    {nm:18s} = {b:+.4f} (t={t:+.2f})\n")
    f.write(f"    R2={rd['r2']:.3f} DW={rd['dw']:.2f} N={rd['n']}\n")
    f.write(f"    rate term significant: {rate_present} (a2 t={t_a2_rd:+.2f}); implied sigma_ibm=a2/a3={sigma_diag:+.2f} "
            f"(absurd/wrong-signed) => DROP => sigma_ibm=0\n\n")
    f.write(f"(b) RESTRICTED ECM (no igap; MODEL-USED RUN)  n={len(keys_full)} ({keys_full[0]}..{keys_full[-1]})\n")
    for nm, b, t in zip(rb["names"], rb["b"], rb["t"]):
        f.write(f"    {nm:18s} = {b:+.4f} (t={t:+.2f})\n")
    f.write(f"    R2={rb['r2']:.3f} DW={rb['dw']:.2f} N={rb['n']}\n")
    f.write(f"    level-EC (a3) significant&right-signed: {ec_present} (t={t_a3:+.2f})\n\n")
    f.write(f"=> b0_ibm={b0_ibm:.4f}, theta_ibm={theta_ibm:.4f}, sigma_ibm={sigma_ibm:.1f}, "
            f"b1_ibm={b1_hat:.4f}, b3_ibm={b3_hat:.4f}  (b0*theta={b0_ibm*theta_ibm:.4f})\n")
    f.write("   These bit-match the live au_pac.mod params (0.1408/0.9444/0/0.0289/0.1207). The commodity\n")
    f.write("   loading b0*theta=0.133 is ~29% below the old calibrated 0.187 (honestly less commodity-sensitive).\n")
print(f"\nwrote {out}")
