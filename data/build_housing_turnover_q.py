#!/usr/bin/env python3
"""build_housing_turnover_q.py -- ROW SP.DN7a (R349, register 1.-1038): the HOUSING TURNOVER GAP on ABS 6432.0 (Total Value of Dwellings) Table 2 transfer COUNTS.
RAW file only: data/abs_rba/abs_6432_643202_transfers.xlsx, sheet Data1 (ORIGINAL, quarterly). The 30 columns are found by EXACT descriptor prefix ('Number of Established House Transfers' /
'Number of Attached Dwelling Transfers'), 15 each, never by position; their series IDs are asserted equal to the Tier 0's lists. Total = the sum of the 30 over the quarters ALL of them cover (2003Q3..).
Method (the Tier 0, tools/sp_d_n7_tier0.py): log total -> ONE additive classical X-11 pass on the logs (build_govt_accounts_q.py's algorithm) -> minus an HP(1600) trend of its own span (R293 convention;
data/build_household_bs_q.py's sparse solve). FIXED BEFORE THE RUN: the last quarter is DROPPED when its year-on-year change is below -15 % (late registrations; 2026Q2 is -24.9 %) and the series is
carried flat to the launch by the block. Writes data/housing_turnover_q.csv (date YYYYQn; to_gap, sa_log, transfers). Token 'HOUSING TURNOVER: DONE'. Run from anywhere."""
import csv, datetime, pathlib
import numpy as np, openpyxl, scipy.sparse as sp, scipy.sparse.linalg as spl
HERE = pathlib.Path(__file__).resolve().parent
SRC = HERE / 'abs_rba' / 'abs_6432_643202_transfers.xlsx'
HOUSES = ['A83728543L', 'A83728575F', 'A83728547W', 'A83728579R', 'A83728551L', 'A83728583F', 'A83728555W', 'A83728587R', 'A83728559F', 'A83728591F', 'A83728563W', 'A83728595R', 'A83728567F', 'A83728599X', 'A83728571W']
ATTACHED = ['A83728544R', 'A83728576J', 'A83728548X', 'A83728580X', 'A83728552R', 'A83728584J', 'A83728556X', 'A83728588T', 'A83728560R', 'A83728592J', 'A83728564X', 'A83728596T', 'A83728568J', 'A83728600W', 'A83728572X']
rows = list(openpyxl.load_workbook(SRC, read_only=True, data_only=True)['Data1'].iter_rows(values_only=True))
desc, typ, unit, ids = rows[0], rows[2], rows[1], list(rows[9])
assert ids[0] == 'Series ID' and typ[1] == 'Original'
pick = lambda prefix: [ids[j] for j in range(1, len(ids)) if isinstance(desc[j], str) and desc[j].startswith(prefix) and typ[j] == 'Original' and unit[j] == 'Number']
fh, fa = pick('Number of Established House Transfers'), pick('Number of Attached Dwelling Transfers')
assert len(fh) == 15 and len(fa) == 15, 'C1: %d house / %d attached transfer columns (need 15 / 15)' % (len(fh), len(fa))
assert sorted(fh) == sorted(HOUSES) and sorted(fa) == sorted(ATTACHED), 'C1: the descriptor-found columns are not the Tier 0 series IDs'
body = [r for r in rows[10:] if isinstance(r[0], datetime.datetime)]
key = lambda d: d.year * 4 + (d.month - 1) // 3
ser = {i: {key(r[0]): float(r[ids.index(i)]) for r in body if r[ids.index(i)] not in (None, '')} for i in fh + fa}
ks = sorted(set.intersection(*[set(v) for v in ser.values()])); assert ks == list(range(ks[0], ks[-1] + 1)), 'C2: gap in the quarters'
tot = np.array([sum(ser[i][k] for i in fh + fa) for k in ks])
yoy = tot[-1] / tot[-5] - 1; drop = yoy < -0.15
if drop: ks, tot = ks[:-1], tot[:-1]
def hp(y, lam=1600.0):
    n = len(y); Dm = sp.diags([1.0, -2.0, 1.0], [0, 1, 2], shape=(n - 2, n))
    tau = spl.spsolve((sp.identity(n, format='csc') + lam * (Dm.T @ Dm)).tocsc(), y)
    foc = (tau - y) + lam * (Dm.T @ (Dm @ tau)); assert np.max(np.abs(foc)) < 1e-8, 'HP first-order condition'
    return tau
def x11_additive(y):
    n = len(y); kq = np.arange(n) % 4
    def ma2x4(x):
        o = np.full(len(x), np.nan)
        for t in range(2, len(x) - 2): o[t] = (0.5 * x[t-2] + x[t-1] + x[t] + x[t+1] + 0.5 * x[t+2]) / 4.0
        return o
    Tr = ma2x4(y); SI = y - Tr; w = np.array([1, 2, 3, 3, 3, 2, 1]) / 15.0; S1 = np.full(n, np.nan)
    for q in range(4):
        idx = np.array([t for t in range(n) if kq[t] == q and np.isfinite(SI[t])]); v = SI[idx]; s = np.full(len(v), np.nan)
        for i in range(3, len(v) - 3): s[i] = np.dot(w, v[i-3:i+4])
        g = np.where(np.isfinite(s))[0]; s[:g[0]] = s[g[0]]; s[g[-1]+1:] = s[g[-1]]; S1[idx] = s
        for t in range(n):
            if kq[t] == q and not np.isfinite(S1[t]): S1[t] = s[0] if t < idx[0] else s[-1]
    M = ma2x4(S1)
    for t in range(n):
        if not np.isfinite(M[t]): lo = min(max(t - 2, 0), n - 4); M[t] = S1[lo:lo+4].mean()
    return y - (S1 - M)
y = np.log(tot); ysa = x11_additive(y); gap = ysa - hp(ysa)
assert abs(gap.mean()) < 0.05 and 0.05 < gap.std(ddof=1) < 0.2, 'C3: the gap has implausible moments (mean %.4f sd %.4f)' % (gap.mean(), gap.std(ddof=1))
with open(HERE / 'housing_turnover_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'to_gap', 'sa_log', 'transfers'])
    for k, g, s_, t_ in zip(ks, gap, ysa, tot): w.writerow(['%dQ%d' % (k // 4, k % 4 + 1), '%.10f' % g, '%.10f' % s_, '%d' % t_])
print('HOUSING TURNOVER | %dQ%d..%dQ%d (%d q); last quarter %s (yoy %+.1f %%); gap sd %.4f' % (ks[0] // 4, ks[0] % 4 + 1, ks[-1] // 4, ks[-1] % 4 + 1, len(ks), 'DROPPED' if drop else 'kept', 100 * yoy, gap.std(ddof=1)))
print('HOUSING TURNOVER: DONE')
