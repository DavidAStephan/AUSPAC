#!/usr/bin/env python3
"""estimate_housing_investment_structural.py  --  proper housing investment (2026-06-05)

AUSPAC's residential-investment PAC error-corrects to a REDUCED-FORM target ih_hat (loads output/rate/
inflation/unemployment gaps), and the two genuine housing transmission channels are DEAD: the Tobin-Q
house-price term b_ph_ih=0, and the mortgage user cost is gated (lambda_hyst=0). FR-BDF (wp1044 Eq 67) /
ECB-MC make residential investment a flexible accelerator toward a desired housing stock driven by income,
the user cost of housing (real mortgage rate), and a Tobin's Q (house price). This estimates the two
missing channels on AU data so the housing/mortgage MONETARY channel can be activated:

  dln_ih_t = c + rho*dln_ih(-1) + a_y*ygap(-1) + a_ph*ph_gap(-1) - a_uc*rmort_gap(-1)

  -> b_ph_ih  = a_ph   (Tobin-Q house-price elasticity; wired into the host, b_ph_ih*ph_gap(-1))
  -> the income/user-cost loadings (a_y, a_uc) inform the STRUCTURAL target ih_hat =
     (1-rho_ih_aux)*(c_ih_y*yhat_au - c_ih_uc*(i_gap - pi_au_gap)) (D1 template; user cost in the target).

Data: dwelling_data_quarterly.csv (I_dw_cvm_sa real residential investment); house_price_spliced.csv / CPI
(ph_gap, same as C1); au_mortgage_rate_q.csv (mortgage rate, annual %); dataset.csv (au_ygap, au_pi). pp.
Run: python3 data/pac_blocks/estimate_housing_investment_structural.py
"""
from pathlib import Path
import csv
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
HP_LAM = 1600.0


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


def qk2(ds):  # 1993Q1 format
    return (int(ds[:4]), int(ds[5]))


# residential investment (real, SA)
I = {}
for r in csv.DictReader(open(ROOT / "data/dwelling_data_quarterly.csv")):
    try:
        I[(int(r["year"]), int(r["quarter"]))] = float(r["I_dw_cvm_sa"])
    except (ValueError, KeyError):
        pass
# house prices
ph = {qk(r["date"]): float(r["ph_spliced"]) for r in csv.DictReader(open(ROOT / "data/house_price_spliced.csv"))}
# mortgage rate (annual %)
mort = {qk2(r["date"]): float(r["mortgage_rate_ann_pct"]) for r in csv.DictReader(open(ROOT / "data/au_mortgage_rate_q.csv"))}
# macro
ds = {}
for r in csv.DictReader(open(ROOT / "dataset.csv")):
    try:
        ds[qk(r["date"])] = (float(r["au_ygap"]), float(r["au_pi"]))
    except (ValueError, KeyError):
        pass

keys = sorted(set(I) & set(ph) & set(mort) & set(ds))
keys = [k for k in keys if not (np.isnan(I[k]) or np.isnan(mort[k]) or any(np.isnan(v) for v in ds[k]))]
print(f"overlap sample n={len(keys)} ({keys[0]}..{keys[-1]})")

lnI = np.array([np.log(I[k]) for k in keys])
phn = np.array([ph[k] for k in keys])
mrt = np.array([mort[k] for k in keys])
yg = np.array([ds[k][0] for k in keys])
pi = np.array([ds[k][1] for k in keys])

cpi = np.cumprod(1.0 + pi / 100.0)
ph_gap = 100.0 * hp_gap(np.log(phn / cpi))            # real house-price gap (pp), as in C1
rmort_gap = hp_gap(mrt - 4.0 * pi)                    # real mortgage rate gap (annual pp): (nominal - annualised inflation), HP-detrended
dlnI = 100.0 * np.diff(lnI)                           # residential investment growth (pp)

T = len(dlnI)
y = dlnI[1:]                                          # t = 2..T
X = np.column_stack([np.ones(T - 1), dlnI[:-1], yg[1:T], ph_gap[1:T], rmort_gap[1:T]])
nm = ["const", "rho(dln_ih-1)", "a_y(ygap-1)", "a_ph(ph_gap-1)", "a_uc(rmort_gap-1)"]
res = ols(y, X, nm)
b, t = res["b"], res["t"]
print("[housing-investment channels, pp]  dln_ih = c + rho*dln_ih(-1) + a_y*ygap(-1) + a_ph*ph_gap(-1) + a_uc*rmort_gap(-1)")
for nm_i, bi, ti in zip(res["names"], b, t):
    print(f"   {nm_i:18s} = {bi:+.4f} (t={ti:+.2f})")
print(f"   R2={res['r2']:.3f} DW={res['dw']:.2f} N={res['n']}")
b_ph_ih = b[3]; a_y = b[2]; a_uc = b[4]
print(f"=> b_ph_ih (Tobin-Q) = {b_ph_ih:+.4f} (t={t[3]:+.2f})   a_y = {a_y:+.4f} (t={t[2]:+.2f})   a_uc = {a_uc:+.4f} (t={t[4]:+.2f})")
# structural-target loadings (normalise so income coef = 1; user-cost elasticity sigma_h = -a_uc/a_y if both sig)
sigma_h = (-a_uc / a_y) if abs(a_y) > 1e-6 else float('nan')
print(f"   structural target ih_hat ~ yhat_au - sigma_h*real_rate, sigma_h = -a_uc/a_y = {sigma_h:+.3f}")

out = ROOT / "data/pac_blocks/results_housing_investment_structural.txt"
with open(out, "w") as f:
    f.write("Proper housing investment: Tobin-Q + user-cost channels (pp)\n")
    f.write("dln_ih = c + rho*dln_ih(-1) + a_y*ygap(-1) + a_ph*ph_gap(-1) + a_uc*rmort_gap(-1)\n\n")
    f.write(f"overlap sample n={len(keys)} ({keys[0]}..{keys[-1]})\n")
    for nm_i, bi, ti in zip(res["names"], b, t):
        f.write(f"   {nm_i:18s} = {bi:+.4f} (t={ti:+.2f})\n")
    f.write(f"   R2={res['r2']:.3f} DW={res['dw']:.2f} N={res['n']}\n")
    f.write(f"=> b_ph_ih (Tobin-Q, host) = {b_ph_ih:+.4f} (t={t[3]:+.2f})\n")
    f.write(f"   a_y = {a_y:+.4f} (t={t[2]:+.2f}), a_uc = {a_uc:+.4f} (t={t[4]:+.2f}), sigma_h = -a_uc/a_y = {sigma_h:+.3f}\n")
print(f"\nwrote {out}")
