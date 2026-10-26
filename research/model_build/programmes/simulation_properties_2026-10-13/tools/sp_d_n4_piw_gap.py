#!/usr/bin/env python3
"""sp_d_n4_piw_gap.py -- SP.D row N4 Tier 0 (R349, register 1.-1038; audit AUDIT_SP_HISTORY_REAUDIT_2026-10-27.md N4). Offline, no MATLAB.

AU_PIW_GAP's history (auspac/data/build_dbase.m:277-279) is 100*dlog(AU_W) less its SAMPLE MEAN. Its live law (consumption_joint.mod:2597) is
    AU_PIW_GAP = res_AU_PIW_GAP + 100*(diff(log(AU_W)) - diff(AU_PROD_LAB)) - AU_PIBAR
Every input of the law is on dbase_updated.mat (AU_W data, AU_PROD_LAB the supply-block trend identity, AU_PIBAR the anchor history), so the law's
history is computable here with res_AU_PIW_GAP = 0. This script measures CUR (the dbase series) against LAW, and propagates the swap through the
three history constructions that read AU_PIW_GAP (all re-derived here from their code, each reproduced against the dbase first):
  (a) AU_PQ_HAT       prices.m:228-243  (production's var_piQ_hat on observed forcing; a level member of the price PAC companion)
  (b) res_AU_PI_Q_DW  dwelling_deflator.m:16-27 + h2b_dwelling_overlay.m (data minus the law on data lags; the rent leg of AU_PI_AU)
  (c) res_AU_PQ_NM shift through the host's contemporaneous leg au_pq_ulc_sr*AU_PIW_GAP/100 (joint :2588)
  (d) AU_PIQ_PHIL_REP prices.m:268-277 (reporting only)
Output: evidence/sp_d_t0/sp_d_n4_piw_gap.txt and sp_d_n4_piw_gap.csv. Token 'SP.D N4 T0: DONE'.
"""
import json, pathlib, numpy as np, scipy.io as sio

ROOT = pathlib.Path(__file__).resolve().parents[5]
OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_d_t0'; OUT.mkdir(parents=True, exist_ok=True)

d = sio.loadmat(ROOT / 'auspac' / 'data' / 'dbase_updated.mat', squeeze_me=True)
names = [str(n) for n in d['NAMES__']]; D = np.asarray(d['DATA__'], float)
y0, q0 = str(d['INIT__']).split('Q'); k0 = int(y0) * 4 + int(q0) - 1
dates = [f'{(k0 + i) // 4}Q{(k0 + i) % 4 + 1}' for i in range(D.shape[0])]
db = {n: D[:, i] for i, n in enumerate(names)}
J = json.load(open(ROOT / 'auspac' / 'aux' / 'auspac_model_object.json')); P = {p['name']: p['value'] for p in J['param']}
L = []; pr = lambda s='': (L.append(s), print(s))

def st(x, m=None):
    f = np.isfinite(x) if m is None else np.isfinite(x) & m
    return f"n {f.sum():3d}  mean {np.mean(x[f]):+.4f}  sd {np.std(x[f], ddof=1):.4f}  min {np.min(x[f]):+.4f}  max {np.max(x[f]):+.4f}"
def cr(a, b, m=None):
    f = np.isfinite(a) & np.isfinite(b)
    if m is not None: f &= m
    return float(np.corrcoef(a[f], b[f])[0, 1])
T = len(dates); idx = {q: i for i, q in enumerate(dates)}
est = np.array([q >= '1995Q1' for q in dates])          # rangeOLS starts 1995Q1 (prices.m:105)
pre = est & np.array([q < '2020Q1' for q in dates])
xcov = est & ~np.array(['2020Q1' <= q <= '2021Q4' for q in dates])

