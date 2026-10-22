#!/usr/bin/env python3
"""build_business_investment_q.py -- ROW SP.M6 data (R291 queue item 11; RULING R307, register §1.-954). A two-level Denton:
  inputs  data/mining_investment_quarterly_cvm.csv, data/nonmining_investment_quarterly_cvm.csv  (the existing Denton disaggregations of annual 5204
          Table 64 industry GFCF on the 5625 capex survey; columns fy and extrapolated) and the RAW 5206 quarterly private business investment
          (data/abs_rba/abs_5206_vol.xlsx, A2304095K, chain volume, SA, $m);
  level 1 the TOTAL: 5206 private business investment, Denton-benchmarked (proportional first differences, Denton 1971) to the ANNUAL industry totals
          sum over each financial year of (mining + non-mining market) -- benchmarked years only (extrapolated = 0); beyond the last benchmark the
          solution carries the last ratio forward on the 5206 indicator (the Denton property);
  level 2 the SPLIT: the total x the existing Denton mining share mining_q / (mining_q + nm_q).
So the annual industry levels are kept exactly, the combined quarterly MOVEMENT follows the published aggregate, and the split is the capex-based one.
Output data/business_investment_q.csv: ib_m, ib_nm ($m, CVM), total, the 5206 indicator, benchmarked flag. Token 'BUSINESS INVESTMENT: DONE'."""
import csv, pathlib, datetime, numpy as np, openpyxl
H = pathlib.Path(__file__).resolve().parent
def rd(f, col):
    out = {}
    for r in csv.DictReader(open(H / f, encoding='utf-8-sig')):
        d = datetime.date.fromisoformat(r['date']); out[(d.year, (d.month - 1) // 3 + 1)] = (float(r[col]), int(r['fy']), int(r['extrapolated']))
    return out
M, N = rd('mining_investment_quarterly_cvm.csv', 'mining_gfcf_cvm_q'), rd('nonmining_investment_quarterly_cvm.csv', 'nm_gfcf_cvm_q')
wb = openpyxl.load_workbook(H / 'abs_rba' / 'abs_5206_vol.xlsx', read_only=True, data_only=True); rr = list(wb['Data1'].iter_rows(values_only=True))
j = list(rr[9]).index('A2304095K'); BI = {(r[0].year, (r[0].month - 1) // 3 + 1): float(r[j]) for r in rr[10:] if isinstance(r[0], datetime.datetime) and r[j] is not None}
keys = sorted(k for k in M if k in N and k in BI)
kq = lambda k: k[0] * 4 + k[1] - 1
assert [kq(k) for k in keys] == list(range(kq(keys[0]), kq(keys[-1]) + 1)), 'build_business_investment_q: a gap in the quarters'
assert all(M[k][1] == N[k][1] and M[k][2] == N[k][2] for k in keys), 'build_business_investment_q: the two files disagree on fy / extrapolated'
n = len(keys); ind = np.array([BI[k] for k in keys]); tot0 = np.array([M[k][0] + N[k][0] for k in keys])
fy = np.array([M[k][1] for k in keys]); ext = np.array([M[k][2] for k in keys])
years = [y for y in sorted(set(fy[ext == 0])) if (fy == y).sum() == 4 and (ext[fy == y] == 0).all()]
B = np.zeros((len(years), n)); b = np.zeros(len(years))
for i, y in enumerate(years): B[i, fy == y] = 1.0; b[i] = tot0[fy == y].sum()
# Denton proportional first differences: min sum_t (x_t/i_t - x_{t-1}/i_{t-1})^2  s.t.  B x = b   (x = diag(i) r, minimise over r)
import scipy.sparse as sp, scipy.sparse.linalg as spl   # sparse throughout: the dense BLAS path raised FP warnings (the HP-filter lesson, SP.M1a)
D = sp.diags([-np.ones(n - 1), np.ones(n - 1)], [0, 1], shape=(n - 1, n), format='csc'); Q = (D.T @ D).tocsc()
Bi = sp.csc_matrix(B * ind[None, :])
KKT = sp.bmat([[2 * Q, Bi.T], [Bi, None]], format='csc')
rhs = np.r_[np.zeros(n), b]; sol = spl.spsolve(KKT, rhs); x = ind * sol[:n]
kres = np.max(np.abs(KKT @ sol - rhs)); assert kres < 1e-6 * np.max(np.abs(b)), 'build_business_investment_q: the KKT system is not solved (%.2e)' % kres
err = np.max(np.abs(np.array([x[fy == y].sum() for y in years]) - b) / b); assert err < 1e-9, 'build_business_investment_q: benchmarks not met (%.2e)' % err
share = np.array([M[k][0] / (M[k][0] + N[k][0]) for k in keys]); ibm, ibnm = x * share, x * (1 - share)
g = lambda v: np.diff(np.log(v)); c_old = np.corrcoef(g(tot0), g(ind))[0, 1]; c_new = np.corrcoef(g(x), g(ind))[0, 1]
with open(H / 'business_investment_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'ib_m', 'ib_nm', 'total', 'bi_5206', 'benchmarked'])
    for i, k in enumerate(keys): w.writerow(['%dQ%d' % k, '%.6f' % ibm[i], '%.6f' % ibnm[i], '%.6f' % x[i], '%.1f' % ind[i], int(fy[i] in years)])
print('BUSINESS INVESTMENT: %dQ%d..%dQ%d (%d q), %d benchmark years (FY%d..FY%d), max benchmark error %.1e' % (keys[0] + keys[-1] + (n, len(years), years[0], years[-1], err)))
print('  q/q growth corr with 5206 private BI: the old split total %.3f -> the reconciled total %.3f; level ratio to 5206 %.3f..%.3f' % (c_old, c_new, (x / ind).min(), (x / ind).max()))
print('wrote data/business_investment_q.csv'); print('BUSINESS INVESTMENT: DONE')
