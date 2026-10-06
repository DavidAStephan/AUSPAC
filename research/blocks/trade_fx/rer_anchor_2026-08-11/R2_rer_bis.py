"""R2 (workflow W2/W3) -- the RER reversion question re-measured on BIS effective exchange rates.

WHY THIS SUPERSEDES R1's PANEL. R1 measured z = lnP_US - lnTWI - lnP_AU: a TRADE-WEIGHTED exchange
rate against a US-ONLY price proxy, on T=133 (1993Q1+, the limit of `us_pi`). Both were binding:
  - basket mismatch -> the commodity-conditioned placebo LEAKED (US inflation is commodity-driven);
  - T=133 -> no unit-root test could reject, which is a power problem, not a finding.

BIS effective exchange rates fix both at once and need NO price proxy at all. With EER up =
appreciation and the model's z up = real DEPRECIATION:

    z        = -ln(REER)                     the real exchange rate  (model: pcm_aud - pQ)
    FX leg   = -ln(NEER)                     the nominal exchange rate
    price leg=  ln(NEER) - ln(REER)          = ln P_foreign* - ln P_AU, trade-weighted

    identity:  FX leg + price leg = -ln(REER) = z    (exact, by construction)

so the "which side corrects" decomposition is available with CORRECT time-varying trade weights and
no constructed foreign price. NARROW indices run from 1964 (T~250, ~2x R1); BROAD from 1994 (better
modern coverage incl. China) as the robustness check.

⚠ DEFLATOR MISMATCH, disclosed: BIS REERs are CPI-deflated; the model's theta_rer leg is a VA
price (pQ_level_nm) and lambda_ppp's EC uses pQ_level_nm_cyc. Section 4 re-runs the split with the
ABS GDP deflator to check the answer does not turn on that.

Sources: FRED/BIS RNAUBIS, NNAUBIS (narrow); RBAUBIS, NBAUBIS (broad); RBA I2 GRCPAIUSD;
ABS 5206 GDP IPD A2303730T.

Run from repo root:  python3 research/blocks/trade_fx/rer_anchor_2026-08-11/R2_rer_bis.py
"""
import datetime
import math

import numpy as np
import pandas as pd

CV_ADF_C = {'1%': -3.43, '5%': -2.86, '10%': -2.57}
CV_EG_1 = {'1%': -3.90, '5%': -3.34, '10%': -3.04}


def qkey(d):
    return d.year * 4 + (d.month - 1) // 3


def fred_q(fn):
    """Monthly FRED/BIS csv -> quarterly average, complete quarters only."""
    d = pd.read_csv('data/' + fn, parse_dates=['observation_date'])
    col = [c for c in d.columns if c != 'observation_date'][0]
    out = {}
    for _, r in d.iterrows():
        v = r[col]
        if pd.notna(v):
            out.setdefault(qkey(r['observation_date']), []).append(float(v))
    return {k: float(np.mean(v)) for k, v in out.items() if len(v) == 3}


def commodity_usd_quarterly():
    d = pd.read_excel('data/abs_rba/rba_i02_commodity.xlsx', sheet_name='Data', header=None)
    out = {}
    for _, r in d.iloc[11:].iterrows():
        dt, v = r[0], r[3]
        if isinstance(dt, (datetime.datetime, pd.Timestamp)) and isinstance(v, (int, float)) and np.isfinite(v):
            out.setdefault(qkey(dt), []).append(float(v))
    return {k: float(np.mean(v)) for k, v in out.items() if len(v) == 3}


def gdp_ipd_quarterly():
    d = pd.read_excel('data/abs_rba/abs_5206_ipd.xlsx', sheet_name='Data1', header=None)
    ids = {v: c for c, v in enumerate(d.iloc[9].tolist()) if isinstance(v, str)}
    c = ids['A2303730T']
    out = {}
    for _, r in d.iloc[10:].iterrows():
        dt, v = r[0], r[c]
        if isinstance(dt, (datetime.datetime, pd.Timestamp)) and isinstance(v, (int, float)) and np.isfinite(v):
            out[qkey(dt)] = float(v)
    return out


