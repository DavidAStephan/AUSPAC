#!/usr/bin/env python3
"""trade_residual_tests.py -- RDP rewrite (programme RW, register 1.-1244), TODOs W06a_other.tex :220 and :324-325.

MATLAB-free. Reads the block-stage database auspac/data/dbase_updated.mat (Dynare dseries save format: INIT__, NAMES__, DATA__) and
  1. reproduces the non-resource export target regression of auspac/blocks/exports.m:96-112 (ROW XT) and asserts it matches
     auspac/blocks/exports_block_report.txt (au_xnr_gamma, au_xnr_tau, 126 obs) to 3 decimals; only then
  2. runs Engle-Granger residual ADF tests on the target residual: the record regression (one dummy per quarter 2020Q1-2021Q4),
     the same residual with the pandemic quarters removed, and the regression with the pandemic quarters left in (no dummies);
     critical values: MacKinnon (2010) response surface for N = 2 with constant and trend, and a Monte Carlo of the exact procedure
     under the null of no cointegration (two independent driftless random walks, the same deterministic terms and dummies);
  3. reproduces the import speed regression of auspac/blocks/imports.m:236-249 (ROW E1-m) and the import target (ROW OE1 (c)) and asserts
     them against auspac/blocks/imports_block_report.txt (EC 0.2998 joint, 0.3037 two-step, T 124); only then
  4. reads the ADF of the import target gap (constant; lag by AIC on the common sample, at most 6, as
     research/model_build/programmes/open_economy_beliefs_2026-12-03/evidence/OE1_probe.txt S1) with and without the step and to 2019Q4,
     the speed on a sample ending 2019Q4, and the post-2019 slope interaction (OE1_probe.txt S3) -- to check the record artefact
     reproduces on the current database.

Run from the repo root:  python3 research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/tools/trade_residual_tests.py
Output: research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/trade_residual_tests.txt (also printed). Token 'TRADE RESIDUAL TESTS: DONE'.
"""
import hashlib, pathlib, re, sys, datetime, warnings
import numpy as np
import scipy.io as sio

warnings.filterwarnings('ignore')   # numpy on Apple Accelerate prints spurious matmul overflow warnings; every result is asserted below
ROOT = pathlib.Path(__file__).resolve().parents[4]
OUT = ROOT / 'research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/trade_residual_tests.txt'
LINES = []
def say(s=''):
    print(s); LINES.append(s)

