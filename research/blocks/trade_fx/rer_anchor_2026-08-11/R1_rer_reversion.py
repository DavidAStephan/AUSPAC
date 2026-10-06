"""R1 -- Does the Australian real exchange rate revert, and WHICH SIDE does the correcting?

The ruling owed by register 1.-32: should a permanent NOMINAL FX shock leave a permanent
REAL depreciation? AUSPAC says yes today (2% long-run pass-through into the VA price,
theta_rer = 0.0067, half-life ~103q). ECB-BASE says no by construction (WP2315 eq.38 imposes
beta1 = 1, beta2 = -1, so the nominal rate error-corrects to the domestic/foreign price ratio).

This file measures the AU answer, and in particular DECOMPOSES the correction between the
price side (the theta_rer leg AUSPAC has) and the FX side (the level anchor ECB-BASE has and
AUSPAC does not).

Model object under test:  z = pcm_aud_level - pQ_level_nm, i.e.
    z = ln P_foreign + ln E(AUD per foreign) - ln P_AU        [z up = REAL DEPRECIATION]
built here as   z = lnP_US - lnTWI - lnP_AU   (TWI up = AUD appreciation, so -lnTWI = ln E).

Sample is bounded at 1993Q1 by the only foreign price series in the repo (us_pi, the model's
own foreign-inflation observable). That is also the model's estimation panel.

Run from repo root:  python3 research/blocks/trade_fx/rer_anchor_2026-08-11/R1_rer_reversion.py
"""
import datetime
import math

import numpy as np
import pandas as pd

ABS = 'data/abs_rba/'

# MacKinnon asymptotic critical values.
CV_ADF_C = {'1%': -3.43, '5%': -2.86, '10%': -2.57}          # constant
CV_ADF_CT = {'1%': -3.96, '5%': -3.41, '10%': -3.13}         # constant + trend
CV_EG_1 = {'1%': -3.90, '5%': -3.34, '10%': -3.04}           # Engle-Granger, 1 regressor


def qkey(d):
    return d.year * 4 + (d.month - 1) // 3


# ---------------------------------------------------------------- data --------
def twi_quarterly():
    """Splice RBA F11 monthly TWI (FXRTWI) and average to quarterly."""
    out = {}
    for fn, c in [('rba_f11_pre2009.xls', 14), ('rba_f11_exchange.xls', 2)]:
        d = pd.read_excel(ABS + fn, sheet_name='Data', header=None)
        for _, r in d.iloc[11:].iterrows():
            dt, v = r[0], r[c]
            if isinstance(dt, (datetime.datetime, pd.Timestamp)) and isinstance(v, (int, float)) and np.isfinite(v):
                out.setdefault(qkey(dt), []).append(float(v))
    # complete quarters only -- a 1- or 2-month average is a different object
    return {k: float(np.mean(v)) for k, v in out.items() if len(v) == 3}


def commodity_usd_quarterly():
    d = pd.read_excel(ABS + 'rba_i02_commodity.xlsx', sheet_name='Data', header=None)
    out = {}
    for _, r in d.iloc[11:].iterrows():
        dt, v = r[0], r[3]          # col 3 = GRCPAIUSD, the US$/world price (not the A$ index)
        if isinstance(dt, (datetime.datetime, pd.Timestamp)) and isinstance(v, (int, float)) and np.isfinite(v):
            out.setdefault(qkey(dt), []).append(float(v))
    return {k: float(np.mean(v)) for k, v in out.items() if len(v) == 3}


def gdp_ipd_quarterly():
    """ABS 5206 Table 5, GDP implicit price deflator, SA (A2303730T)."""
    d = pd.read_excel(ABS + 'abs_5206_ipd.xlsx', sheet_name='Data1', header=None)
    ids = {v: c for c, v in enumerate(d.iloc[9].tolist()) if isinstance(v, str)}
    c = ids['A2303730T']
    out = {}
    for _, r in d.iloc[10:].iterrows():
        dt, v = r[0], r[c]
        if isinstance(dt, (datetime.datetime, pd.Timestamp)) and isinstance(v, (int, float)) and np.isfinite(v):
            out[qkey(dt)] = float(v)
    return out


def us_price_level():
    """Cumulate the model's own foreign-inflation observable us_pi (%/q) into a level."""
    d = pd.read_csv('data/manual_data_quarterly.csv', parse_dates=['date'])
    out, lvl = {}, 0.0
    for _, r in d.iterrows():
        lvl += float(r['us_pi']) / 100.0
        out[qkey(r['date'])] = lvl               # already a LOG level (cumulated log-ish growth)
    return out


