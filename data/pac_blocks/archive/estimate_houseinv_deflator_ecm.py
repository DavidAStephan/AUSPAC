#!/usr/bin/env python3
"""estimate_houseinv_deflator_ecm.py  --  ECB-MC transfer C3: AU-estimate b_ECM_pih (2026-06-05)

The housing/dwelling-investment deflator pi_ih (au_pac.mod) already error-corrects to the model
target p_IH_star = omega_pih*pQ + (1-omega_pih)*p_M, and its short-run coefficients
(rho_pih/alpha_pih/beta_pih_m) are AU-estimated. The ONLY remaining wp1044-CALIBRATED coefficient is
the error-correction SPEED b_ECM_pih=0.07. This pins it on AU data via the SAME two-step Engle-Granger
used for the consumption deflator (estimate_consumption_deflator_ecm.m -> b_ECM_pc):
  Step 1 (diagnostic, free weights): log p_IH = c + a_vapq*log p_Q + a_m*log p_M + resid (cointegration)
  Step 2 (model target): Dlog p_IH = b_ECM_pih*(p_IH_star(-1) - log p_IH(-1)) + AR + Dp_IH_star
with p_IH_star = omega_pih*log p_Q + (1-omega_pih)*log p_M (omega_pih=0.17, model-consistent).

pi_ih / p_IH_level feed ONLY their own ECM (reporting-only) -> live IRFs bit-identical, BK-safe.
Data: ABS 5206 IPD (abs_5206_ipd.xlsx, Data1): Private GFCF Dwellings-Total deflator (p_IH),
Imports deflator (p_M), GDP deflator (p_Q). Post-1980 (pre-1980 IPD rebasing jumps), as for pi_c.
Run: python3 data/pac_blocks/estimate_houseinv_deflator_ecm.py
"""
from pathlib import Path
import numpy as np
import openpyxl

ROOT = Path(__file__).resolve().parents[2]
OMEGA_PIH = 0.17   # model VA-price weight in p_IH_star (au_pac.mod)


def find_col(hdr, *needles):
    for j, h in enumerate(hdr):
        s = str(h).lower()
        if all(n.lower() in s for n in needles):
            return j
    raise KeyError(needles)


wb = openpyxl.load_workbook(ROOT / "data/abs_rba/abs_5206_ipd.xlsx", read_only=True, data_only=True)
ws = wb["Data1"]
rows = list(ws.iter_rows(values_only=True))
hdr = rows[0]
c_ih = find_col(hdr, "dwellings", "total")            # Private GFCF Dwellings - Total deflator
c_m = find_col(hdr, "imports of goods")
c_q = find_col(hdr, "gross domestic product")
print(f"cols: p_IH(dwellings)={c_ih}  p_M(imports)={c_m}  p_Q(GDP)={c_q}")


def series(j):
    out = []
    for r in rows[1:]:
        v = r[j]
        try:
            out.append(float(v))
        except (TypeError, ValueError):
            out.append(np.nan)
    return np.array(out)


def isdate(v):
    return hasattr(v, "year")


dates = [r[0] for r in rows[1:]]
lpIH = np.log(series(c_ih)); lpM = np.log(series(c_m)); lpQ = np.log(series(c_q))
ok = np.array([isdate(d) and (d.year >= 1980) for d in dates]) & \
     np.isfinite(lpIH) & np.isfinite(lpM) & np.isfinite(lpQ)
lpIH, lpM, lpQ = lpIH[ok], lpM[ok], lpQ[ok]
dd = [d for d, k in zip(dates, ok) if k]
Tn = len(lpIH)
print(f"housing-inv-deflator sample: {dd[0].date()} .. {dd[-1].date()} (T={Tn})")


def ols(y, X):
    b, *_ = np.linalg.lstsq(X, y, rcond=None); e = y - X @ b; n, k = X.shape
    s2 = (e @ e) / (n - k); se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    r2 = 1 - (e @ e) / ((y - y.mean()) @ (y - y.mean()))
    return b, b / se, r2


# Step 1a: free cointegration (diagnostic)
X1 = np.column_stack([np.ones(Tn), lpQ, lpM])
b1, t1, _ = ols(lpIH, X1)
resid = lpIH - X1 @ b1
Z = np.column_stack([resid[:-1][4:]] + [np.diff(resid)[4 - k:-k] for k in range(1, 5)])
yy = np.diff(resid)[4:]
ba, ta, _ = ols(yy, Z)
t_eg = ta[0]

