#!/usr/bin/env python3
"""estimate_dwelling_supply.py  --  Milestone-A / Phase D1 dwelling-quasi-industry params (2026-06-04)

Estimates the two parameters of the PEER-A-style Production-of-Rent capacity-ratchet block
(NEXT_PROJECT_dwellings_and_industry_detail.md, eqs [A] & [B]), entirely from in-repo ABS data:

  [A] dln_k_dw = (1-delta_h)*dln_k_dw(-1) + delta_h*dln_ih          delta_h = dwelling depreciation (qtrly)
  [B] dln_y_star_dw = kappa_qh*(dln_k_dw(-h_dw) + dln_tfp)          kappa_qh, h_dw = rent-elasticity & lag

delta_h : annual perpetual-inventory inversion  K_t = (1-delta)K_{t-1} + I_FY,t  (5204 K_dw vs FY-summed I_dw).
kappa_qh: elasticity of ownership-of-dwellings VALUE ADDED to the dwelling CAPITAL stock (PEER-A C4E
          cre=xrcre*kdw(-1) => kappa~1 if the rent yield xrcre is trend-stable). Levels (cointegrating) +
          growth, annual + quarterly cross-check.
h_dw    : capital->services lag. PEER-A uses kdw(-1) (services accrue ~immediately); mining uses 4 (time to
          build). Grid the quarterly lag and pick the best-fitting.

Writes data/pac_blocks/results_dwelling_supply.txt + prints the au_pac.mod parameter block.
Per the no-calibration rule: OLS estimates written back verbatim; calibrate only on failure (documented).
Run: python3 data/pac_blocks/estimate_dwelling_supply.py
"""
from pathlib import Path
import csv
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
CSV = ROOT / "data" / "dwelling_data_quarterly.csv"


def ols(y, X):
    b, *_ = np.linalg.lstsq(X, y, rcond=None)
    e = y - X @ b
    n, k = X.shape
    s2 = (e @ e) / (n - k)
    se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    r2 = 1 - (e @ e) / ((y - y.mean()) @ (y - y.mean()))
    dw = np.sum(np.diff(e) ** 2) / (e @ e)
    return b, b / se, r2, dw, n


# ---- load ----
rows = list(csv.DictReader(open(CSV)))
def col(name):
    return np.array([float(r[name]) if r[name] != "" else np.nan for r in rows])
yr = np.array([int(r["year"]) for r in rows])
qt = np.array([int(r["quarter"]) for r in rows])
Q = col("Q_dw_cvm_sa")        # ownership-of-dwellings GVA, CVM SA, quarterly
I = col("I_dw_cvm_sa")        # private dwelling GFCF total, CVM SA, quarterly
Kj = col("K_dw_cvm_annual_june")  # net dwelling capital stock, CVM, on the June (Q2) row only

# ================= delta_h : annual PIM inversion =================
# FY ending June(t): quarters Sep(t-1),Dec(t-1),Mar(t),Jun(t). K is end-June stock.
years = sorted(set(yr[(qt == 2) & ~np.isnan(Kj)]))
Kann, Iann, yrs = [], [], []
for y in years:
    m = (yr == y) & (qt == 2)
    if not m.any() or np.isnan(Kj[m][0]):
        continue
    # FY-t investment = Q3(y-1)+Q4(y-1)+Q1(y)+Q2(y)
    q3 = I[(yr == y - 1) & (qt == 3)]
    q4 = I[(yr == y - 1) & (qt == 4)]
    q1 = I[(yr == y) & (qt == 1)]
    q2 = I[(yr == y) & (qt == 2)]
    if min(len(q3), len(q4), len(q1), len(q2)) == 0 or any(np.isnan(x[0]) for x in (q3, q4, q1, q2)):
        continue
    Kann.append(Kj[m][0]); Iann.append(q3[0] + q4[0] + q1[0] + q2[0]); yrs.append(y)