# ------------------------------------------------------------ econometrics ----
def ols(X, y):
    b, *_ = np.linalg.lstsq(X, y, rcond=None)
    e = y - X @ b
    return b, e


def hac_se(X, e, L):
    n = len(e)
    XtXi = np.linalg.inv(X.T @ X)
    S = (X * e[:, None]).T @ (X * e[:, None])
    for l in range(1, L + 1):
        w = 1 - l / (L + 1)
        G = (X[l:] * e[l:, None]).T @ (X[:-l] * e[:-l, None])
        S += w * (G + G.T)
    V = XtXi @ S @ XtXi
    return np.sqrt(np.diag(V)), n


def adf(y, p=4, trend=False):
    """ADF t on the level coefficient. Returns (t, rho, half-life in quarters)."""
    dy = np.diff(y)
    n = len(dy)
    cols = [np.ones(n - p), y[p:-1] if p else y[:-1]]
    for k in range(1, p + 1):
        cols.append(dy[p - k:n - k])
    if trend:
        cols.insert(1, np.arange(n - p, dtype=float))
    X = np.column_stack(cols)
    yy = dy[p:]
    b, e = ols(X, yy)
    s2 = (e @ e) / (len(yy) - X.shape[1])
    V = s2 * np.linalg.inv(X.T @ X)
    ic = 2 if trend else 1
    gamma = b[ic]
    t = gamma / math.sqrt(V[ic, ic])
    rho = 1 + gamma
    hl = math.log(0.5) / math.log(rho) if 0 < rho < 1 else float('inf')
    return t, rho, hl


def stars(t, cv):
    for k in ('1%', '5%', '10%'):
        if t < cv[k]:
            return 'REJECTS unit root at ' + k
    return 'CANNOT reject a unit root'


def ec_design(ec, dz, nlag=4):
    """Common regressor set: const, ec_{t-1}, and nlag lags of dz.

    Every leg is projected on the SAME X, so by linearity of OLS the decomposition
    lam_F + lam_E - lam_P = lam_z holds as an identity, not an approximation.
    """
    n = len(dz)
    cols = [np.ones(n - nlag), ec[nlag:]]        # ec is already ec_{t-1} aligned to dz
    for k in range(1, nlag + 1):
        cols.append(dz[nlag - k:n - k])
    return np.column_stack(cols), nlag


def ec_leg(dep, X, nlag, label, L=8):
    """dep_t = c + lam*ec_{t-1} + sum_k dz_{t-k}.  Returns lam."""
    yy = dep[nlag:]
    b, e = ols(X, yy)
    se, nn = hac_se(X, e, L)
    lam = b[1]
    print('  %-46s %8.4f  (HAC se %.4f, t %6.2f)  n=%d' % (label, lam, se[1], lam / se[1], nn))
    return lam


# ------------------------------------------------------------------ build -----
twi, pcom, ipd, pus = twi_quarterly(), commodity_usd_quarterly(), gdp_ipd_quarterly(), us_price_level()
keys = sorted(set(twi) & set(pcom) & set(ipd) & set(pus))

lnTWI = np.array([math.log(twi[k]) for k in keys])
lnPAU = np.array([math.log(ipd[k]) for k in keys])
lnPUS = np.array([pus[k] for k in keys])
lnPCOM = np.array([math.log(pcom[k]) for k in keys])
z = lnPUS - lnTWI - lnPAU            # up = real DEPRECIATION of the AUD

y0, y1 = keys[0] // 4, keys[-1] // 4
print('=' * 78)
print('R1 -- AU real exchange rate reversion and the side that corrects')
print('sample %dQ%d..%dQ%d   T=%d' % (y0, keys[0] % 4 + 1, y1, keys[-1] % 4 + 1, len(keys)))
print('z = lnP_US - lnTWI - lnP_AU   (up = real depreciation; the model\'s pcm_aud - pQ)')
print('=' * 78)

print('\n=== 1. Is the RER stationary on its own? (the ECB-BASE beta1=1/beta2=-1 question) ===')
for lab, tr, cv in [('constant', False, CV_ADF_C), ('constant + trend', True, CV_ADF_CT)]:
    t, rho, hl = adf(z, p=4, trend=tr)
    print('  ADF(4), %-17s t = %6.3f   rho = %.4f   half-life = %6.1f q   -> %s'
          % (lab, t, rho, hl, stars(t, cv)))

