#!/usr/bin/env python3
"""sp_n1_t0.py -- row SP.N1 (R351, register 1.-1042) TIER 0: the five sector gaps on the MEASURED sector cycle. MATLAB-free, read-only.
Usage: sp_n1_t0.py <repo>   (stdout; the caller tees into evidence/sp_n1_t0/t0.txt; also writes evidence/sp_n1_t0/t0_series.csv)

Reads auspac/data/dbase_updated.mat (the record's history, written by the last pilot) and the LIVE parameter values from the assignment lines of
auspac/model/consumption_joint.mod (model_facts.py is STALE against the live blob after batch SP.D; nothing here reads the stale object).

 C0  the record reproduced from the dbase alone, to 1e-12:
       (a) the add-factors: AU_QADJ_k = log AU_Q_k - (capacity_k + gap_k)   (build_sector_layer.m:24-28, joint :3248-3263)
       (b) the gap laws on history: AU_QM_GAP (joint :2810, no residual), AU_YHAT_NMK_GAP (:3104), AU_YHAT_DW_GAP (:3107) with their residual = 0,
           AU_YHAT_AG_GAP == 0; the shock-state identities AU_EPS_NMK, AU_NMKS, AU_DWS == 0 (:3014, :3221, :3218)
       (c) the adding-up: AU_YER - AU_TLS - AU_SD - sum_k AU_Q_k == 0 and AU_Q_WEDGE == AU_TLS + AU_SD   (joint :3251, :3266)
 T1  the decomposition D_k = log AU_Q_k - capacity_k = gap_k + AU_QADJ_k (record) and the candidate split D_k = trend_k + cycle_k under four trend
     definitions (constant, linear, HP 1600, HP 1e5); the candidate gap = cycle_k (NM in the identity's weighted units, w_qn_nm * cycle).
     Reported: sd, corr with the record's gap, launch value (2026Q2) and 12-q launch-window mean, the add-factor's sd before / after and the sd of
     its quarterly change before / after (the "cycle content" left in the add-factor), the implied gap-law residual (sd, mean, AR1).
 T2  launch arithmetic (the gaps' changes at the launch quarter, through the LIVE coefficients only, nothing re-estimated):
       the change in every pe_* term at Q1 (h * gap(T)), incl. the AU_YHAT_NM history change through AU_IV_M / AU_IV_AG / the rent leg;
       the direct AU_YHAT_NM_DEM legs (employment, prices, imports) and the MUP offset for the market add-factor (auspac_baseline.m:1037);
       the host-residual carry (12-q trailing mean, res_carry='hosts') under fixed coefficients: net Q1 change = d(term)(T) - mean_12q d(term).
"""
import sys, re, csv, numpy as np, pandas as pd, scipy.io as sio
from scipy import sparse
from scipy.sparse.linalg import spsolve

repo = sys.argv[1] if len(sys.argv) > 1 else '.'
d = sio.loadmat(repo + '/auspac/data/dbase_updated.mat')
names = [str(x[0]) for x in d['NAMES__'].ravel()]
D = d['DATA__'].astype(float)
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q')
T = len(dates)
S = lambda v: D[:, names.index(v)].copy()
mod = open(repo + '/auspac/model/consumption_joint.mod').read()
def P(nm):
    m = re.search(r'(?m)^' + re.escape(nm) + r' = ([-+0-9.eE]+);', mod)
    assert m, 'parameter %s not assigned in consumption_joint.mod' % nm
    return float(m.group(1))
lag = lambda x, k=1: np.r_[np.full(k, np.nan), x[:-k]]
def hp(y, lam):
    ok = np.isfinite(y); x = y[ok]; n = len(x)
    e = np.ones(n); Dm = sparse.diags([e[:-2], -2 * e[:-2], e[:-2]], [0, 1, 2], shape=(n - 2, n))
    tr = spsolve((sparse.eye(n) + lam * Dm.T @ Dm).tocsc(), x)
    out = np.full(len(y), np.nan); out[ok] = tr; return out
