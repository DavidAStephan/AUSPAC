#!/usr/bin/env python3
"""sp_m5_p1.py -- ROW SP.M5 (PREREG_SP_M5.md) P1 and control C0, independent of build_dbase.m.
Usage: sp_m5_p1.py <dbase_updated.mat> <repo> [--c0]
  --c0: the record's AU_RKB_GAP = au_10y/4 - 100*dlog(au_cpi) (data/manual_data_quarterly.csv), demeaned over the panel's finite quarters, to 1e-10.
  else: AU_RKB_GAP = rr/4 (data/real_rate_q.csv) demeaned over the panel's finite quarters, to 1e-10 over >= 120 q; REPORTED its sd, launch value,
        corr with the old construction, and the quarters the B-fill supplies."""
import sys, numpy as np, pandas as pd, scipy.io as sio
mat, repo = sys.argv[1:3]; C0 = '--c0' in sys.argv
d = sio.loadmat(mat); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']
dates = pd.period_range(str(d['INIT__'][0]), periods=D.shape[0], freq='Q'); rkb = D[:, n.index('AU_RKB_GAP')].astype(float)
T = pd.read_csv(repo + '/data/manual_data_quarterly.csv'); T.index = pd.to_datetime(T['date']).dt.to_period('Q')
old = (T['au_10y'] / 4 - 100 * np.log(T['au_cpi']).diff()); old = old - old.mean()
if C0:
    x = old.reindex(dates).values
else:
    R = pd.read_csv(repo + '/data/real_rate_q.csv'); R.index = pd.PeriodIndex(R['date'], freq='Q')
    r = (R['rr'] / 4).reindex(T.index); r = r - r.mean(); x = r.reindex(dates).values
e = np.abs(rkb - x); m = np.isfinite(e)
ok = m.sum() >= 120 and e[m].max() < 1e-10
tag = 'C0' if C0 else 'P1'
print('%s AU_RKB_GAP = %s: max |diff| %.2e over %d q (%s..%s)' % (tag, 'the old construction' if C0 else 'rr/4 demeaned', e[m].max(), m.sum(), dates[np.where(m)[0][0]], dates[np.where(m)[0][-1]]))
if not C0:
    o = old.reindex(dates).values; mm = np.isfinite(o) & np.isfinite(rkb)
    fill = [str(p) for p in R.index[R['src'] == 'B-fill']]
    print('REPORTED sd %.4f (old %.4f), launch %s %+.4f (old %+.4f), corr with old %.3f; B-filled quarters %s' % (
        np.nanstd(rkb), np.nanstd(o), dates[-1], rkb[-1], o[-1], np.corrcoef(rkb[mm], o[mm])[0, 1], ','.join(fill)))
print(tag + (': PASS' if ok else ': STOP')); sys.exit(0 if ok else 1)
