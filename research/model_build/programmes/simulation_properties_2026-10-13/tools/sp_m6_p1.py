#!/usr/bin/env python3
"""sp_m6_p1.py -- ROW SP.M6 (PREREG_SP_M6.md) P1 and control C0, independent of build_dbase.m.
Usage: sp_m6_p1.py <dbase_updated.mat> <repo> [--c0]
  --c0: AU_IB_M = mining_investment_quarterly_cvm.csv / 1000 and AU_IB_NM = the panel's au_nm_investment_cvm / 1000 (the record's sources) to 1e-12;
  else: AU_IB_M = ib_m / 1000, AU_IB_NM = ib_nm / 1000 (data/business_investment_q.csv) to 1e-12 over >= 120 q; REPORTED growth correlations."""
import sys, numpy as np, pandas as pd, scipy.io as sio
mat, repo = sys.argv[1:3]; C0 = '--c0' in sys.argv
d = sio.loadmat(mat); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q'); g = lambda v: D[:, n.index(v)].astype(float)
ibm, ibnm = g('AU_IB_M'), g('AU_IB_NM')
if C0:
    M = pd.read_csv(repo + '/data/mining_investment_quarterly_cvm.csv'); M.index = pd.to_datetime(M['date']).dt.to_period('Q')
    T = pd.read_csv(repo + '/data/manual_data_quarterly.csv'); T.index = pd.to_datetime(T['date']).dt.to_period('Q')
    dm, dn = M['mining_gfcf_cvm_q'].reindex(dates).values / 1000, T['au_nm_investment_cvm'].reindex(dates).values / 1000
else:
    B = pd.read_csv(repo + '/data/business_investment_q.csv'); B.index = pd.PeriodIndex(B['date'], freq='Q')
    dm, dn = B['ib_m'].reindex(dates).values / 1000, B['ib_nm'].reindex(dates).values / 1000
ok = True; tag = 'C0' if C0 else 'P1'
for k, mdl, dat in [('AU_IB_M', ibm, dm), ('AU_IB_NM', ibnm, dn)]:
    e = np.abs(mdl - dat); m = np.isfinite(e)
    print('%s %-8s = %s: max |diff| %.2e over %d q' % (tag, k, 'the record sources' if C0 else 'the reconciled data', e[m].max(), m.sum())); ok &= e[m].max() < 1e-12 and m.sum() >= 120
if not C0:
    B5 = B['bi_5206'].reindex(dates).values; tot = ibm + ibnm; m = np.isfinite(tot) & np.isfinite(B5)
    gl = lambda v: np.diff(np.log(v[m])); print('REPORTED q/q growth corr (IB_M + IB_NM) with 5206 private BI %.3f; launch %s IB_M %.3f IB_NM %.3f $bn' % (np.corrcoef(gl(tot), gl(B5))[0, 1], dates[-1], ibm[-1], ibnm[-1]))
print(tag + (': PASS' if ok else ': STOP')); sys.exit(0 if ok else 1)
