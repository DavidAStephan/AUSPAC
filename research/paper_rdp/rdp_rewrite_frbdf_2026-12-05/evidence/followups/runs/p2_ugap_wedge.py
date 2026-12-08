#!/usr/bin/env python3
"""p2_ugap_wedge.py -- PART 2: trace the unemployment-identity residual res_AU_U_GAP over the whole history.

READ-ONLY. Reads auspac/data/dbase_updated.mat (the database auspac_baseline inverts), data/labour_macro_series.csv (the LFS labour force,
unemployment and participation rates the history is built from, quarterly means of ABS 6202) and the ABS 6202 workbook
(data/abs_rba/abs_6202_labour_force.xlsx, employed total SA A84423043C, quarterly mean).

The identity (auspac/model/consumption_joint.mod:3491, with :3575 and :3476 substituted):
    U_GAP = 100(1-UBAR/100)(1 - exp(N_LEVEL - phi*LFP_GAP)) + res,   N_LEVEL = log N - NSUP_L - log(1-UBAR/100)
 => U_id = UBAR + U_GAP - res = 100 - 100 * N / exp(NSUP_L + phi*LFP_GAP)              (UBAR cancels EXACTLY)
The data (auspac/data/build_dbase.m:526, :871):  NSUP_L + LFP_GAP = log(LF/1000)       (the labour force, millions)
    U_obs = U_ABS (quarterly mean of the monthly rate)
So, EXACTLY,  res = U_obs - U_id = P + E + J  with
    P = 100 (N/LF) [exp((1-phi) LFP_GAP) - 1]         the participation half-weight (phi = 0.5 counts half the participation gap)
    E = 100 (N - N_lfs) / LF                           employment: the model's AU_N (manual panel au_employment) vs LFS employed (6202)
    J = U_obs - 100 (1 - N_lfs/LF)                     mean-of-ratios vs ratio-of-means (quarterly averaging), and LF/U/E rounding
and LF itself is reconstructed from the dbase as exp(NSUP_L + LFP_GAP) and checked against the CSV.
Also: AR(1) persistence (OLS) of res and of the hours-per-worker and participation gap-law residuals (:3578, :3581).
Writes p2_ugap_wedge_report.txt and p2_ugap_wedge_history.csv. Token: P2 WEDGE: DONE.
"""
import os, sys, csv, math, datetime as dt
import numpy as np, scipy.io as sio

REPO = '/Users/davidstephan/Documents/AUSPAC'
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'p2_ugap_wedge_report.txt')
OUTC = os.path.join(HERE, 'p2_ugap_wedge_history.csv')
lines = []
def say(s=''):
    print(s); lines.append(s)

# ---------------------------------------------------------------- the dbase
m = sio.loadmat(os.path.join(REPO, 'auspac/data/dbase_updated.mat'))
names = [n[0][0] for n in m['NAMES__']]
D = m['DATA__']
init = m['INIT__'][0]; y0, q0 = int(init[:4]), int(init[5])
nobs = D.shape[0]
qs = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(nobs)]
lab = [f'{y}Q{q}' for y, q in qs]
def s(n):
    return D[:, names.index(n)].astype(float)

# parameters from the compiled model (model_facts.py, f6c35d675e6f): au_phi_lfp 0.5, au_rho_lfp 0.85, au_alpha_lfp_u -0.15,
# au_rho_h 0.8228272249087972, au_alpha_h_y 0.09126630135298068, au_lambda_h 0.1 -- READ from the joint, asserted below
J = open(os.path.join(REPO, 'auspac/model/consumption_joint.mod')).read()
import re
def par(n):
    h = re.findall(r'^\s*' + re.escape(n) + r'\s*=\s*([-+0-9.eE]+)\s*;', J, re.M)
    assert len(h) == 1, n
    return float(h[0])
phi, rho_lfp, a_lfp, rho_h, a_hy, lam_h = (par('au_phi_lfp'), par('au_rho_lfp'), par('au_alpha_lfp_u'), par('au_rho_h'),
                                           par('au_alpha_h_y'), par('au_lambda_h'))
say('# PART 2: the unemployment-identity residual over the whole history (p2_ugap_wedge.py; read-only)')
say(f'# parameters read from auspac/model/consumption_joint.mod: au_phi_lfp {phi}, au_rho_lfp {rho_lfp}, au_alpha_lfp_u {a_lfp}, '
    f'au_rho_h {rho_h:.6f}, au_alpha_h_y {a_hy:.6f}, au_lambda_h {lam_h}')

