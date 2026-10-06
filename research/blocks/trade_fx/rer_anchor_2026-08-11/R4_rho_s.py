"""R4 (workflow W5) -- is rho_s = 0.775 supported, and did the PPP anchor make it redundant?

THE HYPOTHESIS TO TEST, from the W-workflow: rho_s carried the persistence of the real exchange
rate gap in a block that had NO level anchor at all; now that e_level error-corrects at lambda_ppp,
part of that job may be done twice, and rho_s could come down -- which would also shrink the
1/(1-rho_s) = 4.44x branch-asymmetry gain M7 FIX-A only partly resolved.

⚠ METHOD, and why it is NOT the retired yardstick. The 2026-08-07 ruling retired std/variance
matching as an accept/reject criterion ("i dont care about std(var) for auspac modelling"). This
file does NOT compare model-simulated moments to data moments. It estimates a STRUCTURAL SPEED
directly by regression, which is exactly what the coefficient policy prescribes ("impose theory
targets, ESTIMATE SPEEDS and short-run dynamics") and what every other rho_* in the model rests on.

THE OBJECT. In the model, s_gap is the deviation of the real exchange rate from its
COMMODITY-determined equilibrium s_bar, and rho_s is the coefficient on s_gap(-1) in an equation
that also carries forcing terms (UIP PV, inflation-gap differential, commodity gap, real long-rate
differential, NIIP). The like-for-like estimate is therefore the AR(1) coefficient of the
commodity-conditioned RER gap CONDITIONAL ON THOSE SAME FORCING TERMS -- not the unconditional
residual AR, which absorbs the persistence of the forcing and so overstates rho_s.
Both are reported, because the gap between them is itself the answer.

Sources: as R2/R3 (BIS narrow+broad, RBA I2 GRCPAIUSD, FRED GS10/TB3MS, manual panel).
Run from repo root:  python3 research/blocks/trade_fx/rer_anchor_2026-08-11/R4_rho_s.py
"""
import datetime
import math

import numpy as np
import pandas as pd

MODEL_RHO_S = 0.775


def qkey(d):
    return d.year * 4 + (d.month - 1) // 3


def fred_q(fn):
    d = pd.read_csv('data/' + fn, parse_dates=['observation_date'])
    col = [c for c in d.columns if c != 'observation_date'][0]
    out = {}
    for _, r in d.iterrows():
        if pd.notna(r[col]):
            out.setdefault(qkey(r['observation_date']), []).append(float(r[col]))
    return {k: float(np.mean(v)) for k, v in out.items() if len(v) == 3}


def commodity_q():
    d = pd.read_excel('data/abs_rba/rba_i02_commodity.xlsx', sheet_name='Data', header=None)
    out = {}
    for _, r in d.iloc[11:].iterrows():
        dt, v = r[0], r[3]
        if isinstance(dt, (datetime.datetime, pd.Timestamp)) and isinstance(v, (int, float)) and np.isfinite(v):
            out.setdefault(qkey(dt), []).append(float(v))
    return {k: float(np.mean(v)) for k, v in out.items() if len(v) == 3}


def ols(X, y):
    if np.linalg.cond(X) > 1e10:
        raise RuntimeError('ill-conditioned')
    with np.errstate(divide='ignore', over='ignore', invalid='ignore'):
        Q, R = np.linalg.qr(X)
        b = np.linalg.solve(R, Q.T @ y)
        e = y - X @ b
    return b, e


def hac(X, e, L=8):
    with np.errstate(divide='ignore', over='ignore', invalid='ignore'):
        XtXi = np.linalg.inv(X.T @ X)
        S = (X * e[:, None]).T @ (X * e[:, None])
        for l in range(1, L + 1):
            w = 1 - l / (L + 1)
            G = (X[l:] * e[l:, None]).T @ (X[:-l] * e[:-l, None])
            S += w * (G + G.T)
        V = XtXi @ S @ XtXi
    return np.sqrt(np.diag(V))


