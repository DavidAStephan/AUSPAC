#!/usr/bin/env python3
"""df_tier0.py -- programme DF (ruling R427, register §1.-1158): Tier 0 on DATA for the demand and VA deflators in FR-BDF form
(wp736 §4.7, FR-BDF 2026 update §3.6). No model change. Reads the pilot's own history objects (auspac/data/dbase_updated.mat, the
record's dbase) and the raw deflator files the pilot overlays (data/abs_expenditure_deflators_q.csv, data/au_industry_deflators_q.csv).

FR-BDF's common form, per deflator d (levels 100*log, inflation %/q):
  long run   p*_d = pQ + sum_k b_k (p_k - pQ) + c            (homogeneous; b_k the import-content (IAD) weights in FR-BDF)
  short run  pi_d - pibar = rho (pi_d(-1) - pibar) + a (piQ - pibar) + sum_k s_k (pi_k - pibar) + lam (p*_d - p_d)(-1) + e
pibar is the steady-state inflation (the target path on history, the model laws' Tq). Each deflator is fitted three ways:
  LR-free : b_k by OLS (two-step, Engle-Granger ADF on the residual; the s.e. are NOT valid under non-stationarity -- reported, flagged)
  LR-IO   : b_k at the IO bridge's content weights (FR-BDF's principle)
  LR-port : b_k at the model's ported weights
and the short run on each LR residual (OLS, Newey-West(4) t). Token 'DF TIER 0: DONE'.
Usage: python3 df_tier0.py [--from 1994Q1] [--to 2026Q1] [--dummies]"""
import csv, sys, pathlib, subprocess
import numpy as np, scipy.io as sio

ROOT = pathlib.Path(__file__).resolve().parents[5]
OUT = pathlib.Path(__file__).resolve().parents[1] / 'evidence' / 'df_tier0.txt'
args = sys.argv[1:]
A = lambda k, d: args[args.index(k) + 1] if k in args else d
Q0, Q1, DUM = A('--from', '1994Q1'), A('--to', '2026Q1'), '--dummies' in args
L = []
def p(s=''):
    L.append(s); print(s)

