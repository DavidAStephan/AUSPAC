#!/usr/bin/env python3
"""rx_read.py -- programme RX, row RX1: score the Tier 0 bars of PREREG_RX1.md (fixed before the run) from two rx_t0.m dumps (record, clone) and the
comparator rows (record = the FWVC1 comparator file on 668810a0e826; clone = COMPARM_OUTDIR). Usage: rx_read.py rec.csv clone.csv rec_comp.csv clone_comp.csv
Prints every number the bars read and the line 'RX T0 BARS: PASS' or 'RX T0 BARS: FAIL (<which>)'."""
import csv, sys, math
from collections import defaultdict
def dump(fn):
    D = defaultdict(dict); meta = {}
    for r in csv.DictReader(open(fn)):
        if r['arm'] == '#': meta[r['var']] = float(r['value'] or 0); continue   # the record has no au_s_mom: rx_t0 writes an empty value
        D[(r['arm'], r['var'])][int(r['h'])] = float(r['value'])
    return D, meta
def comp(fn, arms):
    C = defaultdict(dict)
    for r in csv.DictReader(open(fn)):
        if r['source_ref'] in arms and r['variant'] == 'R0': C[(r['source_ref'], r['variable'])][int(float(r['horizon']))] = float(r['value'])
    return C
REC, mr = dump(sys.argv[1]); CLO, mc = dump(sys.argv[2])
H = [1, 4, 8, 12, 20, 40, 80, 200]
LOGV = {'AU_YER', 'AU_HH_COR', 'AU_M', 'AU_X', 'AU_X_NR', 'AU_PQ'}
def dev(D, arm, v):
    a, b = D[(arm, v)], D[('base', v)]
    return {h: (100 * (math.log(a[h]) - math.log(b[h])) if v in LOGV else a[h] - b[h]) for h in a}
def tot(D, arm):   # total real rate, + = depreciation, PERCENT
    g, s = dev(D, arm, 'AU_S_GAP'), dev(D, arm, 'AU_S_BAR'); return {h: g[h] + s[h] for h in g}
def ppp(D, arm):
    r = dev(D, arm, 'AU_RER_PQ_GAP'); return {h: 100 * r[h] for h in r}
print('RX T0 READ | record au_s_mom %+.6f lambda_ppp %d | clone au_s_mom %+.6f lambda_ppp %d' % (mr.get('au_s_mom', 0), mr.get('has_lambda_ppp', -1), mc.get('au_s_mom', 0), mc.get('has_lambda_ppp', -1)))
fails = []
ARMS = ['eps_s_1q', 'eps_s_8q', 'mon_100bp', 'pcom_perm10']
for arm in ARMS:
    print('\n=== %s (deviation from each model\'s own no-shock path) ===' % arm); print('%-26s %-6s' % ('object', 'model') + ''.join('%9s' % ('Q%d' % h) for h in H))
    for v, lbl in [('AU_YER', 'GDP %'), ('AU_HH_COR', 'consumption %'), ('AU_X', 'exports %'), ('AU_X_NR', 'non-resource exports %'), ('AU_M', 'imports %'),
                   ('AU_PQ', 'CPI level %'), ('AU_PI_AU', 'CPI infl %/q'), ('TOT', 'total real S_GAP+S_BAR'), ('PPP', 'PPP real 100*RER_PQ_GAP'),
                   ('AU_E_L', 'nominal E_L'), ('AU_NFA_GDP', 'NFA ratio'), ('AU_U', 'unemployment pp'), ('AU_I_GAP', 'policy rate %/q')]:
        for nm, D in [('record', REC), ('clone', CLO)]:
            x = tot(D, arm) if v == 'TOT' else ppp(D, arm) if v == 'PPP' else dev(D, arm, v)
            print('%-26s %-6s' % (lbl, nm) + ''.join('%+9.3f' % x[h] for h in H))
    t, p = tot(CLO, arm), ppp(CLO, arm); m1 = max(abs(t[h] - p[h]) for h in range(1, 41))
    tr, pr = tot(REC, arm), ppp(REC, arm); m0 = max(abs(tr[h] - pr[h]) for h in range(1, 41))
    print('(t1) %-12s max |total - PPP real| Q1-40: clone %.2e (bar <= 1e-6) | record %.3f' % (arm, m1, m0))
    if m1 > 1e-6: fails.append('t1 ' + arm)
