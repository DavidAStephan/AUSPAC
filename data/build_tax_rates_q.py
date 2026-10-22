#!/usr/bin/env python3
"""build_tax_rates_q.py -- ROW SP.M2 data (R291 queue item 10; RULINGS R304-R306, register §1.-952). From RAW ABS workbooks (seasonally adjusted, $m):
  data/abs_rba/abs_5206_taxes.xlsx           A2302784F GST, A2302783C sales taxes, A2323360T company income tax, A2302780W land taxes,
                                             A2302782A taxes on financial and capital transactions (mostly conveyancing stamp duty)
  data/abs_rba/abs_5206_hfce.xlsx            A2302236T household final consumption expenditure, current prices
  data/abs_rba/abs_5206_income_from_gdp.xlsx A2303369R total corporations' gross operating surplus (5206 Table 7, downloaded 2026-10-22)
  data/abs_rba/abs_5232_household_balance_sheet.xlsx  A83728305F household residential land and dwellings, $bn, end of quarter (Original)
Output data/tax_rates_q.csv (fractions):
  gst_rate  = (GST + sales taxes) / nominal consumption;  gst_gap = gst_rate less its own mean in each regime, the step at 2000Q3 (R304)
  cit_rate  = company tax / corporate GOS;                 cit_gap = cit_rate less its mean (R305)
  prop_rate = 4 x land taxes / residential stock (ANNUAL);  stamp_rate = 4 x stamp duty / residential stock (ANNUAL);
  prop_gap, stamp_gap = each less an HP(1600) trend of its own data (R306; sparse solve, first-order condition asserted)
The model's per-quarter bridge for the property tax (/4) is applied in auspac/blocks/dwelling.m. Token 'TAX RATES: DONE'. Run from the repo root."""
import csv, pathlib, datetime, numpy as np, openpyxl
H = pathlib.Path(__file__).resolve().parent; A = H / 'abs_rba'
def hp(y, lam=1600.0):
    import scipy.sparse as sp, scipy.sparse.linalg as spl
    n = len(y); D = sp.diags([np.ones(n - 2), -2 * np.ones(n - 2), np.ones(n - 2)], [0, 1, 2], shape=(n - 2, n), format='csc')
    tau = spl.spsolve((sp.identity(n, format='csc') + lam * (D.T @ D)).tocsc(), y)
    foc = tau - y + lam * (D.T @ (D @ tau)); assert np.max(np.abs(foc)) < 1e-9, np.max(np.abs(foc))
    return tau
def ser(f, sid):
    wb = openpyxl.load_workbook(A / f, read_only=True, data_only=True); rr = list(wb['Data1'].iter_rows(values_only=True)); j = list(rr[9]).index(sid)
    return {(r[0].year, (r[0].month - 1) // 3 + 1): float(r[j]) for r in rr[10:] if isinstance(r[0], datetime.datetime) and r[j] is not None}
gst, st, cit, land, fct = (ser('abs_5206_taxes.xlsx', s) for s in ('A2302784F', 'A2302783C', 'A2323360T', 'A2302780W', 'A2302782A'))
hfce = ser('abs_5206_hfce.xlsx', 'A2302236T'); gos = ser('abs_5206_income_from_gdp.xlsx', 'A2303369R')
stock = ser('abs_5232_household_balance_sheet.xlsx', 'A83728305F')   # $bn
K0 = (1993, 1)
keys = sorted(k for k in hfce if k >= K0 and k in gos)
kq = lambda k: k[0] * 4 + k[1] - 1
out = {k: {} for k in keys}
gr = np.array([(gst.get(k, 0.0) + st.get(k, 0.0)) / hfce[k] for k in keys])
pre = np.array([k < (2000, 3) for k in keys])
gg = gr - np.where(pre, gr[pre].mean(), gr[~pre].mean())
cr = np.array([cit[k] / gos[k] for k in keys]); cg = cr - cr.mean()
for i, k in enumerate(keys): out[k].update(gst_rate=gr[i], gst_gap=gg[i], cit_rate=cr[i], cit_gap=cg[i])
sk = [k for k in keys if k in stock and k in land and k in fct]
assert [kq(k) for k in sk] == list(range(kq(sk[0]), kq(sk[-1]) + 1)), 'build_tax_rates_q: the residential stock has a gap'
pr = np.array([4 * land[k] / (1000 * stock[k]) for k in sk]); sr = np.array([4 * fct[k] / (1000 * stock[k]) for k in sk])
pg, sg = pr - hp(pr), sr - hp(sr)
for i, k in enumerate(sk): out[k].update(prop_rate=pr[i], prop_gap=pg[i], stamp_rate=sr[i], stamp_gap=sg[i])
cols = ['gst_rate', 'gst_gap', 'cit_rate', 'cit_gap', 'prop_rate', 'prop_gap', 'stamp_rate', 'stamp_gap']
with open(H / 'tax_rates_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date'] + cols)
    for k in keys: w.writerow(['%dQ%d' % k] + ['%.8f' % out[k][c] if c in out[k] else '' for c in cols])
print('TAX RATES: %dQ%d..%dQ%d (%d q); stock %dQ%d..%dQ%d' % (keys[0] + keys[-1] + (len(keys),) + sk[0] + sk[-1]))
print('  gst rate pre-2000 mean %.4f, post %.4f; gap sd %.4f | cit rate mean %.4f, gap sd %.4f' % (gr[pre].mean(), gr[~pre].mean(), gg.std(), cr.mean(), cg.std()))
print('  prop rate %.4f..%.4f p.a., HP gap sd %.5f | stamp rate %.4f..%.4f p.a., HP gap sd %.5f' % (pr.min(), pr.max(), pg.std(), sr.min(), sr.max(), sg.std()))
print('wrote data/tax_rates_q.csv'); print('TAX RATES: DONE')
