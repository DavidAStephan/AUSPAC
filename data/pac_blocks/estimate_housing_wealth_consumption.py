#!/usr/bin/env python3
"""estimate_housing_wealth_consumption.py  --  ECB-MC transfer B3: housing-wealth -> consumption (2026-06-05)

FR-BDF (and AUSPAC) omit housing wealth from consumption; ECB-MC (ECB wp3119) routes a house-price boom
into consumption via a housing-wealth term in the consumption target. AUSPAC adaptation (lean, host-only):
append a TRANSITORY wealth-gain term b_hw*(ph_gap(-1) - ph_gap(-2)) to the consumption host ln_c_level
(NOT the c_hat belief -> no h_pac regen). ph_gap is the real house-price gap (now mean-reverting after C1).
LAGGED change -> no contemporaneous consumption<->house-price loop (BK-safer) and less simultaneity bias.

Estimate the wealth-MPC on AU data:
   dln_c_t = c + rho*dln_c(-1) + b_y*dln_gdp_t + b_hw*Dph_gap(-1) + e
(dln_c real per-capita consumption growth controlling for income/GDP growth; b_hw = housing-wealth effect.)

Data: ABS 5206 vol SA (abs_5206_vol.csv col86 Households FCE, col123 GDP); house_price_spliced.csv /
CPI(cumprod dataset.csv au_pi) for the real house-price gap (same construction as C1). pp units.
Run: python3 data/pac_blocks/estimate_housing_wealth_consumption.py
"""
from pathlib import Path
import csv
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
HP_LAM = 1600.0
COL_C_SA, COL_GDP_SA = 86, 123


def hp_gap(y, lam=HP_LAM):
    n = len(y); I = np.eye(n); D = np.zeros((n - 2, n))
    for i in range(n - 2):
        D[i, i], D[i, i + 1], D[i, i + 2] = 1.0, -2.0, 1.0
    return y - np.linalg.solve(I + lam * (D.T @ D), y)


def ols(y, X, names):
    b, *_ = np.linalg.lstsq(X, y, rcond=None); e = y - X @ b; n, k = X.shape
    s2 = (e @ e) / (n - k); se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    r2 = 1 - (e @ e) / ((y - y.mean()) @ (y - y.mean())); dw = np.sum(np.diff(e) ** 2) / (e @ e)
    return dict(b=b, t=b / se, r2=r2, dw=dw, n=n, names=names, sd=np.std(e, ddof=k))


def qk(ds):
    return (int(ds[:4]), (int(ds[5:7]) - 1) // 3 + 1)


# real consumption + GDP (ABS 5206 vol SA)
rows = list(csv.reader(open(ROOT / "data/abs_rba/abs_5206_vol.csv")))
stype = rows[2]
assert "Seasonally Adjusted" in stype[COL_C_SA] and "Seasonally Adjusted" in stype[COL_GDP_SA]
data0 = next(i for i, r in enumerate(rows) if r and r[0].count("/") == 2)


def vcol(j):
    out = {}
    for r in rows[data0:]:
        k = (int(r[0].split("/")[2]), (int(r[0].split("/")[1]) - 1) // 3 + 1)
        try:
            out[k] = float(r[j])
        except (ValueError, IndexError):
            pass
    return out


C = vcol(COL_C_SA); G = vcol(COL_GDP_SA)

# real house price (RPPI / CPI from dataset au_pi)
ph = {qk(r["date"]): float(r["ph_spliced"]) for r in csv.DictReader(open(ROOT / "data/house_price_spliced.csv"))}
ds = list(csv.DictReader(open(ROOT / "dataset.csv")))
pi = {}
for r in ds:
    try:
        pi[qk(r["date"])] = float(r["au_pi"])
    except (ValueError, KeyError):
        pass

keys = sorted(set(C) & set(G) & set(ph) & set(pi))
keys = [k for k in keys if not (np.isnan(C[k]) or np.isnan(G[k]) or np.isnan(pi[k]))]
# build CPI index over the (contiguous) dataset window
cpi = {}
acc = 1.0
for k in keys:
    acc *= (1.0 + pi[k] / 100.0); cpi[k] = acc
lnC = np.array([np.log(C[k]) for k in keys])
lnG = np.array([np.log(G[k]) for k in keys])
ph_real = np.array([ph[k] / cpi[k] for k in keys])
ph_gap = 100.0 * hp_gap(np.log(ph_real))
print(f"sample n={len(keys)} ({keys[0]}..{keys[-1]})")

dlnC = 100.0 * np.diff(lnC)
dlnG = 100.0 * np.diff(lnG)
dphg = np.diff(ph_gap)               # Dph_gap

# dln_c_t = c + rho*dln_c(-1) + b_y*dln_gdp_t + b_hw*Dph_gap(-1)
T = len(dlnC)
y = dlnC[2:]
X = np.column_stack([np.ones(T - 2), dlnC[1:-1], dlnG[2:], dphg[1:-1]])
nm = ["const", "rho(dln_c-1)", "b_y(dln_gdp)", "b_hw(Dph_gap-1)"]
res = ols(y, X, nm)
b, t = res["b"], res["t"]
b_hw = b[3]
print("[wealth-MPC regression, pp]")
for nm_i, bi, ti in zip(res["names"], b, t):
    print(f"   {nm_i:18s} = {bi:+.4f} (t={ti:+.2f})")
print(f"   R2={res['r2']:.3f} DW={res['dw']:.2f} N={res['n']}")
print(f"=> b_hw = {b_hw:.4f} (t={t[3]:+.2f})  [housing-wealth -> consumption-growth, on Dph_gap(-1)]")
sig = abs(t[3]) > 1.6 and b_hw > 0
print(f"   VERDICT: {'significant + right-signed -> wire it (host-only)' if sig else 'weak/insig -> wire verbatim but expect ~inert; ship OFF (b_hw=0) if BK moves'}")

out = ROOT / "data/pac_blocks/results_housing_wealth_consumption.txt"
with open(out, "w") as f:
    f.write("Housing-wealth -> consumption MPC (ECB-MC B3, pp)\n")
    f.write("dln_c = c + rho*dln_c(-1) + b_y*dln_gdp + b_hw*Dph_gap(-1)\n\n")
    f.write(f"sample n={len(keys)} ({keys[0]}..{keys[-1]})\n")
    for nm_i, bi, ti in zip(res["names"], b, t):
        f.write(f"   {nm_i:18s} = {bi:+.4f} (t={ti:+.2f})\n")
    f.write(f"   R2={res['r2']:.3f} DW={res['dw']:.2f} N={res['n']}\n")
    f.write(f"=> b_hw = {b_hw:.4f} (t={t[3]:+.2f}); {'SIG' if sig else 'weak/insig (verbatim; ship OFF if BK moves)'}\n")
    f.write("Wired host-only: + b_hw*(ph_gap(-1)-ph_gap(-2)) in ln_c_level (no c_hat belief change -> no h_pac regen).\n")
print(f"\nwrote {out}")
