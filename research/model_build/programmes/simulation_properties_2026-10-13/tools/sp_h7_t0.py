#!/usr/bin/env python3
"""sp_h7_t0.py -- ROW SP.H7 Tier 0 (PREREG_SP_H7.md): the real-wage gap's object on per-EMPLOYEE compensation. RW_unadj = log(COE/N) - log P_NM - PROD_LAB
(the record's AU_RW_L before its constant: the UNADJUSTED wage share) vs RW_adj = RW_unadj - log s_E (compensation per employee: the ADJUSTED wage share,
AMECO/ECB convention), s_E the all-industry NA-employee share (data/lfs_employee_shares_by_sector_q.csv, SA; held flat after 2026Q1). Trend, an ADF
(constant, 4 lags, MacKinnon 5 % -2.88) and the AR(1) half-life for each, 1995Q1..launch, ex-2020/21 beside. MATLAB-free. Token 'SP_H7 T0: DONE'."""
import csv, pathlib, numpy as np, scipy.io as sio
REPO = pathlib.Path(__file__).resolve().parents[5]; OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_h7' / 'sp_h7_t0.txt'
d = sio.loadmat(REPO / 'auspac' / 'data' / 'dbase_updated.mat'); nm = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
y0 = int(str(d['INIT__'][0])[:4]); n = D.shape[0]; q = ['%dQ%d' % (y0 + i // 4, i % 4 + 1) for i in range(n)]
g = lambda v: D[:, nm.index(v)].astype(float)
S = {r['date']: float(r['share_tot_sa']) for r in csv.DictReader(open(REPO / 'data' / 'lfs_employee_shares_by_sector_q.csv'))}
ks = sorted(S); sE = np.array([S.get(k, S[ks[-1]] if k > ks[-1] else S[ks[0]]) for k in q])
ru = np.log(g('AU_W')) - np.log(g('AU_PQ_NM')) - g('AU_PROD_LAB'); ra = ru - np.log(sE)
def adf(x, p=4):
    dx = np.diff(x); T = len(dx) - p; Y = dx[p:]; X = np.column_stack([np.ones(T), x[p:-1]] + [dx[p - j:-j] for j in range(1, p + 1)])
    b = np.linalg.lstsq(X, Y, rcond=None)[0]; e = Y - X @ b; se = np.sqrt(np.diag(e @ e / (T - X.shape[1]) * np.linalg.inv(X.T @ X))); return b[1] / se[1]
out = []; p = out.append
p(f'SP_H7 T0 | dbase_updated.mat (record) + lfs_employee_shares_by_sector_q.csv | s_E {q[0]} {sE[0]:.4f} .. launch {sE[-1]:.4f}')
for lab, keep in [('1995Q1..launch', np.array([k >= '1995Q1' for k in q])), ('ex-2020/21', np.array([k >= '1995Q1' and k[:4] not in ('2020', '2021') for k in q]))]:
    for nmx, x in [('RW_unadj (record object)', ru), ('RW_adj (per employee)', ra)]:
        ok = keep & np.isfinite(x); xx = x[ok]; t = np.arange(len(xx)); b = np.polyfit(t, xx, 1)
        rho = np.polyfit(xx[:-1] - xx.mean(), xx[1:] - xx.mean(), 1)[0]
        p(f'  {lab:15s} {nmx:26s} T {len(xx)} mean {xx.mean():+.4f} sd {xx.std():.4f} trend {100*b[0]*len(xx):+.2f} pp over sample, ADF t {adf(xx):+.2f} (5 % -2.88), AR1 {rho:.3f} half-life {np.log(.5)/np.log(rho):.1f} q')
p(f'  launch values: RW_unadj {ru[-1]:+.4f}, RW_adj {ra[-1]:+.4f}; their difference -log s_E moves {(-np.log(sE[-1]))-(-np.log(sE[q.index("1995Q1")])):+.4f} 1995Q1->launch')
p('SP_H7 T0: DONE'); OUT.write_text('\n'.join(out) + '\n'); print('\n'.join(out))