# ⚠ FP-FLAG NOTE (investigated 2026-08-11, do not "fix" by deleting the errstate).
# numpy's matmul on this machine (Apple Accelerate BLAS, arm64) raises divide-by-zero / overflow /
# invalid RuntimeWarnings from its blocked-SIMD path even when every input is finite and the answer
# is exact. Verified three ways before suppressing: (a) all inputs finite and quarters contiguous;
# (b) the narrow-BIS ADF recomputed through the normal equations gives t = -1.837316 against the
# QR path's -1.837316; (c) every leg decomposition closes to <1e-16. A warning that is always
# benign is a warning nobody reads -- so the BLAS flags are silenced and replaced by an EXPLICIT
# finiteness assertion, which catches the real failure the flags were pretending to catch.
def _finite(name, *arrs):
    for a in arrs:
        if not np.isfinite(a).all():
            raise RuntimeError('non-finite values in %s' % name)


def ols(X, y):
    _finite('ols inputs', X, y)
    c = np.linalg.cond(X)
    if c > 1e10:
        raise RuntimeError('ill-conditioned design: cond = %.3e' % c)
    with np.errstate(divide='ignore', over='ignore', invalid='ignore'):
        Q, R = np.linalg.qr(X)
        b = np.linalg.solve(R, Q.T @ y)
        e = y - X @ b
    _finite('ols output', b, e)
    return b, e


def hac_se(X, e, L):
    _finite('hac inputs', X, e)
    with np.errstate(divide='ignore', over='ignore', invalid='ignore'):
        XtXi = np.linalg.inv(X.T @ X)
        S = (X * e[:, None]).T @ (X * e[:, None])
        for l in range(1, L + 1):
            w = 1 - l / (L + 1)
            G = (X[l:] * e[l:, None]).T @ (X[:-l] * e[:-l, None])
            S += w * (G + G.T)
        V = XtXi @ S @ XtXi
    d = np.diag(V)
    _finite('hac output', d)
    if (d < 0).any():
        raise RuntimeError('negative HAC variance -- Newey-West window too short')
    return np.sqrt(d), len(e)


def adf(y, p=4):
    dy = np.diff(y)
    n = len(dy)
    cols = [np.ones(n - p), y[p:-1]]
    for k in range(1, p + 1):
        cols.append(dy[p - k:n - k])
    X = np.column_stack(cols)
    b, e = ols(X, dy[p:])
    s2 = (e @ e) / (len(dy) - p - X.shape[1])
    V = s2 * np.linalg.inv(X.T @ X)
    g = b[1]
    t = g / math.sqrt(V[1, 1])
    rho = 1 + g
    return t, rho, (math.log(0.5) / math.log(rho) if 0 < rho < 1 else float('inf'))


def verdict(t, cv):
    for k in ('1%', '5%', '10%'):
        if t < cv[k]:
            return 'REJECTS unit root at ' + k
    return 'CANNOT reject a unit root'


def decompose(label, z, legs, pcom=None, L=8, nlag=4):
    """legs = list of (name, series). Common regressor set -> the split is an identity."""
    print('\n--- %s ---' % label)
    t, rho, hl = adf(z, 4)
    print('  ADF(4) on z            t = %6.3f  rho = %.4f  half-life = %6.1f q  -> %s'
          % (t, rho, hl, verdict(t, CV_ADF_C)))
    ecs = [('ec = z - mean', z - z.mean())]
    if pcom is not None:
        X = np.column_stack([np.ones(len(z)), pcom])
        b, e = ols(X, z)
        se, n = hac_se(X, e, L)
        print('  commodity long run     b = %+.4f (HAC se %.4f, t %5.2f) n=%d   [model theta_rer_com = 0.214]'
              % (b[1], se[1], b[1] / se[1], n))
        teg, reg_, hleg = adf(e, 4)
        print('  EG-ADF(4) on residual  t = %6.3f  rho = %.4f  half-life = %6.1f q  -> %s'
              % (teg, reg_, hleg, verdict(teg, CV_EG_1)))
        ecs.append(('ec = z - commodity LR', e))
    for eclab, ec in ecs:
        print('  %s:' % eclab)
        dz = np.diff(z)
        ecl = ec[:-1]
        n = len(dz)
        cols = [np.ones(n - nlag), ecl[nlag:]]
        for k in range(1, nlag + 1):
            cols.append(dz[nlag - k:n - k])
        X = np.column_stack(cols)
        lam = {}
        for name, s in legs:
            d = np.diff(s)
            b, e = ols(X, d[nlag:])
            se, nn = hac_se(X, e, L)
            lam[name] = b[1]
            print('      %-34s %+8.4f  (HAC se %.4f, t %6.2f)  n=%d'
                  % (name, b[1], se[1], b[1] / se[1], nn))
        b, e = ols(X, dz[nlag:])
        se, nn = hac_se(X, e, L)
        tot = b[1]
        print('      %-34s %+8.4f  (HAC se %.4f, t %6.2f)' % ('TOTAL d z', tot, se[1], tot / se[1]))
        s = sum(lam.values())
        print('      closure: sum of legs %+.6f vs total %+.6f (resid %.1e)' % (s, tot, abs(s - tot)))
        if tot < 0:
            # SIGNED shares of the total, not abs(). sum(lam) == tot exactly, so lam_i/tot sums to
            # 100% and a leg that works AGAINST reversion shows as a NEGATIVE share. Using abs()
            # here would report an anti-reverting leg as if it were doing part of the correcting --
            # which is exactly what the three-way split in section 4 does.
            for k, v in lam.items():
                flag = '' if (v < 0) else '   <-- ANTI-REVERTING (pushes z away)'
                print('      share %-34s %+6.1f%%%s' % (k.split('(')[0].strip(), 100 * v / tot, flag))
            print('      implied half-life %.1f q' % (math.log(0.5) / math.log(1 + tot)))


