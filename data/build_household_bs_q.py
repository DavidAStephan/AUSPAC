#!/usr/bin/env python3
"""build_household_bs_q.py -- ROW SP.M1a data (R291 queue item 6; RULING R293: household gaps against a statistical trend of their own data). From RAW files:
  RBA E2 (data/abs_rba/rba_e2_data.csv; quarter-end):  BHFDDIT household debt / income (%), BHFADIT assets / income (%), BHFADIFA financial assets / income (%)
  ABS 5206 household income account (data/abs_rba/abs_5206_household_income.xlsx, Data1): A2302926A interest payable on dwellings, A2302927C on consumer debt,
                                                        A2302939L gross disposable income
Series in the model's units (archive/au_pac.mod: d2y_gap a fractional deviation -- kappa_debt "debt ~30% of housing value"; fwstock_gap and wealth_gap
fractional; the DSR in pp of income, d2y_ss "4x annual debt/income"):
  d2y  = log(BHFDDIT/100)                    fw  = log(BHFADIFA/100)      wealth = log((BHFADIT - BHFDDIT)/100)   (net worth / income)
  dsr  = 100*(A2302926A + A2302927C)/A2302939L    (interest payable, pp of disposable income -- rebuilt from raw 5206; it replaces data/au_household_dsr_q.csv,
                                                    whose provenance is disputed)
Each gap = the series minus its HP(lambda 1600, two-sided) trend over the series' own span (R293); `*_gap_lin` = minus a linear trend, REPORTED beside.
Output data/household_bs_q.csv; token 'HOUSEHOLD BS: DONE'. Run from the repo root."""
import csv, re, datetime, pathlib, numpy as np, openpyxl
H = pathlib.Path(__file__).resolve().parent
def hp(y, lam=1600.0):
    """HP trend by a SPARSE solve of (I + lam D'D) tau = y (a dense BLAS matmul raised FP warnings and a 1e-4 first-order-condition residual)."""
    import scipy.sparse as sp, scipy.sparse.linalg as spl
    n = len(y); D = sp.diags([np.ones(n - 2), -2 * np.ones(n - 2), np.ones(n - 2)], [0, 1, 2], shape=(n - 2, n), format='csc')
    tau = spl.spsolve((sp.identity(n, format='csc') + lam * (D.T @ D)).tocsc(), y)
    foc = tau - y + lam * (D.T @ (D @ tau)); assert np.max(np.abs(foc)) < 1e-9, np.max(np.abs(foc))
    return tau
rows = list(csv.reader(open(H / 'abs_rba' / 'rba_e2_data.csv', encoding='utf-8-sig')))
ids = next(r for r in rows if r and r[0] == 'Series ID'); body = [r for r in rows if r and re.match(r'\d{2}/\d{2}/\d{4}$', r[0])]
def e2(sid):
    j = ids.index(sid); out = {}
    for r in body:
        if j < len(r) and r[j]:
            d = datetime.datetime.strptime(r[0], '%d/%m/%Y'); out[(d.year, (d.month - 1) // 3 + 1)] = float(r[j])
    return out
deb, ass, fin = e2('BHFDDIT'), e2('BHFADIT'), e2('BHFADIFA')
wb = openpyxl.load_workbook(H / 'abs_rba' / 'abs_5206_household_income.xlsx', read_only=True); rr = list(wb['Data1'].iter_rows(values_only=True)); sid = rr[9]
def a(s):
    j = sid.index(s); return {(r[0].year, (r[0].month - 1) // 3 + 1): float(r[j]) for r in rr[10:] if isinstance(r[0], datetime.datetime) and r[j] is not None}
idw, icd, gdi = a('A2302926A'), a('A2302927C'), a('A2302939L')
series = {'d2y': {k: np.log(v / 100) for k, v in deb.items()}, 'fw': {k: np.log(v / 100) for k, v in fin.items()},
          'wealth': {k: np.log((ass[k] - deb[k]) / 100) for k in ass if k in deb},
          'dsr': {k: 100 * (idw[k] + icd[k]) / gdi[k] for k in gdi if k in idw and k in icd}}
cols = {}; rep = []
for nm, s in series.items():
    ks = sorted(k for k in s if k >= (1988, 1)); y = np.array([s[k] for k in ks]); t = np.arange(len(y))
    tr = hp(y); lin = np.polyval(np.polyfit(t, y, 1), t)
    cols[nm] = dict(zip(ks, zip(y, y - tr, y - lin)))
    g = y - tr; rep.append(f'  {nm:6s} {ks[0][0]}Q{ks[0][1]}..{ks[-1][0]}Q{ks[-1][1]} ({len(ks)} q): level {y[0]:+.3f} -> {y[-1]:+.3f}; HP gap sd {g.std():.4f}, '
                           f'last {g[-1]:+.4f}; linear gap sd {(y - lin).std():.4f}, last {(y - lin)[-1]:+.4f}')
keys = sorted(set().union(*[set(c) for c in cols.values()]))
with open(H / 'household_bs_q.csv', 'w', newline='') as f:
    w = csv.writer(f); hdr = ['date'] + [f'{n}{x}' for n in cols for x in ('', '_gap', '_gap_lin')]; w.writerow(hdr)
    for k in keys:
        row = [f'{k[0]}Q{k[1]}']
        for n in cols: row += [f'{v:.8f}' for v in cols[n][k]] if k in cols[n] else ['', '', '']
        w.writerow(row)
print('HOUSEHOLD BS | RBA E2 + ABS 5206; gaps vs HP(1600) (R293)'); print('\n'.join(rep)); print('HOUSEHOLD BS: DONE')
