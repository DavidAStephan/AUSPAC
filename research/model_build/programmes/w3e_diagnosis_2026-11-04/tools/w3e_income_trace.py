#!/usr/bin/env python3
"""w3e_income_trace.py -- W3e diagnosis (register §1.-1129): what makes real disposable income's growth gap turn negative and grow late (witness solve,
T* + 60 = 380)? AU_YH_INC_AGG = log(sum_i w_i exp(x_i)/sum w), x = real wage, transfer (net of the fiscal term) and property income gaps; AU_YH_DIS_REP adds
the saving-weighted transfer term and subtracts AU_TAU_PAYG_GAP. Linear split of AU_YH_INC_AGG's deviation by share s_i = w_i exp(x_i)/sum (shares on the
T* control path, valid to Q320); CONTROL: the split sums to AU_YH_INC_AGG's deviation. Plus late rates and sign changes of the candidate drivers. Token 'W3E INCOME: DONE'."""
import csv, pathlib, numpy as np
E = pathlib.Path(__file__).resolve().parents[1]/'evidence'
rd = lambda f: {r[0]: np.array([float(x) for x in r[1:]]) for r in list(csv.reader(open(E/f)))[1:]}
B, C = rd('w3e_dev_witness.csv'), rd('w3e_ctl.csv'); par = {r[0]: float(r[1]) for r in csv.reader(open(E/'w3e_params.csv'))}
gr = lambda x: np.concatenate([[x[0]], np.diff(x)]); T = 320
w = {'wage': (par['au_w_sav_l'], 'AU_WT_H_REAL_GAP'), 'transfer': (par['au_w_sav_t'], None), 'property': (par['au_w_sav_p'], 'AU_PROP_H_REAL_GAP')}
xc = {'wage': C['AU_WT_H_REAL_GAP'], 'transfer': C['AU_TR_H_REAL_GAP'] - C['AU_TR_H_FISC'], 'property': C['AU_PROP_H_REAL_GAP']}
xd = {'wage': B['AU_WT_H_REAL_GAP'][:T], 'transfer': (B['AU_TR_H_REAL_GAP'] - B['AU_TR_H_FISC'])[:T], 'property': B['AU_PROP_H_REAL_GAP'][:T]}
den = sum(w[k][0]*np.exp(xc[k]) for k in w); s = {k: w[k][0]*np.exp(xc[k])/den for k in w}
part = {k: s[k]*xd[k] for k in w}; tot = B['AU_YH_INC_AGG'][:T]
print(f'CONTROL linear split vs AU_YH_INC_AGG deviation: max |diff| {np.max(np.abs(sum(part.values()) - tot)):.2e} (peak {np.max(np.abs(tot)):.2e}); shares Q1 ' + ' '.join(f'{k} {s[k][0]:.3f}' for k in s))
Q = [96, 146, 196, 230, 264, 296, 320]
for k, v in list(part.items()) + [('AU_YH_INC_AGG', tot), ('- AU_TAU_PAYG_GAP', -B['AU_TAU_PAYG_GAP'][:T]), ('AU_YH_DIS_REP', B['AU_YH_DIS_REP'][:T])]:
    g = gr(v); print(f'  growth {k:20}' + ''.join(f' Q{q} {g[q-1]:+.3e}' for q in Q))
print('\nlate behaviour on the witness (growth gap g; rates |g| per quarter; sign changes Q96-340):')
for nm in ['AU_WT_H_REAL_GAP', 'AU_TR_H_REAL_GAP', 'AU_TR_H_FISC', 'AU_PROP_H_REAL_GAP', 'AU_TAU_PAYG_GAP', 'AU_S_GAP', 'AU_RER_PQ_GAP', 'AU_NFA_GDP', 'AU_NFA_BAR',
           'AU_INC_OUT_GAP', 'AU_P_C_L', 'AU_COE', 'AU_YSTAR_L', 'AU_Y_GAP']:
    if nm not in B: print(f'  {nm}: absent'); continue
    v = B[nm]; g = gr(v); a = np.abs(g); rr = [(a[b-1]/a[c-1])**(1/(b-c)) if a[c-1] > 0 else np.nan for c, b in [(146, 196), (196, 246), (246, 296), (296, 340)]]
    sc = list(np.where(np.diff(np.sign(g[95:340])) != 0)[0] + 97)
    print(f'  {nm:20} level Q96 {v[95]:+.3e} Q196 {v[195]:+.3e} Q296 {v[295]:+.3e} Q340 {v[339]:+.3e} | g rates {rr[0]:.4f} {rr[1]:.4f} {rr[2]:.4f} {rr[3]:.4f} | sign ch {sc[:5]}')
print('\nW3E INCOME: DONE')
