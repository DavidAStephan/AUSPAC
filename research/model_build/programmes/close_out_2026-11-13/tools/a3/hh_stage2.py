#!/usr/bin/env python3
"""hh_stage2.py <repo root> <out folder> -- STAGE 2 of the household framework review (specs/a3/HH_FRAMEWORK.md): three candidate
consumption functions on ONE dataset (the stage-1 account), outside the model. A Tier 0 read: single-equation error-correction
regressions by OLS with Newey-West standard errors; long-run coefficients by the delta method; each estimate tested against the value
it would replace. Nothing here is the model's PAC estimator; the question is which FORM the Australian data can identify.

  (i)   PRESENT   c* = y_total + w log(net worth / income)            y_total = gross disposable income (property income and the dwelling surplus inside)
  (ii)  ECB       c* = yL + nT (yT - yL) + nP (yP - yL) + nW (w - yL)  three after-tax incomes and total net worth, weights summing to one
  (iii) MUELLBAUER c* = y_np + g1 NLA/Y + g2 IFA/Y + g3 HA/Y           y_np = non-property income; three balance-sheet parts over annual income
All three: the same dependent variable (the change in log real consumption per head), the same short-run block (the change in real
after-tax labour-and-transfer income per head, the change in the unemployment rate, the real cash rate), one dummy per quarter 2020Q1-2021Q4.
Run:  python3 hh_stage2.py /Users/davidstephan/Documents/AUSPAC <out>   (reads evidence/a3/hh/account/hh_account_q.csv from stage 1)."""
import sys, site, csv, os, math
sys.path.append(site.getusersitepackages())
import numpy as np, openpyxl
from scipy import stats

ROOT, OUT = sys.argv[1], sys.argv[2]; os.makedirs(OUT, exist_ok=True)
P = os.path.join(ROOT, 'research/model_build/programmes/close_out_2026-11-13')


def qk(s): return (int(s[:4]), int(s[5]))


