#!/usr/bin/env python3
"""nu_r0_table.py <label>=<sw_solve report> ... -- PROGRAMME SW, stages S8/S9: one table per arm across R0 runs of tools/sw_solve.m (panel mode,
SL_TARGET none) with SL_VARS including AU_S_GAP, AU_S_BAR, AU_E_L, AU_PQ, AU_I_GAP, AU_PI_GAP_TAR, AU_U_GAP, AU_NFA_GDP and SL_CUM=AU_U_GAP.
Columns: the real rate (S_GAP + S_BAR) at the printed quarters, then at the last quarter: the nominal rate, the price level, the cumulated
unemployment gap, the policy-rate and inflation gaps (pp a year) and NFA (per cent of quarterly GDP) with its move over the last 200 quarters
(or the last printed interval). A read."""
import re, sys


def parse(p):
    txt = open(p).read(); out = {}
    for blk in re.split(r'\n== ', txt)[1:]:
        lines = blk.splitlines(); arm = re.sub(r'^\[[^\]]*\]\s*', '', lines[0]).replace(' (panel, no solve)', '').strip()
        rows = {}; qs = None
        for ln in lines[1:]:
            f = ln.split()
            if not f: continue
            if f[0] == 'variable': qs = [int(x[1:]) for x in f[2:]]; continue
            if f[0] == 'SUM': rows['SUM ' + f[1]] = [float(x) for x in f[4:]]; continue
            if f[0].startswith('AU_') and len(f) > 3:
                try: rows[f[0]] = [float(x) for x in f[3:]]
                except ValueError: pass
        out[arm] = (qs, rows)
    return out


runs = [(a.split('=', 1)[0], parse(a.split('=', 1)[1])) for a in sys.argv[1:]]
arms = []
for _, r in runs:
    for a in r:
        if a not in arms: arms.append(a)
for arm in arms:
    qs = next(r[arm][0] for _, r in runs if arm in r)
    show = [q for q in qs if q in (1, 2, 4, 8, 20, 80)] + [qs[-1]]
    print('\n### %s' % arm)
    print('| run | ' + ' | '.join('RER Q%d' % q for q in show) + ' | nominal Q%d | price level | SUM u gap | i (pp yr) | infl (pp yr) | NFA (move) |' % qs[-1])
    print('|---' * (len(show) + 7) + '|')
    for lab, r in runs:
        if arm not in r: continue
        q, rw = r[arm]
        if 'AU_S_GAP' not in rw: print('| %s | (no rows) |' % lab); continue
        rer = [a + b for a, b in zip(rw['AU_S_GAP'], rw['AU_S_BAR'])]
        col = lambda v, qq: rw[v][q.index(qq)]
        nfa = rw['AU_NFA_GDP']; mv = nfa[-1] - nfa[-2]
        print('| %s | ' % lab + ' | '.join('%+.2f' % rer[q.index(s)] for s in show) +
              ' | %+.2f | %+.2f | %+.2f | %+.3f | %+.3f | %+.1f (%+.1f) |' % (col('AU_E_L', q[-1]), col('AU_PQ', q[-1]), rw['SUM AU_U_GAP'][-1],
                                                                            4 * col('AU_I_GAP', q[-1]), 4 * col('AU_PI_GAP_TAR', q[-1]), nfa[-1], mv))
