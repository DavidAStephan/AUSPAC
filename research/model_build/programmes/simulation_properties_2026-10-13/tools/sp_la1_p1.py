#!/usr/bin/env python3
"""sp_la1_p1.py -- ROW SP.LA1 P1 / C0: <dbase_updated.mat> <repo> [--c0]. C0: AU_I10Y_GAP = 10y/4 - its sample mean (the record); P1: = 10y/4 - (AU_IBAR + 0.3)."""
import sys, numpy as np, pandas as pd, scipy.io as sio
mat, repo = sys.argv[1:3]; C0 = '--c0' in sys.argv
d = sio.loadmat(mat); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']; dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q')
g = lambda v: D[:, n.index(v)].astype(float)
T = pd.read_csv(repo + '/data/manual_data_quarterly.csv'); T.index = pd.to_datetime(T['date']).dt.to_period('Q'); i10 = (T['au_10y'] / 4)
x = (i10 - i10.mean()).reindex(dates).values if C0 else i10.reindex(dates).values - (g('AU_IBAR') + 0.3)
e = np.abs(g('AU_I10Y_GAP') - x); m = np.isfinite(e); ok = e[m].max() < 1e-12 and m.sum() >= 120
print('%s AU_I10Y_GAP = %s: max |diff| %.2e over %d q; mean %+.4f, launch %+.4f' % ('C0' if C0 else 'P1', 'the sample-mean form' if C0 else '10y/4 - (AU_IBAR + 0.3)', e[m].max(), m.sum(), np.nanmean(g('AU_I10Y_GAP')), g('AU_I10Y_GAP')[-1]))
print(('C0' if C0 else 'P1') + (': PASS' if ok else ': STOP')); sys.exit(0 if ok else 1)
