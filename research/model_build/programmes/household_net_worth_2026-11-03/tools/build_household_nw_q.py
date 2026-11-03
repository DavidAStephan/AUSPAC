#!/usr/bin/env python3
"""build_household_nw_q.py -- ROW NW data (principal 2026-11-03: "do the net worth built from ABS data like ECB-Base").
ECB-BASE (WP 2315, eqs 59-61): household wealth HHW = gross housing wealth GHW + net financial wealth NFW (financial assets less liabilities); other
non-financial assets are not modelled. From RAW files only:
  ABS 5232.0 Table 35 (data/abs_rba/abs_5232_household_balance_sheet.xlsx, Data1, $bn, quarter-end):
      A83728305F residential land and dwellings (GHW), A83722657A financial assets (FA), A83722670V liabilities (L), A83722648X net worth (memo)
  ABS 5206 household income account (data/abs_rba/abs_5206_household_income.xlsx, Data1): A2302939L gross disposable income (GDI, $m, quarterly)
Series, ratios to annualised GDI (the units of the RBA E2 ratios they sit beside):
  nw = log(HHW / (4*GDI)), ghw = log(GHW/(4*GDI)), fa = log(FA/(4*GDI)), li = log(L/(4*GDI)); each gap = series minus an HP(1600) trend of its own
  span (R293, the SP.M1a convention), `*_gap_lin` minus a linear trend, REPORTED.
Shares of HHW (s_g = GHW/HHW, s_f = FA/HHW, s_l = L/HHW, s_g + s_f - s_l = 1), printed for the last 4 quarters and the full-span mean.
Output: --out <csv> (default data/household_nw_q.csv); token 'HOUSEHOLD NW: DONE'. Run from the repo root."""
import sys, datetime, pathlib, numpy as np, openpyxl
ROOT = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else pathlib.Path('.')
OUT = pathlib.Path(sys.argv[sys.argv.index('--out') + 1]) if '--out' in sys.argv else ROOT / 'data' / 'household_nw_q.csv'
D = ROOT / 'data' / 'abs_rba'
def hp(y, lam=1600.0):
    import scipy.sparse as sp, scipy.sparse.linalg as spl
    n = len(y); Dm = sp.diags([np.ones(n - 2), -2 * np.ones(n - 2), np.ones(n - 2)], [0, 1, 2], shape=(n - 2, n), format='csc')
    tau = spl.spsolve((sp.identity(n, format='csc') + lam * (Dm.T @ Dm)).tocsc(), y)
    assert np.max(np.abs(tau - y + lam * (Dm.T @ (Dm @ tau)))) < 1e-9
    return tau
def absx(path, sids):
    rr = list(openpyxl.load_workbook(path, read_only=True)['Data1'].iter_rows(values_only=True)); sid = rr[9]
    out = {}
    for s in sids:
        j = sid.index(s)
        out[s] = {(r[0].year, (r[0].month - 1) // 3 + 1): float(r[j]) for r in rr[10:] if isinstance(r[0], datetime.datetime) and r[j] is not None}
    return out
b = absx(D / 'abs_5232_household_balance_sheet.xlsx', ['A83728305F', 'A83722657A', 'A83722670V', 'A83722648X'])
y = absx(D / 'abs_5206_household_income.xlsx', ['A2302939L'])['A2302939L']
G, F, L, NWm = b['A83728305F'], b['A83722657A'], b['A83722670V'], b['A83722648X']
ks = sorted(k for k in G if k in F and k in L and k in y)
inc = np.array([4 * y[k] / 1000 for k in ks])                     # $m quarterly -> $bn annualised: the visible bridge
g, f, l = (np.array([d[k] for k in ks]) for d in (G, F, L)); hhw = g + f - l
ser = {'nw': np.log(hhw / inc), 'ghw': np.log(g / inc), 'fa': np.log(f / inc), 'li': np.log(l / inc)}
t = np.arange(len(ks)); cols = {}
for nm, v in ser.items():
    cols[nm] = (v, v - hp(v), v - np.polyval(np.polyfit(t, v, 1), t))
print(f'HOUSEHOLD NW | ABS 5232 T35 + 5206; HHW = GHW + FA - L (ECB-BASE eq 59); {ks[0][0]}Q{ks[0][1]}..{ks[-1][0]}Q{ks[-1][1]} ({len(ks)} q)')
sh = np.vstack([g / hhw, f / hhw, l / hhw]).T
print(f'  shares of HHW, last 4 q: s_g {sh[-4:,0].mean():.4f} s_f {sh[-4:,1].mean():.4f} s_l {sh[-4:,2].mean():.4f} (s_g+s_f-s_l {sh[-4:,0].mean()+sh[-4:,1].mean()-sh[-4:,2].mean():.6f})')
print(f'  shares of HHW, full mean: s_g {sh[:,0].mean():.4f} s_f {sh[:,1].mean():.4f} s_l {sh[:,2].mean():.4f}; first {sh[0].round(3)}')
print(f'  HHW / ABS net worth, last q {hhw[-1] / NWm[ks[-1]]:.4f} (the gap is other non-financial assets, not modelled, ECB-BASE fn 35)')
for nm in ser:
    v, hg, lg = cols[nm]; print(f'  {nm:4s} level {v[0]:+.3f} -> {v[-1]:+.3f}; HP gap sd {hg.std():.4f} last {hg[-1]:+.4f}; linear gap sd {lg.std():.4f}')
s = sh[-4:].mean(0); comp = s[0] * cols['ghw'][1] + s[1] * cols['fa'][1] - s[2] * cols['li'][1]
e = cols['nw'][1] - comp
print(f'  CONTROL identity (fixed last-4q shares, HP gaps): nw_gap - (s_g ghw + s_f fa - s_l li) sd {e.std():.5f} max {np.abs(e).max():.5f} vs sd nw_gap {cols["nw"][1].std():.5f}; corr {np.corrcoef(comp, cols["nw"][1])[0,1]:.4f}')
OUT.parent.mkdir(parents=True, exist_ok=True)
with open(OUT, 'w') as fo:
    fo.write('date,' + ','.join(f'{n}{x}' for n in ser for x in ('', '_gap', '_gap_lin')) + '\n')
    for i, k in enumerate(ks):
        fo.write(f'{k[0]}Q{k[1]},' + ','.join(f'{cols[n][j][i]:.8f}' for n in ser for j in range(3)) + '\n')
print(f'  wrote {OUT}'); print('HOUSEHOLD NW: DONE')
