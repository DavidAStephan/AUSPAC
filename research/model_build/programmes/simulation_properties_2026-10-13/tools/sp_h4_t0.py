#!/usr/bin/env python3
"""sp_h4_t0.py -- ROW SP.H4 Tier 0 (PREREG_SP_H4.md): actual market hours (Labour Account hours actually worked, TOTAL - A - B - O - P - Q) against the
record's proxy (market heads x all-industry hours per worker), both from ABS 6150.0.55.003. Measures the log gap rel = log(market h/worker / all h/worker),
its trend, and the growth agreement. MATLAB-free. Token 'SP_H4 T0: DONE'."""
import csv, pathlib, numpy as np
REPO = pathlib.Path(__file__).resolve().parents[5]; OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'sp_h4' / 'sp_h4_t0.txt'
V = {}
for r in csv.DictReader(open(REPO / 'data' / 'abs_labour_account_hours_by_division_q.csv')):
    V[(r['MEASURE'], r['LABOURACCT_IND'], r['TIME_PERIOD'])] = float(r['OBS_VALUE'])
t = sorted({k[2] for k in V}); g = lambda m, i: np.array([V[(m, i, q)] for q in t])
mk = lambda m: g(m, 'TOTAL') - sum(g(m, i) for i in 'ABOPQ')
H, Hm, E, Em = g('HAW', 'TOTAL'), mk('HAW'), g('M19', 'TOTAL'), mk('M19')
rel = np.log(Hm / H) - np.log(Em / E); n = len(t); X = np.c_[np.ones(n), np.arange(n)]; b = np.linalg.lstsq(X, rel, rcond=None)[0]
out = []; p = out.append
p(f'SP_H4 T0 | {t[0]}..{t[-1]} ({n} quarters) | rel = log(market hours share / market heads share)')
for i in [0, 20, 40, 60, 80, 100, n - 1]: p(f'  {t[i]}  hours share {Hm[i]/H[i]:.4f}  heads share {Em[i]/E[i]:.4f}  rel {rel[i]:+.4f}')
p(f'rel: mean {rel.mean():+.4f}, trend {100*b[1]:+.4f} pp/q ({100*b[1]*n:+.2f} pp over the sample), sd detrended {np.std(rel - X @ b):.4f}, 2019Q4 {rel[t.index("2019-Q4")]:+.4f}, launch {rel[-1]:+.4f}')
da, dp = np.diff(np.log(Hm)), np.diff(np.log(Em * H / E)); cov = np.array([q[:4] in ('2020', '2021') for q in t[1:]])
p(f'growth (dlog market hours, actual vs proxy): sd {100*da.std():.3f} vs {100*dp.std():.3f} %/q, corr {np.corrcoef(da, dp)[0,1]:.3f}, sd(diff) {100*(da-dp).std():.3f} %/q; '
  f'ex-2020/21 corr {np.corrcoef(da[~cov], dp[~cov])[0,1]:.3f}, sd(diff) {100*(da[~cov]-dp[~cov]).std():.3f} %/q')
p('SP_H4 T0: DONE'); OUT.write_text('\n'.join(out) + '\n'); print('\n'.join(out))
