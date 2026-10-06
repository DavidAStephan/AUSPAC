#!/usr/bin/env python3
"""ir2_a12_table.py -- IR2.A1/A2 step 4: the target statistics under each channel switch (dumps of tools/run_ir2_a12.sh).

M1 (prod_1pct_sustained_fxfix, R0): CPI y/y first lobe (min h<=6) and positive lobe (max h 4..16); CPI price level at h = 40 / 99;
   unit labour cost level 100*(dlog W - d AU_PROD_LAB) at h = 0 / 8 / 40.
M2 (mon_100bp, R0): CPI y/y trough (min h<=12), overshoot (max h 12..30); price level at h = 12 / 30 / 99; unemployment at h = 23.
Controls: costpush_gdpd1pp_fiscfix (A1) and cons_1pctgdp_fxfix (A2): max |CPI y/y(switch) - CPI y/y(base)| over h <= 40, i.e. how far a
switch moves an arm whose response is not in question (a switch's own direct effect is visible there).
CPI y/y = sum of the last four quarters of 100*dlog AU_PQ, exactly the comparator's `yy4` (rows_of).
"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ir_terms as T

E = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'evidence', 'probe')
TAGS = ['a12_base', 'a12_ulc0', 'a12_wprod1', 'a12_ecmpq0', 'a12_ppp0', 'a12_rer0', 'a12_taypi0', 'a12_nL1pre']


def paths(tag, arm):
    d = os.path.join(E, tag, 'dump')
    h, s1 = T.load_dump(d, arm, 'R0', 's1'); _, s0 = T.load_dump(d, arm, 'R0', 's0')
    g = h >= 0
    dl = lambda v: 100 * (np.log(s1[v]) - np.log(s0[v]))
    pl = dl('AU_PQ'); q = np.diff(np.concatenate([[pl[np.where(g)[0][0] - 1]], pl[g]]))   # q/q from h = 0
    yy = np.array([q[max(0, t - 3):t + 1].sum() for t in range(len(q))])
    ulc = (dl('AU_W') - 100 * (s1['AU_PROD_LAB'] - s0['AU_PROD_LAB']))[g]
    u = (s1['AU_U'] - s0['AU_U'])[g]
    return dict(yy=yy, pl=pl[g], ulc=ulc, u=u)


def stamp_ok(tag):
    f = os.path.join(E, tag, 'STAMP.txt')
    return os.path.exists(f) and 'IR_PROBE: DONE' in open(f).read()


def main():
    base = {a: paths('a12_base', a) for a in ('costpush_gdpd1pp_fiscfix', 'cons_1pctgdp_fxfix')}
    print('# IR2.A1/A2 channel switches, R0 (tools/ir2_a12_table.py; dumps evidence/probe/a12_*)\n')
    print('| switch | M1 CPI y/y first lobe | M1 positive lobe | M1 price level @40 / @99 | M1 ULC @0 / @8 / @40 | '
          'M2 CPI trough | M2 overshoot | M2 price level @12 / @30 / @99 | M2 u @23 | ctrl A1 max|dCPI| | ctrl A2 max|dCPI| |')
    print('|---|---|---|---|---|---|---|---|---|---|---|')
    for tag in TAGS:
        if not stamp_ok(tag):
            print(f'| {tag} | (no DONE stamp) |'); continue
        P = paths(tag, 'prod_1pct_sustained_fxfix'); M = paths(tag, 'mon_100bp')
        c1 = paths(tag, 'costpush_gdpd1pp_fiscfix'); c2 = paths(tag, 'cons_1pctgdp_fxfix')
        i1 = int(np.argmin(P['yy'][:7])); i2 = 4 + int(np.argmax(P['yy'][4:17]))
        j1 = int(np.argmin(M['yy'][:13])); j2 = 12 + int(np.argmax(M['yy'][12:31]))
        a1 = np.max(np.abs(c1['yy'][:41] - base['costpush_gdpd1pp_fiscfix']['yy'][:41]))
        a2 = np.max(np.abs(c2['yy'][:41] - base['cons_1pctgdp_fxfix']['yy'][:41]))
        print(f"| {tag[4:]} | {P['yy'][i1]:+.3f}@{i1} | {P['yy'][i2]:+.3f}@{i2} | {P['pl'][40]:+.3f} / {P['pl'][99]:+.3f} | "
              f"{P['ulc'][0]:+.3f} / {P['ulc'][8]:+.3f} / {P['ulc'][40]:+.3f} | {M['yy'][j1]:+.3f}@{j1} | {M['yy'][j2]:+.3f}@{j2} | "
              f"{M['pl'][12]:+.3f} / {M['pl'][30]:+.3f} / {M['pl'][99]:+.3f} | {M['u'][23]:+.3f} | {a1:.3f} | {a2:.3f} |")


if __name__ == '__main__':
    main()
