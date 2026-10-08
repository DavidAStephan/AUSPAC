#!/usr/bin/env python3
"""score_episode.py EPISODE -- ROW DB4.3: score one episode replication (the conditioned and the unconditional R0 paths of the record model
launched at the episode's origin) against outturns, with the forecast evaluation's own statistic (score.py: RMSE and bias per variable and
horizon against the no-change and AR(BIC) benchmarks) plus a sign-agreement count on the 4-quarter changes. For the mining episodes the
model-only variables (mining investment, the real exchange-rate gap, the nominal effective rate level, non-mining market output) are scored
against the record database's outturns with a no-change benchmark only (said so). Writes evidence/db4/episodes/<EPISODE>/score.md."""
import os, sys, math, csv
import scipy.io as sio
HERE = os.path.dirname(os.path.abspath(__file__)); DB = os.path.dirname(HERE)
REPO = HERE
while not (os.path.isdir(os.path.join(REPO, 'auspac')) and os.path.isdir(os.path.join(REPO, 'data'))): REPO = os.path.dirname(REPO)   # the repo root: the first ancestor holding auspac/ and data/
FE = os.path.join(REPO, 'research', 'forecasting', 'forecast_evaluation_2026-10-01', 'tools'); sys.path.insert(0, FE)
import score  # noqa: E402  (load_observed, model_forecasts, bench_forecasts, outcome, BENCH)
EP = {'gfc': ('2008Q2', 12), 'gfc8': ('2008Q2', 12), 'boom': ('2003Q4', 40), 'unwind': ('2012Q2', 20), 'pandemic': ('2019Q4', 12)}   # gfc8 = the GFC with the eight drivers only (its uncond twin is gfc/uncond)
EXTRA = [('AU_IB_M', 'mining investment, % change from launch'), ('AU_S_GAP', 'real exchange-rate gap, pp change from launch'), ('AU_E_L', 'NEER log level x100: pp change from launch'), ('AU_Q_NM', 'non-mining market output, % change from launch')]
def qkey(lab): return int(lab[:4]) * 4 + int(lab[5]) - 1
def read_paths(f):
    P = {}
    for r in csv.DictReader(open(f)):
        P[qkey(r['quarter'])] = {k: float(v) for k, v in r.items() if k != 'quarter' and v not in ('', 'NaN')}
    return P
def rmse_bias(errs):
    e = [x for x in errs if x == x]
    return (math.sqrt(sum(x * x for x in e) / len(e)), sum(e) / len(e)) if e else (float('nan'), float('nan'))
def main(ep):
    origin, H = EP[ep]; k0 = qkey(origin); out = os.path.join(DB, 'evidence', 'db4', 'episodes', ep)
    obs = score.load_observed()
    runs = {}
    for lab in ('cond', 'uncond'):
        f = os.path.join(out, lab, 'paths.csv')
        if os.path.isfile(f): runs[lab] = read_paths(f)
    if not runs: print(f'{ep}: no paths.csv'); return 1
    Hs = min(H, max(k for k in runs[next(iter(runs))]) - k0, max(obs['GDP']) - k0)
    bench = score.bench_forecasts(obs, k0, H=Hs)
    rows = []; signs = {}
    for var in ('GDP_YE', 'CPI_YE', 'U', 'CASH'):
        actual = {h: score.outcome(obs, var, k0 + h) for h in range(1, Hs + 1) if (k0 + h) in obs['GDP' if var.startswith('GDP') else 'CPI' if var.startswith('CPI') else 'U' if var == 'U' else 'CASH']}
        line = {'var': var}
        for lab, P in runs.items():
            f = score.model_forecasts(P, obs, k0, H=Hs)
            errs = [f[(var, h)] - actual[h] for h in actual]; line[lab] = rmse_bias(errs)
            # sign agreement on the 4-quarter change (h = 4, 8, ...): forecast change vs actual change, both from the launch value
            a0 = score.outcome(obs, var, k0); agree = n = 0
            for h in range(4, Hs + 1, 4):
                if h in actual: n += 1; agree += (f[(var, h)] - a0) * (actual[h] - a0) > 0
            signs[(var, lab)] = (agree, n)
        for bm in score.BENCH:
            errs = [bench[(bm, var, h)] - actual[h] for h in actual]; line[bm] = rmse_bias(errs)
        rows.append(line)
    # model-only variables vs the record database
    m = sio.loadmat(os.path.join(REPO, 'auspac', 'data', 'dbase_updated.mat'), simplify_cells=True); names = list(m['NAMES__']); data = m['DATA__']; kf = qkey(str(m['INIT__']).strip())
    extra = []
    for var, lab_ in EXTRA:
        if var not in names: continue
        j = names.index(var); line = {'var': f'{var} ({lab_})'}
        for lab, P in runs.items():
            if var not in P[k0]: continue
            errs = []
            for h in range(1, Hs + 1):
                ka = k0 + h
                if ka - kf >= data.shape[0]: break
                a, a0 = data[ka - kf, j], data[k0 - kf, j]; fm, f0 = P[ka][var], P[k0][var]
                if var in ('AU_IB_M', 'AU_Q_NM'): errs.append(100 * (math.log(fm / f0) - math.log(a / a0)))
                else: errs.append((fm - f0) - (a - a0))
            line[lab] = rmse_bias(errs)
        line['RW'] = rmse_bias([-100 * math.log(data[k0 + h - kf, j] / data[k0 - kf, j]) if var in ('AU_IB_M', 'AU_Q_NM') else -(data[k0 + h - kf, j] - data[k0 - kf, j]) for h in range(1, Hs + 1) if k0 + h - kf < data.shape[0]])
        extra.append(line)
    L = [f'<!-- DB4.3 episode {ep}: origin {origin}, horizon scored {Hs} of {H}; the record model launched at the origin (T0), conditioned on the outturn legs (cond) and unconditional (uncond); statistic = score.py\'s -->',
         f'# Episode {ep} ({origin}, h = 1..{Hs}): RMSE / bias against outturns', '',
         '| variable | model, conditioned RMSE / bias | model, unconditional RMSE / bias | no-change (RW) | AR(BIC) | BVAR |', '|---|---|---|---|---|---|']
    fmt = lambda t: f'{t[0]:.2f} / {t[1]:+.2f}' if t and t[0] == t[0] else '—'
    for r in rows: L.append(f"| {r['var']} | {fmt(r.get('cond'))} | {fmt(r.get('uncond'))} | {fmt(r.get('RW'))} | {fmt(r.get('AR'))} | {fmt(r.get('BVAR'))} |")
    L += ['', '**Sign agreement of the 4-quarter changes (h = 4, 8, …), conditioned / unconditional:** ' + '; '.join(f"{v} {signs[(v,'cond')][0]}/{signs[(v,'cond')][1]}" + (f" vs {signs[(v,'uncond')][0]}/{signs[(v,'uncond')][1]}" if (v, 'uncond') in signs else '') for v in ('GDP_YE', 'CPI_YE', 'U', 'CASH') if (v, 'cond') in signs)]
    if extra:
        L += ['', '## Model-only variables against the record database (changes from the launch quarter; no-change benchmark only)', '', '| variable | conditioned RMSE / bias | unconditional RMSE / bias | no-change |', '|---|---|---|---|']
        for r in extra: L.append(f"| {r['var']} | {fmt(r.get('cond'))} | {fmt(r.get('uncond'))} | {fmt(r.get('RW'))} |")
    open(os.path.join(out, 'score.md'), 'w').write('\n'.join(L) + '\n'); print(f'{ep}: scored h=1..{Hs} -> {out}/score.md'); return 0
if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
