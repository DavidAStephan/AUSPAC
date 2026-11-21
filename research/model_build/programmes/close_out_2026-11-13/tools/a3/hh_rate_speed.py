# hh_rate_speed.py -- run from the repo root. The household framework review: speeds of the effective household interest rates (stage-1 account) toward
# the market rate, long-run pass-through one imposed, and the free long run beside it. Used by apply_HH3.py v2 (au_hh_kl, au_hh_kd).
import csv, numpy as np, re
A = {r['quarter']: r for r in csv.DictReader(open('research/model_build/programmes/close_out_2026-11-13/evidence/a3/hh/account/hh_account_q.csv'))}
M = list(csv.reader(open('data/manual_data_quarterly.csv'))); h = M[0]; jq = 0; jc = h.index('au_cash_rate')
cash = {}
for r in M[1:]:
    try: cash[r[jq]] = float(r[jc])
    except: pass
# mortgage SVR, quarterly average from monthly
F = list(csv.reader(open('data/abs_rba/rba_f5_data.csv', encoding='utf-8-sig'))); sid = [r for r in F if r and r[0] == 'Series ID'][0]; jm = sid.index('FILRHLBVS')
mm = {}
for r in F:
    if r and re.match(r'\d\d/\d\d/\d{4}', r[0]) and len(r) > jm and r[jm]:
        d, m, y = r[0].split('/'); q = '%sQ%d' % (y, (int(m) - 1) // 3 + 1); mm.setdefault(q, []).append(float(r[jm]))
mort = {q: np.mean(v) for q, v in mm.items()}
def norm(q):
    m = re.match(r'(\d{4})-(\d\d)-\d\d', q)
    if m: return '%sQ%d' % (m.group(1), (int(m.group(2)) - 1) // 3 + 1)
    return q
cash = {norm(k): v for k, v in cash.items()}
qs = sorted(A); print('account', qs[0], qs[-1], '| cash keys e.g.', list(cash)[:2], '| mort', len(mort))
def f(x):
    try: return float(x)
    except: return np.nan
rows = []
for i in range(1, len(qs)):
    q, p = qs[i], qs[i - 1]; a, b = A[q], A[p]
    liab, dep = f(b['B_LIAB']), f(b['B_DEP'])
    el = 400 * f(a['PP_TOT']) / liab if liab else np.nan     # total interest payable incl. rent? check
    el2 = 0.4 * (f(a['PP_INT_DW']) + f(a['PP_INT_CONS']) + f(a['PP_INT_UNINC'])) / liab if liab else np.nan
    ed = 0.4 * f(a['PI_INT']) / dep if dep else np.nan
    rows.append((norm(q), el2, ed, mort.get(norm(q), np.nan), cash.get(norm(q), np.nan)))
def speed(name, y, x, lo='1993Q1', hi='2024Q4'):
    d = [(r[0], r[y], r[x]) for r in rows if lo <= r[0] <= hi]
    Y = np.array([v[1] for v in d]); X = np.array([v[2] for v in d]); ok = ~np.isnan(Y) & ~np.isnan(X); ok[0] = False
    Yl = np.r_[np.nan, Y[:-1]]; ok &= ~np.isnan(Yl)
    # long run 1 imposed: dY = c + k*(X - Y(-1)) + e
    dY = Y[ok] - Yl[ok]; Z = np.c_[np.ones(ok.sum()), X[ok] - Yl[ok]]
    b, *_ = np.linalg.lstsq(Z, dY, rcond=None); e = dY - Z @ b; s2 = e @ e / (len(e) - 2); se = np.sqrt(np.diag(s2 * np.linalg.inv(Z.T @ Z)))
    # free long run: Y = c + a*Y(-1) + g*X
    Z2 = np.c_[np.ones(ok.sum()), Yl[ok], X[ok]]; b2, *_ = np.linalg.lstsq(Z2, Y[ok], rcond=None); e2 = Y[ok] - Z2 @ b2; s22 = e2 @ e2 / (len(e2) - 3); se2 = np.sqrt(np.diag(s22 * np.linalg.inv(Z2.T @ Z2)))
    lr = b2[2] / (1 - b2[1]); k = b[1]
    print('%-12s n %3d | LR 1 imposed: speed k %.3f (s.e. %.3f), 4-q cumulative %.3f | free: a %.3f g %.3f (s.e. %.3f), long run %.2f' % (name, ok.sum(), k, se[1], 1 - (1 - k) ** 4, b2[1], b2[2], se2[2], lr))
for lo, hi in (('1993Q1','2024Q4'), ('1993Q1','2019Q4'), ('2000Q1','2024Q4')):
    print(lo, hi); speed('liabilities', 1, 3, lo, hi); speed('deposits', 2, 4, lo, hi)
print([ (r[0], round(r[1],2), round(r[2],2), round(r[3],2), round(r[4],2)) for r in rows if r[0] in ('2008Q3','2019Q4','2026Q1')])
