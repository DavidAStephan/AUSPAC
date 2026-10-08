#!/usr/bin/env python3
"""score.py -- E5 of the dd forecast evaluation (register §1.-715). MATLAB-free scorer: benchmarks, forecasts, errors, statistics and
the pre-registered headline sentence, all exactly as PREREG.md §4-§8 fix them. Re-runnable on the saved paths.

  python3 score.py --runset exante [--tiers T0 T1 T2] [--out results/exante]
  python3 score.py --c3 2017Q4          # print the AR(BIC) forecasts at one origin for control C3

Inputs: runs/<runset>/<tier>/<origin>/{paths.csv, walls.txt}; observed data data/manual_data_quarterly.csv (GDP, CPI, cash rate) and
data/labour_macro_series.csv (unemployment rate). A model origin counts only if its walls.txt ends with an FE_DONE line whose verdict
is WALLS PASS (a crashed or stale run has none, or a failure verdict).
"""
import argparse, csv, math, os, re, sys
import numpy as np
import warnings
# numpy on macOS Accelerate emits spurious 'divide by zero / overflow / invalid value encountered in matmul' on finite, well-conditioned
# products (measured 2026-10-01: BVAR posterior equal to an independent augmented-least-squares solve to 2.4e-13). Only those are silenced.
warnings.filterwarnings('ignore', message='.*encountered in matmul')

HERE = os.path.dirname(os.path.abspath(__file__))
FE = os.path.dirname(HERE)
REPO = FE
while not (os.path.isdir(os.path.join(REPO, 'auspac')) and os.path.isdir(os.path.join(REPO, 'data'))): REPO = os.path.dirname(REPO)   # ROW DB4.3 (register §1.-765): the repo root by walking up -- the fixed dirname count broke at the §1.-733 move (research/forecasting/)
HEAD = ['GDP_YE', 'CPI_YE', 'U', 'CASH']                      # the 4 headline variables (PREREG §4)
SEC = ['GDP_QA', 'WAGE_YE', 'U_RAW', 'CASH_RAW']              # pre-registered secondaries
HS = [1, 2, 4, 8]
BENCH = ['AR', 'RW', 'BVAR']


def qkey(lab):
    y, q = int(lab[:4]), int(lab[5]); return y * 4 + q - 1


def qlab(k):
    return f'{k // 4}Q{k % 4 + 1}'


def origins_all():
    return [qlab(k) for k in range(qkey('2010Q1'), qkey('2024Q2') + 1)]


def origins_headline():
    return [o for o in origins_all() if qkey(o) <= qkey('2017Q4') or qkey(o) >= qkey('2021Q4')]