def run(lbl, X, y, names):
    b, e = ols(X, y)
    se = hac(X, e)
    r2 = 1 - (e @ e) / ((y - y.mean()) @ (y - y.mean()))
    print('  %-46s n=%3d  R2=%.3f' % (lbl, len(y), r2))
    for i, nm in enumerate(names):
        extra = ''
        if nm == 'gap(-1)':
            hl = math.log(0.5) / math.log(b[i]) if 0 < b[i] < 1 else float('inf')
            t_vs = (b[i] - MODEL_RHO_S) / se[i]
            extra = '   half-life %5.1f q | vs rho_s=0.775: %+.2f se' % (hl, t_vs)
        print('      %-26s %+8.4f  (HAC se %.4f, t %6.2f)%s' % (nm, b[i], se[i], b[i] / se[i], extra))
    return b


rn, rb = fred_q('fred_RNAUBIS.csv'), fred_q('fred_RBAUBIS.csv')
us10, us3 = fred_q('fred_GS10.csv'), fred_q('fred_TB3MS.csv')
pcom = commodity_q()
p = pd.read_csv('data/manual_data_quarterly.csv', parse_dates=['date'])
au = {qkey(r['date']): r for _, r in p.iterrows()}
au_cpi = {k: float(v['au_cpi']) for k, v in au.items()}
pi_au = {k: 100 * (au_cpi[k] / au_cpi[k - 4] - 1) for k in au_cpi if (k - 4) in au_cpi}
uspq = {k: float(v['us_pi']) for k, v in au.items()}
pi_us = {k: sum(uspq[k - j] for j in range(4)) for k in uspq if all((k - j) in uspq for j in range(4))}

print('=' * 88)
print('R4 -- the persistence of the RER gap around its COMMODITY equilibrium (the rho_s object)')
print('model rho_s = %.3f  (half-life %.1f q)' % (MODEL_RHO_S, math.log(0.5) / math.log(MODEL_RHO_S)))
print('=' * 88)

for panel, R in [('BIS narrow (1964+)', rn), ('BIS broad (1994+)', rb)]:
    ks = sorted(set(R) & set(pcom))
    z = np.array([-math.log(R[k]) for k in ks])
    lp = np.array([math.log(pcom[k]) for k in ks])
    X = np.column_stack([np.ones(len(z)), lp])
    b, gap = ols(X, z)                       # gap = RER deviation from the commodity equilibrium
    print('\n=== %s :  %dQ%d..%dQ%d  T=%d ==='
          % (panel, ks[0] // 4, ks[0] % 4 + 1, ks[-1] // 4, ks[-1] % 4 + 1, len(ks)))
    print('  (commodity long-run coefficient %+.4f; the gap is its residual)' % b[1])
    # (a) UNCONDITIONAL AR(1) -- absorbs the persistence of the forcing, so it OVERSTATES rho_s
    g0, g1 = gap[1:], gap[:-1]
    run('(a) unconditional AR(1)  [OVERSTATES rho_s]',
        np.column_stack([np.ones(len(g0)), g1]), g0, ['const', 'gap(-1)'])
    # (b) conditional on the model's own forcing terms, where the data allow
    kk = [i for i, k in enumerate(ks) if k in pi_au and k in pi_us and k in us10
          and pd.notna(au.get(k, {}).get('au_10y', np.nan))]
    if len(kk) > 30:
        kk = np.array(kk)
        kk = kk[kk > 0]
        rl = np.array([(float(au[ks[i]]['au_10y']) - pi_au[ks[i]]) - (us10[ks[i]] - pi_us[ks[i]]) for i in kk])
        pg = np.array([lp[i] - np.mean(lp) for i in kk])
        y = gap[kk]
        ylag = gap[kk - 1]
        run('(b) conditional on real-10y diff + commodity gap',
            np.column_stack([np.ones(len(y)), ylag, rl, pg]), y,
            ['const', 'gap(-1)', 'real 10y differential', 'commodity gap'])

print('\n=== reading ===')
print('  (a) is the RIGHT comparator for NOTHING in the model -- it is a reduced form.')
print('  (b) is the like-for-like rho_s object: own lag, holding the forcing terms the s_gap')
print('      equation itself carries. If (b) sits ABOVE 0.775 the model gap is too TRANSIENT,')
print('      not too persistent, and the "rho_s is now redundant" hypothesis is refuted.')
print('  ⚠ Neither is a moment-matching exercise: both are direct regression estimates of a SPEED,')
print('    which is what the coefficient policy prescribes.')
