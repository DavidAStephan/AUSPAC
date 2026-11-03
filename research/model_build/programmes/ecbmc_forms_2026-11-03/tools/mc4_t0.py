#!/usr/bin/env python3
"""mc4_t0.py -- programme MC, row MC4 Tier 0 (register §1.-1126): should the single export deflator AU_P_X_L (target p_QNM + 0.68*oil in A$) split into
a RESOURCE price (the model's resource exports = BOP items 1400+1450+1500, build_dbase.m:1414) and a NON-RESOURCE price, matching the volume split?
Data, raw files only: ABS 5302 Table 6 (data/abs_5302_t6_goods_credits.xlsx) current prices SA and chain volumes SA for metal ores and minerals, coal,
other mineral fuels, and general merchandise; the A$ commodity price index pcom_aud (data/real_commodity_prices_q.csv, RBA ICP in A$); the non-mining VA
deflator from the industry panel (data/au_industry_deflators_q.csv: (nom_total - nom_mining)/(vol_total - vol_mining)).
P_res = sum CP / sum CVM over the three resource items; P_nr = (CP_gm - CP_res)/(CVM_gm - CVM_res) (goods only; services are not in 5302).
BARS (fixed before the run): RESOURCE leg BUILT iff the long-run pass-through from log pcom_aud is significant (DOLS, NW s.e., t >= 2) and inside
[0.5, 1.2], AND the ECM speed is negative with |t| >= 2. NON-RESOURCE leg BUILT on p_QNM iff its long-run elasticity on log p_QNM is not rejected
against 1 (|t vs 1| < 2) and the ECM speed is negative with |t| >= 2. Sample 1990Q1-2025Q4. Token 'MC4 T0: DONE'."""
import csv, datetime, numpy as np, openpyxl, pathlib, sys
R = pathlib.Path('/Users/davidstephan/Documents/AUSPAC'); out = open(sys.argv[1], 'w') if len(sys.argv) > 1 else sys.stdout
p = lambda *a: print(*a, file=out)
rr = list(openpyxl.load_workbook(R / 'data/abs_5302_t6_goods_credits.xlsx', read_only=True)['Data1'].iter_rows(values_only=True)); sid = rr[9]
def ser(s):
    j = sid.index(s); return {(r[0].year, (r[0].month - 1)//3 + 1): float(r[j]) for r in rr[10:] if isinstance(r[0], datetime.datetime) and r[j] is not None}
CP = [ser(s) for s in ('A3535199W', 'A3535200V', 'A3535201W')]; CV = [ser(s) for s in ('A3535047K', 'A3535048L', 'A3535049R')]
CPg, CVg = ser('A3535189T'), ser('A3535040V')
pc = {};
for r in csv.DictReader(open(R / 'data/real_commodity_prices_q.csv')):
    pc[(int(r['date'][:4]), int(r['date'][-1]))] = float(r['pcom_aud'])
pq = {}
for r in csv.DictReader(open(R / 'data/au_industry_deflators_q.csv')):
    try:
        k = (int(r['date'][:4]), int(r['date'][-1])); pq[k] = (float(r['nom_total']) - float(r['nom_mining']))/(float(r['vol_total']) - float(r['vol_mining']))
    except (ValueError, KeyError): pass
ks = [k for k in sorted(CPg) if (1990, 1) <= k <= (2025, 4) and all(k in d for d in CP + CV + [CVg, pc, pq])]
cpr = np.array([sum(d[k] for d in CP) for k in ks]); cvr = np.array([sum(d[k] for d in CV) for k in ks])
lpr = np.log(cpr/cvr); lpn = np.log((np.array([CPg[k] for k in ks]) - cpr)/(np.array([CVg[k] for k in ks]) - cvr))
lpc = np.log(np.array([pc[k] for k in ks])); lpq = np.log(np.array([pq[k] for k in ks])); n = len(ks)
p(f'MC4 T0 | {ks[0][0]}Q{ks[0][1]}..{ks[-1][0]}Q{ks[-1][1]} N {n} | resource nominal share of goods credits, last 4 q {np.mean(cpr[-4:]/np.array([CPg[k] for k in ks[-4:]])):.3f}')
def ols(y, X):
    b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X @ b; return b, e
def nw(X, e, m=4):
    k = X*e[:, None]; S = k.T @ k
    for j in range(1, m + 1):
        G = k[j:].T @ k[:-j]; S += (1 - j/(m + 1))*(G + G.T)
    B = np.linalg.inv(X.T @ X); return np.sqrt(np.diag(B @ S @ B))
def dols(y, x, extra=None, L=2):
    dx = np.diff(x, prepend=np.nan); cols = [x, np.ones(n)] + ([extra] if extra is not None else [])
    for j in range(-L, L + 1): cols.append(np.roll(dx, -j))
    X = np.column_stack(cols); ok = np.all(np.isfinite(X), 1) & np.isfinite(y); ok[:L + 1] = False; ok[-L:] = False
    b, e = ols(y[ok], X[ok]); s = nw(X[ok], e); return b, s, ok
def ecm(y, x, beta, c):
    g = y - beta*x - c; dy = np.diff(y); dx = np.diff(x)
    X = np.column_stack([g[1:-1], dx[1:], dy[:-1], np.ones(n - 2)]); b, e = ols(dy[1:], X); s = nw(X, e)
    return b, s, e
for nm, y, x, xn in [('RESOURCE price on log pcom_aud', lpr, lpc, 'pcom_aud'), ('NON-RESOURCE price on log p_QNM', lpn, lpq, 'p_QNM')]:
    b, s, ok = dols(y, x); p(f'\n{nm}: DOLS long run {xn} {b[0]:+.3f} (NW s.e. {s[0]:.3f}, t vs 0 {b[0]/s[0]:+.2f}, t vs 1 {(b[0]-1)/s[0]:+.2f}), N {ok.sum()}')
    be, se, e = ecm(y, x, b[0], b[1])
    p(f'  ECM: speed {be[0]:+.4f} (t {be[0]/se[0]:+.2f}), impact d{xn} {be[1]:+.3f} (t {be[1]/se[1]:+.2f}), own lag {be[2]:+.3f} (t {be[2]/se[2]:+.2f}); residual sd {e.std():.4f}')
b, s, ok = dols(lpn, lpq, extra=lpc); p(f'  NON-RESOURCE with pcom_aud too: p_QNM {b[0]:+.3f} (t vs 1 {(b[0]-1)/s[0]:+.2f}), pcom_aud {b[2]:+.3f} (t {b[2]/s[2]:+.2f})')
lpx = np.log((np.array([CPg[k] for k in ks]))/(np.array([CVg[k] for k in ks])))
b, s, ok = dols(lpx, lpq, extra=lpc); p(f'\nAGGREGATE goods price on p_QNM and pcom_aud (the record has p_QNM + 0.68*oil): p_QNM {b[0]:+.3f} (t vs 1 {(b[0]-1)/s[0]:+.2f}), pcom_aud {b[2]:+.3f} (t {b[2]/s[2]:+.2f})')
p('\nMC4 T0: DONE')
