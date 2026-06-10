#!/usr/bin/env python3
"""estimate_inventories_ecm.py  --  ECB-MC transfer B1: inventories / stockbuilding (2026-06-05)

AUSPAC's expenditure identity yhat_dom (au_pac.mod:2180) = w_c*dln_c + w_ib*dln_ib + w_ih*dln_ih
+ w_g*dln_g + w_x*dln_x - w_m*dln_m OMITS changes-in-inventories entirely (the wedge currently
lands in sd_gap). ECB-MC (ECB wp3119) models stockbuilding as a stock/output-ratio error-correction
block (ecb_mc_equations.txt:458: diff(log SIVR)=de_ecm_sivr*(log T_Y_SIVR(-1)-log Y_SIVR(-1))+...).

AUSPAC adaptation (stationary-gap idiom): model the CYCLICAL changes-in-inventories-to-GDP ratio
   iv_gap = HP-gap( CII / GDP )           (a level-gap = the inventory contribution to the output GAP)
as a mean-reverting AR(1) with a procyclical accelerator:
   iv_gap_t = rho_iv*iv_gap(-1) + psi_iv*ygap(-1) + eps_iv          (SS=0)
The contribution to demand GROWTH is then d(iv_gap), which telescopes into the expenditure-gap
accumulator yhat_E (so yhat_E_full = yhat_E + iv_gap). Wired REPORT-ONLY first (feeds yhat_E/sd_gap
only) => live IRFs bit-identical, no h_pac regen, n_exp stays 5 (iv_gap is a backward AR(1), like
q_m_gap). Units: CII/GDP is a fraction, matching yhat_E's fraction units — no rescale.

Data: data/abs_rba/abs_5206_vol.csv, SEASONALLY ADJUSTED columns (the memory's ABS Series-Type lesson:
col 118 = 'Changes in inventories' [SA], col 123 = 'GROSS DOMESTIC PRODUCT' [SA]; the Trend cols 36/41
must NOT be used). ygap = HP-gap of log(GDP_SA). All coeffs written back VERBATIM (no-calibration rule).
Run: python3 data/pac_blocks/estimate_inventories_ecm.py
"""
from pathlib import Path
import csv
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
CSV = ROOT / "data/abs_rba/abs_5206_vol.csv"
COL_CII_SA, COL_GDP_SA = 118, 123   # verified Seasonally Adjusted columns (Series-Type row)
HP_LAM = 1600.0


def hp_gap(y, lam=HP_LAM):
    n = len(y); I = np.eye(n); D = np.zeros((n - 2, n))
    for i in range(n - 2):
        D[i, i], D[i, i + 1], D[i, i + 2] = 1.0, -2.0, 1.0
    return y - np.linalg.solve(I + lam * (D.T @ D), y)


def ols(y, X):
    b, *_ = np.linalg.lstsq(X, y, rcond=None)
    e = y - X @ b; n, k = X.shape
    s2 = (e @ e) / (n - k); se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    r2 = 1 - (e @ e) / ((y - y.mean()) @ (y - y.mean())); dw = np.sum(np.diff(e) ** 2) / (e @ e)
    return b, b / se, r2, dw, n, np.std(e, ddof=k)


rows = list(csv.reader(open(CSV)))
data0 = next(i for i, r in enumerate(rows) if r and r[0].count("/") == 2)


def col(j):
    out = []
    for r in rows[data0:]:
        try:
            out.append(float(r[j]))
        except (ValueError, IndexError):
            out.append(np.nan)
    return np.array(out)


# guard: confirm we are on the SA columns (Series-Type row = index 2)
stype = rows[2]
assert "Seasonally Adjusted" in stype[COL_CII_SA] and "Seasonally Adjusted" in stype[COL_GDP_SA], \
    "column Series-Type is not Seasonally Adjusted — check abs_5206_vol.csv layout"

