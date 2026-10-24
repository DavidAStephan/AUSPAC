#!/usr/bin/env python3
"""sp_dy2_lh_est.py -- ROW SP.DY2 Tier 0 part B (R336; PREREG_SP_DY2.md Addendum B): how the EFFECTIVE (outstanding) housing lending rate loads the cash rate
and the 10-year yield, on RBA F6 (2019Q3..), credit-weighted owner-occupier + investor (D2), quarterly means of monthly data. Control: the F5 standard
variable rate (the model's history since SP.M3) in the same regression. Partial-adjustment form of the model's law (AU_I_LH = rho*LH(-1) +
(1-rho)*(omega*cash + (1-omega)*10y + spread)): OLS LH_t = c + a*LH_{t-1} + b1*cash_t + b2*10y_t; rho = a, omega = b1/(b1+b2). Token 'SP_DY2 LH: DONE'."""
import csv, re, datetime, collections, pathlib, sys
import numpy as np
D = pathlib.Path(__file__).resolve().parents[5] / 'data'
def rba(fn, ids):
    rows = list(csv.reader(open(D / 'abs_rba' / fn, encoding='utf-8-sig'))); sid = next(r for r in rows if r and r[0] == 'Series ID')
    out = {}
    for s in ids:
        j = sid.index(s); m = collections.defaultdict(list)
        for r in rows:
            if r and re.match(r'\d{2}/\d{2}/\d{4}$', r[0]) and j < len(r) and r[j].strip():
                d = datetime.datetime.strptime(r[0], '%d/%m/%Y'); m[(d.year, (d.month - 1) // 3 + 1)].append(float(r[j]))
        out[s] = {k: sum(v) / len(v) for k, v in m.items() if len(v) == 3}
    return out
f6 = rba('rba_f6_data.csv', ['FLRHOOTA', 'FLRHIOTA', 'FLRHOOVA', 'FLRHIOVA', 'FLRHOOFA', 'FLRHIOFA'])
d2 = rba('rba_d2_data.csv', ['DLCACOHN', 'DLCACIHN'])
f5 = rba('rba_f5_data.csv', ['FILRHLBVS', 'FILRHL3YF'])
P = {}
for r in csv.DictReader(open(D / 'manual_data_quarterly.csv')):
    y, mo = int(r['date'][:4]), int(r['date'][5:7]); P[(y, (mo - 1) // 3 + 1)] = (float(r['au_cash_rate']) if r['au_cash_rate'] else np.nan, float(r['au_10y']) if r['au_10y'] else np.nan)
def wavg(a, b, k):
    wo, wi = d2['DLCACOHN'].get(k), d2['DLCACIHN'].get(k)
    if wo is None or wi is None or k not in f6[a] or k not in f6[b]: return None
    return (wo * f6[a][k] + wi * f6[b][k]) / (wo + wi)
K = sorted(k for k in f6['FLRHOOTA'] if k in P)
eff = {k: wavg('FLRHOOTA', 'FLRHIOTA', k) for k in K}; var = {k: wavg('FLRHOOVA', 'FLRHIOVA', k) for k in K}; fix = {k: wavg('FLRHOOFA', 'FLRHIOFA', k) for k in K}
print('SP_DY2 LH | F6 outstanding housing rates, credit-weighted owner-occupier + investor; quarters %dQ%d..%dQ%d (%d)' % (K[0] + K[-1] + (len(K),)))
print('implied fixed share s = (all - variable)/(fixed<=3y - variable):', ' '.join('%dQ%d %.2f' % (k[0], k[1], (eff[k] - var[k]) / (fix[k] - var[k])) for k in K[::4] if abs(fix[k] - var[k]) > 0.3))
def est(name, s, keys):
    ks = [k for k in keys if k in s and s[k] is not None and (k[0] - (k[1] == 1), (k[1] - 2) % 4 + 1) in s and np.isfinite(P[k][0]) and np.isfinite(P[k][1])]
    lag = lambda k: (k[0] - (k[1] == 1), (k[1] - 2) % 4 + 1)
    ks = [k for k in ks if s.get(lag(k)) is not None]
    y = np.array([s[k] for k in ks]); X = np.column_stack([np.ones(len(ks)), [s[lag(k)] for k in ks], [P[k][0] for k in ks], [P[k][1] for k in ks]])
    b, *_ = np.linalg.lstsq(X, y, rcond=None); e = y - X @ b; s2 = e @ e / (len(y) - 4); se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    om = b[2] / (b[2] + b[3]); lr = (b[2] + b[3]) / (1 - b[1])
    # delta-method s.e. of omega
    g = np.array([0, 0, b[3] / (b[2] + b[3]) ** 2, -b[2] / (b[2] + b[3]) ** 2]); V = s2 * np.linalg.inv(X.T @ X); seo = float(np.sqrt(g @ V @ g))
    print('%-46s N %2d %dQ%d..%dQ%d | rho %.3f (t %.1f) | cash %+.3f (t %.2f) | 10y %+.3f (t %.2f) | omega %.3f (s.e. %.3f) | LR pass-through %.2f' %
          ((name, len(ks)) + ks[0] + ks[-1] + (b[1], b[1] / se[1], b[2], b[2] / se[2], b[3], b[3] / se[3], om, seo, lr)))
    return om
om = est('EFFECTIVE outstanding (F6 all loans)', eff, K)
est('control: F5 standard variable, same quarters', f5['FILRHLBVS'], K)
est('control: F6 outstanding VARIABLE-rate loans', var, K)
est('F5 standard variable, 1993Q2.. (the model history)', f5['FILRHLBVS'], sorted(P))
est('F5 3-year fixed (new loans), 1993Q2..', f5['FILRHL3YF'], sorted(P))
print('OMEGA_EFF %.4f' % om)
print('SP_DY2 LH: DONE')
