#!/usr/bin/env python3
# co7_t0.py -- PROGRAMME CO row CO7 (farm harvest in an in-transit stock), Tier 0. MATLAB-free. Run from the repo root:
#     python3 research/model_build/programmes/close_out_2026-11-13/tools/co7_t0.py
# Writes research/model_build/programmes/close_out_2026-11-13/evidence/co7_t0.txt. Specification: specs/CO7_SPEC.md section 4
# (4.1 the numbers, 4.2 the instruction). Reproduces (a) the local projections of where a harvest goes, (b) the stock run-down
# estimate (delta, the omega = 1 test) and (c) the calibration au_ags_cx; prints each beside the spec's value.
# Method of the LP is FS2's (farm_stocks_2026-11-05/tools/fs2_tier0.py:74-82): AR(2) innovation e_t of dlog farm VA (full sample),
# Sum_{j<=h} flow_{t+j} on [1, e_t] over Sum_{j<=h}(Q_{t+j}-Q_{t-1}) on [1, e_t], Newey-West(4). Nothing is tuned to agree.
import csv, hashlib, json, math, os, re, sys
import numpy as np
from scipy.optimize import minimize_scalar
from scipy.stats import chi2
np.seterr(all='ignore')

HERE = os.path.dirname(os.path.abspath(__file__)); PROG = os.path.dirname(HERE)
REPO = os.path.abspath(os.path.join(PROG, '..', '..', '..', '..'))
os.chdir(REPO)
OUT = os.path.join(PROG, 'evidence', 'co7_t0.txt')
L = []; MIS = []                                    # report lines; list of mismatches
def P(s=''): L.append(s); print(s)

def cmp(label, got, spec, nd, note=''):
    """agree = the value rounded to the spec's printed decimals equals the spec's number"""
    ok = round(got, nd) == round(spec, nd)
    P('  %-58s %12.*f   spec %*.*f   %s%s' % (label, max(nd, 4), got, 9, nd, spec, 'ok' if ok else 'MISMATCH', ('  ' + note) if note else ''))
    if not ok: MIS.append('%s: got %.*f, spec %.*f %s' % (label, max(nd, 4), got, nd, spec, note))
    return ok

def ols(y, X, nw=4):
    X = np.column_stack(X); b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X @ b
    XtXi = np.linalg.inv(X.T @ X); S = (X*e[:, None]).T @ (X*e[:, None])
    for l in range(1, nw + 1):
        w = 1 - l/(nw + 1); G = (X[l:]*e[l:, None]).T @ (X[:-l]*e[:-l, None]); S += w*(G + G.T)
    return b, np.sqrt(np.diag(XtXi @ S @ XtXi)), e
def hp(y, lam=1600):
    n = len(y); D = np.diff(np.eye(n), 2, axis=0); return y - np.linalg.solve(np.eye(n) + lam*D.T @ D, y)