CII, GDP = col(COL_CII_SA), col(COL_GDP_SA)
m = ~np.isnan(CII) & ~np.isnan(GDP)
CII, GDP = CII[m], GDP[m]
# AUSPAC works in PERCENT (pp) units (e.g. yhat_au, yhat_E are 100*log-deviation; eps_c stderr=1.84pp),
# so model iv_gap and ygap are in pp: rho_iv/psi_iv are scale-invariant slopes, std(eps_iv) comes out in pp.
iv_y = CII / GDP                      # changes-in-inventories as a share of GDP (fraction)
iv_gap = 100.0 * hp_gap(iv_y)         # cyclical inventory rate (pp of GDP) = contribution to the output GAP level
ygap = 100.0 * hp_gap(np.log(GDP))    # output-gap proxy (pp), the empirical analogue of yhat_au
print(f"sample n={m.sum()}  iv_y mean={iv_y.mean():.4f} std={iv_y.std():.4f}  iv_gap std(pp)={iv_gap.std():.3f}")

# --- headline: iv_gap_t = c + rho_iv*iv_gap(-1) + psi_iv*ygap(-1) ---
y = iv_gap[1:]
X = np.column_stack([np.ones(len(y)), iv_gap[:-1], ygap[:-1]])
b, t, r2, dw, n, sd = ols(y, X)
rho_iv, psi_iv = b[1], b[2]
print(f"[iv_gap = c + rho_iv*iv_gap(-1) + psi_iv*ygap(-1)]  c={b[0]:+.6f}(t={t[0]:+.2f})  "
      f"rho_iv={rho_iv:+.4f}(t={t[1]:+.2f})  psi_iv={psi_iv:+.4f}(t={t[2]:+.2f})  R2={r2:.3f} DW={dw:.2f} N={n}")
# AR(1)-only robustness
b2, t2, r22, dw2, n2, sd2 = ols(iv_gap[1:], np.column_stack([np.ones(n), iv_gap[:-1]]))
print(f"[AR(1) only]  rho_iv={b2[1]:+.4f}(t={t2[1]:+.2f})  R2={r22:.3f}")
print(f"=> rho_iv={rho_iv:.4f}, psi_iv={psi_iv:.4f} (t={t[2]:+.2f}, weak — written back verbatim), "
      f"std(eps_iv)={sd:.4f} (pp of GDP)")

out = ROOT / "data/pac_blocks/results_inventories_ecm.txt"
with open(out, "w") as f:
    f.write("Inventories / stockbuilding ECM (ECB-MC transfer B1, model form, fraction-of-GDP units)\n")
    f.write("iv_gap = HP-gap(changes-in-inventories / GDP), SA (ABS 5206 cols 118/123)\n\n")
    f.write(f"sample n={m.sum()}  iv_y mean={iv_y.mean():.4f}  iv_gap std={iv_gap.std():.5f}\n\n")
    f.write(f"[iv_gap = c + rho_iv*iv_gap(-1) + psi_iv*ygap(-1)]\n")
    f.write(f"   c={b[0]:+.6f} (t={t[0]:+.2f})\n")
    f.write(f"   rho_iv={rho_iv:+.4f} (t={t[1]:+.2f})\n")
    f.write(f"   psi_iv={psi_iv:+.4f} (t={t[2]:+.2f})  [procyclical accelerator — weak/insignificant]\n")
    f.write(f"   R2={r2:.3f} DW={dw:.2f} N={n}  std(eps_iv)={sd:.4f} (pp of GDP)\n\n")
    f.write(f"[AR(1) only]  rho_iv={b2[1]:+.4f} (t={t2[1]:+.2f}) R2={r22:.3f}\n\n")
    f.write("Write-back (verbatim): rho_iv, psi_iv, std(eps_iv). Wired REPORT-ONLY into yhat_E/sd_gap\n")
    f.write("(au_pac.mod) => live IRFs bit-identical, n_exp=5. Promotion into yhat_dom (live) is gated.\n")
print(f"\nwrote {out}")