for nm, D in [('record', REC), ('clone', CLO)]:
    g = dev(D, 'eps_s_8q', 'AU_YER'); ip = max(range(1, 41), key=lambda h: abs(g[h])); r = abs(g[40] / g[ip])
    print('(t2) %-6s eps_s held 8q: GDP peak %+.3f @Q%d, Q40 %+.3f, ratio %.2f (bar <= 0.25)' % (nm, g[ip], ip, g[40], r))
    if nm == 'clone' and r > 0.25: fails.append('t2')
for nm, D in [('record', REC), ('clone', CLO)]:
    s = dev(D, 'mon_100bp', 'AU_S_GAP'); ok = all(s[h] < 0 for h in range(1, 9))
    print('(t4) %-6s mon +100bp: S_GAP Q1..Q8 %s -> %s' % (nm, ' '.join('%+.3f' % s[h] for h in range(1, 9)), 'PASS' if ok else 'FAIL'))
    if nm == 'clone' and not ok: fails.append('t4')
print('\n(t5) NO-SHOCK LAUNCH PATH, clone minus record (levels: 100*dlog for volumes/prices, difference otherwise)')
for v in ['AU_YER', 'AU_HH_COR', 'AU_M', 'AU_X', 'AU_PQ', 'AU_E_L', 'AU_S_GAP', 'TOTL', 'AU_U']:
    if v == 'TOTL': c = {h: CLO[('base', 'AU_S_GAP')][h] + CLO[('base', 'AU_S_BAR')][h] for h in H}; r = {h: REC[('base', 'AU_S_GAP')][h] + REC[('base', 'AU_S_BAR')][h] for h in H}; d = {h: c[h] - r[h] for h in H}
    elif v in LOGV: d = {h: 100 * (math.log(CLO[('base', v)][h]) - math.log(REC[('base', v)][h])) for h in H}
    else: d = {h: CLO[('base', v)][h] - REC[('base', v)][h] for h in H}
    print('    %-12s' % v + ''.join('%+9.3f' % d[h] for h in H))
    if v in ('AU_YER', 'AU_HH_COR') and max(abs(d[h]) for h in (1, 4, 8, 12)) > 1.0: fails.append('t5 ' + v)
    if v == 'AU_M' and max(abs(d[h]) for h in (1, 4, 8, 12)) > 3.0: fails.append('t5 imports')
if len(sys.argv) > 4:
    A = ['fx_10pct_8q_ruleoff', 'fx_10pct_8q_ruleoff_neerw', 'fx_10pct_16q_ruleoff_fxfix_neerw', 'mon_100bp']
    CR, CC = comp(sys.argv[3], A), comp(sys.argv[4], A)
    print('\n(t3) COMPARATOR ARMS, R0 (record = FWVC1 file; clone = this run)')
    for arm in A:
        for v in ['gdp', 'exports', 'consumption', 'inflation_cpi', 'exchange_rate', 'real_exchange_rate', 'rer_gap_plus_bar']:
            for nm, C in [('record', CR), ('clone', CC)]:
                x = C.get((arm, v))
                if not x: print('    %-34s %-20s %-6s MISSING' % (arm, v, nm)); continue
                print('    %-34s %-20s %-6s' % (arm, v, nm) + ''.join('%+9.3f' % x.get(h, float('nan')) for h in [1, 4, 8, 12, 20, 40]))
    for nm, C in [('record', CR), ('clone', CC)]:
        for v in ['gdp', 'exports']:
            x = C.get(('fx_10pct_8q_ruleoff_neerw', v))
            if not x: fails.append('t3 missing ' + nm + ' ' + v) if nm == 'clone' else None; continue
            ip = max(range(1, 41), key=lambda h: abs(x[h])); r = abs(x[40] / x[ip])
            print('(t3) %-6s FR-BDF 2026 FX arm (neerw) %-8s peak %+.3f @Q%d, Q40 %+.3f, ratio %.2f (bar <= 0.25)' % (nm, v, x[ip], ip, x[40], r))
            if nm == 'clone' and r > 0.25: fails.append('t3 ' + v)
else:
    fails.append('t3 not run')
print('\nRX T0 BARS: ' + ('PASS' if not fails else 'FAIL (' + ', '.join(fails) + ')'))