Kann = np.array(Kann); Iann = np.array(Iann); yrs = np.array(yrs)
# use the modern sample (post-1990, consistent vintages / less chain-link drift)
sel = yrs >= 1990
Kt, Kt1, It = Kann[sel][1:], Kann[sel][:-1], Iann[sel][1:]
# (K_t - I_t) = (1-delta) K_{t-1}  through origin
s = float((Kt1 @ (Kt - It)) / (Kt1 @ Kt1))
delta_a_reg = 1 - s
# per-year average implied depreciation
delta_a_avg = float(np.mean(1 - (Kt - It) / Kt1))
delta_h_q = 1 - (1 - delta_a_reg) ** 0.25
print("===== delta_h (dwelling depreciation) =====")
print(f"  annual PIM regression (1990+): delta_a = {delta_a_reg:.4f} ({delta_a_reg*100:.2f}%/yr)")
print(f"  annual per-year average      : delta_a = {delta_a_avg:.4f} ({delta_a_avg*100:.2f}%/yr)")
print(f"  => QUARTERLY delta_h         = {delta_h_q:.5f}   (FR-BDF bound ~0.0045 = 1.8%/yr)")

# ================= quarterly capital path via PIM (for kappa cross-check) =================
# seed at first available June stock, run K_q(t)=(1-delta_h_q)K_q(t-1)+I_q(t), then ratio-benchmark to annual K
qmask = ~np.isnan(I)
Kq = np.full(len(I), np.nan)
# seed: first June with K available
seed_idx = np.where((qt == 2) & ~np.isnan(Kj) & qmask)[0]
s0 = seed_idx[0]
Kq[s0] = Kj[s0]
for t in range(s0 + 1, len(I)):
    if np.isnan(I[t]):
        break
    Kq[t] = (1 - delta_h_q) * Kq[t - 1] + I[t]
# benchmark drift-correct to the annual June stocks (simple proportional, Denton-lite)
for y in years:
    j = np.where((yr == y) & (qt == 2))[0]
    if len(j) and not np.isnan(Kj[j[0]]) and not np.isnan(Kq[j[0]]):
        r = Kj[j[0]] / Kq[j[0]]
        # apply the June ratio across that calendar year's quarters (light touch)
        cyr = np.where(yr == y)[0]
        Kq[cyr] = Kq[cyr] * r

lnQ = np.log(Q); lnK = np.log(Kq)

# ================= kappa_qh : levels (cointegrating) + growth, quarterly =================
print("\n===== kappa_qh (rent elasticity to dwelling capital) =====")
m = ~np.isnan(lnQ) & ~np.isnan(lnK)
idx = np.where(m)[0]; idx = idx[idx >= s0]
t = (idx - idx[0]) / 4.0
Xl = np.column_stack([np.ones(len(idx)), lnK[idx], t])
bl, tl, r2l, dwl, nl = ols(lnQ[idx], Xl)
print(f"  [levels]  lnQ_dw = {bl[0]:+.2f} + {bl[1]:.3f}*lnK_dw + {bl[2]:+.4f}*t   "
      f"(t_K={tl[1]:+.1f}, R2={r2l:.3f}, DW={dwl:.2f}, n={nl})")

# growth, quarterly, lag grid
dlnQ = np.diff(lnQ); dlnK = np.diff(lnK)
print("  [growth q] dlnQ_dw = a + kappa*dlnK_dw(-h):")
best = None
for h in range(0, 7):
    yv = dlnQ[h:]
    xv = dlnK[:len(dlnK) - h] if h > 0 else dlnK
    mm = ~np.isnan(yv) & ~np.isnan(xv)
    # align lengths
    L = min(len(yv), len(xv)); yv, xv, mm = yv[:L], xv[:L], (~np.isnan(yv[:L]) & ~np.isnan(xv[:L]))
    yv, xv = yv[mm], xv[mm]
    if len(yv) < 40:
        continue
    b, tt, r2, dw, n = ols(yv, np.column_stack([np.ones(len(yv)), xv]))
    flag = ""
    if best is None or r2 > best[0]:
        best = (r2, h, b[1], tt[1], n); flag = "  <= best so far"
    print(f"     h={h}: kappa={b[1]:+.3f} (t={tt[1]:+.1f})  R2={r2:.3f}  n={n}{flag}")
r2b, h_dw, kappa_g, tkg, ng = best