print('\n=== 2. Conditional on the terms of trade (the AU commodity-currency long run) ===')
X = np.column_stack([np.ones(len(z)), lnPCOM])
b, e = ols(X, z)
se, n = hac_se(X, e, 8)
print('  z = c + b*ln(pcom US$)      b = %+.4f  (HAC se %.4f, t %5.2f)  n=%d' % (b[1], se[1], b[1] / se[1], n))
print('    [b<0 = commodity boom appreciates the AUD in real terms;')
print('     |b| is the LEVEL elasticity comparable to the model\'s theta_rer_com = 0.214]')
t_eg, rho_eg, hl_eg = adf(e, p=4, trend=False)
print('  EG-ADF(4) on residual       t = %6.3f   rho = %.4f   half-life = %6.1f q   -> %s'
      % (t_eg, rho_eg, hl_eg, stars(t_eg, CV_EG_1)))

print('\n=== 3. WHICH SIDE CORRECTS?  (the ruling: price-side theta_rer vs FX-side anchor) ===')
print('  Each row: d(component)_t on ec_{t-1}, 4 own lags, HAC(8).')
for eclab, ec in [('ec = z - mean (unconditional PPP)', z - z.mean()),
                  ('ec = z - commodity long run', e)]:
    print('\n  --- %s ---' % eclab)
    dPAU = np.diff(lnPAU)
    dnegTWI = np.diff(-lnTWI)
    dPUS = np.diff(lnPUS)
    dz = np.diff(z)
    ecl = ec[:-1]                      # ec_{t-1} aligned to d(.)_t
    X, nl = ec_design(ecl, dz)
    lam_P = ec_leg(dPAU, X, nl, 'd lnP_AU      (price side: theta_rer)')
    lam_E = ec_leg(dnegTWI, X, nl, 'd(-lnTWI)     (FX side: the ECB-BASE anchor)')
    lam_F = ec_leg(dPUS, X, nl, 'd lnP_US      (placebo: foreign price)')
    lam_z = ec_leg(dz, X, nl, 'd z           (total reversion)')
    # z = lnP_US - lnTWI - lnP_AU  =>  dz = dlnP_US + d(-lnTWI) - dlnP_AU
    print('    closure  lam_F + lam_E - lam_P = %+.6f  vs direct lam_z = %+.6f  (resid %.2e)'
          % (lam_F + lam_E - lam_P, lam_z, abs(lam_F + lam_E - lam_P - lam_z)))
    contrib = {'FX': abs(lam_E), 'domestic prices': abs(lam_P), 'foreign prices': abs(lam_F)}
    tot = sum(contrib.values())
    if tot > 0:
        print('    share of the reversion:  ' + '   '.join(
            '%s %.1f%%' % (k, 100 * v / tot) for k, v in contrib.items()))
    if lam_z < 0:
        print('    implied half-life of z: %.1f q' % (math.log(0.5) / math.log(1 + lam_z)))
        print('    if the PRICE side alone had to deliver it, theta_rer would need %.4f (%.0fx the incumbent 0.0067)'
              % (abs(lam_z), abs(lam_z) / 0.0067))

print('\n=== 4. Robustness: pre-COVID (to 2019Q4) ===')
cut = [i for i, k in enumerate(keys) if k // 4 <= 2019]
zc = z[cut]
t, rho, hl = adf(zc, p=4, trend=False)
print('  ADF(4) on z, constant       t = %6.3f   rho = %.4f   half-life = %6.1f q   -> %s'
      % (t, rho, hl, stars(t, CV_ADF_C)))
Xc = np.column_stack([np.ones(len(zc)), lnPCOM[cut]])
bc, ecc = ols(Xc, zc)
sec, nc = hac_se(Xc, ecc, 8)
print('  z = c + b*ln(pcom US$)      b = %+.4f  (HAC se %.4f, t %5.2f)  n=%d' % (bc[1], sec[1], bc[1] / sec[1], nc))
t_egc, rho_egc, hl_egc = adf(ecc, p=4, trend=False)
print('  EG-ADF(4) on residual       t = %6.3f   rho = %.4f   half-life = %6.1f q   -> %s'
      % (t_egc, rho_egc, hl_egc, stars(t_egc, CV_EG_1)))

print('\n=== 5. Benchmarks ===')
print('  incumbent theta_rer = 0.0067  -> half-life %.0f q (%.0f yr)' % (math.log(0.5) / math.log(1 - 0.0067),
                                                                        math.log(0.5) / math.log(1 - 0.0067) / 4))
print('  PPP literature (Rogoff 1996) consensus half-life: 3-5 yr = 12-20 q')
print('  ECB-BASE WP2315 eq.38: beta1=1, beta2=-1 IMPOSED (RER stationary by construction)')