# ---------------- data
m = sio.loadmat(ROOT / 'auspac/data/dbase_updated.mat')
NAMES = [str(x[0][0]) for x in m['NAMES__']]; DATA = m['DATA__']
y0, q0 = map(int, str(m['INIT__'][0]).split('Q'))
T = DATA.shape[0]; KEY = [(y0*4 + q0 - 1) + i for i in range(T)]
lab = lambda k: '%dQ%d' % (k // 4, k % 4 + 1)
def db(n): return DATA[:, NAMES.index(n)].astype(float)
def csvcol(f, col):
    out = np.full(T, np.nan)
    for r in csv.DictReader(open(ROOT / 'data' / f)):
        y, q = map(int, r['date'].split('Q')); k = y*4 + q - 1
        if k in KEY and r[col] not in ('', None): out[KEY.index(k)] = float(r[col])
    return out
def mf(n):
    o = subprocess.run(['python3', str(ROOT / 'auspac/aux/model_facts.py'), n], capture_output=True, text=True).stdout
    for l in o.splitlines():
        if l.strip().startswith('value'): return float(l.split()[1])
    raise SystemExit('model_facts: no value for ' + n)
def io(n):
    for r in csv.DictReader(open(ROOT / 'data/io_bridge_coefficients.csv')):
        if r['coefficient'] == n: return float(r['value'])
    raise SystemExit('io: ' + n)
lv = lambda x: 100*np.log(x)
def cum(pi):                       # full level from %/q inflation, 0 at the first finite quarter
    out = np.full(T, np.nan); i = int(np.argmax(np.isfinite(pi))); out[i - 1 if i > 0 else 0] = 0.0
    for t in range(i, T):
        if np.isfinite(pi[t]) and np.isfinite(out[t-1]): out[t] = out[t-1] + pi[t]
    return out

PIBAR = mf('au_piss_au')
pQ = db('AU_P_QNM_L')                                  # the market VA price, full level (percent)
conv = pQ - db('AU_PQ_NM_CYC')                          # cyc -> full
P = {
  'Q':    pQ,
  'M':    cum(db('AU_PI_M')),
  'MNE':  cum(db('AU_PI_M_NE')),
  'ME':   cum(db('AU_PI_M_E')),
  'CM':   db('AU_PCM_AUD_L') + conv,                    # foreign competitors' price in A$ (PHASE B)
  'FUEL': db('AU_P_FUEL_AUD_L') + conv,
  'OIL':  db('AU_P_OIL_AUD_L') + conv,
  'C':    cum(db('AU_PI_C')),
  'IB':   lv(csvcol('abs_expenditure_deflators_q.csv', 'ipd_ib')),
  'IH':   lv(csvcol('abs_expenditure_deflators_q.csv', 'ipd_ih')),
  'X':    lv(csvcol('abs_expenditure_deflators_q.csv', 'ipd_x')),
  'QM':   lv(csvcol('au_industry_deflators_q.csv', 'defl_mining')),
  'QAG':  lv(csvcol('au_industry_deflators_q.csv', 'defl_agriculture')),
  'QG':   lv(csvcol('au_industry_deflators_q.csv', 'defl_nonmarket')),
  'QMK':  lv(csvcol('au_industry_deflators_q.csv', 'defl_market')),
  'QDW':  lv(csvcol('au_industry_deflators_q.csv', 'defl_dwellings')),
  'G':    cum(db('AU_PI_G')),
}
PI = {k: np.r_[np.nan, np.diff(v)] for k, v in P.items()}
PI['ENd'] = np.r_[np.nan, np.diff(np.exp(P['FUEL']/100))]   # FR-BDF's absolute energy change (scaled below)

k0 = KEY.index(int(Q0[:4])*4 + int(Q0[-1]) - 1); k1 = KEY.index(int(Q1[:4])*4 + int(Q1[-1]) - 1)
S = np.zeros(T, bool); S[k0:k1+1] = True

def ols(y, X, nw=4):
    ok = np.isfinite(y) & np.all(np.isfinite(X), 1) & S
    yy, XX = y[ok], X[ok]; n, k = XX.shape
    b = np.linalg.lstsq(XX, yy, rcond=None)[0]; e = yy - XX @ b
    XtXi = np.linalg.inv(XX.T @ XX); Om = (XX * e[:, None]).T @ (XX * e[:, None])
    for l in range(1, nw + 1):
        w = 1 - l/(nw + 1); G = (XX[l:] * e[l:, None]).T @ (XX[:-l] * e[:-l, None]); Om += w*(G + G.T)
    se = np.sqrt(np.diag(XtXi @ Om @ XtXi)); r2 = 1 - e.var()/yy.var()
    res = np.full(T, np.nan); res[ok] = e
    return b, se, r2, n, res
def adf(u, lags=1):
    du = np.r_[np.nan, np.diff(u)]; X = [np.r_[np.nan, u[:-1]], np.ones(T)]
    for l in range(1, lags + 1): X.append(np.r_[[np.nan]*(l+1), du[1:-l]] if l else du)
    X = np.column_stack(X); ok = np.isfinite(du) & np.all(np.isfinite(X), 1) & S
    b = np.linalg.lstsq(X[ok], du[ok], rcond=None)[0]; e = du[ok] - X[ok] @ b
    s2 = e @ e/(ok.sum() - X.shape[1]); se = np.sqrt(s2*np.linalg.inv(X[ok].T @ X[ok])[0, 0])
    return b[0]/se
EG5 = {1: -3.37, 2: -3.77, 3: -4.11}   # Engle-Granger 5 % critical values by number of regressors (MacKinnon, n~120)

DUMS = {'GST00Q3': 2000*4 + 2, 'COV20Q2': 2020*4 + 1, 'COV20Q3': 2020*4 + 2}
def dummies():
    return [np.array([1.0 if k == v else 0.0 for k in KEY]) for v in DUMS.values()]

def fit(name, d, legs, w_io, w_port, sr_legs, extra=(), lam_port=None, sr_port=None, note=''):
    """d: the deflator key; legs: foreign/other level keys in the target; sr_legs: inflation keys in the short run (besides the lag and piQ)."""
    p('\n' + '='*118); p('%s  (%s)  sample %s..%s%s' % (name, d, Q0, Q1, '  +dummies GST/COVID' if DUM else '')); p('='*118)
    if note: p('  ' + note)
    y = P[d] - pQ; Xf = np.column_stack([np.ones(T)] + [P[k] - pQ for k in legs])
    b, se, r2, n, uf = ols(y, Xf, nw=0)
    nreg = len(legs) + 1
    p('  LR-free : ' + '  '.join('b_%s %+.3f' % (k, v) for k, v in zip(legs, b[1:])) + '  (domestic VA %+.3f)  R2 %.3f  n %d  EG ADF %.2f (5 %% %.2f)' % (
        1 - b[1:].sum(), r2, n, adf(uf), EG5.get(nreg, -4.4)))
    out = {}
    for tag, w in (('LR-IO', w_io), ('LR-port', w_port)):
        if w is None: continue
        u = y - sum(wk*(P[k] - pQ) for k, wk in zip(legs, w)); u = u - np.nanmean(u[S & np.isfinite(u)])
        p('  %-8s: ' % tag + '  '.join('b_%s %.3f' % (k, v) for k, v in zip(legs, w)) + '  (domestic VA %.3f)  EG ADF %.2f (5 %% %.2f; weights imposed, 1 regressor)' % (
            1 - sum(w), adf(u), EG5[1]))
        out[tag] = u
    out['LR-free'] = uf
    pid = PI[d] - PIBAR
    for tag, u in out.items():
        X = [np.r_[np.nan, pid[:-1]], PI['Q'] - PIBAR] + [PI[k] - (PIBAR if k != 'ENd' else 0) for k in sr_legs] + [np.r_[np.nan, u[:-1]]] + list(extra) + [np.ones(T)]
        nm = ['rho', 'a_Q'] + ['s_' + k for k in sr_legs] + ['lam'] + ['x%d' % i for i in range(len(extra))] + ['const']
        if DUM: X += dummies(); nm += list(DUMS)
        bb, ss, rr, nn, ee = ols(pid, np.column_stack(X))
        p('  SR on %-7s: ' % tag + '  '.join('%s %+.3f (t %+.2f)' % (a, v, v/s) for a, v, s in zip(nm, bb, ss) if not a.startswith(('GST', 'COV'))) +
          '  | R2 %.2f sd %.3f n %d' % (rr, np.nanstd(ee), nn))
        if tag == 'LR-IO' and lam_port is not None:
            j = nm.index('lam'); p('      lam vs the ported EC %.4f (lam = -EC: the model multiplies target minus level): t %+.2f' % (lam_port, (bb[j] + lam_port)/ss[j]))
    if sr_port: p('  ported short run: ' + sr_port)

p('DF TIER 0 | %s..%s | pibar %.4f %%/q | dbase %s | IO: data/io_bridge_coefficients.csv' % (Q0, Q1, PIBAR, 'auspac/data/dbase_updated.mat'))

# 1. imports
fit('1a NON-ENERGY IMPORT PRICE', 'MNE', ['CM'], None, [1 - mf('au_pmne_w')], ['CM'], lam_port=mf('au_pmne_ecm'),
    sr_port='rho %.3f a_Q %.4f s_CM %.4f lam %.4f' % (mf('au_pmne_rho'), mf('au_pmne_alpha'), mf('au_pmne_sr'), mf('au_pmne_ecm')),
    note='FR-BDF: p* = 0.56 pQ + 0.44 pCM (+ emerging-market weight); SR pi_CM 0.21, lag 0.36, lam -0.07. AUSPAC target weight on pCM = 1 - au_pmne_w.')
fit('1b ENERGY IMPORT PRICE', 'ME', ['FUEL'], None, [mf('au_pme_w')], ['FUEL'], lam_port=mf('au_pme_ecm'),
    sr_port='rho %.3f a_Q %.4f s_FUEL %.4f lam %.4f' % (mf('au_pme_rho'), mf('au_pme_alpha'), mf('au_pme_sr'), mf('au_pme_ecm')),
    note='FR-BDF: p* = 0.18 pQ + 0.82 (oil - usd); SR d(oil-usd) 0.55, lam -0.65. AUSPAC: fuel in A$ (6457 SITC-3 overlay = the history).')
# 3. consumption and investment
lc = io('leak_c'); lib = io('leak_ib')
fit('3a CONSUMPTION DEFLATOR', 'C', ['M'], [lc], [mf('au_pc_omega')], ['M', 'ENd'], lam_port=mf('au_b_ecm_pc'),
    extra=(db('AU_TAU_GST_GAP'),),
    sr_port='partial adjustment rho %.3f, (1-rho)*[(1-om)(%.3f piQ + %.3f piG) + om piM], om %.4f, lam %.4f, en %.4f, gst %.3f' % (
        mf('au_pc_rho'), mf('au_pc_w_nm'), mf('au_pc_w_nmk'), mf('au_pc_omega'), mf('au_b_ecm_pc'), mf('au_pc_en'), mf('au_pc_gst')),
    note='FR-BDF 2026: p* = 0.78 pQ + 0.22 pM; SR 0.385 piQ + 0.224 piQ(-1) + 0.061 dpMHNRJ + 0.023 d(PEN/Pbar), lam -0.072. x0 = GST gap. s_ENd = FR-BDF absolute energy change.')
fit("3a' CONSUMPTION DEFLATOR, the IO sector contents (non-market, dwellings, imports+taxes; market the rest)", 'C', ['QG', 'QDW', 'M'],
    [io('n_c'), io('dw_c'), lc], None, ['QG', 'QDW', 'M', 'ENd'], lam_port=mf('au_b_ecm_pc'), extra=(db('AU_TAU_GST_GAP'),),
    note='IO per $ of consumption: non-market %.3f, dwellings %.3f, imports+taxes %.3f (farm %.3f and mining %.3f on pQ).' % (io('n_c'), io('dw_c'), lc, io('ag_c'), io('mn_c')))
PI['EN'] = db('AU_PI_AU_EN') - db('AU_PIBAR') + PIBAR; PI['FOOD'] = db('AU_PI_AU_FOOD') - db('AU_PIBAR') + PIBAR   # the model's legs read pi - AU_PIBAR
fit("3a'' CONSUMPTION DEFLATOR, IO sector contents, the MODEL's regressors (CPI energy and food, GST gap)", 'C', ['QG', 'QDW', 'M'],
    [io('n_c'), io('dw_c'), lc], None, ['M', 'EN', 'FOOD'], lam_port=mf('au_b_ecm_pc'), extra=(db('AU_TAU_GST_GAP'),),
    note='The build candidate: s_EN, s_FOOD on (pi_k - AU_PIBAR) as the live law reads them; the non-market and dwelling short-run legs (insignificant in 3a\') dropped.')
pqm_db = np.r_[np.nan, np.diff(db('AU_P_QM_L'))]
p('\n  MINING VA convention: corr(dAU_P_QM_L, dlog defl_mining) %.4f; mean dAU_P_QM_L %.4f vs mean dlog defl_mining %.4f (difference = the PTREND drift if the model level is detrended)' % (
    np.corrcoef(pqm_db[S & np.isfinite(pqm_db) & np.isfinite(PI['QM'])], PI['QM'][S & np.isfinite(pqm_db) & np.isfinite(PI['QM'])])[0, 1], np.nanmean(pqm_db[S]), np.nanmean(PI['QM'][S])))
fit('3b BUSINESS INVESTMENT DEFLATOR', 'IB', ['M'], [lib], [1 - mf('au_pib_wq')], ['M'], lam_port=mf('au_b_ecm_pib'),
    sr_port='rho %.3f a_Q %.3f b_M %.4f lam %.3f' % (mf('au_rho_pib'), mf('au_alpha_pib'), mf('au_beta_pib_m'), mf('au_b_ecm_pib')),
    note='FR-BDF 2026: p* = 0.72 pQ + 0.28 imports; SR piM 0.144, lag 0.301, piQ 0.151, lam -0.131 (2019: lam -0.06).')
fit('3c DWELLING INVESTMENT DEFLATOR', 'IH', ['M'], [lib], [1 - mf('au_pih_wq')], ['M'], lam_port=mf('au_b_ecm_pih'),
    sr_port='rho %.3f a_Q %.3f b_M %.4f lam %.3f' % (mf('au_rho_pih'), mf('au_alpha_pih'), mf('au_beta_pih_m'), mf('au_b_ecm_pih')),
    note='FR-BDF 2026: p* = 0.83 pQ + 0.17 pM; SR piQ 0.237, dpM 0.227, lam -0.276. IO: the bridge gives ih the GFCF content (leak 0.295, imports + taxes).')
# 4. exports
fit('4a EXPORT DEFLATOR, the live form (oil)', 'X', ['OIL'], None, [1 - mf('au_px_wva')], ['OIL'], lam_port=mf('au_b_ecm_px'),
    sr_port='rho %.3f a_Q %.3f s_OIL %.4f lam %.4f' % (mf('au_rho_px'), mf('au_alpha_px'), mf('au_b_sr_px'), mf('au_b_ecm_px')),
    note='The live target: pQ + (1 - au_px_wva)(oil A$ - pQ).')
mx, mnx, agx, lx = io('mn_x'), io('n_x'), io('ag_x'), io('leak_x')
fit('4b EXPORT DEFLATOR, FR-BDF IAD form (sector VA prices + imports)', 'X', ['QM', 'QAG', 'M'], [mx, agx, lx], None, ['QM', 'M'],
    note='IAD weights per $ of exports (IO bridge): mining VA %.3f, farm VA %.3f, imports+taxes %.3f; market + non-market + dwellings the rest (on pQ).' % (mx, agx, lx))
fit('4c EXPORT DEFLATOR, FR-BDF 2019 form (competitors\' price + import content)', 'X', ['CM', 'M'], [0.27, lx], None, ['CM', 'M'],
    note='FR-BDF eq 85: (1-b2)[domestic + import content] + b2 pCX; pCX proxied by the foreign price in A$ (pCM); b2 0.27 is FR-BDF\'s.')
# 2. government (non-market VA) deflator: FR-BDF eq 92 vs the live law
p('\n' + '='*118); p('2 NON-MARKET VA (GOVERNMENT) DEFLATOR  -- the wage share is from ABS 5204 (data, separate script); here the law on history'); p('='*118)
piG, piW = PI['QG'], db('AU_PI_W_NMK')
for tag, anchor in (('FR-BDF eq 92 (anchor)', np.full(T, PIBAR)), ('R426 (market VA inflation)', PI['Q'])):
    y = piG - anchor; X = np.column_stack([np.r_[np.nan, piG[:-1]] - np.r_[np.nan, anchor[:-1]], piW - anchor, np.r_[np.nan, piW[:-1]] - np.r_[np.nan, anchor[:-1]], np.ones(T)])
    bb, ss, rr, nn, ee = ols(y, X)
    p('  %-28s  rho %+.3f (t %+.2f)  w %+.3f (t %+.2f)  w(-1) %+.3f (t %+.2f)  const %+.3f | R2 %.2f sd %.3f n %d' % (
        tag, bb[0], bb[0]/ss[0], bb[1], bb[1]/ss[1], bb[2], bb[2]/ss[2], bb[3], rr, np.nanstd(ee), nn))
p('  live: rho_pg %.3f alpha_pg %.3f prod_pub %.3f (FR-BDF 0.54 = French public wage share of government spending, 2014Q4)' % (mf('au_rho_pg'), mf('au_alpha_pg'), mf('au_prod_pub')))
p('  NOTE: the non-market VA deflator\'s quarterly path is interpolated within each FY on the GG consumption deflator (row M6b): its quarterly persistence partly reflects that indicator.')
# 5. farm VA deflator
p('\n' + '='*118); p('5 FARM VA DEFLATOR -- the live model has none (nominal farm VA = real x the market VA price x exogenous AU_PADJ_AG)'); p('='*118)
fit('5 FARM VA DEFLATOR vs the A$ commodity price and the market VA price', 'QAG', ['QM'], None, None, ['QM'],
    note='No rural commodity price exists in the model; the mining VA price (A$ commodity-driven) stands in for the world price. Quarterly path interpolated on RBA rural (SP.P1d).')
p('\nDF TIER 0: DONE')
OUT.write_text('\n'.join(L) + '\n')