U, Uobs, UBAR, UGAP = s('AU_U'), s('AU_U_OBS'), s('AU_UBAR'), s('AU_U_GAP')
N, NSUP, NSTAR, G, NLEV = s('AU_N'), s('AU_NSUP_L'), s('AU_NSTAR_L'), s('AU_LFP_GAP'), s('AU_N_LEVEL')
RES_DB = s('res_AU_U_GAP')
HG, YG = s('AU_H_GAP'), s('AU_Y_GAP')
NM, NNMK, NAG, NMKT = s('AU_N_M'), s('AU_N_NMK'), s('AU_N_AG'), s('AU_N_MKT')

# the identity's residual recomputed from its own definition (:3491)
Gfun = 100 * (1 - UBAR / 100) * (1 - np.exp(NLEV - phi * G))
RES = UGAP - Gfun
ok = np.isfinite(RES)
say(f'\n## 0. Checks on the dbase ({lab[0]}..{lab[-1]}, {nobs} quarters; identity finite on {ok.sum()} quarters, {lab[np.argmax(ok)]}..{lab[len(ok)-1-np.argmax(ok[::-1])]})')
say(f'  recomputed residual vs the dbase res_AU_U_GAP (supply.m:280): max|d| {np.nanmax(np.abs(RES[ok] - RES_DB[ok])):.3e}')
say(f'  AU_U == AU_U_OBS on history: max|d| {np.nanmax(np.abs(U[ok] - Uobs[ok])):.3e};  AU_U_GAP == AU_U_OBS - AU_UBAR: max|d| {np.nanmax(np.abs(UGAP[ok] - (Uobs[ok] - UBAR[ok]))):.3e}')
say(f'  AU_N == N_MKT + N_M + N_NMK + N_AG: max|d| {np.nanmax(np.abs(N[ok] - (NMKT + NM + NNMK + NAG)[ok])):.3e}  (build_dbase.m:1686-1689, the industry split is shares of AU_N)')
say(f'  AU_NSTAR_L == AU_NSUP_L + log(1-UBAR/100): max|d| {np.nanmax(np.abs(NSTAR[ok] - (NSUP[ok] + np.log(1 - UBAR[ok] / 100)))):.3e}')
Uid = 100 - 100 * N / np.exp(NSUP + phi * G)
say(f'  UBAR cancels: U_obs - (100 - 100 N/exp(NSUP+phi*LFP_GAP)) vs res: max|d| {np.nanmax(np.abs((Uobs - Uid)[ok] - RES[ok])):.3e}')

# ---------------------------------------------------------------- the LFS (data/labour_macro_series.csv; the same file build_dbase reads, :490)
LF_csv, U_csv, PR_csv = {}, {}, {}
for r in csv.DictReader(open(os.path.join(REPO, 'data/labour_macro_series.csv'))):
    d = dt.date.fromisoformat(r['date']); k = f'{d.year}Q{(d.month - 1) // 3 + 1}'
    try:
        LF_csv[k] = float(r['labour_force_000_sa']) / 1000; U_csv[k] = float(r['unemployment_rate_sa']); PR_csv[k] = float(r['participation_rate_sa'])
    except ValueError:
        pass
LF = np.array([LF_csv.get(k, np.nan) for k in lab])
Ucsv = np.array([U_csv.get(k, np.nan) for k in lab])
LF_db = np.exp(NSUP + G)
say(f'  LF from the dbase, exp(NSUP_L + LFP_GAP), vs the CSV labour force (millions): max relative |d| {np.nanmax(np.abs(LF_db[ok] / LF[ok] - 1)):.3e}')
say(f'  U_obs vs the CSV unemployment rate: max|d| {np.nanmax(np.abs(Uobs[ok] - Ucsv[ok])):.3e}')

# LFS employed total SA, quarterly mean, from the 6202 workbook (the same series and averaging as build_labour_macro_series.py)
import openpyxl
wb = openpyxl.load_workbook(os.path.join(REPO, 'data/abs_rba/abs_6202_labour_force.xlsx'), read_only=True, data_only=True)
ws = wb['Data1']; rows = list(ws.iter_rows(values_only=True))
hdr_row = [i for i, r in enumerate(rows[:12]) if r and 'Series ID' in [str(x) for x in r]]
assert hdr_row, 'no Series ID row'
ids = [str(x) for x in rows[hdr_row[0]]]
ce = ids.index('A84423043C')
mon = {}
for r in rows[hdr_row[0] + 1:]:
    if isinstance(r[0], (dt.datetime, dt.date)) and r[ce] is not None:
        d = r[0]; mon[(d.year, d.month)] = float(r[ce])