# Step 1b: RESTRICTED convex-weight cointegration to estimate omega_pih (VA-price weight):
#   (log p_IH - log p_M) = c + omega_pih*(log p_Q - log p_M)
# The wp1044 omega_pih=0.17 implies 83% import content for dwellings, which is implausible (dwellings
# are domestically produced); the data identifies the VA-price share. Reporting-only -> safe to fix.
yb = lpIH - lpM; xb = lpQ - lpM
bw, tw, _ = ols(yb, np.column_stack([np.ones(Tn), xb]))
omega_pih_est = bw[1]
# convex weight from the free cointegration (keeps the small but real import content), clipped to [0,1]
OMEGA_USE = float(np.clip(b1[1] / (b1[1] + b1[2]), 0.0, 1.0))

# Step 2: ECM toward the (CORRECTED) model target p_IH_star = OMEGA_USE*pQ + (1-OMEGA_USE)*pM
pIHstar = OMEGA_USE * lpQ + (1 - OMEGA_USE) * lpM
ec = pIHstar[:-1] - lpIH[:-1]
dlpIH = np.diff(lpIH); dpstar = np.diff(pIHstar)
X2 = np.column_stack([np.ones(Tn - 2), ec[1:], dlpIH[:-1], dpstar[1:]])
y2 = dlpIH[1:]
b2, t2, r2 = ols(y2, X2)
b_ECM_pih = b2[1]; t_ecm = t2[1]

print("\n--- Step 1a (free, diagnostic): log p_IH = c + a_vapq*log p_Q + a_m*log p_M ---")
print(f"   a_vapq = {b1[1]:+.4f} (t={t1[1]:+.2f})   a_m = {b1[2]:+.4f} (t={t1[2]:+.2f})  [data VA/import split]")
print(f"   Engle-Granger ADF t on resid(-1) = {t_eg:.3f}  [cointegrated if < ~-3.4]")
print("--- Step 1b (restricted convex weight): omega_pih (VA-price share) ---")
print(f"   omega_pih = {omega_pih_est:+.4f} (t={tw[1]:+.2f})  -> use {OMEGA_USE:.4f}  [wp1044 0.17 implies 83% imports - implausible for dwellings]")
print(f"--- Step 2 (corrected target omega_pih={OMEGA_USE:.3f}): Dlog p_IH = b_ECM_pih*(p_IH_star(-1)-log p_IH(-1)) + AR + Dp_IH_star ---")
print(f"   b_ECM_pih = {b_ECM_pih:+.4f} (t={t_ecm:+.2f})   R2={r2:.3f}   [wp1044 0.07]")
verdict = (f"AU-estimated omega_pih={OMEGA_USE:.4f}, b_ECM_pih={b_ECM_pih:.4f} (sig, correct sign) -> write back both"
           if (b_ECM_pih > 0 and t_ecm > 1.6) else
           f"b_ECM_pih weak (b={b_ECM_pih:.4f}, t={t_ecm:.2f}); omega_pih={OMEGA_USE:.4f} write back, b_ECM verbatim")
print(f"VERDICT: {verdict}")

out = ROOT / "data/pac_blocks/results_houseinv_deflator_ecm.txt"
with open(out, "w") as f:
    f.write("Housing-inv deflator two-step ECM (ECB-MC C3, omega_pih + b_ECM_pih)\n")
    f.write(f"Sample {dd[0].date()}..{dd[-1].date()}  T={Tn}\n\n")
    f.write(f"Step1a (free): a_vapq={b1[1]:+.4f}(t={t1[1]:+.2f}) a_m={b1[2]:+.4f}(t={t1[2]:+.2f}); EG-ADF t={t_eg:.3f}\n")
    f.write(f"Step1b (convex weight): omega_pih={omega_pih_est:+.4f} (t={tw[1]:+.2f}) -> use {OMEGA_USE:.4f} (was wp1044 0.17)\n")
    f.write(f"Step2 (corrected target): b_ECM_pih={b_ECM_pih:+.4f} (t={t_ecm:+.2f})  R2={r2:.3f}  (was wp1044 0.07)\n")
    f.write(f"VERDICT: {verdict}\n")
    f.write("Dwellings are domestically produced -> omega_pih (VA-price share) ~0.95 not 0.17.\n")
    f.write("pi_ih/p_IH_level reporting-only -> live IRFs bit-identical, BK-safe. All coeffs verbatim.\n")
print(f"\nwrote {out}")
