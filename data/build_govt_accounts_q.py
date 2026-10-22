#!/usr/bin/env python3
"""build_govt_accounts_q.py -- ROW SP.M1b data (R291 queue item 6; RULINGS R294/R295, register §1.-938). From the RAW ABS 5232 Table 28 workbook
(data/abs_rba/abs_5232_gengov_fin_assets_liabilities.xlsx, sheet Data1; general government, $ million, ORIGINAL):
  A83822809X  net lending (+) / net borrowing (-), a flow in the quarter
  A3416768J   net financial position, amount outstanding at the end of the quarter
Output (data/govt_accounts_q.csv, $ billion): nl (original), nl_seas (the seasonal component), nl_sa = nl - nl_seas, nfp.
SEASONAL ADJUSTMENT (fixed in PREREG_SP_M1b.md): net lending's seasonal pattern is not stable (Q1/Q3 about +-0.003 of GDP before 2009, +-0.02 after), so a
stable-dummy adjustment is wrong; one pass of the classical X-11 moving-seasonal steps, ADDITIVE (net lending changes sign):
  1. trend T = centred 2x4 moving average of nl (undefined for the first and last two quarters);
  2. SI = nl - T;
  3. for each quarter of the year, the seasonal S1 = a 3x5 moving average of that quarter's SI across years (weights 1,2,3,3,3,2,1 / 15), the nearest
     computed value repeated where the window runs out (the series' ends);
  4. normalised so it sums to about zero over any four quarters: S = S1 - centred 2x4 moving average of S1 (ends: minus the mean of the nearest four).
The model's ratios to nominal GDP (AU_YEN) are formed in fiscal.m, not here. Token 'GOVT ACCOUNTS: DONE'. Run from the repo root."""
import csv, datetime, pathlib, numpy as np, openpyxl
H = pathlib.Path(__file__).resolve().parent
wb = openpyxl.load_workbook(H / 'abs_rba' / 'abs_5232_gengov_fin_assets_liabilities.xlsx', read_only=True, data_only=True)
rows = list(wb['Data1'].iter_rows(values_only=True))
ids = list(rows[9]); body = [r for r in rows[10:] if isinstance(r[0], datetime.datetime)]
def col(sid):
    j = ids.index(sid); out = {}
    for r in body:
        if r[j] is not None and r[j] != '':
            out[(r[0].year, (r[0].month - 1) // 3 + 1)] = float(r[j]) / 1000.0
    return out
nl_d, nfp_d = col('A83822809X'), col('A3416768J')
keys = sorted(nl_d); k0, k1 = keys[0], keys[-1]
kq = lambda k: k[0] * 4 + k[1] - 1
assert [kq(k) for k in keys] == list(range(kq(k0), kq(k1) + 1)), 'build_govt_accounts_q: net lending has a gap'
y = np.array([nl_d[k] for k in keys]); n = len(y)
def ma2x4(x):
    out = np.full(len(x), np.nan)
    for t in range(2, len(x) - 2):
        out[t] = (0.5 * x[t - 2] + x[t - 1] + x[t] + x[t + 1] + 0.5 * x[t + 2]) / 4.0
    return out
T = ma2x4(y); SI = y - T
w = np.array([1, 2, 3, 3, 3, 2, 1]) / 15.0
S1 = np.full(n, np.nan)
for q in range(4):
    idx = np.array([t for t in range(n) if (kq(keys[t]) % 4) == q and np.isfinite(SI[t])])
    v = SI[idx]; m = len(v); s = np.full(m, np.nan)
    for i in range(3, m - 3):
        s[i] = np.dot(w, v[i - 3:i + 4])
    good = np.where(np.isfinite(s))[0]
    s[:good[0]] = s[good[0]]; s[good[-1] + 1:] = s[good[-1]]
    S1[idx] = s
    for t in range(n):   # quarters without an SI (the series' first/last two): the nearest computed value of the same quarter
        if (kq(keys[t]) % 4) == q and not np.isfinite(S1[t]):
            S1[t] = s[0] if t < idx[0] else s[-1]
assert np.all(np.isfinite(S1)), 'build_govt_accounts_q: seasonal not finite'
M = ma2x4(S1)
for t in range(n):
    if not np.isfinite(M[t]):
        lo = min(max(t - 2, 0), n - 4); M[t] = S1[lo:lo + 4].mean()
S = S1 - M; sa = y - S
four = np.array([S[t:t + 4].sum() for t in range(n - 3)])
qm = lambda x, a, b: [round(float(np.mean([x[t] for t in range(n) if a <= keys[t][0] <= b and keys[t][1] == q])), 2) for q in (1, 2, 3, 4)]
print('GOVT ACCOUNTS: net lending %dQ%d..%dQ%d (%d q); nfp %d q' % (k0 + k1 + (n, len(nfp_d))))
print('  seasonal: max |4-quarter sum| %.3f $bn (scale: max |S| %.2f); sd nl %.2f -> nl_sa %.2f $bn' % (np.max(np.abs(four)), np.max(np.abs(S)), y.std(), sa.std()))
print('  quarter means of S 1993-2008 %s | 2009-2025 %s ($bn)' % (qm(S, 1993, 2008), qm(S, 2009, 2025)))
out = H / 'govt_accounts_q.csv'
with open(out, 'w', newline='') as f:
    wr = csv.writer(f); wr.writerow(['date', 'nl', 'nl_seas', 'nl_sa', 'nfp'])
    allk = sorted(set(keys) | set(nfp_d))
    for k in allk:
        i = keys.index(k) if k in nl_d else None
        g = lambda v: '' if v is None or not np.isfinite(v) else '%.6f' % v
        wr.writerow(['%dQ%d' % k, g(y[i] if i is not None else None), g(S[i] if i is not None else None), g(sa[i] if i is not None else None), g(nfp_d.get(k))])
print('wrote', out.relative_to(H.parent)); print('GOVT ACCOUNTS: DONE')