# ---------------------------------------------------------------- data
DB = ROOT / 'auspac/data/dbase_updated.mat'
m = sio.loadmat(str(DB))
init = str(m['INIT__'][0]); assert init == '1993Q1', init
names = [str(x[0][0]) for x in m['NAMES__']]; D = m['DATA__']
def g(n): return D[:, names.index(n)].astype(float)
nobs = D.shape[0]
kq = np.array([1993 * 4 + i for i in range(nobs)])            # year*4 + (quarter-1)
lab = lambda k: '%dQ%d' % (k // 4, k % 4 + 1)
sha_db = hashlib.sha1(DB.read_bytes()).hexdigest()[:12]
sha_mod = hashlib.sha1((ROOT / 'auspac/model/consumption_joint.mod').read_bytes()).hexdigest()[:12]
say('trade_residual_tests  %s' % datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S'))
say('database auspac/data/dbase_updated.mat sha1 %s (mtime %s), %s..%s; consumption_joint.mod sha1 %s'
    % (sha_db, datetime.datetime.fromtimestamp(DB.stat().st_mtime).strftime('%Y-%m-%d %H:%M'), lab(kq[0]), lab(kq[-1]), sha_mod))

def ols(X, y):
    b = np.linalg.lstsq(X, y, rcond=None)[0]; e = y - X @ b
    return b, e

def adf(x, p, const):
    """ADF t on rho in dx_t = [c] + rho x_{t-1} + sum_{j<=p} phi_j dx_{t-j}; sample t = p+1..T-1 (0-based)."""
    dx = np.diff(x); T = len(dx)
    rows = range(p, T)
    Y = dx[p:]
    cols = [x[p:-1]] + [dx[p - j:T - j] for j in range(1, p + 1)]
    if const: cols = [np.ones(T - p)] + cols
    X = np.column_stack(cols); b, e = ols(X, Y)
    s2 = e @ e / (len(Y) - X.shape[1]); V = s2 * np.linalg.inv(X.T @ X); i = 1 if const else 0
    return b[i] / np.sqrt(V[i, i])

def adf_aic(x, maxlag, const):
    """lag chosen by AIC on the common sample (t = maxlag+1..), then the statistic re-estimated on its own largest sample."""
    dx = np.diff(x); T = len(dx); best = None
    for p in range(maxlag + 1):
        Y = dx[maxlag:]
        cols = [x[maxlag:-1]] + [dx[maxlag - j:T - j] for j in range(1, p + 1)]
        if const: cols = [np.ones(T - maxlag)] + cols
        X = np.column_stack(cols); b, e = ols(X, Y); n = len(Y)
        aic = n * np.log(e @ e / n) + 2 * X.shape[1]
        if best is None or aic < best[0]: best = (aic, p)
    return adf(x, best[1], const), best[1]

def mackinnon(N, case, T):
    """MacKinnon (2010, Queen's Economics Department WP 1227, Table 2) response surface: crit = b_inf + b1/T + b2/T^2 (+ b3/T^3)."""
    tab = {(1, 'c'): [(-3.43035, -6.5393, -16.786, -79.433), (-2.86154, -2.8903, -4.234, -40.040), (-2.56677, -1.5384, -2.809, 0.0)],
           (2, 'ct'): [(-4.32762, -15.4387, -35.679, 0.0), (-3.78057, -9.5106, -12.074, 0.0), (-3.49631, -7.0815, -7.538, 21.892)]}
    return [b[0] + b[1] / T + b[2] / T ** 2 + b[3] / T ** 3 for b in tab[(N, case)]]

def report_num(path, pat):
    t = (ROOT / path).read_text(); mm = re.search(pat, t); assert mm, (path, pat); return float(mm.group(1))

# ================================================================ 1. EXPORTS: reproduce ROW XT
say('\n=== 1. EXPORTS: the non-resource target regression of auspac/blocks/exports.m:96-112 (ROW XT) ===')
i1 = (1995 - 1993) * 4; i2 = nobs - 1; r = np.arange(i1, i2 + 1)       # rangeOLS 1995Q1..2026Q2 (every input finite from 1993Q1)
for n in ['AU_X_NR', 'AU_WDR_L', 'AU_RER_PQ_GAP', 'AU_S_GAP', 'AU_YHAT_US', 'AU_QNM_CYC', 'AU_QM_TREND', 'AU_ELS_L']:
    assert np.all(np.isfinite(g(n)[r])), n
xnr_wdr = 1.0   # au_xnr_wdr (model_facts: 1; exports_block_report.txt 'au_xnr_wdr = +1.0000000000')
y = np.log(g('AU_X_NR')) - xnr_wdr * g('AU_WDR_L'); rer = g('AU_RER_PQ_GAP'); tr = (kq - 1995 * 4) / 100
pand = (kq >= 2020 * 4) & (kq <= 2021 * 4 + 3)
Dm = np.column_stack([(kq[r] == k).astype(float) for k in range(2020 * 4, 2021 * 4 + 4)])
X = np.column_stack([np.ones(len(r)), rer[r], tr[r], Dm]); b, e = ols(X, y[r])
Q = np.linalg.inv(X.T @ X); S = (X * e[:, None]).T @ (X * e[:, None])
for L in range(1, 9):
    G = (X[L:] * e[L:, None]).T @ (X[:-L] * e[:-L, None]); S += (1 - L / 9) * (G + G.T)
t_nw = b / np.sqrt(np.diag(Q @ S @ Q))
rep_g = report_num('auspac/blocks/exports_block_report.txt', r'au_xnr_gamma\s+=\s+([-+0-9.]+)')
rep_t = report_num('auspac/blocks/exports_block_report.txt', r'au_xnr_tau\s+=\s+([-+0-9.]+)')
say('  reproduced: c %+.6f  gamma %+.6f (NW(8) t %.2f)  tau %+.6f (NW(8) t %.2f)  %d obs %s..%s'
    % (b[0], b[1], t_nw[1], b[2], t_nw[2], len(r), lab(kq[r[0]]), lab(kq[r[-1]])))
say('  block report: gamma %+.10f  tau %+.10f  126 obs' % (rep_g, rep_t))
match_x = abs(b[1] - rep_g) < 5e-4 and abs(b[2] - rep_t) < 5e-4 and len(r) == 126
say('  MATCH to 3 decimals: %s (|diff| gamma %.1e, tau %.1e)' % (match_x, abs(b[1] - rep_g), abs(b[2] - rep_t)))
assert match_x, 'the export target regression does not reproduce: no test is run on it'

# ================================================================ 2. EXPORTS: residual tests
say('\n=== 2. EXPORTS: Engle-Granger ADF on the target residual (no constant in the ADF regression; the residual is mean zero) ===')
e_rec = e                                                   # record fit, dummied quarters exactly zero
keep = ~pand[r]; e_ex = (y[r] - np.column_stack([np.ones(len(r)), rer[r], tr[r]]) @ b[:3])   # record coefficients, every quarter
b_full, e_full = ols(np.column_stack([np.ones(len(r)), rer[r], tr[r]]), y[r])               # no dummies: the pandemic quarters left in
say('  regression with the pandemic quarters left in (no dummies): gamma %+.4f  tau %+.4f' % (b_full[1], b_full[2]))
cases = [('(A) record fit, 2020Q1-2021Q4 dummied (their residuals are zero), T 126', e_rec),
         ('(B) record coefficients, 2020Q1-2021Q4 removed and the series spliced, T 118', e_ex[keep]),
         ('(C) pandemic quarters left in: OLS without the dummies, T 126', e_full)]
stats = {}
for lbl, x in cases:
    a4 = adf(x, 4, False); a1 = adf(x, 1, False); aa, pa = adf_aic(x, 12, False)
    stats[lbl[:3]] = (a4, aa, pa, len(x))
    say('  %-80s ADF(4) %.2f | ADF(1) %.2f | ADF(AIC, max 12) %.2f at p=%d' % (lbl, a4, a1, aa, pa))
mk126 = mackinnon(2, 'ct', 126); mk118 = mackinnon(2, 'ct', 118)
say('  MacKinnon (2010) N=2, constant and trend: T 126 1%% %.2f 5%% %.2f 10%% %.2f | T 118 1%% %.2f 5%% %.2f 10%% %.2f'
    % (*mk126, *mk118))

# Monte Carlo of the exact procedure under the null (two independent driftless random walks)
rng = np.random.default_rng(20261205); R = 20000
def sim(nT, dummies, splice):
    out4 = np.empty(R); outa = np.empty(R)
    trs = (np.arange(nT) + 0.0) / 100
    for i in range(R):
        yy = np.cumsum(rng.standard_normal(nT)); xx = np.cumsum(rng.standard_normal(nT))
        cols = [np.ones(nT), xx, trs]
        if dummies: cols += [np.eye(nT)[:, j] for j in range(100, 108)]       # rows 100..107 = 2020Q1..2021Q4 of 1995Q1..2026Q2
        _, ee = ols(np.column_stack(cols), yy)
        if splice: ee = np.delete(ee, range(100, 108))
        out4[i] = adf(ee, 4, False); outa[i] = adf_aic(ee, 12, False)[0]
    q = lambda v: np.quantile(v, [0.01, 0.05, 0.10])
    return q(out4), q(outa)
say('  Monte Carlo of the exact procedure under no cointegration (%d draws, seed 20261205, rows 100-107 = 2020Q1-2021Q4):' % R)
cv = {}
for key, nT, dmy, spl in [('(A)', 126, True, False), ('(B)', 126, True, True), ('(C)', 126, False, False)]:
    c4, ca = sim(nT, dmy, spl); cv[key] = (c4, ca)
    say('    %s ADF(4) 1%% %.2f 5%% %.2f 10%% %.2f | ADF(AIC) 1%% %.2f 5%% %.2f 10%% %.2f' % (key, *c4, *ca))
say('  VERDICTS (ADF(4) against the simulated values of its own procedure):')
for key in ['(A)', '(B)', '(C)']:
    a4, aa, pa, n = stats[key]; c4, ca = cv[key]
    lvl = '1 %' if a4 < c4[0] else '5 %' if a4 < c4[1] else '10 %' if a4 < c4[2] else 'not at 10 %'
    lvla = '1 %' if aa < ca[0] else '5 %' if aa < ca[1] else '10 %' if aa < ca[2] else 'not at 10 %'
    say('    %s ADF(4) %.2f rejects no cointegration at %s; ADF(AIC p=%d) %.2f at %s' % (key, a4, lvl, pa, aa, lvla))
say('  record artefact for comparison: research/model_build/programmes/close_out_2026-11-13/evidence/a3/tr_exports_t0.txt:25-27 (A2, GOVERNING:'
    ' block ADF(4) -3.85, full -3.69, to 2019Q4 -3.16; approximate 5 % values -3.78 with trend)')

# ================================================================ 3. IMPORTS: reproduce ROW E1-m and OE1 (c)
say('\n=== 3. IMPORTS: the speed regression of auspac/blocks/imports.m:236-249 and the target of :212-226 (ROW OE1 (c)) ===')
gm = 0.5536810775594332 / 100   # au_g_m (model_facts; imports_block_report.txt 'au_g_m = +0.5536810776')
lm = np.log(g('AU_M')); iad = g('AU_IAD_L'); giad = g('AU_G_IAD'); mo = g('AU_M_O')
def speed(target, rr):
    yy = (lm[rr] - lm[rr - 1]) - gm - (iad[rr] - iad[rr - 1] - giad[rr])
    XX = np.column_stack([target[rr - 1] - lm[rr - 1], (lm[rr - 1] - lm[rr - 2]) - gm])
    k = np.isfinite(yy) & np.all(np.isfinite(XX), 1); yy = yy[k]; XX = XX[k]
    bb, ee = ols(XX, yy); n = len(yy); tt = bb / np.sqrt(np.diag((ee @ ee / (n - 2)) * np.linalg.inv(XX.T @ XX)))
    yC = yy - XX[:, 1] * 0.0804; xC = XX[:, 0]; bj = (xC @ yC) / (xC @ xC); ej = yC - xC * bj
    tj = bj / np.sqrt((ej @ ej / (n - 1)) / (xC @ xC))
    return bb, tt, bj, tj, n
rI = np.arange(i1, nobs)   # rangeOLS 1995Q1..2026Q2
bb, tt, bj, tj, n = speed(mo, rI)
rep_j = report_num('auspac/blocks/imports_block_report.txt', r'joint: EC ([-+0-9.]+)')
rep_c = report_num('auspac/blocks/imports_block_report.txt', r'after the two-step: EC ([-+0-9.]+)')
say('  reproduced on the record target AU_M_O: joint EC %+.6f (t %.2f), lag %+.6f (t %.2f); two-step EC %+.6f (t %.2f); T %d' % (bb[0], tt[0], bb[1], tt[1], bj, tj, n))
say('  block report: joint EC %+.6f; two-step EC %+.6f; T 124' % (rep_j, rep_c))
match_m = abs(bb[0] - rep_j) < 5e-4 and abs(bj - rep_c) < 5e-4 and n == 124
say('  MATCH to 3 decimals: %s' % match_m); assert match_m, 'the import speed does not reproduce: no test is run'
# the target: log M less the imposed terms, on a constant and the step, target rows 1995Q2..2026Q2
gne, ge, chi = -0.7935240865, -0.0149917859, 0.857633   # au_gamma_m_ne_w, au_gamma_m_e_w, chi_m_cyc_w (OE1_probe.txt:4, model_facts)
yh1 = np.r_[np.nan, g('AU_YHAT_NM_DEM')[:-1]]
z = lm - (iad + gne * g('AU_RPM_NE_GAP') + ge * g('AU_RPM_E_GAP') + chi * yh1)
rt = np.arange(i1 + 1, nobs); step = (kq >= 2022 * 4).astype(float)
bt, et = ols(np.column_stack([np.ones(len(rt)), step[rt]]), z[rt])
say('  target constant %+.6f, step %+.6f (block report -0.5239472263, +0.1044017328); max|AU_M_O - fitted| %.1e'
    % (bt[0], bt[1], np.nanmax(np.abs(mo[rt] - (z[rt] - et + (lm[rt] - z[rt]))))))
assert abs(bt[0] + 0.5239472263) < 5e-4 and abs(bt[1] - 0.1044017328) < 5e-4
gap_c = mo - lm                                                         # the record gap (AU_M_O is the fitted target)
b0, e0 = ols(np.ones((len(rt), 1)), z[rt]); tgt_a = z * 0 + (lm - z) + b0[0]   # no step, constant on the full rows
gap_a = tgt_a - lm
r19 = rt[kq[rt] <= 2019 * 4 + 3]; b19, _ = ols(np.ones((len(r19), 1)), z[r19]); tgt_b2 = (lm - z) + b19[0]; gap_b2 = tgt_b2 - lm
tgt_a[:rt[0]] = np.nan; tgt_b2[:rt[0]] = np.nan   # as AU_M_O: the target exists on the target rows only (from 1995Q2), so every speed fit has T 124 / 98
say('  no-step constant (full rows) %+.6f; constant fitted to 2019Q4 %+.6f (OE1_probe.txt:188 -0.5221710905)' % (b0[0], b19[0]))

# ================================================================ 4. IMPORTS: the gap's stationarity, the speed to 2019Q4, the post-2019 slope
say('\n=== 4. IMPORTS: ADF of the target gap (constant; AIC lag on the common sample, at most 6), OE1_probe.txt S1 frame ===')
for lbl, gp, rows in [('(c) the record target, step from 2022Q1, 1995Q2..2026Q2', gap_c, rt),
                      ('(a) no step, constant on the full rows, 1995Q2..2026Q2', gap_a, rt),
                      ('(b2) no step, constant and gap to 2019Q4, 1995Q2..2019Q4', gap_b2, r19)]:
    x = gp[rows]; aa, pa = adf_aic(x, 6, True)
    say('  %-62s ADF(AIC p=%d) %.2f | ADF(1) %.2f | ADF(4) %.2f | T %d | mean gap 2022Q1-2026Q2 %s'
        % (lbl, pa, aa, adf(x, 1, True), adf(x, 4, True), len(x),
           ('%+.4f' % np.mean(gp[kq >= 2022 * 4])) if rows is not r19 else 'n/a'))
say('  simulated critical values, OE1_probe.txt:21-23 (20,000 draws): no step T 125 5 % -2.98 10 % -2.64; T 99 5 % -2.99 10 % -2.66;'
    ' rule A (date searched, then ADF) T 125 5 % -4.09 10 % -3.80')
say('\n  the speed on samples ending 2019Q4 (joint; the two-step holds the lag at 0.0804, which R89 does only when the lag has |t| < 1.96):')
r19s = np.arange(i1, (2019 - 1993) * 4 + 3 + 1)
for lbl, tg in [('record target (step zero before 2022)', mo), ('target constant re-fitted to 2019Q4 (b2)', tgt_b2)]:
    bb, tt, bj, tj, n = speed(tg, r19s)
    say('    %-44s joint EC %+.4f (t %.2f), lag %+.4f (t %.2f); two-step EC %+.4f (t %.2f); T %d' % (lbl, bb[0], tt[0], bb[1], tt[1], bj, tj, n))
say('  the post-2019 slope (OE1_probe.txt S3: the joint ECM plus gap(-1) x 1[after 2019Q4]):')
for lbl, tg in [('(c) record target', mo), ('(a) no-step target', tgt_a)]:
    yy = (lm[rI] - lm[rI - 1]) - gm - (iad[rI] - iad[rI - 1] - giad[rI]); gg = tg[rI - 1] - lm[rI - 1]
    XX = np.column_stack([gg, (lm[rI - 1] - lm[rI - 2]) - gm, gg * (kq[rI] > 2019 * 4 + 3)])
    k = np.isfinite(yy) & np.all(np.isfinite(XX), 1); bb, ee = ols(XX[k], yy[k]); nn = k.sum()
    tt = bb / np.sqrt(np.diag((ee @ ee / (nn - 3)) * np.linalg.inv(XX[k].T @ XX[k])))
    bf, _, _, _, _ = speed(tg, rI)
    say('    %-22s full-sample joint EC %+.4f | interaction %+.4f (t %.2f); EC to 2019Q4 %+.4f, after it %+.4f' % (lbl, bf[0], bb[2], tt[2], bb[0], bb[0] + bb[2]))
OUT.write_text('\n'.join(LINES) + '\nTRADE RESIDUAL TESTS: DONE\n')
print('TRADE RESIDUAL TESTS: DONE ->', OUT.relative_to(ROOT))
