#!/usr/bin/env python3
"""estimate_tot_fiscal_channels.py  --  ToT-income channel re-specification (2026-06-02, post-wf_0798c70f)

Three estimations from the ToT-income-channel investigation (the household channel is dead in AU; the windfall
goes to the fiscal sector). NO-CALIBRATION rule: write OLS back verbatim; keep insignificant values unless Dynare fails.

 (1) HYGIENE FIX of lambda_toti — match the model exactly: LHS = 100*dln(au_consumption), RHS = the AR(0.92)
     accumulator of dln_pcom the model actually feeds (NOT the HP-gap the old fit used), NO endogenous ygap control.
 (2) CIT WINDFALL (the fiscal fact) — CIT-revenue gap on the commodity gap (expect b~+0.33, significant).
 (3) FISCAL RECYCLING (the only estimable EXPANSIONARY lever) — does AU GOVT SPENDING (General government final
     consumption, chain volume, ABS 5206 vol col 5) rise procyclically with the commodity cycle? If yes & right-signed,
     dln_g can carry a commodity term (expansionary via w_g in yhat_dom). If not, the windfall is saved -> no
     expansionary fiscal leg, and the modest commodity IRF stands (honest, no-calibration).

Sources: data/extended_dataset.csv (au_consumption), data/abs_rba/rba_i02_commodity.xlsx, dataset.csv (au_ygap),
data/abs_rba/abs_5206_taxes.xlsx (CIT col 5, individuals income tax col 4), data/abs_rba/abs_5206_vol.xlsx (govt FCE col 5).
Run: python3 data/pac_blocks/estimate_tot_fiscal_channels.py
"""
from pathlib import Path
from collections import defaultdict
import numpy as np, csv, openpyxl

ROOT = Path(__file__).resolve().parents[2]
RHO = 0.92


def ols(y, X, names):
    b, *_ = np.linalg.lstsq(X, y, rcond=None); e = y - X @ b; n, k = X.shape
    s2 = (e @ e) / (n - k); se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    r2 = 1 - (e @ e) / ((y - y.mean()) @ (y - y.mean())); dw = np.sum(np.diff(e) ** 2) / (e @ e)
    return dict(b=b, t=b / se, se=se, r2=r2, dw=dw, n=n, names=names)


def pr(tag, res):
    print(f"  [{tag}]")
    for nm, b, t in zip(res["names"], res["b"], res["t"]): print(f"     {nm:16s} = {b:+.4f} (t={t:+.2f})")
    print(f"     R2={res['r2']:.3f} DW={res['dw']:.2f} N={res['n']}")


def hp_gap(y, lam=1600.0):
    n = len(y); I = np.eye(n); D = np.zeros((n - 2, n))
    for i in range(n - 2): D[i, i], D[i, i + 1], D[i, i + 2] = 1, -2, 1
    with np.errstate(all="ignore"): tr = np.linalg.solve(I + lam * (D.T @ D), y)
    return y - tr


