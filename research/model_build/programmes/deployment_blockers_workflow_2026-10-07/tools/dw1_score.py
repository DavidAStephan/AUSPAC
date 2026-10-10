#!/usr/bin/env python3
"""dw1_score.py -- ROW DW1 Tier 0 scorer, the statistics of PREREG_DW1.md exactly as named, from ir_probe dumps
(evidence/probe/dw1_<tree>_<arm>/dump/<id>_R0_s1.csv / _s0.csv). Purpose: max over h1..h12 of 100*dlog AU_IH on oil_10pct_8q_ruleoff;
control = the live record (must be > 0); bar = candidate <= 0.5 x control. Side 1: eps_i dwelling trough (min h1..h20), sign kept, move
vs record (> 25 % = STOP for ruling). Side 2: max |candidate - record| on the R0 no-shock path (s0), Q1..Q200, AU_IH and AU_YER (% of level)."""
import csv, os, math, glob
EV = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'evidence', 'probe')
def load(tree, arm):
    d = os.path.join(EV, f'dw1_{tree}_{arm}', 'dump')
    f1 = glob.glob(os.path.join(d, '*_R0_s1.csv')); f0 = glob.glob(os.path.join(d, '*_R0_s0.csv'))
    if not f1 or not f0: return None, None
    return list(csv.DictReader(open(f1[0]))), list(csv.DictReader(open(f0[0])))
def dev(tree, arm, v):
    s1, s0 = load(tree, arm)
    if s1 is None: return None
    return {int(float(a['h'])): 100 * (math.log(float(a[v])) - math.log(float(b[v]))) for a, b in zip(s1, s0)}
def noshock(tree, arm, v):
    _, s0 = load(tree, arm)
    return None if s0 is None else {int(float(b['h'])): float(b[v]) for b in s0}
print('DW1 TIER 0 SCORE (PREREG_DW1.md)')
fuel = {t: dev(t, 'oil_10pct_8q_ruleoff', 'AU_IH') for t in ('live', 'VE', 'VX')}
epsi = {t: dev(t, 'eps_i', 'AU_IH') for t in ('live', 'VE', 'VX')}
ctl = max(fuel['live'][h] for h in range(1, 13)) if fuel['live'] else float('nan')
print(f'purpose control (record): max h1..h12 100*dlog AU_IH on the fuel arm = {ctl:+.4f} % ({"> 0, the bar measures" if ctl > 0 else "NOT > 0: the bar measures nothing"}); bar = {0.5*ctl:+.4f}')
for t in ('VE', 'VX'):
    if not fuel[t] or not epsi[t]: print(f'{t}: dumps missing'); continue
    st = max(fuel[t][h] for h in range(1, 13)); ok = st <= 0.5 * ctl
    tr_r = min(epsi['live'][h] for h in range(1, 21)); tr_c = min(epsi[t][h] for h in range(1, 21)); mv = abs(tr_c - tr_r) / abs(tr_r)
    path = ' '.join(f'{fuel[t][h]:+.3f}' for h in range(1, 13))
    print(f'{t}: fuel arm max h1..h12 {st:+.4f} % -> PURPOSE {"PASS" if ok else "FAIL"} | path {path}')
    print(f'{t}: eps_i dwelling trough {tr_c:+.4f} vs record {tr_r:+.4f} (sign {"kept" if tr_c*tr_r > 0 else "FLIPPED"}; move {100*mv:.1f} % {"-> STOP for ruling" if mv > 0.25 else "within 25 %"})')
    for v in ('AU_IH', 'AU_YER'):
        a = noshock(t, 'eps_i', v); b = noshock('live', 'eps_i', v)
        m = max(abs(100 * (math.log(a[h]) - math.log(b[h]))) for h in range(1, 201) if h in a and h in b)
        print(f'{t}: no-shock |candidate - record| Q1..Q200 {v} {m:.3e} % of level (C-Q1 reported; a build needs <= 1e-6 or a ruling)')
print('record fuel path h1..h12: ' + ' '.join(f'{fuel["live"][h]:+.3f}' for h in range(1, 13)))
print('DW1 T0 SCORE: DONE')
