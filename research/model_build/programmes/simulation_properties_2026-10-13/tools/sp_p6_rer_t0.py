#!/usr/bin/env python3
"""sp_p6_rer_t0.py -- ROW SP.P6 Tier 0 (PREREG_SP_P3.md Addendum J): AU_S_GAP's law estimated on the ACTUAL real exchange rate (RBA F15 real TWI)
and, beside it, on the model's current nominal-TWI history; regressors from the live dbase (auspac/data/dbase_updated.mat). Token 'SP_P6 T0: DONE'."""
import csv, datetime, pathlib, numpy as np, scipy.io as sio
REPO = pathlib.Path(__file__).resolve().parents[5]; OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_p' / 'sp_p6_rer_t0.txt'
d = sio.loadmat(REPO / 'auspac' / 'data' / 'dbase_updated.mat'); names = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
y0 = int(str(d['INIT__'][0])[:4]); n = D.shape[0]; q = [f'{y0 + i // 4}Q{i % 4 + 1}' for i in range(n)]
g = lambda nm: D[:, names.index(nm)].astype(float)
f15 = {}
for r in csv.reader(open(REPO / 'data' / 'abs_rba' / 'rba_f15_real_exchange.csv', encoding='utf-8-sig')):
    try: dt = datetime.datetime.strptime(r[0].strip(), '%d/%m/%Y')
    except (ValueError, IndexError): continue
    if r[1].strip(): f15[f'{dt.year}Q{(dt.month - 1) // 3 + 1}'] = float(r[1])
rt = np.array([f15.get(k, np.nan) for k in q]); ok = np.isfinite(rt)
S_real = -100 * (np.log(rt) - np.nanmean(np.log(rt[ok])))
L = lambda x: np.concatenate([[np.nan], x[:-1]])
pv, tot, pid = 100 * g('AU_PV_I_UIP'), g('AU_PCOM_L') - g('AU_PCOM_BAR'), g('AU_PI_GAP') - g('AU_PI_US_GAP')
cov = np.array([k in {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'} for k in q])
out = []; p = out.append
p(f'SP_P6 T0 | F15 real TWI {min(f15)}..{max(f15)} | dbase_updated.mat (the live model) | corr(S_real, S_nominal-history) {np.corrcoef(S_real[ok & np.isfinite(g("AU_S_GAP"))], g("AU_S_GAP")[ok & np.isfinite(g("AU_S_GAP"))])[0,1]:.3f}')
p('law: S = rho*S(-1) - a_uip*100*PV_I_UIP - a_tot*(PCOM - PCOM_BAR) + a_pi*(PI_GAP - PI_US_GAP) + c   (ported: rho 0.775, a_uip 0.0185, a_tot 3, a_pi 1)')
for lab, S in [('REAL TWI (F15) -- the actual data', S_real), ('NOMINAL TWI (the model\'s current history)', g('AU_S_GAP'))]:
    for xcv in [True, False]:
        X = np.column_stack([L(S), -pv, -tot, pid, np.ones(n)]); okr = np.all(np.isfinite(np.column_stack([S, X])), axis=1)
        if xcv: Dm = np.array([[1.0 if (cov[i] and okr[i] and k == j) else 0.0 for j in range(n)] for i, k in enumerate(range(n))])[:, cov & okr]; X = np.column_stack([X, Dm])
        y = S[okr]; Xo = X[okr]; b, *_ = np.linalg.lstsq(Xo, y, rcond=None); e = y - Xo @ b; T, k = Xo.shape
        se = np.sqrt(np.diag((e @ e / (T - k)) * np.linalg.pinv(Xo.T @ Xo)))
        p(f'\n=== {lab} | {"ex-2020/21 (PRIMARY)" if xcv else "full sample"} | {q[np.where(okr)[0][0]]}..{q[np.where(okr)[0][-1]]} (T {T}) | resid sd {np.std(e):.3f}')
        for j, nm, port in [(0, 'rho', 0.775), (1, 'a_uip', 0.0185), (2, 'a_tot', 3.0), (3, 'a_pi', 1.0)]:
            p(f'   {nm:6s} {b[j]:+9.4f} (se {se[j]:.4f}; t vs 0 {b[j] / se[j]:+6.2f}; ported {port:+.4f}, t vs ported {(b[j] - port) / se[j]:+6.2f})')
p('\nSP_P6 T0: DONE'); OUT.write_text('\n'.join(out) + '\n'); print('\n'.join(out))