def lin(y):
    ok = np.isfinite(y); t = np.arange(len(y)); b = np.polyfit(t[ok], y[ok], 1)
    out = np.full(len(y), np.nan); out[ok] = np.polyval(b, t[ok]); return out
def const(y):
    out = np.full(len(y), np.nan); out[np.isfinite(y)] = np.nanmean(y); return out
def ar1(x):
    ok = np.isfinite(x) & np.isfinite(lag(x)); return np.corrcoef(x[ok], lag(x)[ok])[0, 1]
def corr(a, b):
    ok = np.isfinite(a) & np.isfinite(b)
    return np.nan if np.nanstd(b[ok]) < 1e-14 else np.corrcoef(a[ok], b[ok])[0, 1]
W = 12  # auspac_baseline res_window / the N1.6c launch window
wm = lambda x: np.nanmean(x[-W:])

import subprocess
blob = subprocess.run(['git', '-C', repo, 'hash-object', repo + '/auspac/model/consumption_joint.mod'], capture_output=True, text=True).stdout.strip()
print('SP.N1 TIER 0 | consumption_joint.mod blob %s | dbase %d q %s..%s | launch %s' % (blob, T, dates[0], dates[-1], dates[-1]))

# ------------------------------------------------------------------ parameters (live .mod)
w_nm, w_nmk, w_m, w_ag = P('au_w_qn_nm'), P('au_w_qn_nmk'), P('au_w_qn_m'), P('au_w_qn_ag')
xl, kqh = P('au_x_qm_leff'), P('au_kappa_qh')
rho_qm, psi_wd, psi_qm = P('au_rho_qm'), P('au_psi_qm_wd'), P('au_psi_qm')
rho_nmk, b_nmk_c, b_nmk_x = P('au_rho_nmk'), P('au_beta_nmk_c'), P('au_beta_nmk_xed')
rho_dw, b_dw_c, rho_ag = P('au_rho_dw'), P('au_beta_dw_c'), P('au_rho_ag')
print('live: w_qn nm %.4f nmk %.4f m %.4f ag %.4f | x_qm_leff %.2f kappa_qh %g | rho qm %.4f nmk %.4f dw %.4f ag %.4f | psi_qm %g psi_qm_wd %.4f | '
      'beta nmk_c %.3f nmk_xed %.3f dw_c %.3f' % (w_nm, w_nmk, w_m, w_ag, xl, kqh, rho_qm, rho_nmk, rho_dw, rho_ag, psi_qm, psi_wd, b_nmk_c, b_nmk_x, b_dw_c))

# ------------------------------------------------------------------ record series
Q = {k: S('AU_Q_' + k) for k in ('M', 'NM', 'NMK', 'DW', 'AG')}
QADJ = {k: S('AU_QADJ_' + k) for k in Q}
QMG, YNMD, NMK, DW, AG = S('AU_QM_GAP'), S('AU_YHAT_NM_DEM'), S('AU_YHAT_NMK_GAP'), S('AU_YHAT_DW_GAP'), S('AU_YHAT_AG_GAP')
ELS, QMT, QNC, QNNM, QNMKL, QNNMK = S('AU_ELS_L'), S('AU_QM_TREND'), S('AU_QNM_CYC'), S('AU_QN_NM_L'), S('AU_Q_NMK_L'), S('AU_QN_NMK_L')
KDW, YUS, YNMKD = S('AU_KDW_L'), S('AU_YHAT_US'), S('AU_YHAT_NMK_DEM')
cap = {'M': QNC + QMT + xl * (ELS - QMT), 'NM': QNNM, 'NMK': QNNMK, 'DW': kqh * lag(KDW) + (1 - kqh) * ELS, 'AG': ELS}
gap_rec = {'M': QMG, 'NM': YNMD / w_nm, 'NMK': YNMKD / w_nmk, 'DW': DW, 'AG': AG}   # the gap INSIDE each output identity (NMK: AU_YHAT_NMK_DEM)

