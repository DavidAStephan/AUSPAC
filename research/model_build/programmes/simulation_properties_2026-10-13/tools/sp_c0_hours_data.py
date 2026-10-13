#!/usr/bin/env python3
"""sp_c0_hours_data.py -- PROGRAMME SP, row SP.C Tier 0 (DATA ONLY): how Australian total hours, hours per worker, heads and GDP per hour
move with the output cycle. Sources: data/labour_macro_series.csv (avg monthly hours per worker, labour force, unemployment rate) and
data/manual_data_quarterly.csv (au_gdp_cvm). Heads = labour force x (1 - u/100). Cycles = HP(1600) deviations of logs; the pandemic
quarters 2020Q1-2021Q4 are kept in the filter and EXCLUDED from every statistic (row LB1's window). Reports: sds; elasticities on the
output gap (contemporaneous and the sum of a 0..4 distributed lag, OLS with HAC-free s.e. -- a description, not an estimate for the
model); cross-correlations at leads/lags; the hours share of the labour-input response (the data's analogue of theta_h); the
cyclicality of GDP per hour. Writes evidence/sp_c/sp_c0_hours_data.txt."""
import csv, math, os, numpy as np
from scipy import sparse
from scipy.sparse.linalg import spsolve
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
OUT = os.path.join(HERE, '..', 'evidence', 'sp_c', 'sp_c0_hours_data.txt')
def rd(p):
    return list(csv.DictReader(open(os.path.join(REPO, p))))
def f(x):
    try: v = float(x); return v if math.isfinite(v) else None
    except (TypeError, ValueError): return None
def q(d): y, m = int(d[:4]), int(d[5:7]); return '%dQ%d' % (y, (m - 1)//3 + 1)
L = {}
for r in rd('data/labour_macro_series.csv'):
    h, lf, u = f(r['avg_monthly_hours_per_worker_sa']), f(r['labour_force_000_sa']), f(r['unemployment_rate_sa'])
    if None not in (h, lf, u): L.setdefault(q(r['date']), []).append((h, lf*(1-u/100)))
Y = {q(r['date']): f(r['au_gdp_cvm']) for r in rd('data/manual_data_quarterly.csv') if f(r.get('au_gdp_cvm'))}
keys = sorted(k for k in L if k in Y)
hpw = np.array([np.mean([a for a, _ in L[k]]) for k in keys]); N = np.array([np.mean([b for _, b in L[k]]) for k in keys]); y = np.array([Y[k] for k in keys])
def hp(x, lam=1600.0):
    n = len(x); D = sparse.diags([np.ones(n-2), -2*np.ones(n-2), np.ones(n-2)], [0, 1, 2], shape=(n-2, n)); return x - spsolve(sparse.eye(n) + lam*D.T@D, x)
ly, ln, lh = np.log(y), np.log(N), np.log(hpw); lH = ln + lh; lp = ly - lH
G = {'output': hp(ly), 'heads': hp(ln), 'hours per worker': hp(lh), 'total hours': hp(lH), 'GDP per hour': hp(lp), 'GDP per head': hp(ly - ln)}
cov = np.array([k[:4] in ('2020', '2021') for k in keys]); ok = ~cov
o = []; p = o.append
p('SP.C0 HOURS DATA (data only; HP 1600 cycles of logs, 2020Q1-2021Q4 excluded from statistics) | %s..%s, %d quarters (%d used)' % (keys[0], keys[-1], len(keys), ok.sum()))
p('\nstandard deviation of the cycle (%), and relative to output:')
for k, v in G.items(): p('  %-17s %6.3f   %5.2f' % (k, 100*v[ok].std(), v[ok].std()/G['output'][ok].std()))
def ols(yv, X):
    X = np.column_stack([np.ones(len(yv))] + X); b, *_ = np.linalg.lstsq(X, yv, rcond=None); e = yv - X@b; s2 = e@e/(len(yv)-X.shape[1]); V = s2*np.linalg.inv(X.T@X); return b, np.sqrt(np.diag(V)), V
x = G['output']
p('\nelasticity on the output cycle (OLS; contemporaneous | sum of lags 0..4, with s.e.):')
for k in ('heads', 'hours per worker', 'total hours', 'GDP per hour', 'GDP per head'):
    b, se, _ = ols(G[k][ok], [x[ok]])
    idx = np.arange(4, len(keys)); m = ok[idx] & ok[idx-4]
    Xl = [x[idx-j][m] for j in range(5)]; bl, sel, Vl = ols(G[k][idx][m], Xl); s = bl[1:].sum(); ss = math.sqrt(np.ones(5)@Vl[1:, 1:]@np.ones(5))
    p('  %-17s %+.3f (se %.3f) | %+.3f (se %.3f)' % (k, b[1], se[1], s, ss))
p('\ncross-correlation with the output cycle, corr(x(t+k), output(t)) for k = -4..+4 (positive k = x LAGS output):')
p('  %-17s %s' % ('', ''.join('%7d' % k for k in range(-4, 5))))
for k in ('heads', 'hours per worker', 'total hours', 'GDP per hour'):
    r = []
    for s in range(-4, 5):
        a, c = (G[k][s:], x[:len(x)-s]) if s >= 0 else (G[k][:s], x[-s:]); mm = (ok[s:] if s >= 0 else ok[:s]) & (ok[:len(x)-s] if s >= 0 else ok[-s:])
        r.append(np.corrcoef(a[mm], c[mm])[0, 1])
    p('  %-17s %s' % (k, ''.join('%+7.2f' % v for v in r)))
bh = ols(G['hours per worker'][ok], [x[ok]])[0][1]; bn = ols(G['heads'][ok], [x[ok]])[0][1]
p('\nhours share of the labour-input response (contemporaneous): %.3f   [the model\'s theta_h = 0.323 (R138); the hours law\'s implied share 1.25/(1.25+0.68) ~ 0.65]' % (bh/(bh+bn)))
p('GDP per hour is %s: elasticity on output %+.3f (1 - total-hours elasticity).' % ('PROCYCLICAL' if ols(G['GDP per hour'][ok], [x[ok]])[0][1] > 0 else 'countercyclical', ols(G['GDP per hour'][ok], [x[ok]])[0][1]))
p('\nSP.C0 HOURS DATA: DONE')
open(OUT, 'w').write('\n'.join(o) + '\n'); print('\n'.join(o))
