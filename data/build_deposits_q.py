#!/usr/bin/env python3
"""build_deposits_q.py -- ROW SP.M1d data (R291 queue item 6; RULINGS R296/R297, register §1.-940). From RAW files:
  RBA F4 (data/abs_rba/rba_f4_data.csv; monthly, % p.a.): FRDIRBTD10K3M banks' 3-month term deposit rate ($10000), the quarterly MEAN of its months (R296)
  ABS 5206 household income account (data/abs_rba/abs_5206_household_income.xlsx, Data1, seasonally adjusted): A85125541J property income receivable --
      interest (imputed interest excluded), A2302939L gross disposable income
Output data/deposits_q.csv: td3m (% p.a.); dep_inc = 100 x A85125541J / A2302939L (pp of income); dep_inc_gap = dep_inc minus its HP(lambda 1600,
two-sided) trend over its own span (R297, the R293 rule of the debt-service ratio); dep_inc_gap_lin (minus a linear trend) REPORTED beside.
The model's unit bridge (AU_I_DEP_GAP = td3m/4 - i_ss, %/q) is applied in fiscal.m. Token 'DEPOSITS: DONE'. Run from the repo root."""
import csv, re, datetime, pathlib, numpy as np, openpyxl
H = pathlib.Path(__file__).resolve().parent
def hp(y, lam=1600.0):
    """HP trend by a SPARSE solve of (I + lam D'D) tau = y, the first-order condition asserted (the build_household_bs_q.py routine)."""
    import scipy.sparse as sp, scipy.sparse.linalg as spl
    n = len(y); D = sp.diags([np.ones(n - 2), -2 * np.ones(n - 2), np.ones(n - 2)], [0, 1, 2], shape=(n - 2, n), format='csc')
    tau = spl.spsolve((sp.identity(n, format='csc') + lam * (D.T @ D)).tocsc(), y)
    foc = tau - y + lam * (D.T @ (D @ tau)); assert np.max(np.abs(foc)) < 1e-9, np.max(np.abs(foc))
    return tau
rows = list(csv.reader(open(H / 'abs_rba' / 'rba_f4_data.csv', encoding='utf-8-sig')))
ids = next(r for r in rows if r and r[0] == 'Series ID'); j = ids.index('FRDIRBTD10K3M')
mon = {}
for r in rows:
    if r and re.match(r'\d{2}/\d{2}/\d{4}$', r[0]) and j < len(r) and r[j]:
        d = datetime.datetime.strptime(r[0], '%d/%m/%Y'); mon.setdefault((d.year, (d.month - 1) // 3 + 1), []).append(float(r[j]))
td = {k: float(np.mean(v)) for k, v in mon.items() if len(v) == 3}   # complete quarters only
wb = openpyxl.load_workbook(H / 'abs_rba' / 'abs_5206_household_income.xlsx', read_only=True, data_only=True)
rr = list(wb['Data1'].iter_rows(values_only=True)); ii = list(rr[9])
def a(sid):
    k = ii.index(sid); return {(r[0].year, (r[0].month - 1) // 3 + 1): float(r[k]) for r in rr[10:] if isinstance(r[0], datetime.datetime) and r[k] is not None}
ir, gdi = a('A85125541J'), a('A2302939L')
keys = sorted(k for k in ir if k in gdi and gdi[k] != 0)
kq = lambda k: k[0] * 4 + k[1] - 1
assert [kq(k) for k in keys] == list(range(kq(keys[0]), kq(keys[-1]) + 1)), 'build_deposits_q: deposit income has a gap'
di = np.array([100.0 * ir[k] / gdi[k] for k in keys]); gap = di - hp(di)
t = np.arange(len(di)); gl = di - np.polyval(np.polyfit(t, di, 1), t)
out = H / 'deposits_q.csv'
allk = sorted(set(keys) | set(td))
with open(out, 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'td3m', 'dep_inc', 'dep_inc_gap', 'dep_inc_gap_lin'])
    for k in allk:
        i = keys.index(k) if k in ir and k in gdi else None
        fm = lambda v: '' if v is None else '%.6f' % v
        w.writerow(['%dQ%d' % k, fm(td.get(k)), fm(di[i] if i is not None else None), fm(gap[i] if i is not None else None), fm(gl[i] if i is not None else None)])
tk = sorted(td)
print('DEPOSITS: td3m %dQ%d..%dQ%d (%d q); dep_inc %dQ%d..%dQ%d (%d q), %.2f..%.2f pp' % (tk[0] + tk[-1] + (len(tk),) + keys[0] + keys[-1] + (len(keys), di.min(), di.max())))
print('  dep_inc gap (HP) sd %.3f, last %+.3f | linear-trend gap sd %.3f, last %+.3f' % (gap.std(), gap[-1], gl.std(), gl[-1]))
print('wrote', out.relative_to(H.parent)); print('DEPOSITS: DONE')
