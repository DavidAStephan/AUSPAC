#!/usr/bin/env python3
"""sp_dy2_spread.py -- ROW SP.DY2 Tier 0 part C (PREREG_SP_DY2.md Addendum C): does the variable mortgage spread over the cash rate load the term spread?
spread_t = SVR_t - cash_t = c + a*spread_{t-1} + b*(y_t - cash_t); LR = b/(1-a). Token 'SP_DY2 SPREAD: DONE'."""
import csv, re, datetime, collections, pathlib
import numpy as np
D = pathlib.Path(__file__).resolve().parents[5] / 'data'
def rba(fn, sids, fmt):
    rows = list(csv.reader(open(D / 'abs_rba' / fn, encoding='utf-8-sig'))); sid = next(r for r in rows if r and r[0] == 'Series ID')
    out = {}
    for s in sids:
        j = sid.index(s); m = collections.defaultdict(list)
        for r in rows:
            if r and j < len(r) and r[j].strip():
                try: d = datetime.datetime.strptime(r[0], fmt)
                except ValueError: continue
                m[(d.year, (d.month - 1) // 3 + 1)].append(float(r[j]))
        out[s] = {k: sum(v) / len(v) for k, v in m.items() if len(v) >= 3 or fn.startswith('rba_f2.1')}
    return out
svr = rba('rba_f5_data.csv', ['FILRHLBVS'], '%d/%m/%Y')['FILRHLBVS']
f6 = rba('rba_f6_data.csv', ['FLRHOOVA'], '%d/%m/%Y')['FLRHOOVA']
y3 = rba('rba_f2.1_data.csv', ['FCMYGBAG3'], '%d-%b-%Y')['FCMYGBAG3']
P = {}
for r in csv.DictReader(open(D / 'manual_data_quarterly.csv')):
    k = (int(r['date'][:4]), (int(r['date'][5:7]) - 1) // 3 + 1)
    if r['au_cash_rate'] and r['au_10y']: P[k] = (float(r['au_cash_rate']), float(r['au_10y']))
lag = lambda k: (k[0] - (k[1] == 1), (k[1] - 2) % 4 + 1)
def est(name, rate, yld, keep):
    ks = [k for k in sorted(P) if k in rate and lag(k) in rate and lag(k) in P and (yld is None or k in yld) and keep(k)]
    sp = lambda k: rate[k] - P[k][0]
    ys = lambda k: (P[k][1] if yld is None else yld[k]) - P[k][0]
    y = np.array([sp(k) for k in ks]); X = np.column_stack([np.ones(len(ks)), [sp(lag(k)) for k in ks], [ys(k) for k in ks]])
    b, *_ = np.linalg.lstsq(X, y, rcond=None); e = y - X @ b; V = (e @ e / (len(y) - 3)) * np.linalg.inv(X.T @ X); se = np.sqrt(np.diag(V))
    lr = b[2] / (1 - b[1]); g = np.array([0, b[2] / (1 - b[1]) ** 2, 1 / (1 - b[1])]); selr = float(np.sqrt(g @ V @ g))
    print('%-58s N %3d %dQ%d..%dQ%d | a %.3f | b %+.4f (t %+.2f) | LR %+.3f (s.e. %.3f) | mean spread %.2f' % ((name, len(ks)) + ks[0] + ks[-1] + (b[1], b[2], b[2] / se[2], lr, selr, y.mean())))
    return b[2], b[2] / se[2]
gfc = lambda k: not ((2007, 3) <= k <= (2009, 4))
print('SP_DY2 SPREAD | spread = rate - cash on c + a*spread(-1) + b*(yield - cash)')
r = {}
r['full'] = est('F5 SVR - cash on 10y - cash, full', svr, None, lambda k: True)
r['exgfc'] = est('  ex GFC (2007Q3-2009Q4 dropped)', svr, None, gfc)
r['pre'] = est('  1993-2007Q2', svr, None, lambda k: k <= (2007, 2))
r['post'] = est('  2010-2026', svr, None, lambda k: k >= (2010, 1))
est('robustness: SVR - cash on 3y - cash (F2.1, 2013-)', svr, y3, lambda k: True)
est('robustness: F6 variable outstanding - cash on 10y - cash (2019Q3-)', f6, None, lambda k: True)
ok = r['full'][0] > 0 and r['full'][1] > 2 and r['pre'][0] > 0 and r['post'][0] > 0
print('BAR (b > 0, t > 2 full; same sign in both sub-samples): %s' % ('MET' if ok else 'NOT MET'))
print('SP_DY2 SPREAD: DONE')
