#!/usr/bin/env python3
"""sp_m1b_p1.py -- ROW SP.M1b (PREREG_SP_M1b.md) P1 and control C0, independent of fiscal.m.
Usage: sp_m1b_p1.py <dbase_updated.mat> <consumption_joint.mod> <repo> [--c0]
  equations: the joint model's [S7] AU_TAU_G_GAP, [S8] AU_B_G, [S13] AU_W_G_GAP with the compiled parameter values; each + its residual must hold to 1e-12.
  --c0: the record (no new residuals: read as zero); the data-equality legs are skipped.
  else: also the three histories = the data constructions to 1e-10 on 1993Q2..2025Q4; REPORTED residual means/sds and launch values."""
import sys, re, numpy as np, pandas as pd, scipy.io as sio
mat, modf, repo = sys.argv[1:4]; C0 = '--c0' in sys.argv
mod = open(modf, encoding='utf-8').read()
P = {m.group(1): float(m.group(2)) for m in re.finditer(r'^\s*(au_[A-Za-z0-9_]+)\s*=\s*([-+0-9.eE]+)\s*;', mod, re.M)}; p = lambda k: P[k]
d = sio.loadmat(mat); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q')
g = lambda v: D[:, n.index(v)].astype(float)
r = lambda v: np.zeros(D.shape[0]) if (C0 and v not in n) else g(v)
L = lambda x: np.r_[np.nan, x[:-1]]
for v in ['res_AU_B_G', 'res_AU_TAU_G', 'res_AU_W_G']:
    assert (v in n) != C0, '%s presence wrong for %s' % (v, 'C0' if C0 else 'P1')
ero = np.exp(-(p('au_g_y') + p('au_pi_ss')) / 100)
yen, wg, bg, tg = g('AU_YEN'), g('AU_W_G_GAP'), g('AU_B_G'), g('AU_TAU_G_GAP')
pd_ = g('AU_PITAR_DEV') if 'AU_PITAR_DEV' in n else np.zeros(len(yen)); pd_[~np.isfinite(pd_)] = 0
e7 = tg - ((1 - p('au_rho_stab_1')) * L(tg) - p('au_tauG_ygap') * g('AU_Y_GAP') + p('au_rho_stab_2') * bg
           + p('au_rho_stab_1') * p('au_kappa_wG_stab') * L(wg) + r('res_AU_TAU_G'))
e8 = bg - (-p('au_she_gx0') * ((g('AU_G') + g('AU_IG')) / g('AU_YER') / p('au_rs0') - 1) + p('au_alpha_bG_y') * g('AU_Y_GAP') - tg
           + (p('au_i_ss') + p('au_tp_ss') + pd_ + g('AU_I_G_GAP')) / 100 * (p('au_w_G_ss') + L(wg)) * L(yen) / yen
           - (p('au_i_ss') + p('au_tp_ss') + pd_) / 100 * p('au_w_G_ss') * np.exp(-(p('au_g_y') + p('au_pi_ss') + pd_) / 100)
           + p('au_w_c') * g('AU_TAU_GST_GAP') + p('au_w_bG_payg') * g('AU_TAU_PAYG_GAP') + p('au_w_bG_cit') * g('AU_TAU_CIT_GAP')
           + g('AU_REV_RES_GAP') / 100 + r('res_AU_B_G'))
e13 = wg - ((p('au_w_G_ss') + L(wg)) * L(yen) / yen - p('au_w_G_ss') * np.exp(-(p('au_g_y') + p('au_pi_ss') + pd_) / 100) + bg + r('res_AU_W_G'))
ok = True
for k, e in [('[S7] AU_TAU_G_GAP', e7), ('[S8] AU_B_G', e8), ('[S13] AU_W_G_GAP', e13)]:
    m = np.isfinite(e); i = np.where(m)[0]; mx = np.max(np.abs(e[m]))
    print('%s %-18s eq + residual: max|err| %.2e over %d q (%s..%s)' % ('C0' if C0 else 'P1', k, mx, m.sum(), dates[i[0]], dates[i[-1]])); ok &= mx < 1e-12 and m.sum() >= 130
if not C0:
    ga = pd.read_csv(repo + '/data/govt_accounts_q.csv'); ga.index = pd.PeriodIndex(ga['date'], freq='Q')
    q = pd.read_csv(repo + '/data/model_data_quarterly.csv'); q.index = pd.to_datetime(q['date']).dt.to_period('Q')
    w = (dates >= pd.Period('1993Q2')) & (dates <= pd.Period('2025Q4'))
    nfp = ga['nfp'].reindex(dates).values; nls = ga['nl_sa'].reindex(dates).values; sa = (q['A2302919C'] / 1000).reindex(dates).values
    for k, mdl, dat in [('AU_W_G_GAP', wg, nfp / yen - p('au_w_G_ss')), ('AU_B_G', bg, nls / yen - p('au_w_G_ss') * (1 - ero)),
                        ('AU_TAU_G_GAP', tg, sa / yen - p('au_tau_G_ss'))]:
        e = np.abs(mdl[w] - dat[w]); mm = np.isfinite(e)
        print('P1 %-13s = data: max |diff| %.2e over %d q' % (k, np.max(e[mm]), mm.sum())); ok &= np.max(e[mm]) < 1e-10 and mm.sum() >= 130
    ex = (dates >= pd.Period('2008Q4')) & (dates <= pd.Period('2009Q1')) | ((dates >= pd.Period('2020Q1')) & (dates <= pd.Period('2020Q4')))
    for v in ['res_AU_B_G', 'res_AU_TAU_G', 'res_AU_W_G']:
        x = g(v); m = np.isfinite(x) & (x != 0)
        print('REPORTED %-13s mean %+.4f sd %.4f (n %d); excl. 2008Q4-09Q1 and 2020: mean %+.4f sd %.4f' % (v, x[m].mean(), x[m].std(), m.sum(), x[m & ~ex].mean(), x[m & ~ex].std()))
    print('REPORTED launch %s: W_G_GAP %+.4f  B_G %+.4f  TAU_G_GAP %+.4f' % (dates[-1], wg[-1], bg[-1], tg[-1]))
print(('C0' if C0 else 'P1') + (': PASS' if ok else ': STOP')); sys.exit(0 if ok else 1)