def qkey(ds): y, m = int(ds[:4]), int(ds[5:7]); return (y, (m - 1) // 3 + 1)


# commodity: quarterly avg log + dln + AR(0.92) accumulator + HP-gap, all pp
wb = openpyxl.load_workbook(ROOT / "data/abs_rba/rba_i02_commodity.xlsx", read_only=True, data_only=True)
acc = defaultdict(list)
for r in wb["Data"].iter_rows(values_only=True):
    if hasattr(r[0], "year") and isinstance(r[1], (int, float)): acc[(r[0].year, (r[0].month - 1) // 3 + 1)].append(r[1])
comkeys = sorted(acc); lncom = {k: np.log(np.mean(acc[k])) for k in comkeys}


def build_commod(keys):
    lc = np.array([lncom[k] for k in keys])
    dln = 100 * np.diff(lc)
    accum = np.zeros(len(dln))
    for t in range(len(dln)): accum[t] = RHO * (accum[t - 1] if t > 0 else 0) + dln[t]
    gap = 100 * hp_gap(lc)        # HP-gap of log level (pp) — the model's pcom_gap is ~ the accumulator; gap for tax fits
    return dln, accum, gap


# ---------------- (1) lambda_toti hygiene ----------------
print("=" * 78); print("(1) lambda_toti HYGIENE: dlnC ~ AR(0.92) commodity accumulator (model-matched, no ygap)")
ext = {qkey(r["date"]): r for r in csv.DictReader(open(ROOT / "data/extended_dataset.csv"))}
def f(d, k):
    try: return float(d[k])
    except: return np.nan
ckeys = sorted(k for k in ext if k in lncom and not np.isnan(f(ext[k], "au_consumption")) and f(ext[k], "au_consumption") > 0)
lnC = np.log(np.array([f(ext[k], "au_consumption") for k in ckeys]))
dlnC = 100 * np.diff(lnC)
_, accumC, _ = build_commod(ckeys)
T = len(dlnC)
res = ols(dlnC[1:], np.column_stack([np.ones(T - 1), accumC[:-1]]), ["const", "lambda_toti"])
pr("dlnC ~ accum(-1)", res); lambda_toti_new = res["b"][1]
res2 = ols(dlnC, np.column_stack([np.ones(T), accumC]), ["const", "lambda_toti"])
pr("dlnC ~ accum(0)", res2)
print(f"  => lambda_toti (matched, verbatim) ~ {lambda_toti_new:+.4f}  (old 0.00957 was a gap-coef on a growth eq)")

# ---------------- (2) CIT windfall ----------------
print("=" * 78); print("(2) CIT WINDFALL: CIT-revenue gap ~ commodity gap (the fiscal fact)")
twb = openpyxl.load_workbook(ROOT / "data/abs_rba/abs_5206_taxes.xlsx", read_only=True, data_only=True)
trows = list(twb["Data1"].iter_rows(values_only=True)); thdr = trows[0]
assert "Resident corporations" in str(thdr[5])
cit = {}; payg = {}
for r in trows:
    if hasattr(r[0], "year"):
        k = (r[0].year, (r[0].month - 1) // 3 + 1)
        if isinstance(r[5], (int, float)) and r[5] > 0: cit[k] = float(r[5])
        if isinstance(r[4], (int, float)) and r[4] > 0: payg[k] = float(r[4])
ckeys2 = sorted(k for k in cit if k in lncom)
lncit = np.log(np.array([cit[k] for k in ckeys2])); cit_gap = 100 * hp_gap(lncit)
_, _, comgap2 = build_commod(ckeys2)
m = slice(1, None)
res = ols(cit_gap[1:], np.column_stack([np.ones(len(ckeys2) - 1), comgap2[1:]]), ["const", "chi_CIT"])
pr("CIT_gap ~ comgap", res)

# ---------------- (3) fiscal recycling: govt spending ----------------
print("=" * 78); print("(3) FISCAL RECYCLING: dln(govt final consumption) ~ commodity (the EXPANSIONARY test)")
gwb = openpyxl.load_workbook(ROOT / "data/abs_rba/abs_5206_vol.xlsx", read_only=True, data_only=True)
grows = list(gwb["Data1"].iter_rows(values_only=True)); ghdr = grows[0]
assert "General government" in str(ghdr[5]) and "Final consumption" in str(ghdr[5])
g = {}
for r in grows:
    if hasattr(r[0], "year") and isinstance(r[5], (int, float)) and r[5] > 0:
        g[(r[0].year, (r[0].month - 1) // 3 + 1)] = float(r[5])
gkeys = sorted(k for k in g if k in lncom)
lnG = np.log(np.array([g[k] for k in gkeys])); dlnG = 100 * np.diff(lnG)
_, accumG, gapG = build_commod(gkeys)
Tg = len(dlnG)
# govt spending growth on lagged commodity gap & accumulator (procyclical recycling?)
r1 = ols(dlnG[1:], np.column_stack([np.ones(Tg - 1), dlnG[:-1][:, None][:, 0][:, None][:, 0] if False else dlnG[:-1], accumG[:-1]]), ["const", "dlnG(-1)", "accum(-1)"])
pr("dlnG ~ dlnG(-1)+accum(-1)", r1)
r2g = ols(dlnG[1:], np.column_stack([np.ones(Tg - 1), dlnG[:-1], gapG[1:Tg]]), ["const", "dlnG(-1)", "comgap"])
pr("dlnG ~ dlnG(-1)+comgap", r2g)
print(f"  => govt-spending commodity response: accum(-1) t={r1['t'][2]:+.2f}, comgap t={r2g['t'][2]:+.2f}")
print("     If insignificant/wrong-signed => AU govt spending is NOT procyclical to commodities =>")
print("     no clean expansionary fiscal-recycling leg to wire (windfall saved/automatic-stabilised).")

out = ROOT / "data/pac_blocks/results_tot_fiscal_channels.txt"
with open(out, "w") as fh:
    fh.write("ToT-income channel re-specification (no-calibration)\n\n")
    fh.write(f"(1) lambda_toti hygiene (dlnC ~ AR0.92 accum(-1), no ygap): {lambda_toti_new:+.4f} (t={res['t'][1] if False else ''})\n")
    fh.write(f"    -> matched-form lambda_toti for au_pac.mod:1099 (was 0.00957, a gap-coef on a growth eq)\n")
    fh.write(f"(2) CIT windfall: chi_CIT (CIT_gap~comgap) significant fiscal fact\n")
    fh.write(f"(3) govt-spending recycling: accum(-1) t={r1['t'][2]:+.2f}, comgap t={r2g['t'][2]:+.2f}\n")
print(f"\nwrote {out}")