def abs_series(fn, sid, monthly=False):
    wb = openpyxl.load_workbook(fn, read_only=True, data_only=True); out = {}
    for sn in [s for s in wb.sheetnames if s.startswith('Data')]:
        R = list(wb[sn].iter_rows(values_only=True)); k = next(i for i, r in enumerate(R) if r and r[0] == 'Series ID')
        if sid not in R[k]: continue
        j = R[k].index(sid)
        for r in R[k + 1:]:
            if r[0] is not None and hasattr(r[0], 'year') and isinstance(r[j], (int, float)):
                out.setdefault((r[0].year, (r[0].month - 1) // 3 + 1), []).append(float(r[j]))
    assert out, 'series %s not found in %s' % (sid, fn)
    return {q: sum(v) / len(v) for q, v in out.items() if (not monthly) or len(v) == 3}


A = {}
for r in csv.DictReader(open(os.path.join(P, 'evidence/a3/hh/account/hh_account_q.csv'))):
    A[qk(r['quarter'])] = {k: (float(v) if v not in ('', None) else None) for k, v in r.items() if k != 'quarter'}
CVM = abs_series(os.path.join(ROOT, 'data/abs_rba/abs_5206_hfce.xlsx'), 'A2303280V')        # HFCE chain volume, s.a., $m
UR = abs_series(os.path.join(ROOT, 'data/abs_rba/abs_6202_labour_force_jun2026.xlsx'), 'A84423050A', monthly=True)
POP = {}
for r in csv.DictReader(open(os.path.join(ROOT, 'data/abs_3101_erp_q.csv'))):
    if r['SEX'] == '3' and r['AGE'] == 'TOT' and r['REGION'] == 'AUS' and r['MEASURE'] == '1': POP[(int(r['TIME_PERIOD'][:4]), int(r['TIME_PERIOD'][-1]))] = float(r['OBS_VALUE'])
CASH = {}
for r in csv.DictReader(open(os.path.join(ROOT, 'data/manual_data_quarterly.csv'))):
    y, m = int(r['date'][:4]), int(r['date'][5:7]); CASH[(y, (m - 1) // 3 + 1)] = float(r['au_cash_rate'])
Q = sorted(q for q in A if q in CVM and q in POP and A[q].get('B_NW') is not None)
prev = lambda q, k=1: Q[Q.index(q) - k] if Q.index(q) >= k else None
D = {}
for q in Q:
    a = A[q]; pc = a['C'] / CVM[q]; n = POP[q]; d = {}
    real = lambda x: math.log(x / pc / n)
    tau = a['SEC_PAY'] / (a['TOT_GROSS'] - a['PP_TOT'])                    # all secondary payables as one rate on income after property payable
    d['pc'] = pc; d['c'] = math.log(CVM[q] / n)
    d['y_tot'] = real(a['GDI']); d['y_np'] = real(a['YNP'])
    d['yL'] = real((a['COE'] + a['GMI']) * (1 - tau)); d['yT'] = real(a['SEC_REC'] * (1 - tau)); d['yP'] = real((a['NPI'] + a['GOSD']) * (1 - tau))
    d['y_lt'] = real((a['COE'] + a['GMI'] + a['SEC_REC']) * (1 - tau))       # after-tax labour and transfer income (the rule-of-thumb read)
    d['nw'] = 1000 * a['B_NW']; d['nla'] = 1000 * a['NLA']; d['ifa'] = 1000 * a['IFA']; d['ha'] = 1000 * a['HA']
    d['GDI'] = a['GDI']; d['YNP'] = a['YNP']; d['ur'] = UR.get(q); d['cash'] = CASH.get(q)
    D[q] = d
for q in Q:
    p1, p4 = prev(q), prev(q, 4); d = D[q]
    d['infl4'] = 100 * math.log(d['pc'] / D[p4]['pc']) if p4 else None
    d['rr'] = (d['cash'] - d['infl4']) if (d['cash'] is not None and d['infl4'] is not None) else None
    if p1:
        e = D[p1]
        d['dc'] = d['c'] - e['c']; d['dy_lt'] = d['y_lt'] - e['y_lt']; d['dur'] = (d['ur'] - e['ur']) if d['ur'] is not None and e['ur'] is not None else None
        d['L_c'] = e['c']; d['L_rr'] = e['rr']
        d['L_ytot_c'] = e['y_tot'] - e['c']; d['L_ynp_c'] = e['y_np'] - e['c']; d['L_yL_c'] = e['yL'] - e['c']
        d['L_yT_yL'] = e['yT'] - e['yL']; d['L_yP_yL'] = e['yP'] - e['yL']
        d['L_w_yL'] = math.log(e['nw'] / (4 * D[p1]['GDI'])) - 0.0                       # log net worth over annual income (level shift only)
        d['L_lnw'] = math.log(e['nw'] / (4 * e['GDI']))
        d['L_nla'] = e['nla'] / (4 * e['YNP']); d['L_ifa'] = e['ifa'] / (4 * e['YNP']); d['L_ha'] = e['ha'] / (4 * e['YNP'])
        d['L_nwy'] = e['nw'] / (4 * e['YNP'])
COVID = [(y, k) for y in (2020, 2021) for k in (1, 2, 3, 4)]
rep = open(os.path.join(OUT, 'HH_STAGE2_REPORT.txt'), 'w', encoding='utf-8')


def Pr(s=''):
    print(s); rep.write(s + '\n')


def ols(yv, X, L=4):
    b, *_ = np.linalg.lstsq(X, yv, rcond=None); e = yv - X @ b; n, k = X.shape
    XtXi = np.linalg.inv(X.T @ X); S = (X * e[:, None]).T @ (X * e[:, None])
    for l in range(1, L + 1):
        G = (X[l:] * e[l:, None]).T @ (X[:-l] * e[:-l, None]); S += (1 - l / (L + 1)) * (G + G.T)
    V = XtXi @ S @ XtXi * n / (n - k)
    return b, V, e


def run(name, lr, sample, anchors, extra=()):
    """lr: list of (label, column) long-run regressors, the FIRST being the homogeneity term (income less consumption), coefficient = speed."""
    cols = [c for _, c in lr] + ['dy_lt', 'dur', 'L_rr'] + list(extra)
    qs = [q for q in Q if sample[0] <= q <= sample[1] and all(D[q].get(c) is not None for c in cols + ['dc'])]
    dums = [c for c in COVID if qs[0] <= c <= qs[-1]]
    X = np.array([[1.0] + [D[q][c] for c in cols] + [1.0 if q == c else 0.0 for c in dums] for q in qs]); yv = np.array([D[q]['dc'] for q in qs])
    b, V, e = ols(yv, X); n, k = X.shape; se = np.sqrt(np.diag(V))
    keep = np.array([q not in dums for q in qs]); sig = 100 * math.sqrt(float(e[keep] @ e[keep]) / (keep.sum() - (k - len(dums))))
    r2 = 1 - float(e[keep] @ e[keep]) / float(((yv[keep] - yv[keep].mean()) ** 2).sum())
    # Breusch-Godfrey AR(4)
    Z = np.column_stack([X] + [np.r_[np.zeros(l), e[:-l]] for l in range(1, 5)]); g, *_ = np.linalg.lstsq(Z, e, rcond=None); u = e - Z @ g
    lm = n * (1 - float(u @ u) / float(e @ e)); plm = 1 - stats.chi2.cdf(lm, 4)
    lam = b[1]; tl = lam / se[1]
    Pr('  %-11s %dQ%d-%dQ%d  n %d (%d dummied)  speed %.3f (t %.2f)  sigma %.3f %%  R2 %.3f  AR(4) p %.2f' % (name, *qs[0], *qs[-1], n, len(dums), lam, tl, sig, r2, plm))
    line = []
    for j, (lab, c) in enumerate(lr[1:], start=2):
        lrv = b[j] / lam; grad = np.zeros(k); grad[j] = 1 / lam; grad[1] = -b[j] / lam ** 2; s = math.sqrt(float(grad @ V @ grad))
        t0 = lrv / s; txt = '%s %+.3f (s.e. %.3f, t %.2f' % (lab, lrv, s, t0)
        if lab in anchors: txt += '; against %.3g: t %.2f' % (anchors[lab], (lrv - anchors[lab]) / s)
        line.append(txt + ')')
    Pr('      long run: ' + ' | '.join(line) if line else '      long run: income only')
    sr = []
    for lab, c in [('income change', 'dy_lt'), ('unemployment change', 'dur'), ('real cash rate(-1)', 'L_rr')] + [(x, x) for x in extra]:
        j = 1 + cols.index(c); txt = '%s %+.4f (t %.2f' % (lab, b[j], b[j] / se[j])
        if lab in anchors: txt += '; against %.3g: t %.2f' % (anchors[lab], (b[j] - anchors[lab]) / se[j])
        sr.append(txt + ')')
    if 'speed' in anchors: sr.append('speed against %.3g: t %.2f' % (anchors['speed'], (lam - anchors['speed']) / se[1]))
    Pr('      short run: ' + ' | '.join(sr))
    return dict(sig=sig, n=n, k=k, lam=lam, tl=tl)


FORMS = [
    ('(i) PRESENT', [('speed', 'L_ytot_c'), ('log net worth/income', 'L_lnw')], {'speed': 0.12, 'log net worth/income': 0.1, 'income change': 0.18}),
    ('(ii) ECB', [('speed', 'L_yL_c'), ('transfers', 'L_yT_yL'), ('property', 'L_yP_yL'), ('wealth', 'L_lnw')], {'transfers': 0.271, 'property': 0.107, 'wealth': 0.078, 'income change': 0.361}),
    ('(iii) MUELL', [('speed', 'L_ynp_c'), ('net liquid assets', 'L_nla'), ('illiquid financial', 'L_ifa'), ('housing', 'L_ha')], {'speed': 0.23, 'net liquid assets': 0.20, 'illiquid financial': 0.01, 'housing': 0.06}),
    ('(iiib) MUELL, one wealth', [('speed', 'L_ynp_c'), ('net worth/income', 'L_nwy')], {'speed': 0.23}),
]
Pr('STAGE 2 -- three candidate consumption functions on the stage-1 household account (Tier 0, outside the model). OLS, Newey-West(4).')
Pr('Dependent: change in log real consumption per head (HFCE chain volume over ERP). Anchors: (i) the model (speed 0.12, wealth 0.1, labour-income change 0.18);')
Pr('(ii) ECB-BASE Table D.1 (0.271 / 0.107 / 0.078; rule-of-thumb 0.361); (iii) Williams 2010 (speed 0.23; 0.20 / 0.01 / 0.06). Speed t-ratios are NOT standard-normal (no cointegration test applied here).')
for lab, sm in [('A. 1993Q3-2019Q4 (before 2020)', ((1993, 3), (2019, 4))), ('B. 1993Q3-2025Q3 (2020-21 dummied)', ((1993, 3), (2025, 3))), ('C. 1993Q3-2007Q4 (early half; SHORT)', ((1993, 3), (2007, 4))), ('D. 2003Q1-2019Q4 (late half; SHORT)', ((2003, 1), (2019, 4)))]:
    Pr(); Pr(lab)
    for nm, lr, an in FORMS: run(nm, lr, sm, an)
q0, q1 = (1993, 3), (2025, 3); qs = [q for q in Q if q0 <= q <= q1]
Pr(); Pr('DATA, means %dQ%d-%dQ%d: consumption / total income %.3f | consumption / non-property income %.3f | net liquid assets / annual non-property income first %.2f last %.2f | illiquid %.2f -> %.2f | housing %.2f -> %.2f' % (
    *q0, *q1, np.mean([math.exp(D[q]['c'] - D[q]['y_tot']) for q in qs]), np.mean([math.exp(D[q]['c'] - D[q]['y_np']) for q in qs]),
    D[qs[1]]['L_nla'], D[qs[-1]]['L_nla'], D[qs[1]]['L_ifa'], D[qs[-1]]['L_ifa'], D[qs[1]]['L_ha'], D[qs[-1]]['L_ha']))
Pr('HH STAGE 2: DONE'); rep.close()
with open(os.path.join(OUT, 'hh_stage2_data.csv'), 'w', newline='') as f:
    keys = ['c', 'y_tot', 'y_np', 'yL', 'yT', 'yP', 'y_lt', 'dc', 'dy_lt', 'dur', 'rr', 'L_lnw', 'L_nla', 'L_ifa', 'L_ha', 'L_nwy', 'cash', 'infl4', 'ur']
    w = csv.writer(f); w.writerow(['quarter'] + keys)
    for q in Q: w.writerow(['%dQ%d' % q] + ['' if D[q].get(k) is None else repr(D[q][k]) for k in keys])