# ------------------------------------------------------------------ C0
print('\n== C0  the record from the dbase alone')
ok_all = True
law_inside = {'M': cap['M'] + QMG, 'NM': QNNM + YNMD / w_nm, 'NMK': QNMKL, 'DW': cap['DW'] + DW, 'AG': ELS + AG}
for k in Q:
    e = np.log(Q[k]) - law_inside[k] - QADJ[k]; m = np.isfinite(e); mx = np.max(np.abs(e[m]))
    ok_all &= mx < 1e-12
    print('  C0a AU_QADJ_%-3s = log AU_Q_%s - law: max|diff| %.2e over %d q  sd(QADJ) %.4f  sd(dQADJ) %.4f  launch %+.4f' % (
        k, k, mx, m.sum(), np.nanstd(QADJ[k]), np.nanstd(np.diff(QADJ[k])), QADJ[k][-1]))
e = np.abs(QNMKL - (QNNMK + YNMKD / w_nmk)); print('  C0a AU_Q_NMK_L = AU_QN_NMK_L + AU_YHAT_NMK_DEM/w (joint :3023): max %.2e' % np.nanmax(e)); ok_all &= np.nanmax(e) < 1e-12
yus = np.nan_to_num(YUS)
r_qm = QMG - rho_qm * lag(QMG) - psi_wd * lag(yus) / 100
r_nmk = NMK - rho_nmk * lag(NMK) - b_nmk_x * yus / 100 - b_nmk_c * lag(YNMD)
r_dw = DW - rho_dw * lag(DW) - b_dw_c * lag(YNMD)
for lab, r in (('AU_QM_GAP law (:2810, NO residual term)', r_qm), ('AU_YHAT_NMK_GAP law residual (:3104)', r_nmk), ('AU_YHAT_DW_GAP law residual (:3107)', r_dw)):
    m = np.isfinite(r); print('  C0b %-44s max|res| %.2e over %d q' % (lab, np.max(np.abs(r[m])), m.sum())); ok_all &= np.max(np.abs(r[m])) < 1e-12
for v in ('AU_YHAT_AG_GAP', 'AU_EPS_NMK', 'AU_NMKS', 'AU_DWS', 'AU_C_RDEV', 'AU_EPS_Q'):
    x = S(v); print('  C0b %-44s max|x| %.2e (zero on history)' % (v, np.nanmax(np.abs(x)))); ok_all &= np.nanmax(np.abs(x)) < 1e-12
YER, TLS, SD, WEDGE = S('AU_YER'), S('AU_TLS'), S('AU_SD'), S('AU_Q_WEDGE')
add = YER - TLS - SD - sum(Q.values()); m = np.isfinite(add)
print('  C0c adding-up YER - TLS - SD - sum Q (joint :3251): max|.|/YER %.2e over %d q; |WEDGE - TLS - SD| max %.2e' % (
    np.max(np.abs(add[m] / YER[m])), m.sum(), np.nanmax(np.abs(WEDGE - TLS - SD))))
ok_all &= np.max(np.abs(add[m] / YER[m])) < 1e-12
print('  C0 %s' % ('PASS' if ok_all else 'STOP'))

