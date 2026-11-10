# read_nfa.py <variant...> -- the R0 long-run rows (Q200) of each Tier D variant beside the record (XCL1's full LR report)
import re, sys
E = '/Users/davidstephan/Documents/AUSPAC/research/blocks/trade_fx/supply_trade_diagnostics_2026-11-09/evidence/nfa'
REC = '/Users/davidstephan/Documents/AUSPAC/research/blocks/trade_fx/productivity_export_closure_2026-11-09/evidence/xc_land/lr_neutrality_full_XCL1.txt'
ARMS = ['eps_eff_bar', 'eps_pop_bar_B', 'eps_eff_wdr', 'eps_wdr_perm', 'eps_tot_perm']
VARS = ['AU_NFA_GDP', 'AU_NFA_BAR', 'RER', 'real_wage', 'AU_HH_COR', 'AU_YER', 'AU_IB', 'AU_M', 'AU_X']
def load(f):
    d = {}
    for l in open(f):
        c = [x.strip() for x in l.split('|')]
        if len(c) > 10 and c[0] == 'LRROW' and c[3] == 'R0': d[(c[2], c[4])] = (c[10], c[11])
    return d
cols = [('record', load(REC))] + [(v, load(f'{E}/lr_report_{v}.txt')) for v in sys.argv[1:]]
print('%-14s %-11s' % ('arm', 'variable') + ''.join('%14s' % n for n, _ in cols))
for a in ARMS:
    for v in VARS:
        vals = [d.get((a, v)) for _, d in cols]
        if all(x is None for x in vals): continue
        print('%-14s %-11s' % (a, v) + ''.join('%14s' % ('—' if x is None else (x[0] + ('*' if x[1].startswith('FAIL') else ''))) for x in vals))
    print()
print('* = FAIL on a wall row')
