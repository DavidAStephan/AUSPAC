#!/usr/bin/env python3
"""build_bop_nfa_q.py -- ROW SP.L4 data (audit L4; RULINGS R313/R314, register §1.-964/-966). From the RAW ABS 5302 workbooks ($m, ORIGINAL):
  data/abs_rba/abs_5302_iip_niip.xlsx   A3484240C net international investment position, end of quarter (net LIABILITIES positive)
  data/abs_rba/abs_5302_bop_summary.xlsx A3533958L goods and services balance, A3533978W primary income balance (flows in the quarter)
  data/abs_rba/abs_5206_income_from_gdp.xlsx A2304418T GDP, current prices, SA ($m)
Output data/bop_nfa_q.csv: nfa = -NIIP (net foreign ASSETS, the model's sign) and tb_sa, pi_sa (the two flows seasonally adjusted by one pass of the
classical X-11 moving-seasonal steps, additive: the routine of data/build_govt_accounts_q.py), in $m; and, in % of QUARTERLY GDP (R314): nfa_pct, nfa_lev =
nfa_pct less its mean over 1993Q1+, nfa_bar = the HP(1600) trend of nfa_pct less the same mean, tb_gap = 100 tb_sa/GDP less its HP trend, io_gap = minus
100 pi_sa/GDP less its HP trend (HP by a sparse solve, the first-order condition asserted; on the quarters every input covers from 1993Q1).
Token 'BOP NFA: DONE'. Run from the repo root."""
import csv, pathlib, datetime, numpy as np, openpyxl
H = pathlib.Path(__file__).resolve().parent; A = H / 'abs_rba'
def ser(f, sid):
    wb = openpyxl.load_workbook(A / f, read_only=True, data_only=True); rr = list(wb['Data1'].iter_rows(values_only=True)); j = list(rr[9]).index(sid)
    return {(r[0].year, (r[0].month - 1) // 3 + 1): float(r[j]) for r in rr[10:] if isinstance(r[0], datetime.datetime) and r[j] is not None}
kq = lambda k: k[0] * 4 + k[1] - 1
def ma2x4(x):
    out = np.full(len(x), np.nan)
    for t in range(2, len(x) - 2): out[t] = (0.5 * x[t - 2] + x[t - 1] + x[t] + x[t + 1] + 0.5 * x[t + 2]) / 4.0
    return out
def x11_sa(d):
    """One pass of the X-11 moving-seasonal steps, additive; returns {quarter: (sa, seasonal)}."""
    keys = sorted(d); assert [kq(k) for k in keys] == list(range(kq(keys[0]), kq(keys[-1]) + 1)), 'x11_sa: a gap'
    y = np.array([d[k] for k in keys]); n = len(y); SI = y - ma2x4(y); w = np.array([1, 2, 3, 3, 3, 2, 1]) / 15.0; S1 = np.full(n, np.nan)
    for q in range(4):
        idx = np.array([t for t in range(n) if kq(keys[t]) % 4 == q and np.isfinite(SI[t])]); v = SI[idx]; m = len(v); s = np.full(m, np.nan)
        for i in range(3, m - 3): s[i] = np.dot(w, v[i - 3:i + 4])
        g = np.where(np.isfinite(s))[0]; s[:g[0]] = s[g[0]]; s[g[-1] + 1:] = s[g[-1]]; S1[idx] = s
        for t in range(n):
            if kq(keys[t]) % 4 == q and not np.isfinite(S1[t]): S1[t] = s[0] if t < idx[0] else s[-1]
    M = ma2x4(S1)
    for t in range(n):
        if not np.isfinite(M[t]): lo = min(max(t - 2, 0), n - 4); M[t] = S1[lo:lo + 4].mean()
    S = S1 - M; return {k: (y[i] - S[i], S[i]) for i, k in enumerate(keys)}, np.max(np.abs([S[t:t + 4].sum() for t in range(n - 3)])), np.max(np.abs(S))
niip = ser('abs_5302_iip_niip.xlsx', 'A3484240C')
tb, pi = ser('abs_5302_bop_summary.xlsx', 'A3533958L'), ser('abs_5302_bop_summary.xlsx', 'A3533978W')
K0 = (1988, 1)
tb = {k: v for k, v in tb.items() if k >= K0}; pi = {k: v for k, v in pi.items() if k >= K0}
tbs, e1, m1 = x11_sa(tb); pis, e2, m2 = x11_sa(pi)
def hp(y, lam=1600.0):
    import scipy.sparse as sp, scipy.sparse.linalg as spl
    n = len(y); D = sp.diags([np.ones(n - 2), -2 * np.ones(n - 2), np.ones(n - 2)], [0, 1, 2], shape=(n - 2, n), format='csc')
    tau = spl.spsolve((sp.identity(n, format='csc') + lam * (D.T @ D)).tocsc(), y)
    foc = tau - y + lam * (D.T @ (D @ tau)); assert np.max(np.abs(foc)) < 1e-9 * max(1, np.max(np.abs(y))), np.max(np.abs(foc))
    return tau
gdp = ser('abs_5206_income_from_gdp.xlsx', 'A2304418T')
win = [k for k in sorted(gdp) if k >= (1993, 1) and k in niip and k in tbs and k in pis]
assert [kq(k) for k in win] == list(range(kq(win[0]), kq(win[-1]) + 1)), 'build_bop_nfa_q: a gap in the common window'
npct = np.array([-100 * niip[k] / gdp[k] for k in win]); tbp = np.array([100 * tbs[k][0] / gdp[k] for k in win]); iop = np.array([-100 * pis[k][0] / gdp[k] for k in win])
mu = npct.mean(); bar = hp(npct) - mu; tbg = tbp - hp(tbp); iog = iop - hp(iop)
W = {k: (npct[i], npct[i] - mu, bar[i], tbg[i], iog[i]) for i, k in enumerate(win)}
keys = sorted(set(niip) | set(tbs) | set(pis))
with open(H / 'bop_nfa_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'nfa', 'tb', 'tb_sa', 'pi', 'pi_sa', 'nfa_pct', 'nfa_lev', 'nfa_bar', 'tb_gap', 'io_gap'])
    fm = lambda v: '' if v is None else '%.6f' % v
    for k in keys:
        w.writerow(['%dQ%d' % k, fm(-niip[k] if k in niip else None), fm(tb.get(k)), fm(tbs[k][0] if k in tbs else None),
                    fm(pi.get(k)), fm(pis[k][0] if k in pis else None)] + [fm(x) for x in (W[k] if k in W else (None,) * 5)])
print('  %% of quarterly GDP, %dQ%d..%dQ%d: NFA mean %.1f, level %.1f -> %.1f; cyclical gap (level - bar) sd %.2f, last %+.2f; TB gap sd %.3f; INC_OUT gap sd %.3f'
      % (win[0] + win[-1] + (mu, npct[0] - mu, npct[-1] - mu, np.std(npct - mu - bar), npct[-1] - mu - bar[-1], tbg.std(), iog.std())))
nk, tk = sorted(niip), sorted(tbs)
print('BOP NFA: NIIP %dQ%d..%dQ%d (%d q); flows %dQ%d..%dQ%d (%d q)' % (nk[0] + nk[-1] + (len(nk),) + tk[0] + tk[-1] + (len(tk),)))
print('  seasonal: max |4-quarter sum| tb %.1f (max |S| %.1f), pi %.1f (max |S| %.1f) $m' % (e1, m1, e2, m2))
print('wrote data/bop_nfa_q.csv'); print('BOP NFA: DONE')