# ------------------------------------------------------------------ T1
print('\n== T1  D_k = log AU_Q_k - capacity_k = gap_k + AU_QADJ_k, split into trend (-> add-factor) + cycle (-> gap)')
print('  capacity: M = AU_QNM_CYC + AU_QM_TREND + x_leff(ELS - QM_TREND); NM = AU_QN_NM_L; NMK = AU_QN_NMK_L; DW = kappa_qh AU_KDW_L(-1) + (1-kappa_qh) ELS; AG = ELS')
print('  (NMK: the identity carries AU_YHAT_NMK_DEM/w_nmk, NOT the state AU_YHAT_NMK_GAP; both are compared below)')
TR = {'const': const, 'linear': lin, 'HP1600': lambda y: hp(y, 1600.0), 'HP1e5': lambda y: hp(y, 1e5)}
out = {}
rows = []
YG = S('AU_Y_GAP')
for k in ('M', 'NM', 'NMK', 'DW', 'AG'):
    Dk = np.log(Q[k]) - cap[k]
    rec = gap_rec[k]
    print('\n  --- %s: D sd %.4f, D trend slope (linear) %+.4f %%/q, D launch %+.4f; record gap sd %.4f launch %+.5f (12q mean %+.5f); record QADJ sd %.4f, sd(dQADJ) %.4f' % (
        k, np.nanstd(Dk), 100 * np.polyfit(np.arange(T)[np.isfinite(Dk)], Dk[np.isfinite(Dk)], 1)[0], Dk[-1], np.nanstd(rec), rec[-1], wm(rec),
        np.nanstd(QADJ[k]), np.nanstd(np.diff(QADJ[k]))))
    vf = np.nanvar(rec) / np.nanvar(Dk - const(Dk))
    print('      record: the gap carries %.1f %% of var(D - mean D); corr(record gap, D - mean) %.3f; corr(record gap, D - HP1600 trend) %.3f' % (
        100 * vf, corr(rec, Dk - const(Dk)), corr(rec, Dk - hp(Dk, 1600.0))))
    for tn, f in list(TR.items()) + [('HPq', None)]:
        if f is None:   # production's estimation object: the HP1600 cycle of log sector VA alone (no capacity netted)
            lq = np.log(Q[k]); cyc = lq - hp(lq, 1600.0)
        else:
            tr = f(Dk); cyc = Dk - tr
        qadj_new = QADJ[k] + (rec - cyc)          # = log Q - law with the new gap: the add-factor after
        out[(k, tn)] = cyc
        extra = ''
        if k == 'M':
            res = cyc - rho_qm * lag(cyc) - psi_wd * lag(yus) / 100
        elif k == 'DW':
            res = cyc - rho_dw * lag(cyc) - b_dw_c * lag(w_nm * out.get(('NM', tn), YNMD / w_nm))
        elif k == 'AG':
            res = cyc - rho_ag * lag(cyc)
        elif k == 'NMK':
            res = cyc - rho_nmk * lag(cyc) - b_nmk_x * yus / 100 - b_nmk_c * lag(w_nm * out.get(('NM', tn), YNMD / w_nm))
            extra = ' | corr(cycle, AU_YHAT_NMK_GAP state) %+.3f' % corr(cyc, NMK)
        else:
            res = np.full(T, np.nan)
            extra = ' | weighted w*cyc: launch %+.5f, 12q mean %+.5f (AU_Y_GAP 12q mean %+.5f, launch %+.5f)' % (w_nm * cyc[-1], wm(w_nm * cyc), wm(YG), YG[-1])
        rs = '' if k == 'NM' else ' | law residual sd %.4f mean %+.5f AR1 %+.2f' % (np.nanstd(res), np.nanmean(res), ar1(res))
        print('      %-7s gap sd %.4f corr(rec) %+.3f launch %+.5f (d %+.5f) 12q %+.5f | QADJ after: sd %.4f sd(dQADJ) %.4f launch %+.4f (d %+.5f)%s%s' % (
            tn, np.nanstd(cyc), corr(cyc, rec), cyc[-1], cyc[-1] - rec[-1], wm(cyc), np.nanstd(qadj_new), np.nanstd(np.diff(qadj_new)), qadj_new[-1],
            qadj_new[-1] - QADJ[k][-1], rs, extra))
        rows.append((k, tn, np.nanstd(cyc), corr(cyc, rec), cyc[-1], cyc[-1] - rec[-1], np.nanstd(qadj_new), np.nanstd(np.diff(qadj_new)),
                     np.nanstd(res) if k != 'NM' else np.nan, ar1(res) if k != 'NM' else np.nan))
