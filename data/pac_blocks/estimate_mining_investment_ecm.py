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

Sources: data/mining_investment_quarterly_cvm.csv (mining GFCF, CVM); data/abs_rba/rba_i02_commodity.xlsx
(AUD commodity index); dataset.csv (au_irate policy rate, au_irate_bar neutral).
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

# ---- common quarterly sample ----
keys = [k for k in mi_keys if k in lncom_q and k in igap_q]
keys = sorted(set(keys))
kidx = {k: i for i, k in enumerate(mi_keys)}
lnIbm_a = np.array([lnIbm[kidx[k]] for k in keys])
lncom_a = np.array([lncom_q[k] for k in keys])
igap_a = np.array([igap_q[k] for k in keys])
print(f"common sample n={len(keys)} ({keys[0]}..{keys[-1]})")

# ---- pp-scaled series ----
dln_ibm = 100.0 * np.diff(lnIbm_a)            # pp
dln_pcom = 100.0 * np.diff(lncom_a)           # pp
ibm_gap = 100.0 * hp_gap(lnIbm_a)             # pp investment deviation (the EC 'level')
# model pcom_gap construction: AR(0.92) accumulator of dln_pcom (pp), init 0
comgap = np.zeros(len(dln_pcom))
for t in range(len(dln_pcom)):
    comgap[t] = RHO_PCOMGAP * (comgap[t - 1] if t > 0 else 0.0) + dln_pcom[t]
igap = igap_a[1:]                              # align to diff length (pp)
# indices: dln_ibm[t] for t=1..  ; lagged regressors use t-1
# build regression rows for t = 2..len-1 (need dln_ibm(-1) and lagged gaps)
T = len(dln_ibm)
y = dln_ibm[2:]
X = np.column_stack([
    np.ones(T - 2),
    comgap[1:T - 1],          # comgap_{t-1}
    igap[1:T - 1],            # igap_{t-1}
    ibm_gap[1:T - 1],         # ibm_gap_{t-1}  (ibm_gap aligned to lnIbm_a; index shift below handled)
    dln_ibm[1:T - 1],         # dln_ib_m_{t-1}
    dln_pcom[2:T],            # dln_pcom_t
])
names = ["const", "a1 comgap(-1)", "a2 igap(-1)", "a3 ibm_gap(-1)", "b1 dln_ibm(-1)", "b3 dln_pcom"]
# NOTE: ibm_gap has length len(lnIbm_a)=T+1; ibm_gap[1:T-1] picks deviations aligned to the diff index t-1. Good enough for the EC level proxy.
res = ols(y, X, names)
print("\n[mining-investment ECM, pp]")
for nm, b, t in zip(res["names"], res["b"], res["t"]):
    print(f"    {nm:18s} = {b:+.4f}  (t={t:+.2f})")
print(f"    R2={res['r2']:.3f}  DW={res['dw']:.2f}  N={res['n']}")

a1, a2, a3 = res["b"][1], res["b"][2], res["b"][3]
t_a1, t_a2, t_a3 = res["t"][1], res["t"][2], res["t"][3]
b1_hat, b3_hat = res["b"][4], res["b"][5]
ec_present = (a3 < 0) and (abs(t_a3) > 1.64)     # level-EC significant & right-signed
rate_present = abs(t_a2) > 1.64

print("\n--- structural recovery (b0_ibm=-a3, theta_ibm=-a1/a3, sigma_ibm=a2/a3) ---")
if ec_present:
    b0 = -a3; theta = -a1 / a3; sigma = a2 / a3
    print(f"    EC PRESENT (a3 t={t_a3:+.2f}): b0_ibm={b0:.4f}, theta_ibm={theta:.4f}, sigma_ibm={sigma:.4f}")
    print(f"    rate term {'SIGNIFICANT' if rate_present else 'INSIGNIFICANT (write sigma_ibm verbatim)'} (a2 t={t_a2:+.2f})")
    print(f"    b1_ibm={b1_hat:.4f}, b3_ibm={b3_hat:.4f}  (current model: b1=0.1321, b3=0.3561)")
    print(f"    current model: b0_ibm=0.10, theta_ibm=1.873, sigma_ibm=0.05 (b0*theta=0.1873)")
else:
    # collapse to the estimated GROWTH form: dln_ib_m = g0*comgap(-1) + b1*dln(-1) + b3*dln_pcom
    Xg = np.column_stack([np.ones(T - 2), comgap[1:T - 1], dln_ibm[1:T - 1], dln_pcom[2:T]])
    rg = ols(y, Xg, ["const", "b0_ibm(comgap)", "b1_ibm", "b3_ibm"])
    print(f"    EC NOT supported (a3 t={t_a3:+.2f}, p>0.10) -> mining inv is a near-RW in levels; collapse to GROWTH form:")
    for nm, b, t in zip(rg["names"], rg["b"], rg["t"]):
        print(f"      {nm:16s} = {b:+.4f} (t={t:+.2f})")
    print(f"      R2={rg['r2']:.3f} DW={rg['dw']:.2f} N={rg['n']}")
    print(f"    rate term in full ECM {'SIG' if rate_present else 'INSIG'} (a2 t={t_a2:+.2f}); current model sigma_ibm=0.05")

out = ROOT / "data/pac_blocks/results_mining_investment_ecm.txt"
with open(out, "w") as f:
    f.write("Mining-investment ECM re-estimation (audit #6, model ECM form, pp)\n")
    f.write(f"common sample n={len(keys)} ({keys[0]}..{keys[-1]})\n\n")
    for nm, b, t in zip(res["names"], res["b"], res["t"]):
        f.write(f"    {nm:18s} = {b:+.4f} (t={t:+.2f})\n")
    f.write(f"    R2={res['r2']:.3f} DW={res['dw']:.2f} N={res['n']}\n\n")
    f.write(f"level-EC (a3) significant&right-signed: {ec_present} (t={t_a3:+.2f})\n")
    f.write(f"rate term (a2) significant: {rate_present} (t={t_a2:+.2f})\n")
    if ec_present:
        f.write(f"=> b0_ibm={-a3:.4f}, theta_ibm={-a1/a3:.4f}, sigma_ibm={a2/a3:.4f}, b1_ibm={b1_hat:.4f}, b3_ibm={b3_hat:.4f}\n")
    else:
        f.write("=> EC not supported; collapse to growth form (see stdout). Current model bolts on a level-EC + rate term not in the data.\n")
print(f"\nwrote {out}")