pr(f"SP.D N4 Tier 0 -- AU_PIW_GAP: current history vs the live law on the same dbase | model-sha1 {J['stamp']['mod_sha1']} | dbase {dates[0]}..{dates[-1]}")
W, PL, PB, CUR = db['AU_W'], db['AU_PROD_LAB'], db['AU_PIBAR'], db['AU_PIW_GAP']
dlw = np.r_[np.nan, 100 * np.diff(np.log(W))]; dpl = np.r_[np.nan, 100 * np.diff(PL)]
LAW = dlw - dpl - PB
# control: CUR is exactly 100*dlog(AU_W) demeaned (build_dbase.m:277-279)
c0 = np.nanmax(np.abs(CUR - (dlw - np.nanmean(dlw))))
pr(f"C0 CUR == 100*dlog(AU_W) - its sample mean (build_dbase.m:277-279): max|diff| {c0:.2e} -> {'PASS' if c0 < 1e-10 else 'FAIL'}")
pr()
pr("components (%/q, whole sample)")
pr(f"  100*dlog AU_W        {st(dlw)}")
pr(f"  100*d AU_PROD_LAB    {st(dpl)}")
pr(f"  AU_PIBAR             {st(PB)}")
pr()
for lab, m in (('whole sample', None), ('estimation 1995Q1+', est), ('1995Q1..2019Q4', pre), ('1995Q1+ ex 2020Q1-2021Q4', xcov)):
    pr(f"[{lab}]")
    pr(f"  CUR  {st(CUR, m)}")
    pr(f"  LAW  {st(LAW, m)}")
    pr(f"  LAW-CUR {st(LAW - CUR, m)}   corr(CUR,LAW) {cr(CUR, LAW, m):.4f}")
pr()
dif = LAW - CUR; f = np.isfinite(dif)
order = np.argsort(-np.abs(np.where(f, dif, 0)))[:6]
pr("largest |LAW - CUR| quarters: " + ", ".join(f"{dates[i]} {dif[i]:+.3f}" for i in order))
pr("largest |CUR| quarters:       " + ", ".join(f"{dates[i]} {CUR[i]:+.3f}" for i in np.argsort(-np.abs(np.nan_to_num(CUR)))[:6]))
pr("largest |LAW| quarters:       " + ", ".join(f"{dates[i]} {LAW[i]:+.3f}" for i in np.argsort(-np.abs(np.nan_to_num(LAW)))[:6]))
# drift: the decomposition of LAW-CUR's mean
pr(f"mean(LAW-CUR) over the whole sample = mean(100 dlogW) - mean(100 dPROD_LAB) - mean(PIBAR) = {np.nanmean(dlw[f]):+.4f} - {np.nanmean(dpl[f]):.4f} - "
   f"{np.nanmean(PB[f]):.4f} = {np.nanmean(dlw[f]) - np.nanmean(dpl[f]) - np.nanmean(PB[f]):+.4f} (direct {np.nanmean(dif):+.4f})")
pr("trend-productivity steps carried by AU_PROD_LAB (100*d, |.| > 1): " + ", ".join(f"{dates[i]} {dpl[i]:+.3f}" for i in range(T) if np.isfinite(dpl[i]) and abs(dpl[i]) > 1))
# trailing windows (where the launch sits)
for w in (4, 8, 12, 20):
    pr(f"  trailing {w:2d}q mean: CUR {np.nanmean(CUR[-w:]):+.4f}  LAW {np.nanmean(LAW[-w:]):+.4f}  (dlogW {np.nanmean(dlw[-w:]):+.4f}, dPROD_LAB {np.nanmean(dpl[-w:]):+.4f}, PIBAR {np.nanmean(PB[-w:]):+.4f})")
pr(f"LAUNCH {dates[-1]}: CUR {CUR[-1]:+.4f}  LAW {LAW[-1]:+.4f}  (the law's value at T+1 with res 0 is what the projection continues from; under CUR the history->law seam at T+1 is a level step of about mean(LAW)-mean(CUR))")
pr()