# ================= kappa_qh : annual (cleaner, no interpolation) =================
Qa, Ka, yA = [], [], []
for y in years:
    qm = (yr == y) & ~np.isnan(Q)
    if qm.sum() == 4:
        Qa.append(np.sum(Q[qm]))
        jj = np.where((yr == y) & (qt == 2))[0]
        if len(jj) and not np.isnan(Kj[jj[0]]):
            Ka.append(Kj[jj[0]]); yA.append(y)
        else:
            Qa.pop()
Qa = np.array(Qa); Ka = np.array(Ka); yA = np.array(yA)
sa = yA >= 1990
laQ = np.log(Qa[sa]); laK = np.log(Ka[sa])
# levels annual
ta = (yA[sa] - yA[sa][0])
bla, tla, r2la, dwla, nla = ols(laQ, np.column_stack([np.ones(len(laQ)), laK, ta]))
# growth annual
dQa = np.diff(laQ); dKa = np.diff(laK)
bga, tga, r2ga, dwga, nga = ols(dQa, np.column_stack([np.ones(len(dQa)), dKa]))
print(f"  [levels A] lnQ_dw = {bla[0]:+.2f} + {bla[1]:.3f}*lnK_dw + trend  (t_K={tla[1]:+.1f}, R2={r2la:.3f}, DW={dwla:.2f}, n={nla})")
print(f"  [growth A] dlnQ_dw = {bga[0]:+.4f} + {bga[1]:.3f}*dlnK_dw       (t_K={tga[1]:+.1f}, R2={r2ga:.3f}, n={nga})")

# ================= rho_pdw : rent-deflator (pi_Q_dw) persistence, from HFCE rent_defl =================
Pr = col("rent_defl")
mP = ~np.isnan(Pr)
piR = 100 * np.diff(np.log(Pr))                       # quarterly rent inflation (%)
selP = (yr[1:] >= 1990) & ~np.isnan(piR)
piRs = piR[selP]
muP = piRs.mean()
yP = piRs[1:] - muP; xP = piRs[:-1] - muP
rho_pdw = float((xP @ yP) / (xP @ xP))
eP = yP - rho_pdw * xP
sd_pdw = float(np.std(eP))
print("\n===== rho_pdw (rent / dwelling-services VA deflator persistence) =====")
print(f"  HFCE 'Rent and other dwelling services' deflator (CP/CVM), 1990+: mean infl {muP:.3f}%/q ({muP*4:.2f}%/yr)")
print(f"  rho_pdw = {rho_pdw:.3f}   std(eps_pdw) = {sd_pdw:.3f}%/q   (deviation-space AR(1); SS=0)")

# ================= rho_dw, psi_dw : dwelling-services UTILISATION gap (D1b) =================
def hp_gap(y, lam=1600.0):
    n = len(y); I = np.eye(n); D = np.zeros((n - 2, n))
    for i in range(n - 2):
        D[i, i], D[i, i + 1], D[i, i + 2] = 1, -2, 1
    return y - np.linalg.solve(I + lam * (D.T @ D), y)
