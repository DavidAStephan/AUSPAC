#!/usr/bin/env python3
"""sp_m10_p1.py -- ROW SP.M10 (PREREG_SP_M10.md) P1 and control C0, independent of dwelling.m.
Usage: sp_m10_p1.py <dbase_updated.mat> <house price csv> [--ref <record dbase_updated.mat>]
  AU_PH_GAP = log(price) - log(AU_PQ) minus its OLS linear trend (on the observation index) over the finite window, to 1e-10 over >= 120 q;
  AU_DLN_PH = diff(AU_PH_GAP) to 1e-12. With --ref: REPORTED correlation / max difference against that dbase's AU_PH_GAP."""
import sys, numpy as np, pandas as pd, scipy.io as sio
mat, csvf = sys.argv[1:3]
d = sio.loadmat(mat); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q'); g = lambda v: D[:, n.index(v)].astype(float)
ph = pd.read_csv(csvf); ph.index = pd.to_datetime(ph['date']).dt.to_period('Q'); ph = ph['ph_spliced'].astype(float).reindex(dates).values
re_ = np.log(ph) - np.log(g('AU_PQ')); ok = np.isfinite(re_); idx = np.arange(1, len(dates) + 1)
X = np.c_[np.ones(ok.sum()), idx[ok]]; b = np.linalg.lstsq(X, re_[ok], rcond=None)[0]
gap = np.full(len(dates), np.nan); gap[ok] = re_[ok] - X @ b
mg, md = g('AU_PH_GAP'), g('AU_DLN_PH')
e1 = np.abs(mg - gap); m1 = np.isfinite(e1); e2 = np.abs(md[1:] - np.diff(mg)); m2 = np.isfinite(e2)
print('P1 AU_PH_GAP = independent construction: max |diff| %.2e over %d q (%s..%s); trend %.5f/q' % (e1[m1].max(), m1.sum(), dates[np.where(m1)[0][0]], dates[np.where(m1)[0][-1]], b[1]))
print('P1 AU_DLN_PH = diff(AU_PH_GAP): max |diff| %.2e over %d q' % (e2[m2].max(), m2.sum()))
okp = e1[m1].max() < 1e-10 and m1.sum() >= 120 and e2[m2].max() < 1e-12
if '--ref' in sys.argv:
    r = sio.loadmat(sys.argv[sys.argv.index('--ref') + 1]); rn = [str(x[0]) for x in r['NAMES__'].ravel()]; rg = r['DATA__'][:, rn.index('AU_PH_GAP')].astype(float)
    m = np.isfinite(rg) & np.isfinite(mg); w03 = m & (dates >= pd.Period('2003Q3'))
    print('REPORTED vs record: corr %.4f, max |diff| %.4f (all); from 2003Q3 corr %.4f, max |diff| %.4f; launch %s %+.4f (record %+.4f)' % (
        np.corrcoef(rg[m], mg[m])[0, 1], np.abs(rg[m] - mg[m]).max(), np.corrcoef(rg[w03], mg[w03])[0, 1], np.abs(rg[w03] - mg[w03]).max(), dates[-1], mg[-1], rg[-1]))
print('P1: PASS' if okp else 'P1: STOP'); sys.exit(0 if okp else 1)