# the N1.6c launch-normalised variant of the market gap (the record's own normalisation applied to the data-implied gap)
Dnm = np.log(Q['NM']) - QNNM
for tn in ('const', 'linear', 'HP1600', 'HPq'):
    cyc = out[('NM', tn)]; sh = wm(YG) - wm(w_nm * cyc); c2 = cyc + sh / w_nm
    print('\n  NM %s, N1.6c launch-window normalised (12q mean of w*gap = AU_Y_GAP 12q mean): shift %+.5f, launch w*gap %+.5f vs record %+.5f; '
          'corr(rec) %+.3f' % (tn, sh, w_nm * c2[-1], YNMD[-1], corr(c2, YNMD / w_nm)))
    out[('NM', tn + '_n16c')] = c2

pd.DataFrame({'date': dates.astype(str), **{'D_' + k: np.log(Q[k]) - cap[k] for k in Q}, **{'rec_' + k: gap_rec[k] for k in Q},
              **{'%s_%s' % (k, tn): v for (k, tn), v in out.items()}}).to_csv(repo + '/research/model_build/programmes/simulation_properties_2026-10-13/evidence/sp_n1_t0/t0_series.csv', index=False, float_format='%.8g')

# ------------------------------------------------------------------ T2  launch arithmetic
print('\n== T2  launch arithmetic, coefficients held (nothing re-estimated). HP1600_n16c = every gap the HP1600 cycle of log Q_k - capacity_k, the market gap re-normalised as N1.6c (THE PROPOSAL); HPq_n16c = the same on log Q_k alone (production\'s estimation object, the alternative arm); HP1600 = no N1.6c re-normalisation; linear beside.')
hv = lambda comp, var: P('h_pac_%s_var_%s_lag_1' % (comp, var))
PE = [('consumption', 'component1', 'pe_ocor', 1.0), ('consumption', 'component2', 'pe_i_gap', P('au_c_tw_i')), ('consumption', 'component3', 'pe_pi_gap', P('au_c_tw_pi')),
      ('consumption', 'component4', 'pe_yh', P('au_c_tw_yh')), ('consumption', 'component5', 'pe_c_tau', P('au_c_tw_tau')),
      ('binv', 'component1', 'pe_ibnm_o', 1.0), ('binv', 'component2', 'pe_ibhat', P('au_binv_hat_w')),
      ('ih', 'component1', 'pe_ih_o', 1.0), ('ih', 'component2', 'pe_ih_hat', P('au_ih_hat_w')),
      ('l', 'component1', 'pe_l_o', 1.0), ('l', 'component2', 'pe_l_hat', P('au_l_hat_w')),
      ('pq', 'component1', 'pe_pq_o', 1.0), ('pq', 'component2', 'pe_pq_hat', P('au_pq_hat_tw'))]
# AU_YHAT_NM history change through its live law (:3128, :3125): IV_M, IV_AG and the rent leg of AU_DLN_C (:2228)
nf_m = P('au_chi_ivm') * (w_m - P('au_mn_xres_c') * P('au_w_x_res') * P('au_w_x') * P('au_eta_xm') * P('au_chi_xsup'))
nf_ag = P('au_chi_ivag') * (w_ag - P('au_w_x_ag_val') * P('au_w_x') * P('au_eta_xag') * P('au_chi_xag') * P('au_ag_xag_c'))
rent = P('au_chi_csup') * P('au_s_crent') * P('au_ldsh_c'); rho_ynm = P('au_rho_ynm')
ihy, ihr = P('au_ih_hat_y'), P('au_ih_hat_rho')
bcm, bcnm, bcag, bcnmk, bcdw = P('bc_w_qn_m'), P('bc_w_qn_nm'), P('bc_w_qn_ag'), P('bc_w_qn_nmk'), P('bc_w_qn_dw')
print('  coefficients: IV_M net factor %.4f, IV_AG net factor %.4f, rent leg chi_csup*s_crent*ldsh_c %.4f, rho_ynm %.2f; IH_HAT rho %.3f y %.3f' % (nf_m, nf_ag, rent, rho_ynm, ihr, ihy))
def d0(x):
    return np.nan_to_num(x)
