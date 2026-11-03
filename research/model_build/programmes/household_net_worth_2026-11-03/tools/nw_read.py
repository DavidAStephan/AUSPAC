#!/usr/bin/env python3
"""nw_read.py -- row NW, R0 arms against the record (ctrial/base) and row CW: consumption, GDP, half-recovery; the wealth gap and its legs; and the
housing-STOCK leg ECB-BASE eq 60 carries and row NW leaves out, read off the dumps as a_w*s_g*dev(log AU_KH) (no feedback; an upper-bound reading)."""
import csv, math
S = '/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/'
RUNS = [('record', S + 'ctrial/base/dump/'), ('CW', S + 'ctrial/CW/dump/'), ('NW', S + 'nw/arms/dump/'), ('NW2', S + 'nw/arms2/dump/')]
SG, AW = 0.6887, 0.100
def load(f):
    r = list(csv.reader(open(f))); h = r[0]; R = [[float(x) for x in row] for row in r[1:]]
    return {n: [row[i] for row in R] for i, n in enumerate(h)}
Q = [4, 8, 12, 16, 20, 25, 30, 40, 60, 80]
for arm in ['mon_100bp', 'fisc_1pct_rho09_ruleoff_neerw', 'costpush_1pct_ruleoff_neerw', 'prod_1pct_phased_ruleoff_neerw']:
    print(f'\n{arm}  Q ' + ' '.join('%7d' % q for q in Q) + '   peak, half')
    for tag, d in RUNS:
        try: s1 = load(d + arm + '_R0_s1.csv'); s0 = load(d + arm + '_R0_s0.csv')
        except Exception: print(f'  {tag}: no dump'); continue
        i0 = s1['h'].index(0.0)
        lg = lambda v: [100 * (math.log(s1[v][i0 + q]) - math.log(s0[v][i0 + q])) for q in range(160)]
        lv = lambda v: [100 * (s1[v][i0 + q] - s0[v][i0 + q]) for q in range(160)]
        rows = [('C', lg('AU_HH_COR'), True), ('GDP', lg('AU_YER'), True), ('W gap', lv('AU_WEALTH_GAP'), False)]
        if tag == 'NW2':
            rows += [('  PH', lv('AU_PH_GAP'), False), ('  YH', lv('AU_YH_DIS_REP'), False), ('  FW', lv('AU_FWSTOCK_GAP'), False), ('  D2Y', lv('AU_D2Y_GAP'), False),
                     ('  stock leg in C*', [AW * SG * x for x in lg('AU_KH')], False)]
        for nm, p, hl in rows:
            pk = max(range(160), key=lambda i: abs(p[i])); hr = next((i + 1 for i in range(pk, 160) if abs(p[i]) <= abs(p[pk]) / 2), None) if hl else None
            print('  %-7s%-17s' % (tag, nm) + ' '.join('%7.3f' % p[q - 1] for q in Q) + ('   %+.3f@Q%d, half Q%s' % (p[pk], pk + 1, hr) if hl else '   peak %+.3f@Q%d' % (p[pk], pk + 1)))