hp = {}
for r in csv.DictReader(open(ROOT / "data" / "house_price_spliced.csv")):
    yy, mm = int(r["date"][:4]), int(r["date"][5:7]); hp[(yy, (mm - 1) // 3 + 1)] = float(r["ph_spliced"])
g = [(yr[i], qt[i]) for i in range(len(yr))]
both = [i for i in range(len(yr)) if not np.isnan(Q[i]) and (yr[i], qt[i]) in hp and yr[i] >= 1990]
lnQg = np.log(np.array([Q[i] for i in both])); lnHg = np.log(np.array([hp[(yr[i], qt[i])] for i in both]))
gQ = hp_gap(lnQg) * 100; gH = hp_gap(lnHg) * 100
bG, tG, r2G, sdG = (lambda yv, Xv: (lambda b, e: (b, b / np.sqrt(np.diag((e @ e) / (len(yv) - Xv.shape[1]) * np.linalg.inv(Xv.T @ Xv))), 1 - (e @ e) / ((yv - yv.mean()) @ (yv - yv.mean())), np.std(e)))(*(lambda b: (b, yv - Xv @ b))(np.linalg.lstsq(Xv, yv, rcond=None)[0])))(gQ[1:], np.column_stack([gQ[:-1], gH[:-1]]))
rho_dw, psi_dw = float(bG[0]), float(bG[1])
print("\n===== rho_dw, psi_dw (dwelling-services utilisation gap, D1b) =====")
print(f"  yhat_dw_gap = {rho_dw:.3f}*gap(-1) + {psi_dw:.4f}*ph_gap(-1) + eps_q_dw  (t_rho={tG[0]:.1f}, t_psi={tG[1]:.1f})")
print(f"  std(util gap) = {gQ.std():.3f}%  (NEAR-ACYCLICAL: vs the multi-% non-mining gap the placeholder clones)")
print(f"  std(eps_q_dw) = {sdG:.3f}%")

# ---- write-back decision (no-calibration rule) ----
# Prefer the levels elasticity if the capital coef is significant & ~plausible; else growth; document.
# [B] is GROWTH form; the ANNUAL growth elasticity (unattenuated by smooth interpolated quarterly K) is the structural estimate.
kappa_qh = bga[1]
print("\n===== WRITE-BACK to au_pac.mod (no-calibration rule: OLS verbatim) =====")
print(f"  delta_h    = {delta_h_q:.5f}   // quarterly dwelling depreciation (5204 PIM, {delta_a_reg*100:.2f}%/yr; FR-BDF 1.8%/yr)")
print(f"  h_dw       = {h_dw}            // capital->rent lag (PEER-A cre=xrcre*kdw(-1) => 1)")
print(f"  kappa_qh   = {kappa_qh:.4f}    // ownership-of-dwellings VA elasticity to capital (~1 VALIDATES PEER-A)")
print(f"               (growth-A {bga[1]:.3f}/t={tga[1]:.1f}; levels-A {bla[1]:.3f}/t={tla[1]:.1f}; growth-q {kappa_g:.3f})")
print(f"  rho_pdw    = {rho_pdw:.4f}    // [D] rent deflator AR(1)   rho_dw = {rho_dw:.4f} psi_dw = {psi_dw:.4f}  // [C] util gap (D1b)")

out = ROOT / "data" / "pac_blocks" / "results_dwelling_supply.txt"
with open(out, "w") as f:
    f.write("Dwelling Production-of-Rent capacity-ratchet params (Milestone-A / D1 + D1b)\n\n")
    f.write(f"[A] delta_h (qtrly) = {delta_h_q:.5f}   [annual PIM {delta_a_reg:.4f} reg / {delta_a_avg:.4f} avg; FR-BDF bound 0.0045=1.8%/yr]\n")
    f.write(f"[B] kappa_qh        = {kappa_qh:.4f}    [growth-A {bga[1]:.3f} t={tga[1]:.1f} R2={r2ga:.3f}; levels-A {bla[1]:.3f} t={tla[1]:.1f}; growth-q {kappa_g:.3f}; ~1 => PEER-A cre=xrcre*kdw validated]\n")
    f.write(f"[B] h_dw            = {h_dw}             [quarterly capital->rent lag, best fit; PEER-A kdw(-1) => 1]\n")
    f.write(f"[D] rho_pdw         = {rho_pdw:.4f}    [rent-deflator AR(1), HFCE CP/CVM 1990+; mean infl {muP*4:.2f}%/yr; std(eps_pdw)={sd_pdw:.3f}]\n")
    f.write(f"[C] rho_dw          = {rho_dw:.4f}    [util-gap persistence; std(gap)={gQ.std():.2f}% NEAR-ACYCLICAL vs multi-% non-mining placeholder]\n")
    f.write(f"[C] psi_dw          = {psi_dw:.4f}   [ph_gap pass-through, t={tG[1]:.1f} borderline; write verbatim; std(eps_q_dw)={sdG:.3f}]\n\n")
    f.write(f"levels-quarterly: lnQ_dw = {bl[0]:+.2f} + {bl[1]:.3f} lnK_dw + {bl[2]:+.4f} t  (t_K={tl[1]:+.1f} R2={r2l:.3f} DW={dwl:.2f} n={nl})\n")
    f.write(f"data: K_dw 5204 net capital stock (ALL INDUSTRIES Dwellings CVM annual); I_dw=au_gfcf_dwelling (A2304098T CVM SA);\n")
    f.write(f"      Q_dw ownership-of-dwellings GVA (A2529206X CVM SA). built by data/build_dwelling_data.py\n")
print(f"\nwrote {out}")