qm = {}
for (y, mth), v in mon.items():
    qm.setdefault(f'{y}Q{(mth - 1) // 3 + 1}', []).append(v)
Nlfs = np.array([np.mean(qm[k]) / 1000 if k in qm and len(qm[k]) == 3 else np.nan for k in lab])
say(f'  LFS employed (6202 A84423043C, quarterly mean of the workbook vintage) covers {np.isfinite(Nlfs).sum()} of the dbase quarters')

# ---------------------------------------------------------------- the exact decomposition
P = 100 * (N / LF_db) * (np.exp((1 - phi) * G) - 1)
E = 100 * (N - Nlfs) / LF_db
Jt = Uobs - 100 * (1 - Nlfs / LF_db)
tot = P + E + Jt
okd = ok & np.isfinite(tot)
say(f'\n## 1. Exact decomposition res = P + E + J ({okd.sum()} quarters); max|res - (P+E+J)| {np.nanmax(np.abs(RES[okd] - tot[okd])):.3e}')
say('  P = 100 (N/LF)[exp((1-phi) LFP_GAP) - 1]   the identity counts phi = 0.5 of the participation gap; the data''s LF counts all of it')
say('  E = 100 (N - N_LFS)/LF                       the model''s employment AU_N (manual panel au_employment) vs LFS employed (6202, current vintage)')
say('  J = U_obs - 100 (1 - N_LFS/LF)              quarterly averaging of the monthly rate vs the ratio of quarterly means')
def stats(x, msk):
    x = x[msk]; return f'mean {np.mean(x):+.4f} sd {np.std(x, ddof=1):.4f} min {np.min(x):+.4f} max {np.max(x):+.4f}'
for nm_, x in [('res', RES), ('P', P), ('E', E), ('J', Jt)]:
    say(f'  {nm_:4s} {stats(x, okd)}')
vr = np.var(RES[okd]); cP = np.cov(RES[okd], P[okd])[0, 1] / vr; cE = np.cov(RES[okd], E[okd])[0, 1] / vr; cJ = np.cov(RES[okd], Jt[okd])[0, 1] / vr
say(f'  variance shares (cov(res, part)/var(res), sum to 1): P {cP:.3f}  E {cE:.3f}  J {cJ:.3f}')
say(f'  corr(res, P) {np.corrcoef(RES[okd], P[okd])[0, 1]:.4f}; corr(res, LFP_GAP) {np.corrcoef(RES[okd], G[okd])[0, 1]:.4f}')
# what phi would make the residual mean-zero / minimise its variance, on the data's own definitions (diagnostic only)
def res_at(ph):
    return Uobs - (100 - 100 * N / np.exp(NSUP + ph * G))
say('  the residual at other phi (diagnostic; the identity with phi = 1 is the LFS accounting u = 1 - N/LF):')
for ph in [0.0, 0.5, 0.75, 1.0]:
    r_ = res_at(ph); say(f'    phi {ph:4.2f}: {stats(r_, okd)}')

say('\n## 2. By year (annual means, pp)')
say(f'  {"year":6s} {"U_obs":>7s} {"U_id":>7s} {"res":>8s} {"P":>8s} {"E":>8s} {"J":>8s} {"LFP_GAP%":>9s} {"N-N_LFS(000)":>13s}')
years = sorted(set(y for (y, q), o in zip(qs, okd) if o))
for y in years:
    msk = np.array([(yy == y) for (yy, q) in qs]) & okd
    say(f'  {y:<6d} {np.mean(Uobs[msk]):7.3f} {np.mean(Uid[msk]):7.3f} {np.mean(RES[msk]):+8.4f} {np.mean(P[msk]):+8.4f} {np.mean(E[msk]):+8.4f} '
        f'{np.mean(Jt[msk]):+8.4f} {100*np.mean(G[msk]):+9.3f} {1000*np.mean((N - Nlfs)[msk]):+13.1f}')
say('\n  the last 8 quarters:')
say(f'  {"quarter":8s} {"res":>8s} {"P":>8s} {"E":>8s} {"J":>8s} {"LFP_GAP%":>9s} {"N(m)":>9s} {"N_LFS(m)":>9s}')
idx = np.where(okd)[0][-8:]
for i in idx:
    say(f'  {lab[i]:8s} {RES[i]:+8.4f} {P[i]:+8.4f} {E[i]:+8.4f} {Jt[i]:+8.4f} {100*G[i]:+9.4f} {N[i]:9.5f} {Nlfs[i]:9.5f}')