# ------------------------------------------------------------------ build -----
rn, nn = fred_q('fred_RNAUBIS.csv'), fred_q('fred_NNAUBIS.csv')
rb, nb = fred_q('fred_RBAUBIS.csv'), fred_q('fred_NBAUBIS.csv')
pcom, ipd = commodity_usd_quarterly(), gdp_ipd_quarterly()

print('=' * 84)
print('R2 -- AU real exchange rate reversion on BIS effective rates (correct trade weights)')
print('z = -ln(REER)  (up = real depreciation) ;  FX leg = -ln(NEER) ;  price leg = ln NEER - ln REER')
print('=' * 84)

for name, R, N in [('NARROW BIS (long sample)', rn, nn), ('BROAD BIS (modern weights)', rb, nb)]:
    ks = sorted(set(R) & set(N))
    z = np.array([-math.log(R[k]) for k in ks])
    fx = np.array([-math.log(N[k]) for k in ks])
    pr = np.array([math.log(N[k]) - math.log(R[k]) for k in ks])
    kp = sorted(set(ks) & set(pcom))
    zc = np.array([-math.log(R[k]) for k in kp])
    pc = np.array([math.log(pcom[k]) for k in kp])
    print('\n=== %s :  %dQ%d..%dQ%d  T=%d ==='
          % (name, ks[0] // 4, ks[0] % 4 + 1, ks[-1] // 4, ks[-1] % 4 + 1, len(ks)))
    decompose('full sample', z, [('FX  (-ln NEER)', fx), ('prices (ln NEER - ln REER)', pr)])
    # commodity conditioning on the overlapping window
    idx = [ks.index(k) for k in kp]
    decompose('commodity-conditioned window', zc,
              [('FX  (-ln NEER)', fx[idx]), ('prices (ln NEER - ln REER)', pr[idx])], pcom=pc)

# ---- 4. deflator check: is the price leg really DOMESTIC, and does GDP-IPD change it? ----
print('\n' + '=' * 84)
print('4. DEFLATOR / PLACEBO CHECK (narrow BIS, window with ABS GDP IPD)')
print('   price leg = ln P_f* - ln P_AU. Split it using the ABS GDP deflator to recover P_f*,')
print('   then re-run the three-way split -- the domestic leg is the theta_rer object.')
ks = sorted(set(rn) & set(nn) & set(ipd))
z = np.array([-math.log(rn[k]) for k in ks])
fx = np.array([-math.log(nn[k]) for k in ks])
pr = np.array([math.log(nn[k]) - math.log(rn[k]) for k in ks])
pau = np.array([math.log(ipd[k]) for k in ks])
pf = pr + pau                      # implied trade-weighted foreign price (BIS-consistent basis)
print('   %dQ%d..%dQ%d  T=%d' % (ks[0] // 4, ks[0] % 4 + 1, ks[-1] // 4, ks[-1] % 4 + 1, len(ks)))
decompose('three-way (FX / foreign P / domestic P)', z,
          [('FX      (-ln NEER)', fx), ('foreign P (+)', pf), ('domestic P (-, theta_rer)', -pau)])

print('\n=== benchmarks ===')
print('  R1 (US proxy, T=133): FX -0.0292 (clean) / -0.0709 (commodity); total HL 22.4 / 8.7 q')
print('  shipped lambda_ppp = 0.0709 ; shipped theta_rer = 0.0067 ; theta_rer_com = 0.214')
print('  ECB-BASE WP2315 eq.38: beta1=1, beta2=-1 IMPOSED (st. error 0.000)')