# ------------------------------------------------------------------------------------------------------------------ data
F = {r['TIME_PERIOD']: r for r in csv.DictReader(l for l in open('data/farm_series_q.csv') if not l.startswith('#'))}
def qlab(d): return '%s-Q%d' % (d[:4], (int(d[5:7]) - 1)//3 + 1)
SV = {}
for r in csv.DictReader(open('data/sector_va_panel.csv')):
    for c in ('q_ag', 'q_market', 'q_gdp'):
        if r[c] not in ('', 'NaN'): SV.setdefault(c, {})[qlab(r['date'])] = float(r[c])
ks = sorted(F); assert ks == sorted(SV['q_ag']); n = len(ks)
q = np.array([SV['q_ag'][k] for k in ks]); qmk = np.array([SV['q_market'].get(k, np.nan) for k in ks])
col = lambda c: np.array([float(F[k][c]) if F[k][c] else np.nan for k in ks])
ivf, ivn, X = col('iv_farm_sa'), col('iv_nonfarm_sa'), col('x_ag_cvm_sa')
rows5 = list(csv.reader(open('data/abs_rba/abs_5206_vol.csv', encoding='latin-1')))
assert rows5[0][118].strip().startswith('Changes in inventories') and rows5[2][118] == 'Seasonally Adjusted'
assert rows5[0][120].strip().startswith('Exports of goods') and rows5[0][121].strip().startswith('Imports of goods') and rows5[0][123].strip().startswith('GROSS DOMESTIC PRODUCT')
R5 = {}
for r in rows5[10:]:
    if r[0].strip() and r[118].strip():
        d, m, yy = r[0].strip().split('/'); R5['%s-Q%d' % (yy, {3: 1, 6: 2, 9: 3, 12: 4}[int(m)])] = r
c5 = lambda j: np.array([float(R5[k][j]) if k in R5 and R5[k][j].strip() else np.nan for k in ks])
ivt, expo, impo, gdp = c5(118), c5(120), c5(121), c5(123)          # ABS 5206 volumes, col 118 = A2304112A total inventories SA
assert np.nanmax(np.abs(ivt - col('iv_tot_sa_abs'))) == 0.0, 'iv_tot_sa_abs differs from 5206 col 118'
P('CO7 Tier 0 (CO7_SPEC.md section 4). %d quarters %s..%s; bundle (x_ag_cvm_sa) from %s.' % (n, ks[0], ks[-1], ks[int(np.where(~np.isnan(X))[0][0])]))
P('model-sha1 stamp: ' + os.popen('python3 auspac/aux/model_facts.py --check').read().strip().replace('\n', ' '))

# AR(2) innovation, full sample (FS2 construction)
dl = np.diff(np.log(q)); e = np.full(n, np.nan); _, _, ee = ols(dl[2:], [np.ones(n - 3), dl[1:-1], dl[:-2]], nw=0); e[3:] = ee

def lp_share(flow, ts, cum_level=None):
    """h-th (num coef, num se, den coef): flow summed over t..t+h (or, cum_level, series levels less the t-1 level), over farm VA."""
    out = []
    for h in range(9):
        num = np.array([(flow[t:t + h + 1] - (cum_level[t - 1] if cum_level is not None else 0)).sum() for t in ts])
        den = np.array([(q[t:t + h + 1] - q[t - 1]).sum() for t in ts])
        bn, sn, _ = ols(num, [np.ones(len(ts)), e[ts]]); bd, sd, _ = ols(den, [np.ones(len(ts)), e[ts]])
        out.append((bn[1], sn[1], bd[1], sd[1]))
    return out
ts197 = np.arange(3, n - 8)                                             # 197 obs: every row with a full 8-quarter lead
i0 = int(np.where(~np.isnan(X))[0][0]); tsB = np.arange(i0 + 1, n - 8)   # 155 obs on the bundle sample

# ------------------------------------------------------------------------------------------------------- step 1: CONTROL
P('\n(1) CONTROL: the farm-held first-year share must be -0.008 +- 0.001 (FS2-B2), %d obs' % len(ts197))
lpF = lp_share(ivf, ts197); shF = [a/c for a, s, c, _ in lpF]
P('    farm-held inventories, LP share h0 %+.4f, h0..3 %+.4f, h0..7 %+.4f' % (shF[0], shF[3], shF[7]))
if abs(shF[3] - (-0.008)) > 0.001:
    P('CONTROL FAILED: stop (CO7_SPEC.md 4.2 step 1).'); MIS.append('CONTROL: farm-held first-year share %.4f' % shF[3])
    open(OUT, 'w').write('\n'.join(L) + '\nCO7 T0: MISMATCH\n' + '\n'.join(MIS) + '\n'); sys.exit(1)
P('    control reproduces FS2-B2 (-0.008): PASS')

# ---------------------------------------------------------------------------------------------- (a) table 4.1 of the spec
P('\n(a) local projections: where a harvest goes. Share = coef(num on e)/coef(dQ on e); t = NW(4) t of the numerator coef')
def row(label, flow, ts, spec, cum_level=None):
    o = lp_share(flow, ts, cum_level)
    for hh, (sv, st) in zip((0, 3, 7), spec):
        a, s, c, _ = o[hh]; tag = 'h0' if hh == 0 else 'h0..%d' % hh
        if sv is not None: cmp('%s %s share' % (label, tag), a/c, sv, 3)
        if st is not None: cmp('%s %s t' % (label, tag), a/s, st, 2)
    return o
S = lambda *v: v
row('farm-held inv', ivf, ts197, S((0.101, 2.02), (-0.008, None), (-0.001, None)))
row('non-farm inv', ivn, ts197, S((0.461, 2.09), (0.326, 1.99), (0.345, 1.39)))
row('total inv', ivt, ts197, S((0.562, 2.49), (0.319, 1.82), (0.344, 1.36)))
row('farm export bundle (n155)', X, tsB, S((0.237, 2.85), (0.583, 4.05), (0.686, 3.44)), cum_level=X)
tse = ts197[~np.isnan(expo[ts197 - 1])]; tsi = ts197[~np.isnan(impo[ts197 - 1])]
row('total exports', expo, tse, S((0.817, 2.21), (1.102, None), (1.776, 2.41)), cum_level=expo)
row('imports', impo, tsi, S((0.521, 1.27), (0.691, None), (1.188, 1.09)), cum_level=impo)
row('GDP', gdp, ts197, S((1.848, 2.51), (2.676, None), (3.608, None)), cum_level=gdp)
tsm = ts197[~np.isnan(qmk[ts197 - 1])]
row('market VA', qmk, tsm, S((1.130, 2.11), (1.907, None), (2.590, None)), cum_level=qmk)

# robustness (spec 4.1): controls
P('\n    robustness: total-inventory h0 share with controls (non-farm GDP growth, contemporaneous and lagged, plus two GDP growth lags)')
gl = np.full(n, np.nan); gl[1:] = np.diff(np.log(gdp)); gnf = np.full(n, np.nan); gnf[1:] = np.diff(np.log(gdp - q))
lag = lambda s, k: np.concatenate([np.full(k, np.nan), s[:-k]])
def lph0(y, ts, ctrl):
    Xr = [np.ones(len(ts)), e[ts]] + [c[ts] for c in ctrl]; d = q[ts] - q[ts - 1]
    b, s, _ = ols(y[ts], Xr); bd, _, _ = ols(d, Xr); return b[1]/bd[1], b[1]/s[1]
ctl = [gnf, lag(gnf, 1), lag(gl, 1), lag(gl, 2)]
t86 = np.arange(ks.index('1986-Q3'), n - 8)
ok_ = lambda t, ct: t[~np.isnan(sum(c[t] for c in ct))] if ct else t
for lab, t_, ct, sv, st in (('controls, full sample', ts197, ctl, 0.562, 2.33), ('1986Q3+, no controls', t86, [], 0.635, 2.38), ('1986Q3+, controls', t86, ctl, 0.700, 2.33)):
    tt = ok_(t_, ct); a, b = lph0(ivt, tt, ct); cmp('total inv h0 share, ' + lab, a, sv, 3); cmp('total inv h0 t, ' + lab, b, st, 2)
# GDP per $ with controls (spec: 0.94-1.03, t 3.0-5.5)
def lpg(ts, ctrl):
    Xr = [np.ones(len(ts)), e[ts]] + [c[ts] for c in ctrl]; d = q[ts] - q[ts - 1]; b, s, _ = ols(gdp[ts] - gdp[ts - 1], Xr); bd, _, _ = ols(d, Xr); return b[1]/bd[1], b[1]/s[1]
for lab, t_, (sv, st) in (('full sample', ts197, (0.94, 3.0)), ('1986Q3+', t86, (1.03, 5.5))):
    tt = ok_(t_, ctl); a, b = lpg(tt, ctl); cmp('GDP per $ h0 controlled, ' + lab, a, sv, 2); cmp('GDP per $ h0 controlled t, ' + lab, b, st, 1)

# ------------------------------------------------------------------------------------------------------ (c) calibration cx
P('\n(c) the calibration au_ags_cx = xiA * ag_xag * (1 - au_tlsp_x)/(1 - tax_xag), the construction of Check IOA S6 (check_io_account.py)')
src = open('auspac/aux/check_io_account.py').read().rsplit('sys.exit(main())', 1)[0]
g = {'__file__': os.path.abspath('auspac/aux/check_io_account.py'), '__name__': 'check_io_account_import'}; exec(src, g)
obj = json.load(open('auspac/aux/auspac_model_object.json')); prm = {x['name']: x['value'] for x in obj['param']}
cb = {}
for l_ in open('data/io_bridge_coefficients.csv', encoding='utf-8'):
    qq = l_.split(',')
    try: cb[qq[0]] = float(qq[1])
    except (ValueError, IndexError): pass
tdump, D = g['load']()
md5_dump = re.search(r'model_md5=([0-9a-f]{32})', tdump[0]).group(1); md5_live = hashlib.md5(open('auspac/model/consumption_joint.mod', 'rb').read()).hexdigest()
fresh = md5_dump == md5_live and tdump[-1] == '# IO ACCOUNT PROBE: DONE'
_, _, xi = g['account'](D, prm, cb)
basis = (1 - prm['au_tlsp_x'])/(1 - cb['tax_xag'])
cx_live = xi['xiA']*cb['ag_xag']*basis
rep = open('auspac/probes/io_account_report.txt').read(); xiA_rep = float(re.search(r'farm\s+([0-9.]+)', rep.split('launch ratios')[1].splitlines()[0]).group(1))
cx_rep = xiA_rep*cb['ag_xag']*basis
P('    live dump io_account_dump.csv: model_md5 %s (live joint %s, %s); base Q1 farm launch ratio xiA = %.6f' % (md5_dump[:12], md5_live[:12], 'FRESH' if fresh else 'STALE', xi['xiA']))
P('    ag_xag %.6f, au_tlsp_x %.6f, tax_xag %.6f, basis %.6f' % (cb['ag_xag'], prm['au_tlsp_x'], cb['tax_xag'], basis))
P('    cx on the LIVE dump              = %.6f' % cx_live)
P('    cx on io_account_report.txt:3    = %.6f   (the report is dated %s, farm ratio %.4f: the spec\'s 1.1031 is this stale vintage)' % (cx_rep, __import__('time').strftime('%Y-%m-%d', __import__('time').localtime(os.path.getmtime('auspac/probes/io_account_report.txt'))), xiA_rep))
cmp('au_ags_cx from the spec\'s construction (report ratio 1.1031)', cx_rep, 0.5452, 4)
if not fresh: MIS.append('the io_account dump is stale against the live joint')
if round(cx_live, 4) != 0.5452:
    P('    ==> the LIVE dump gives %.4f, not the spec\'s 0.5452: Check IOA S6 asserts the live value, so the live value is the one to ship.' % cx_live)
    MIS.append('au_ags_cx on the live Check IOA dump is %.6f (xiA %.4f), not the spec\'s 0.5452 (xiA 1.1031 is from the Nov-4 report, before later rows)' % (cx_live, xi['xiA']))

# --------------------------------------------------------------------------------------------------- (b) the stock law fit
H = 8
def stack(cx, ts, base='U'):
    Sc = []; Uc = []
    for h in range(H + 1):
        y = np.array([ivt[t:t + h + 1].sum() for t in ts]); b, s, _ = ols(y, [np.ones(len(ts)), e[ts]]); Sc.append((b[1], s[1]))
        u = (q[ts + h] - q[ts - 1]) - (cx*(X[ts + h] - X[ts - 1]) if base == 'U' else 0); b, s, _ = ols(u, [np.ones(len(ts)), e[ts]]); Uc.append((b[1], s[1]))
    return np.array(Sc), np.array(Uc)
def path(om, de, U):
    s = 0.0; o = []
    for u in U: s = (1 - de)*s + om*u; o.append(s)
    return np.array(o)
def md(Sv, Uv, W):
    """minimum distance of S_h = (1-d) S_{h-1} + om U_h; W = weight matrix. Returns free (om, d, chi2), om=1 (d, chi2), profile function."""
    chi = lambda om, de: float((Sv - path(om, de, Uv)) @ W @ (Sv - path(om, de, Uv)))
    def bo(de):
        p1 = path(1.0, de, Uv); return float(p1 @ W @ Sv)/float(p1 @ W @ p1)
    kw = dict(bounds=(-0.9, 1.0), method='bounded', options=dict(xatol=1e-10))
    rf = minimize_scalar(lambda d: chi(bo(d), d), **kw); r1 = minimize_scalar(lambda d: chi(1.0, d), **kw)
    return dict(om=bo(rf.x), d=rf.x, chi=rf.fun, d1=r1.x, chi1=r1.fun, chi_f=chi, bo=bo)
def profile_set(r, grid=np.linspace(-0.5, 1.0, 3001)):
    c1 = np.array([r['chi_f'](1.0, d) for d in grid]); ok = grid[c1 <= r['chi1'] + chi2.ppf(0.95, 1)]; return ok.min(), ok.max()

def diag_block(cx, tag, report_spec):
    Sc, Uc = stack(cx, tsB); W = np.diag(1/Sc[:, 1]**2); r = md(Sc[:, 0], Uc[:, 0], W)
    P('\n(b) stock-law fit, %s: cx = %.6f, bundle sample n=%d, S_h = (1-d) S_{h-1} + om U_h, h = 0..8, diagonal weights 1/se(S_h)^2 (the spec 4.1 construction)' % (tag, cx, len(tsB)))
    set1 = profile_set(r)
    d0 = r['chi_f'](1.0, 0.0) - r['chi1']
    s0u0 = Sc[0, 0]/Uc[0, 0]; se_s0u0 = Sc[0, 1]/Uc[0, 0]; t_s0u0 = (s0u0 - 1)/se_s0u0
    Sq, Uq = stack(cx, tsB, 'Q'); rq = md(Sq[:, 0], Uq[:, 0], np.diag(1/Sq[:, 1]**2))
    if report_spec:
        cmp('free om', r['om'], 0.58, 2); cmp('free delta', r['d'], 0.07, 2); cmp('free chi2', r['chi'], 1.36, 2)
        cmp('om=1 imposed: delta', r['d1'], 0.455, 3, '(continuous minimiser; the spec prints "about 0.455")')
        cmp('om=1 imposed: chi2', r['chi1'], 4.11, 2); cmp('om=1 test: delta chi2 (free - imposed)', r['chi1'] - r['chi'], 2.75, 2)
        cmp('impact S0/U0', s0u0, 0.741, 3); cmp('impact se (se(S0)/U0)', se_s0u0, 0.303, 3); cmp('impact t vs 1', t_s0u0, -0.85, 2)
        lo, hi = set1; cmp('profile 95% set for delta | om=1, lower', lo, 0.16, 2); cmp('profile 95% set for delta | om=1, upper', hi, 1.0, 1)
        cmp('delta = 0 rejected: delta chi2', d0, 16.9, 1); cmp('on dQ instead of U: om=1 delta chi2', rq['chi1'] - rq['chi'], 3.45, 2)
        gd = np.linspace(-0.5, 1.0, 301); gv = np.array([r['chi_f'](1.0, d) for d in gd]); d_grid = gd[gv.argmin()]
        P('    note: on a 0.005 grid the om=1 minimum is delta = %.3f (continuous minimum %.5f); chi2 is flat to 1e-3 between them.' % (d_grid, r['d1']))
    else:
        P('    free: om %.4f delta %.4f chi2 %.4f | om=1: delta %.4f chi2 %.4f | delta chi2 %.4f | S0/U0 %.4f (se %.4f, t vs 1 %+.2f) | profile set [%.3f, %.3f] | delta=0: delta chi2 %.2f'
          % (r['om'], r['d'], r['chi'], r['d1'], r['chi1'], r['chi1'] - r['chi'], s0u0, se_s0u0, t_s0u0, set1[0], set1[1], d0))
    return r, Sc, Uc

r_rep, _, _ = diag_block(cx_rep, 'cx of the spec\'s vintage (xiA 1.1031)', True)
r_live, Sc_live, Uc_live = diag_block(cx_live, 'cx of the LIVE dump', False)

# --------------------------------------------------------------- spec 4.2 steps 2-5 (bootstrap covariance, netting, adoption)
P('\n(4.2) steps 2-5 with the LIVE cx: moving-block bootstrap (block 8, 2000 draws, AR(2) re-estimated in each draw), distance-metric test of om=1,')
P('      profile delta | om=1 with its bootstrap 95% interval; robustness (ii) 1986Q3+ and (iii) the non-farm accelerator netted out of S_h.')
lam, psi = prm['au_lambda_iv'], prm['au_psi_iv']
# the non-farm stock law's accelerator on the LP's own GDP-gap path (estimator's construction, fs2_tier0.py stock_law): ivs = 100 hp(stock/gdp), yg = 100 hp(log gdp)
yg = 100*hp(np.log(gdp)); gdp_bar = np.nanmean(gdp[tsB])
def accel(gcoef):                         # gcoef[h] = LP coef of yg_{t+h} on e_t, h = 0..8; stock-ratio deviation x_h = (1-lam) x_{h-1} + psi g_{h-1}
    x = 0.0; a = []
    for h in range(H + 1):
        x = (1 - lam)*x + psi*(gcoef[h - 1] if h else 0.0); a.append(x*gdp_bar/100.0)
    return np.array(a)
def lp_all(ts, ev, cx, withg=True):
    """closed-form slopes of every LHS on [1, ev[ts]]: returns S (9), U (9), g (9)"""
    ee = ev[ts] - ev[ts].mean(); den = (ee**2).sum()
    cum = lambda s_: np.column_stack([np.array([s_[t:t + h + 1].sum() for t in ts]) for h in range(H + 1)])
    Y = cum(ivt); Uy = np.column_stack([(q[ts + h] - q[ts - 1]) - cx*(X[ts + h] - X[ts - 1]) for h in range(H + 1)])
    Gy = np.column_stack([yg[ts + h] for h in range(H + 1)])
    sl = lambda Y_: ee @ (Y_ - Y_.mean(0))/den
    return sl(Y), sl(Uy), sl(Gy)
def point(ts, cx):
    Sv, Uv, gv = lp_all(ts, e, cx); return Sv, Uv, gv
Sp, Up, gp = point(tsB, cx_live); Snet_p = Sp - accel(gp)
# bootstrap
rng = np.random.default_rng(20261113); NB, BL = 2000, 8
rowsAR = np.arange(3, n - 8); m = len(rowsAR)
dlt = np.full(n, np.nan); dlt[1:] = dl                      # dlt[t] = dlog q_t
AR = np.column_stack([np.ones(n), np.roll(dlt, 1), np.roll(dlt, 2)])   # regressors for dlt[t]: dlt[t-1], dlt[t-2]
Sb = np.zeros((NB, H + 1)); Ub = np.zeros((NB, H + 1)); Nb = np.zeros((NB, H + 1)); keep = 0
isB = np.zeros(n, bool); isB[tsB] = True
for b in range(NB):
    nblk = int(math.ceil(m/BL)); st = rng.integers(0, m - BL + 1, nblk); idx = rowsAR[np.concatenate([np.arange(s_, s_ + BL) for s_ in st])[:m]]
    beta = np.linalg.lstsq(AR[idx], dlt[idx], rcond=None)[0]
    ev = np.full(n, np.nan); ev[idx] = dlt[idx] - AR[idx] @ beta
    tb = idx[isB[idx]]                                      # resampled rows on the bundle sample (duplicates allowed)
    ee = ev[tb] - ev[tb].mean(); den = (ee**2).sum()
    if den <= 0: continue
    cum = lambda s_: np.column_stack([np.array([s_[t:t + h + 1].sum() for t in tb]) for h in range(H + 1)])
    Y = cum(ivt); Uy = np.column_stack([(q[tb + h] - q[tb - 1]) - cx_live*(X[tb + h] - X[tb - 1]) for h in range(H + 1)]); Gy = np.column_stack([yg[tb + h] for h in range(H + 1)])
    sl = lambda Y_: ee @ (Y_ - Y_.mean(0))/den
    Sb[b], Ub[b], gb = sl(Y), sl(Uy), sl(Gy); Nb[b] = Sb[b] - accel(gb); keep += 1
def weight(Sdraws, label):
    C = np.cov(Sdraws.T); cond = np.linalg.cond(C); ev_ = np.linalg.eigvalsh(C)
    if not np.isfinite(cond) or cond > 1e12 or ev_.min() <= 0:
        P('    %s: bootstrap covariance singular (cond %.2e): DIAGONAL weights used (disclosed)' % (label, cond)); return np.diag(1/np.diag(C)), 'diagonal'
    P('    %s: bootstrap covariance cond %.2e: full inverse used' % (label, cond)); return np.linalg.inv(C), 'full'
def block(Sv, Uv, Sdraws, Udraws, label):
    W, kind = weight(Sdraws, label); r = md(Sv, Uv, W); dchi = r['chi1'] - r['chi']; crit = chi2.ppf(0.95, 1)
    dd = np.array([md(Sdraws[b], Udraws[b], W)['d1'] for b in range(NB)]); lo, hi = np.percentile(dd, [2.5, 97.5])
    pr = profile_set(r)
    P('    %-34s free om %.4f d %.4f chi2 %.3f | om=1: d %.4f chi2 %.3f | distance-metric stat %.3f vs chi2(1) 3.841, p %.3f | boot 95%% d|om=1 [%.3f, %.3f] | profile set [%.3f, %.3f]'
      % (label, r['om'], r['d'], r['chi'], r['d1'], r['chi1'], dchi, 1 - chi2.cdf(dchi, 1), lo, hi, pr[0], pr[1]))
    return r, dchi, (lo, hi), kind
P('    bootstrap draws used: %d of %d' % (keep, NB))
rA, dchiA, ciA, kindA = block(Sp, Up, Sb, Ub, 'bundle sample, un-netted')
rN, dchiN, ciN, kindN = block(Snet_p, Up, Nb, Ub, 'bundle sample, accelerator NETTED')
# robustness (ii) 1986Q3+ : point estimate with the same weights
t86B = tsB[tsB >= ks.index('1986-Q3')]; S86, U86, g86 = point(t86B, cx_live)
Wd = np.diag(1/np.diag(np.cov(Sb.T))); r86 = md(S86, U86, Wd)
P('    %-34s (diag boot weights) free om %.4f d %.4f chi2 %.3f | om=1: d %.4f chi2 %.3f | delta chi2 %.3f' % ('1986Q3+ sample, un-netted', r86['om'], r86['d'], r86['chi'], r86['d1'], r86['chi1'], r86['chi1'] - r86['chi']))
P('    accelerator netted out of S_h (estimator anchors lambda %.4f, psi %.4f; LP gap path of 100*hp(log GDP); GDP mean %.0f $m): S_h  %s' % (lam, psi, gdp_bar, ' '.join('%.0f' % v for v in Sp)))
P('                                                                                                              accel %s' % ' '.join('%.0f' % v for v in accel(gp)))
P('    [implementation choice, underdetermined in the spec: the accelerator is x_h = (1-lam) x_{h-1} + psi*g_{h-1}, g_h the LP coefficient of the HP gap of log GDP at t+h on e_t, in $ via mean GDP/100.]')

# adoption rule (spec 4.2 step 5)
A_ok = dchiN < chi2.ppf(0.95, 1); B_ok = (ciN[0] > 0) and (ciN[1] <= 1.0 + 1e-9)
P('\nADOPTION RULE (fixed in the spec): (A) om=1 not rejected at 5%%: %s (netted statistic %.3f; un-netted %.3f).  (B) netted delta|om=1 bootstrap 95%% interval [%.3f, %.3f] excludes 0 and lies in (0, 1]: %s.'
  % ('PASS' if A_ok else 'FAIL', dchiN, dchiA, ciN[0], ciN[1], 'PASS' if B_ok else 'FAIL'))
if not (A_ok and B_ok): P('  adoption rule failed: per spec 4.2 step 5 STOP and report to the principal before any MATLAB run (K8).')

# step 6: cumulative LP of farm exports, total exports, imports to h = 8
P('\n(6) cumulative LP, export-$ or import-$ per $ of farm VA (Sum_j (level_{t+j} - level_{t-1}) / Sum_j dQ), h = 0..8 (the read section 1.-1150 asked for)')
for lab, ser, ts_ in (('farm export bundle', X, tsB), ('total exports', expo, tse), ('imports', impo, tsi)):
    o = lp_share(ser, ts_, ser); P('    %-20s ' % lab + ' '.join('%+.3f(t%+.1f)' % (a/c, a/s) for a, s, c, _ in o))

# ----------------------------------------------------------------------------------------------------------------- verdict
d_primary = r_live['d1']
P('\nRESULT: diagonal-weight om=1 fit (the spec 4.1 construction): delta = %.6f at the LIVE cx %.6f, %.6f at the spec-vintage cx %.6f (spec "about 0.455").' % (r_live['d1'], cx_live, r_rep['d1'], cx_rep))
P('The strict spec 4.2 step-5 adoption value (bootstrap-weighted, accelerator netted, live cx) is %.6f, far from 0.455: see the report; it is NOT the DELTA line below.' % rN['d1'])
P('Lines below: CX = Check IOA S6 value on the live dump; DELTA = diagonal-weight delta | om=1 at that cx (the spec 4.1 construction the bars of section 5 use).')
P('CO7 CX_SPECVINTAGE %.6g' % cx_rep); P('CO7 DELTA_SPECVINTAGE %.6g' % r_rep['d1']); P('CO7 DELTA_ADOPTION %.6g' % rN['d1'])
P('CO7 CX %#.6g' % cx_live); P('CO7 DELTA %#.6g' % d_primary)
if MIS:
    P('CO7 T0: MISMATCH'); [P('  - ' + m_) for m_ in MIS]
else:
    P('CO7 T0: REPRODUCED')
open(OUT, 'w').write('\n'.join(L) + '\n')