for tn in ('HP1600_n16c', 'HPq_n16c', 'HP1600', 'linear'):
    tb = tn.replace('_n16c', '')
    dM = d0(out[('M', tb)] - QMG); dDW = d0(out[('DW', tb)] - DW); dAG = d0(out[('AG', tb)] - AG); dNMDw = d0(w_nm * out[('NM', tn)] - YNMD)
    dNMK = d0(out[('NMK', tb)] - NMK)   # the state AU_YHAT_NMK_GAP replaced by the NMK output cycle (option N-b below)
    dydom = nf_m * np.diff(np.r_[0, dM]) + nf_ag * np.diff(np.r_[0, dAG]) + rent * np.diff(np.r_[0, np.diff(np.r_[0, dDW])])
    dYNM = np.zeros(T)
    for t in range(1, T): dYNM[t] = rho_ynm * dYNM[t - 1] + dydom[t]
    dIHH = np.zeros(T)
    for t in range(1, T): dIHH[t] = ihr * dIHH[t - 1] + ihy * (bcm * dM[t - 1] + dYNM[t - 1] * (bcnm + bcag) + bcnmk * dNMK[t - 1] + bcdw * dDW[t - 1])
    print('\n  [%s] gap changes at launch %s: QM %+.5f | NM (weighted) %+.5f | NMK state %+.5f | DW %+.5f | AG %+.5f | => AU_YHAT_NM %+.5f, AU_IH_HAT %+.5f' % (
        tn, dates[-1], dM[-1], dNMDw[-1], dNMK[-1], dDW[-1], dAG[-1], dYNM[-1], dIHH[-1]))
    print('       %-11s %10s %10s %10s | the host carry: d(term) at T, its 12q mean, net Q1 change (fraction/q)' % ('pe term', 'd pe(Q1)', 'x weight', ''))
    host = {}
    for blk, comp, pe, wgt in PE:
        dpe = np.zeros(T)
        for var, dv in (('AU_QM_GAP', dM), ('AU_YHAT_NMK_GAP', dNMK), ('AU_YHAT_DW_GAP', dDW), ('AU_YHAT_NM', dYNM)):
            dpe += hv('%s_%s' % (blk, comp), var) * lag(dv)
        if blk == 'ih' and comp == 'component2' or blk == 'ih' and comp == 'component1':
            dpe += hv('%s_%s' % (blk, comp), 'AU_IH_HAT') * lag(dIHH)
        dpe = np.nan_to_num(dpe)
        host.setdefault(blk, np.zeros(T)); host[blk] += wgt * dpe
        print('       %-11s %+10.6f %+10.6f' % (pe, dpe[-1], wgt * dpe[-1]))
    host['l'] += P('au_l_ygap_sr') * dNMDw
    host['pq'] += P('au_pq_ygap_sr') * dNMDw
    host['m_target'] = P('chi_m_cyc_w') * lag(dNMDw)
    for blk, x in host.items():
        x = np.nan_to_num(x)
        print('       host %-11s d(term) at T %+.6f, 12q mean %+.6f, net Q1 change if the carried residual absorbs it %+.6f' % (blk, x[-1], wm(x), x[-1] - wm(x)))
    print('       direct AU_YHAT_NM_DEM legs at T: employment %+.6f, prices %+.6f (fraction/q), import target %+.6f (log level)' % (
        P('au_l_ygap_sr') * dNMDw[-1], P('au_pq_ygap_sr') * dNMDw[-1], P('chi_m_cyc_w') * dNMDw[-1]))
    print('       AU_QADJ_NM launch change %+.6f -> a recalibrated MUP absorbs it one-for-one (auspac_baseline.m:1037 adds MUP to AU_QADJ_NM) [inferred]' % (-dNMDw[-1] / w_nm))