# ---------------------------------------------------------------- 3. persistence (OLS AR(1) with a constant) of the three launch residuals
def ar1(x, msk, label):
    x = np.where(msk, x, np.nan); y1 = x[1:]; y0 = x[:-1]; k = np.isfinite(y1) & np.isfinite(y0)
    X = np.column_stack([np.ones(k.sum()), y0[k]]); b, *_ = np.linalg.lstsq(X, y1[k], rcond=None)
    e = y1[k] - X @ b; s2 = e @ e / (k.sum() - 2); se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    # and without a constant (the add-factor form: x_h = rho^h x_0)
    b0 = (y0[k] @ y1[k]) / (y0[k] @ y0[k]); e0 = y1[k] - b0 * y0[k]; se0 = math.sqrt((e0 @ e0) / (k.sum() - 1) / (y0[k] @ y0[k]))
    hl = math.log(0.5) / math.log(b0) if 0 < b0 < 1 else float('nan')
    say(f'  {label:44s} T {k.sum():3d}  rho {b[1]:+.4f} (s.e. {se[1]:.4f}), const {b[0]:+.5f}  |  no constant: rho {b0:+.4f} (s.e. {se0:.4f}), half-life {hl:.1f} q')
    return b0, se0, b[1], se[1]
# law residuals on history (the projection's 'rebase' convention sets them to zero from Q1, auspac_baseline.m:157-158)
LFPres = np.full(nobs, np.nan); LFPres[1:] = G[1:] - rho_lfp * G[:-1] - a_lfp * UGAP[:-1] / 100
HGres = np.full(nobs, np.nan); HGres[1:] = HG[1:] - rho_h * HG[:-1] - a_hy * YG[1:] + lam_h * HG[:-1]   # AU_H_STAR_GAP = 0 on history
covid = np.array([(y == 2020) or (y == 2021) for (y, q) in qs])
say('\n## 3. Persistence: OLS AR(1) on history (the add-factor decay a Part-3 hold would use)')
okr = okd.copy()
out_ar = {}
out_ar['ugap_full'] = ar1(RES, okr, 'u-gap identity residual, full sample')
out_ar['ugap_xcov'] = ar1(RES, okr & ~covid, 'u-gap identity residual, ex 2020-21')
s2010 = np.array([y >= 2010 for (y, q) in qs])
out_ar['ugap_2010'] = ar1(RES, okr & s2010, 'u-gap identity residual, 2010 on')
out_ar['P'] = ar1(P, okr, '  its participation part P, full sample')
out_ar['E'] = ar1(E, okr, '  its employment part E, full sample')
out_ar['lfpgap'] = ar1(G, okr, 'LFP_GAP itself (data), full sample')
okl = np.isfinite(LFPres) & ok
out_ar['lfp'] = ar1(LFPres, okl, 'participation gap-law residual (:3578), full')
out_ar['lfp_x'] = ar1(LFPres, okl & ~covid, 'participation gap-law residual, ex 2020-21')
okh = np.isfinite(HGres) & ok
out_ar['hg'] = ar1(HGres, okh, 'hours-per-worker gap-law residual (:3581), full')
out_ar['hg_x'] = ar1(HGres, okh & ~covid, 'hours-per-worker gap-law residual, ex 2020-21')
say(f'  launch values ({lab[idx[-1]]}): u-gap residual {RES[idx[-1]]:+.6f} pp; LFP law residual {LFPres[idx[-1]]:+.6f}; H_GAP law residual {HGres[idx[-1]]:+.6f}')
say(f'  (Run A measured +0.229694, +0.000903331, +0.00333494 on the inverted history)')

with open(OUTC, 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['quarter', 'U_obs', 'U_id', 'res', 'P', 'E', 'J', 'LFP_GAP', 'N', 'N_LFS', 'LF', 'UBAR', 'lfp_law_res', 'hgap_law_res'])
    for i in range(nobs):
        if okd[i]:
            w.writerow([lab[i]] + [f'{v:.8g}' for v in (Uobs[i], Uid[i], RES[i], P[i], E[i], Jt[i], G[i], N[i], Nlfs[i], LF_db[i], UBAR[i], LFPres[i], HGres[i])])
say('\nP2 WEDGE: DONE')
open(OUT, 'w').write('\n'.join(lines) + '\n')
