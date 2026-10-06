"""R3 (workflow W3, question 2) -- are BOTH interest-rate legs in s_gap identified, or only one?

THE QUESTION. AUSPAC's s_gap carries TWO interest legs that read overlapping objects:
    alpha_s_uip   = 0.0185  on pv_i_uip      -- the PV of the SHORT-rate differential
    alpha_s_rlong = 0.0200  on the real LONG-rate differential (via i_10y_eh)
and `i_10y_eh = pv_i + tp + cp_gap + eps_10y` IS that same expected-cash PV plus premia. ECB-BASE
WP2315 eq.38 has exactly ONE such leg -- the ex-ante 10-year REAL differential, beta3 = -0.042.
Combined, AUSPAC's two give ~4.3% per 100bp against ECB-BASE's 4.2%: the TOTAL is right and the
SPLIT is unidentified. This file asks the data which leg survives when both are entered.

SPECIFICATION. Dependent variable is the real exchange rate in the model's own orientation,
z = -ln(REER)  (up = real depreciation), BIS narrow. Regressors are the AU-minus-US real rate
differentials at the short and long end. A HIGHER domestic real rate should APPRECIATE the AUD,
i.e. a NEGATIVE coefficient on z -- the same sign as ECB-BASE's beta3 and as the model's
`- alpha_s_uip` / `- alpha_s_rlong`.

⚠ EX-ANTE REAL RATES are proxied by nominal minus TRAILING year-ended inflation. The truly ex-ante
object needs an expected-inflation series the repo does not have; ECB-BASE uses expected US
inflation for its foreign leg. Disclosed, not hidden -- and the horizon question is exactly why
the SPLIT (not the total) is the fragile object here.

Sources: FRED/BIS RNAUBIS; FRED GS10, TB3MS (US, foreign per the sourcing policy);
data/manual_data_quarterly.csv au_cash_rate / au_10y / au_cpi / us_pi (AU from the ABS-built panel).
Sample 1993Q1-2026Q1, bounded by the AU panel.

Run from repo root:  python3 research/blocks/trade_fx/rer_anchor_2026-08-11/R3_interest_legs.py
"""
import math

import numpy as np
import pandas as pd

CV_ADF_C = {'1%': -3.43, '5%': -2.86, '10%': -2.57}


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


def _finite(name, *a):
    for x in a:
        if not np.isfinite(x).all():
            raise RuntimeError('non-finite in ' + name)


def ols(X, y):
    _finite('ols', X, y)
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


def report(lbl, X, y, names):
    b, e = ols(X, y)
    se = hac(X, e)
    r2 = 1 - (e @ e) / ((y - y.mean()) @ (y - y.mean()))
    print('  %s   (n=%d, R2=%.3f)' % (lbl, len(y), r2))
    for i, nm in enumerate(names):
        print('      %-30s %+8.4f  (HAC se %.4f, t %6.2f)' % (nm, b[i], se[i], b[i] / se[i]))
    return b, se


# ---------------------------------------------------------------- data --------
rn = fred_q('fred_RNAUBIS.csv')
us10, us3 = fred_q('fred_GS10.csv'), fred_q('fred_TB3MS.csv')
p = pd.read_csv('data/manual_data_quarterly.csv', parse_dates=['date'])
au = {qkey(r['date']): r for _, r in p.iterrows()}

# trailing year-ended inflation (proxy for expected inflation), both countries
au_cpi = {k: float(v['au_cpi']) for k, v in au.items()}
pi_au = {k: 100 * (au_cpi[k] / au_cpi[k - 4] - 1) for k in au_cpi if (k - 4) in au_cpi}
us_pi_q = {k: float(v['us_pi']) for k, v in au.items()}          # %/q
pi_us = {k: sum(us_pi_q[k - j] for j in range(4)) for k in us_pi_q
         if all((k - j) in us_pi_q for j in range(4))}

ks = sorted(set(rn) & set(us10) & set(us3) & set(pi_au) & set(pi_us)
            & {k for k, v in au.items() if pd.notna(v['au_10y']) and pd.notna(v['au_cash_rate'])})
z = np.array([-math.log(rn[k]) for k in ks])
r_long = np.array([(float(au[k]['au_10y']) - pi_au[k]) - (us10[k] - pi_us[k]) for k in ks])
r_short = np.array([(float(au[k]['au_cash_rate']) - pi_au[k]) - (us3[k] - pi_us[k]) for k in ks])

print('=' * 80)
print('R3 -- which interest leg does the real exchange rate actually read?')
print('sample %dQ%d..%dQ%d  T=%d   dep: z = -ln(REER narrow), up = real depreciation'
      % (ks[0] // 4, ks[0] % 4 + 1, ks[-1] // 4, ks[-1] % 4 + 1, len(ks)))
print('expected sign on each differential: NEGATIVE (higher AU real rate -> AUD appreciates)')
print('=' * 80)

one = np.ones(len(z))
print('\n=== 1. Levels: each leg alone, then both together ===')
report('LONG only ', np.column_stack([one, r_long]), z, ['const', 'real 10y differential'])
report('SHORT only', np.column_stack([one, r_short]), z, ['const', 'real short differential'])
bB, seB = report('BOTH      ', np.column_stack([one, r_long, r_short]), z,
                 ['const', 'real 10y differential', 'real short differential'])

print('\n=== 2. The same, in DIFFERENCES (levels above are near-I(1) on both sides) ===')
dz, dl, ds = np.diff(z), np.diff(r_long), np.diff(r_short)
one_d = np.ones(len(dz))
report('LONG only ', np.column_stack([one_d, dl]), dz, ['const', 'd real 10y differential'])
report('SHORT only', np.column_stack([one_d, ds]), dz, ['const', 'd real short differential'])
report('BOTH      ', np.column_stack([one_d, dl, ds]), dz,
       ['const', 'd real 10y differential', 'd real short differential'])

print('\n=== 3. Collinearity of the two regressors (why the split may not be identified) ===')
cc = np.corrcoef(r_long, r_short)[0, 1]
ccd = np.corrcoef(dl, ds)[0, 1]
print('  corr(levels)      = %+.4f' % cc)
print('  corr(differences) = %+.4f' % ccd)
b, e = ols(np.column_stack([one, r_short]), r_long)
print('  R2 of long on short (levels) = %.3f' % (1 - (e @ e) / ((r_long - r_long.mean()) @ (r_long - r_long.mean()))))

print('\n=== 4. Model comparison ===')
print('  AUSPAC: TWO legs -- alpha_s_uip=0.0185 (short-rate PV) + alpha_s_rlong=0.0200 (real long)')
print('          implied long-run ~2.1%% + ~2.2%% = ~4.3%% per 100bp (production branch, 1/(1-rho_s) gain)')
print('  ECB-BASE eq.38: ONE leg, ex-ante 10y REAL differential, beta3 = -0.042 => 4.2%% per 100bp')
print('  A coefficient of -0.042 on the real 10y differential in section 1 would reproduce ECB-BASE exactly.')