# ---- (a) AU_PQ_HAT, prices.m:228-243 -----------------------------------------------------------------------------------------------------------
def pqhat(Wp):
    Yp, Ip, Pp, Up, Tp = db['AU_YHAT_NM'], db['AU_I_GAP'], db['AU_PI_GAP'], db['AU_U_GAP'], db['AU_TAU_GST_GAP']
    fin = np.isfinite(Yp) & np.isfinite(Ip) & np.isfinite(Pp) & np.isfinite(Up) & np.isfinite(Wp) & np.isfinite(Tp)
    x = np.full(T, np.nan); i0 = np.where(fin)[0][0]; x[:i0 + 1] = 0
    for t in range(i0 + 1, T):
        x[t] = (P['au_pq_hat_rho'] * x[t - 1] + P['au_pq_hat_y'] * Yp[t - 1] + P['au_pq_hat_i'] * Ip[t - 1] + P['au_pq_hat_pi'] * Pp[t - 1]
                + P['au_pq_hat_u'] / 100 * Up[t - 1] + P['au_pq_hat_w'] * Wp[t - 1] + P['au_pq_hat_gst'] * Tp[t - 1]) if fin[t - 1] else P['au_pq_hat_rho'] * x[t - 1]
    return x
H0 = pqhat(CUR); c1 = np.nanmax(np.abs(H0 - db['AU_PQ_HAT']))
# the law history starts one quarter later than CUR? both start at 1993Q2 (dlog). Feed LAW.
H1 = pqhat(LAW)
pr(f"(a) AU_PQ_HAT (prices.m:228-243). C1 reproduce the dbase series from CUR: max|diff| {c1:.2e} -> {'PASS' if c1 < 1e-9 else 'FAIL'}")
pr(f"    CUR-based {st(H0, est)}")
pr(f"    LAW-based {st(H1, est)}   corr {cr(H0, H1, est):.4f}   launch {H0[-1]:+.4f} -> {H1[-1]:+.4f}")
pr(f"    (AU_PQ_HAT's SS is 0 by construction; a LAW mean of {np.nanmean(LAW[est]):+.4f} feeds a_pQ_w {P['au_pq_hat_w']} / (1-rho {P['au_pq_hat_rho']}) = "
   f"{P['au_pq_hat_w'] / (1 - P['au_pq_hat_rho']) * np.nanmean(LAW[est]):+.4f} of steady-state level into it)")

# ---- (b) dwellings deflator residual (dwelling_deflator.m:16-27, h2b_dwelling_overlay.m) ----------------------------------------------------------
pq_dat = db['AU_PI_Q_DW']           # = 100 dlog defl_dwellings - AU_PIBAR - AU_PITAR_DEV on the overlay range
def res_dw(pw):
    r = np.full(T, np.nan)
    for t in range(1, T):
        if np.isfinite(pw[t]) and np.isfinite(pq_dat[t - 1]):
            r[t] = pq_dat[t] - (P['au_rho_pdw'] * pq_dat[t - 1] + P['au_phi_w_pdw'] * pw[t])
    return r
R0, R1 = res_dw(CUR), res_dw(LAW); rdb = db['res_AU_PI_Q_DW']
m = np.isfinite(R0) & (rdb != 0)
c2 = np.nanmax(np.abs(R0[m] - rdb[m]))
pr(f"(b) res_AU_PI_Q_DW (the dwellings VA deflator less the law). C2 reproduce the dbase residual from CUR: max|diff| {c2:.2e} -> {'PASS' if c2 < 1e-9 else 'FAIL'}")
pr(f"    CUR-based {st(R0, est)}")
pr(f"    LAW-based {st(R1, est)}   (phi_w_pdw {P['au_phi_w_pdw']}: the residual's mean moves by -phi*mean(LAW-CUR))")

# ---- (c) the price host's contemporaneous leg ------------------------------------------------------------------------------------------------------
sh = -P['au_pq_ulc_sr'] * (LAW - CUR) / 100 * 100      # in %/q of the host's dlog*100
pr(f"(c) res_AU_PQ_NM shift through au_pq_ulc_sr*AU_PIW_GAP/100 (au_pq_ulc_sr {P['au_pq_ulc_sr']}), in %/q of non-market VA price growth:")
pr(f"    {st(sh, est)}   (plus the PAC expectation terms via h(AU_PIW_GAP(-1)) {P['h_pac_pq_component2_var_AU_PIW_GAP_lag_1']:+.4f}*au_pq_hat_tw {P['au_pq_hat_tw']} "
   f"and h(AU_PQ_HAT(-1)) {P['h_pac_pq_component2_var_AU_PQ_HAT_lag_1']:+.4f}*au_pq_hat_tw: negligible at au_pq_hat_tw {P['au_pq_hat_tw']})")