print('\nrows (sector, trend, gap sd, corr rec, launch, d launch, QADJ sd after, sd dQADJ after, law res sd, res AR1):')
for r in rows:
    print('  ' + ' '.join(str(x) if isinstance(x, str) else '%+.4f' % x for x in r))

# ------------------------------------------------------------------ T3  the HP1600 candidate in detail (the proposed row)
print('\n== T3  the HP1600 candidate: what the cycle is made of, how persistent it is, and its projection arithmetic')
hpc = lambda y: y - hp(y, 1600.0)
nQ = {'M': S('AU_N_M') if 'AU_N_M' in names else None}
for k in ('M', 'NM', 'NMK', 'DW', 'AG'):
    c = out[(k, 'HP1600')]; lq = hpc(np.log(Q[k])); cc = hpc(cap[k])
    print('  %-3s sd(HPc log Q) %.4f  sd(HPc capacity) %.4f  corr(cycle, HPc log Q) %+.3f  | corr(cycle, AU_Y_GAP) %+.3f (record gap: %+.3f)' % (
        k, np.nanstd(lq), np.nanstd(cc), corr(c, lq), corr(c, YG), corr(gap_rec[k], YG)))
print('  record AU_YHAT_NM_DEM corr AU_Y_GAP %+.3f; AU_YHAT_NMK_GAP state corr AU_Y_GAP %+.3f; AU_QM_GAP corr AU_Y_GAP %+.3f' % (corr(YNMD, YG), corr(NMK, YG), corr(QMG, YG)))
# OLS AR(1) (+ the law's forcing) on the measured cycle: a POINTER for the coefficient question, nothing is changed by it
def ols(y, X):
    ok = np.isfinite(y) & np.all(np.isfinite(X), axis=1); b, *_ = np.linalg.lstsq(X[ok], y[ok], rcond=None)
    e = y[ok] - X[ok] @ b; s2 = e @ e / (ok.sum() - X.shape[1]); se = np.sqrt(np.diag(s2 * np.linalg.inv(X[ok].T @ X[ok]))); return b, se, ok.sum()
cnm = w_nm * out[('NM', 'HP1600')]
for k, rho0, X in (('M', rho_qm, lambda c: np.c_[lag(c), lag(yus) / 100]), ('NMK', rho_nmk, lambda c: np.c_[lag(c), yus / 100, lag(cnm)]),
                   ('DW', rho_dw, lambda c: np.c_[lag(c), lag(cnm)]), ('AG', rho_ag, lambda c: np.c_[lag(c)])):
    c = out[(k, 'HP1600')]; b, se, n = ols(c, X(c))
    print('  OLS on the HP1600 cycle, %-3s: rho %.3f (se %.3f; live %.4f, t vs live %+.1f) other coefs %s  n=%d' % (
        k, b[0], se[0], rho0, (b[0] - rho0) / se[0], ' '.join('%+.3f(%.3f)' % (x, s) for x, s in zip(b[1:], se[1:])), n))
# projection arithmetic: the add-factor is held at its NEW launch value, so (capacity held) the sector level moves by (rho^h - 1) * dgap(T)
print('  projection arithmetic (capacity and forcing held; dgap = new - record at launch; the add-factor change is -dgap, held):')
for k, rho0 in (('M', rho_qm), ('DW', rho_dw), ('AG', rho_ag)):
    dg = out[(k, 'HP1600')][-1] - gap_rec[k][-1]
    print('    %-3s dgap %+.5f -> sector level Q4 %+.3f %%, long run %+.3f %% (%+.3f $bn, %+.3f %% of GDP)' % (
        k, dg, 100 * (rho0 ** 4 - 1) * dg, -100 * dg, -dg * Q[k][-1], -100 * dg * Q[k][-1] / YER[-1]))