def load_observed():
    """quarterly observed series keyed by 0-based quarter key."""
    obs = {}
    with open(os.path.join(REPO, 'data', 'manual_data_quarterly.csv')) as f:
        for r in csv.DictReader(f):
            y, m = int(r['date'][:4]), int(r['date'][5:7]); k = y * 4 + (m - 1) // 3
            obs.setdefault('GDP', {})[k] = float(r['au_gdp_cvm'])
            obs.setdefault('CPI', {})[k] = float(r['au_cpi'])
            obs.setdefault('CASH', {})[k] = float(r['au_cash_rate'])
            obs.setdefault('COE', {})[k] = float(r['au_coe'])
            obs.setdefault('EMP', {})[k] = float(r['au_employment'])
    with open(os.path.join(REPO, 'data', 'labour_macro_series.csv')) as f:
        for r in csv.DictReader(f):
            v = r['unemployment_rate_sa']
            if v in ('', 'NaN'): continue
            y, m = int(r['date'][:4]), int(r['date'][5:7]); obs.setdefault('U', {})[y * 4 + (m - 1) // 3] = float(v)
    obs['WAGE'] = {k: obs['COE'][k] / obs['EMP'][k] for k in obs['COE'] if k in obs['EMP']}
    return obs


# ------------------------------------------------------------------ transformations (PREREG §4)
def ye(lvl, k):          # year-ended growth, %, from a level dict
    return 100.0 * (lvl[k] / lvl[k - 4] - 1.0)


def qa(lvl, k):          # quarterly annualised growth, %
    return 100.0 * ((lvl[k] / lvl[k - 1]) ** 4 - 1.0)


def outcome(obs, var, k):
    if var == 'GDP_YE': return ye(obs['GDP'], k)
    if var == 'GDP_QA': return qa(obs['GDP'], k)
    if var == 'CPI_YE': return ye(obs['CPI'], k)
    if var == 'WAGE_YE': return ye(obs['WAGE'], k)
    if var in ('U', 'U_RAW'): return obs['U'][k]
    if var in ('CASH', 'CASH_RAW'): return obs['CASH'][k]
    raise KeyError(var)


def from_levels(var, hist, path, k0, h):
    """forecast of `var` at k0+h given an observed level history dict `hist` (<= k0) and forecast levels path[1..H] (k0+1..)."""
    lv = dict(hist); lv.update({k0 + j: path[j] for j in path})
    if var.endswith('_YE'): return ye(lv, k0 + h)
    if var.endswith('_QA'): return qa(lv, k0 + h)
    raise KeyError(var)


# ------------------------------------------------------------------ the model's forecast (launch-anchored, PREREG §4)
def read_model(runset, tier, origin):
    d = os.path.join(FE, 'runs', runset, tier, origin)
    wf, pf = os.path.join(d, 'walls.txt'), os.path.join(d, 'paths.csv')
    if not os.path.isfile(wf): return None, 'no walls.txt'
    last = [l for l in open(wf).read().splitlines() if l.startswith('FE_DONE')]
    if not last: return None, 'no FE_DONE line (run did not finish)'
    tok = last[-1]
    if 'WALLS PASS' not in tok: return None, tok
    if tok.split()[1] != origin or tok.split()[2] != tier: return None, 'FE_DONE names another origin/tier: ' + tok
    rows = list(csv.DictReader(open(pf)))
    P = {qkey(r['quarter']): {c: float(v) for c, v in r.items() if c != 'quarter'} for r in rows}
    return P, tok


def model_forecasts(P, obs, k0, H=12):
    f = {}
    lnM = lambda c, k: math.log(P[k][c])
    gdp = {j: obs['GDP'][k0] * math.exp(lnM('AU_YER', k0 + j) - lnM('AU_YER', k0)) for j in range(1, H + 1)}
    cpi = {j: obs['CPI'][k0] * math.exp(lnM('AU_PQ', k0 + j) - lnM('AU_PQ', k0)) for j in range(1, H + 1)}
    wag = {j: obs['WAGE'][k0] * math.exp(lnM('AU_W', k0 + j) - lnM('AU_W', k0)) for j in range(1, H + 1)}
    hist = lambda s: {k: v for k, v in obs[s].items() if k <= k0}
    for h in range(1, H + 1):
        f[('GDP_YE', h)] = from_levels('GDP_YE', hist('GDP'), gdp, k0, h)
        f[('GDP_QA', h)] = from_levels('GDP_QA', hist('GDP'), gdp, k0, h)
        f[('CPI_YE', h)] = from_levels('CPI_YE', hist('CPI'), cpi, k0, h)
        f[('WAGE_YE', h)] = from_levels('WAGE_YE', hist('WAGE'), wag, k0, h)
        f[('U', h)] = obs['U'][k0] + P[k0 + h]['AU_U'] - P[k0]['AU_U']
        f[('CASH', h)] = obs['CASH'][k0] + 4 * (P[k0 + h]['AU_I_AU'] - P[k0]['AU_I_AU'])
        f[('U_RAW', h)] = P[k0 + h]['AU_U']
        f[('CASH_RAW', h)] = 4 * P[k0 + h]['AU_I_AU']
    return f


# ------------------------------------------------------------------ benchmarks (PREREG §5)
K93 = qkey('1993Q2')


def qseries(obs, k0):
    """the four quarterly series 1993Q2..k0: GDP 100 dlog, CPI 100 dlog, U level, CASH level."""
    ks = list(range(K93, k0 + 1))
    g = np.array([100 * math.log(obs['GDP'][k] / obs['GDP'][k - 1]) for k in ks])
    p = np.array([100 * math.log(obs['CPI'][k] / obs['CPI'][k - 1]) for k in ks])
    u = np.array([obs['U'][k] for k in ks]); c = np.array([obs['CASH'][k] for k in ks])
    return ks, {'GDP': g, 'CPI': p, 'U': u, 'CASH': c}


def lagmat(y, p, start):
    """rows t = start..n-1, columns [1, y_{t-1}, ..., y_{t-p}]"""
    X = np.column_stack([np.ones(len(y) - start)] + [y[start - l:len(y) - l] for l in range(1, p + 1)])
    return X, y[start:]


def ar_bic(y):
    best = None
    for p in (1, 2, 3, 4):
        X, Y = lagmat(y, p, 4)                                  # common effective sample: the first 4 held back
        b, *_ = np.linalg.lstsq(X, Y, rcond=None); e = Y - X @ b; N = len(Y)
        bic = N * math.log(e @ e / N) + (p + 1) * math.log(N)
        if best is None or bic < best[0]: best = (bic, p)
    p = best[1]
    X, Y = lagmat(y, p, p)                                      # re-estimated on its own full sample 1993Q2+p..t
    b, *_ = np.linalg.lstsq(X, Y, rcond=None)
    return p, b


def ar_forecast(y, p, b, H):
    hist = list(y); out = []
    for _ in range(H):
        x = b[0] + sum(b[l] * hist[-l] for l in range(1, p + 1)); out.append(x); hist.append(x)
    return np.array(out)


def bvar_forecast(S, H, lam1=0.2, lam2=0.5, lam3=1.0, p=4):
    names = ['GDP', 'CPI', 'U', 'CASH']; Y = np.column_stack([S[n] for n in names]); n, m = Y.shape
    sig = []
    for i in range(m):
        X, yy = lagmat(Y[:, i], 4, 4); b, *_ = np.linalg.lstsq(X, yy, rcond=None); e = yy - X @ b
        sig.append(math.sqrt(e @ e / (len(yy) - X.shape[1])))
    sig = np.array(sig)
    X = np.column_stack([np.ones(n - p)] + [Y[p - l:n - l, :] for l in range(1, p + 1)])   # [1, lag1 (m), ..., lagp (m)]
    B = np.zeros((X.shape[1], m))
    for i in range(m):
        b0 = np.zeros(X.shape[1]); v = np.zeros(X.shape[1]); v[0] = (100 * sig[i]) ** 2
        for l in range(1, p + 1):
            for j in range(m):
                c = 1 + (l - 1) * m + j
                sd = lam1 / l ** lam3 if i == j else lam1 * lam2 * sig[i] / (l ** lam3 * sig[j])
                v[c] = sd ** 2
        if names[i] in ('U', 'CASH'): b0[1 + i] = 1.0                       # own first lag: random walk for levels
        Vi = np.diag(1 / v); yy = Y[p:, i]
        B[:, i] = np.linalg.solve(X.T @ X / sig[i] ** 2 + Vi, X.T @ yy / sig[i] ** 2 + Vi @ b0)
    hist = [Y[k, :] for k in range(n)]; out = []
    for _ in range(H):
        x = np.concatenate([[1.0]] + [hist[-l] for l in range(1, p + 1)]) @ B; out.append(x); hist.append(x)
    out = np.array(out)
    return {nm: out[:, i] for i, nm in enumerate(names)}


def bench_forecasts(obs, k0, H=12):
    ks, S = qseries(obs, k0)
    raw = {}
    for nm in S:
        p, b = ar_bic(S[nm]); raw[('AR', nm)] = ar_forecast(S[nm], p, b, H); raw[('ARp', nm)] = p
        if nm in ('GDP', 'CPI'): raw[('RW', nm)] = np.full(H, S[nm][-4:].mean())
        else: raw[('RW', nm)] = np.full(H, S[nm][-1])
    bv = bvar_forecast(S, H)
    for nm in S: raw[('BVAR', nm)] = bv[nm]
    out = {}
    for bm in BENCH:
        g, c = raw[(bm, 'GDP')], raw[(bm, 'CPI')]
        gl = {j: obs['GDP'][k0] * math.exp(np.sum(g[:j]) / 100) for j in range(1, H + 1)}
        cl = {j: obs['CPI'][k0] * math.exp(np.sum(c[:j]) / 100) for j in range(1, H + 1)}
        hist = lambda s: {k: v for k, v in obs[s].items() if k <= k0}
        for h in range(1, H + 1):
            out[(bm, 'GDP_YE', h)] = from_levels('GDP_YE', hist('GDP'), gl, k0, h)
            out[(bm, 'GDP_QA', h)] = from_levels('GDP_QA', hist('GDP'), gl, k0, h)
            out[(bm, 'CPI_YE', h)] = from_levels('CPI_YE', hist('CPI'), cl, k0, h)
            out[(bm, 'U', h)] = raw[(bm, 'U')][h - 1]
            out[(bm, 'CASH', h)] = raw[(bm, 'CASH')][h - 1]
            out[(bm, 'U_RAW', h)] = out[(bm, 'U', h)]; out[(bm, 'CASH_RAW', h)] = out[(bm, 'CASH', h)]
    out['ARp'] = {nm: raw[('ARp', nm)] for nm in S}
    return out


# ------------------------------------------------------------------ statistics (PREREG §6)
def tcdf(t, df):
    """Student-t CDF via the regularized incomplete beta (continued fraction); no scipy dependency."""
    x = df / (df + t * t)
    def betacf(a, b, x):
        qab, qap, qam = a + b, a + 1, a - 1; c, d = 1.0, 1 - qab * x / qap; d = 1 / d if abs(d) > 1e-30 else 1e30; h = d
        for m in range(1, 300):
            m2 = 2 * m; aa = m * (b - m) * x / ((qam + m2) * (a + m2))
            d = 1 + aa * d; d = 1 / d if abs(d) > 1e-30 else 1e30; c = 1 + aa / c; h *= d * c
            aa = -(a + m) * (qab + m) * x / ((a + m2) * (qap + m2))
            d = 1 + aa * d; d = 1 / d if abs(d) > 1e-30 else 1e30; c = 1 + aa / c; de = d * c; h *= de
            if abs(de - 1) < 1e-14: break
        return h
    a, b = df / 2, 0.5
    lbeta = math.lgamma(a) + math.lgamma(b) - math.lgamma(a + b)
    bt = math.exp(a * math.log(x) + b * math.log(1 - x) - lbeta) if 0 < x < 1 else 0.0
    ib = bt * betacf(a, b, x) / a if x < (a + 1) / (a + b + 2) else 1 - bt * betacf(b, a, 1 - x) / b
    return 1 - 0.5 * ib if t > 0 else 0.5 * ib


def dm_hln(e1, e2, h):
    d = np.asarray(e1) ** 2 - np.asarray(e2) ** 2; N = len(d); dbar = d.mean(); u = d - dbar
    lrv = u @ u / N
    for l in range(1, h):
        lrv += 2 * (1 - l / h) * (u[l:] @ u[:-l]) / N            # Newey-West (Bartlett), h-1 lags
    if lrv <= 0: return float('nan'), float('nan')
    dm = dbar / math.sqrt(lrv / N)
    dm *= math.sqrt((N + 1 - 2 * h + h * (h - 1) / N) / N)       # Harvey-Leybourne-Newbold
    p = 2 * (1 - tcdf(abs(dm), N - 1))
    return dm, p


def rmse(e): return float(np.sqrt(np.mean(np.square(e))))


# ------------------------------------------------------------------ main
def score(runset, tier, obs, outdir):
    rows, failed = [], []
    bcache = {}
    for o in origins_all():
        P, tok = read_model(runset, tier, o)
        if P is None: failed.append((o, tok)); continue
        k0 = qkey(o); mf = model_forecasts(P, obs, k0)
        if o not in bcache: bcache[o] = bench_forecasts(obs, k0)
        bf = bcache[o]
        for var in HEAD + SEC:
            for h in range(1, 9):
                y = outcome(obs, var, k0 + h)
                r = {'origin': o, 'var': var, 'h': h, 'y': y, 'model': mf[(var, h)]}
                for bm in BENCH:
                    bv = var if var not in ('WAGE_YE',) else None
                    r[bm] = bf[(bm, bv, h)] if bv else float('nan')
                rows.append(r)
    os.makedirs(outdir, exist_ok=True)
    with open(os.path.join(outdir, f'forecasts_{tier}.csv'), 'w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=['origin', 'var', 'h', 'y', 'model'] + BENCH); w.writeheader(); w.writerows(rows)
    return rows, failed


def table(rows, sample, var, h):
    R = [r for r in rows if r['origin'] in sample and r['var'] == var and r['h'] == h]
    if not R: return None
    em = np.array([r['y'] - r['model'] for r in R]); out = {'N': len(R), 'rmse': rmse(em), 'me': float(em.mean())}
    for bm in BENCH:
        eb = np.array([r['y'] - r[bm] for r in R])
        if np.all(np.isnan(eb)): out[bm] = None; continue
        dm, p = dm_hln(em, eb, h)
        out[bm] = {'rmse': rmse(eb), 'me': float(eb.mean()), 'ratio': rmse(em) / rmse(eb), 'dm': dm, 'p': p}
    return out


def report(runset, tiers, outdir):
    obs = load_observed(); L = []
    L.append(f'# Forecast evaluation results — runset `{runset}`\n')
    L.append('PSEUDO out-of-sample on final-vintage data (PREREG §0). Written by `tools/score.py`; every number below is computed from '
             '`runs/` and the frozen data files, none is typed.\n')
    for tier in tiers:
        rows, failed = score(runset, tier, obs, outdir)
        ok = sorted({r['origin'] for r in rows})
        hs = [o for o in origins_headline() if o in ok]; fs = ok
        L.append(f'\n## Tier {tier}\n')
        L.append(f'Origins scored: {len(ok)} of 58 (headline {len(hs)} of 43). Failed or missing: {len(failed)}.\n')
        for o, why in failed: L.append(f'- {o}: {why}')
        for sname, smp in (('HEADLINE (ex-COVID)', hs), ('FULL', fs)):
            L.append(f'\n### {sname} sample, N = {len(smp)}\n')
            L.append('| variable | h | RMSE model | ME model | AR ratio (p) | RW ratio (p) | BVAR ratio (p) |')
            L.append('|---|---|---|---|---|---|---|')
            for var in HEAD + SEC:
                for h in HS:
                    t = table(rows, smp, var, h)
                    if t is None: continue
                    cell = lambda bm: '—' if t[bm] is None else f"{t[bm]['ratio']:.3f} ({t[bm]['p']:.3f})"
                    L.append(f"| {var} | {h} | {t['rmse']:.3f} | {t['me']:+.3f} | {cell('AR')} | {cell('RW')} | {cell('BVAR')} |")
            if tier == 'T2' and sname.startswith('HEADLINE'):
                k = m = n = 0; cells = []
                for var in HEAD:
                    for h in HS:
                        t = table(rows, smp, var, h); a = t['AR']; cells.append((var, h, a['ratio'], a['p']))
                        if a['ratio'] < 1: k += 1; m += a['p'] < 0.05
                        elif a['p'] < 0.05: n += 1
                inc = '' if len(hs) >= 39 else f' **INCOMPLETE (N = {len(hs)})**'
                L.append(f'\n**HEADLINE (PREREG §7){inc}.** On the {len(hs)}-origin ex-COVID sample (pseudo out-of-sample, final-vintage data), '
                         f"the dd model's T2 recursive ex-ante forecast has a lower RMSE than the AR(BIC) benchmark in **{k} of 16** headline cells "
                         f'(GDP year-ended growth, CPI year-ended inflation, the unemployment rate and the cash rate, at h = 1, 2, 4, 8); in **{m}** of '
                         f'those {k} cells the difference is significant at 5 % (Diebold-Mariano, HLN, HAC, two-sided), and in **{n}** of the 16 cells '
                         f'the AR benchmark is significantly better.\n')
                for bm in ('RW', 'BVAR'):
                    kk = sum(1 for var in HEAD for h in HS if table(rows, smp, var, h)[bm]['ratio'] < 1)
                    nn = sum(1 for var in HEAD for h in HS if table(rows, smp, var, h)[bm]['ratio'] >= 1 and table(rows, smp, var, h)[bm]['p'] < 0.05)
                    L.append(f'- secondary: lower RMSE than {bm} in {kk} of 16; {bm} significantly better in {nn}.')
                for var in HEAD:
                    rs = [c for c in cells if c[0] == var]
                    better = all(c[2] < 1 for c in rs) and any(c[3] < 0.10 for c in rs)
                    L.append(f"- claim rule (§7) for {var}: {'MAY be described as forecast better than AR' if better else 'may NOT be described as forecast better than AR'}")
    open(os.path.join(outdir, 'RESULTS.md'), 'w').write('\n'.join(L) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--runset', default='exante'); ap.add_argument('--tiers', nargs='+', default=['T0', 'T1', 'T2'])
    ap.add_argument('--out', default=None); ap.add_argument('--c3', default=None)
    a = ap.parse_args()
    if a.c3:
        obs = load_observed(); k0 = qkey(a.c3); ks, S = qseries(obs, k0)
        for nm in S:
            p, b = ar_bic(S[nm]); f = ar_forecast(S[nm], p, b, 8)
            print(nm, 'p', p, 'b', ' '.join('%.12g' % x for x in b), 'f', ' '.join('%.12g' % x for x in f))
        sys.exit(0)
    report(a.runset, a.tiers, a.out or os.path.join(FE, 'results', a.runset))
