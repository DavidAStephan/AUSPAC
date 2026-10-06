#!/usr/bin/env python3
"""ir2_b1_table.py -- IR2.B1 (M7): unemployment lobes per arm under each employment-host switch (dumps of tools/run_ir2_b1.sh).

First lobe = the extremum of the first same-signed run of the unemployment-rate deviation AU_U (pp) after |u| first exceeds 10 % of its
max over h <= 40 (the R58b/R77 lead-lobe convention, as summarise_overlays.py). Second lobe = the opposite-signed extremum after the first
lobe ends (h <= 40). Ratio = |second| / |first|: a ratio near zero is a one-lobed path; a ratio held across arms under a switch that only
touches the employment host says the second lobe is that host's own dynamics, not the shock's.
"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ir_terms as T

E = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'evidence', 'probe')
TAGS = ['b1_base', 'b1_L1pre', 'b1_dyfull', 'b1_ecmhalf', 'b1_ecmdbl', 'b1_L1zero']
ARMS = ['costpush_1pct_ruleoff', 'prod_1pct_sustained_fxfix', 'inv_1pctgdp_fxfix', 'fisc_1pct_rho09_ruleoff', 'tp_100bp_rho091_ruleoff', 'mon_100bp']


def lobes(u, H=40):
    x = u[:H + 1]; big = np.max(np.abs(x))
    if big == 0: return None
    i0 = int(np.argmax(np.abs(x) >= 0.1 * big)); sg = np.sign(x[i0]); i = i0
    while i <= H and np.sign(x[i]) == sg: i += 1
    run = x[i0:i]; j1 = i0 + int(np.argmax(sg * run))
    rest = x[i:]
    if len(rest) == 0 or not np.any(np.sign(rest) == -sg): return (x[j1], j1, 0.0, -1)
    j2 = i + int(np.argmax(-sg * rest))
    return (x[j1], j1, x[j2], j2)


def main():
    print('# IR2.B1 unemployment lobes (pp), R0 (tools/ir2_b1_table.py; dumps evidence/probe/b1_*)\n')
    print('| switch | ' + ' | '.join(a.replace('_', ' ') for a in ARMS) + ' |')
    print('|---|' + '---|' * len(ARMS))
    for tag in TAGS:
        st = os.path.join(E, tag, 'STAMP.txt')
        if not (os.path.exists(st) and 'IR_PROBE: DONE' in open(st).read()):
            print(f'| {tag} | (no DONE stamp) |'); continue
        cells = []
        for a in ARMS:
            h, s1 = T.load_dump(os.path.join(E, tag, 'dump'), a, 'R0', 's1'); _, s0 = T.load_dump(os.path.join(E, tag, 'dump'), a, 'R0', 's0')
            u = (s1['AU_U'] - s0['AU_U'])[h >= 0]
            L = lobes(u)
            cells.append('—' if L is None else f'{L[0]:+.2f}@{L[1]} / {L[2]:+.2f}@{L[3]} (r {abs(L[2]) / abs(L[0]):.2f})')
        print(f'| {tag[3:]} | ' + ' | '.join(cells) + ' |')


if __name__ == '__main__':
    main()