pe = P['au_pq_hat_tw'] * (P['h_pac_pq_component2_var_AU_PIW_GAP_lag_1'] * (np.r_[np.nan, LAW[:-1]] - np.r_[np.nan, CUR[:-1]])
                          + P['h_pac_pq_component2_var_AU_PQ_HAT_lag_1'] * (np.r_[np.nan, H1[:-1]] - np.r_[np.nan, H0[:-1]])) * 100
pr(f"    pe_pq_hat contribution change (x100, %/q): {st(pe, est)}")

# ---- (d) AU_PIQ_PHIL_REP (reporting only) -----------------------------------------------------------------------------------------------------------
def phil(Wq):
    Bp, Gp = PB, db['AU_Y_GAP']; fin = np.isfinite(Bp) & np.isfinite(Gp) & np.isfinite(Wq)
    y = np.full(T, np.nan); i0 = np.where(fin)[0][0]; y[:i0 + 1] = Bp[i0]
    for t in range(i0 + 1, T):
        y[t] = (P['au_lambda_yed'] * y[t - 1] + (1 - P['au_lambda_yed']) * Bp[t] + P['au_theta_yed'] * Gp[t - 1] + P['au_gamma_yed_w'] * Wq[t - 1]) if fin[t - 1] else y[t - 1]
    return y
Y0, Y1 = phil(CUR), phil(LAW); c3 = np.nanmax(np.abs(Y0 - db['AU_PIQ_PHIL_REP']))
pr(f"(d) AU_PIQ_PHIL_REP (reporting only). C3 reproduce from CUR: max|diff| {c3:.2e} -> {'PASS' if c3 < 1e-9 else 'FAIL'}; mean {np.nanmean(Y0[est]):+.4f} -> {np.nanmean(Y1[est]):+.4f}")
pr()
# ---- the SP.H7 denominator mismatch: AU_W per EMPLOYEE, AU_PROD_LAB per PERSON EMPLOYED (wages.m:310) ----
if 'AU_N' in db and 'AU_COE' in db:
    esh = db['AU_COE'] / (db['AU_N'] * W)
    desh = np.r_[np.nan, 100 * np.diff(np.log(esh))]
    pr(f"SP.H7 denominator: employee share of employed persons (AU_COE/(AU_N*AU_W)) {esh[np.isfinite(esh)][0]:.4f} -> {esh[np.isfinite(esh)][-1]:.4f}; "
       f"100*dlog share {st(desh, est)} -- 100*dlog(AU_W) per employee runs below per-person by this, and LAW nets per-PERSON productivity")
pr(f"res_AU_PIW_GAP on history: under LAW it is identically 0 by construction (every input is a dbase series); under CUR calibrateresiduals sets it to CUR-LAW, {st(CUR - LAW, est)}")
pr('SP.D N4 T0: DONE')

(OUT / 'sp_d_n4_piw_gap.txt').write_text('\n'.join(L) + '\n')
with open(OUT / 'sp_d_n4_piw_gap.csv', 'w') as fh:
    fh.write('date,AU_PIW_GAP_cur,AU_PIW_GAP_law,dlogW_x100,dPROD_LAB_x100,AU_PIBAR,AU_PQ_HAT_cur,AU_PQ_HAT_law,res_AU_PI_Q_DW_cur,res_AU_PI_Q_DW_law\n')
    for i, q in enumerate(dates):
        fh.write(','.join([q] + [f'{v[i]:.6f}' if np.isfinite(v[i]) else '' for v in (CUR, LAW, dlw, dpl, PB, H0, H1, R0, R1)]) + '\n')