dgM = out[('M', 'HP1600')][-1] - QMG[-1]
print('    M via AU_INC_OUT_GAP (joint :2474): phi_fo*wqn_m*100*dQM at launch %+.4f (decays at rho_qm)' % (P('au_phi_fo') * P('au_wqn_m') * 100 * dgM))
dgA = out[('AG', 'HP1600')][-1]
print('    AG via AU_X_NR (joint :2774): x_ag_val*eta*chi*(dAG)/(1-w_x_res) at Q1 = %+.5f /q of X_NR growth (dAG(Q1) = (rho_ag-1)*gap(T))' % (
    P('au_x_ag_val') * P('au_eta_xag') * P('au_chi_xag') * (rho_ag - 1) * dgA / (1 - P('au_w_x_res'))))
# NMK: the state's law residual and the efficiency-shock state AU_NMKS it would feed (joint :3221, no residual) unless a res_AU_NMKS is declared
cN = out[('NMK', 'HP1600')]
rN = cN - rho_nmk * lag(cN) - b_nmk_x * yus / 100 - b_nmk_c * lag(cnm)
nmks = np.zeros(T)
for t in range(1, T): nmks[t] = rho_nmk * nmks[t - 1] + (rN[t] if np.isfinite(rN[t]) else 0.0)
print('  NMK: law residual at launch %+.5f; AU_NMKS(T) if it carries the residuals (IG6 form, no res_AU_NMKS) %+.5f -> AU_NLEAF_NMK n_q_nmk*NMKS %+.5f (log, '
      'non-market employment leaf), sd(NMKS) on history %.4f' % (rN[-1], nmks[-1], P('au_n_q_nmk') * nmks[-1], np.std(nmks)))
cD = out[('DW', 'HP1600')]
rD = cD - rho_dw * lag(cD) - b_dw_c * lag(cnm)
print('  DW: law residual sd %.4f, launch %+.5f; AU_DWS kept 0 on history by res_AU_DWS = -res_AU_YHAT_DW_GAP (joint :3218 carries res_AU_DWS) -> AU_C_RDEV 0, GDP history exact' % (np.nanstd(rD), rD[-1]))
# robustness: production's own estimation object (data/pac_blocks/estimate_esat_bvar.m:70-71, estimate_nmk_gap.m:35, estimate_dwelling_supply.m:135,
# estimate_farm_gap.m:28) is the HP1600 cycle of log sector VA ALONE (no capacity netted). Same OLS, same forcing.
print('  robustness, production\'s estimation object HPc(log Q_k) (no capacity netted):')
cnm2 = w_nm * hpc(np.log(Q['NM']))
for k, rho0, X in (('M', rho_qm, lambda c: np.c_[lag(c), lag(yus) / 100]), ('NMK', rho_nmk, lambda c: np.c_[lag(c), yus / 100, lag(cnm2)]),
                   ('DW', rho_dw, lambda c: np.c_[lag(c), lag(cnm2)]), ('AG', rho_ag, lambda c: np.c_[lag(c)])):
    c = hpc(np.log(Q[k])); b, se, n = ols(c, X(c))
    print('    %-3s rho %.3f (se %.3f; live %.4f, t vs live %+.1f) other %s | launch %+.5f vs HPc(D) launch %+.5f' % (
        k, b[0], se[0], rho0, (b[0] - rho0) / se[0], ' '.join('%+.3f(%.3f)' % (x, s) for x, s in zip(b[1:], se[1:])), c[-1], out[(k, 'HP1600')][-1]))
print('    NM  HPc(log Q_NM) launch %+.5f (x w %+.5f) vs HPc(D) %+.5f; corr %+.3f' % (hpc(np.log(Q['NM']))[-1], cnm2[-1], out[('NM', 'HP1600')][-1],
      corr(hpc(np.log(Q['NM'])), out[('NM', 'HP1600')])))
