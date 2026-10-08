#!/usr/bin/env python3
"""db5_3_fuel.py CLONE_TAG LIVE_TAG -- ROW DB5.3 purpose test (PREREG_DB5_3.md §1): the comparator fuel arm oil_10pct_8q_ruleoff from ir_probe's
dumps (evidence/probe/<tag>/dump/<id>_<REG>_s1.csv / _s0.csv). Consumption = 100*dlog AU_HH_COR (shocked - no-shock), h1..h12; the statistic is
the MEAN over h1..h12. Control = the live record's R0 statistic (must be > 0 for the bar to measure anything); purpose = the clone's R0 < 0.
Also the import-income term's value on each regime's NO-SHOCK path (zero in R0 by construction; MCE/HY reported) from the s0 dump."""
import sys, os, csv, math
HERE = os.path.dirname(os.path.abspath(__file__)); EV = os.path.join(HERE, '..', 'evidence', 'probe')
ARM = 'oil_10pct_8q_ruleoff'
def load(tag, reg, s):
    f = os.path.join(EV, tag, 'dump', f'{ARM}_{reg}_{s}.csv')
    if not os.path.isfile(f): return None
    return list(csv.DictReader(open(f)))
def cons(tag, reg):
    s1, s0 = load(tag, reg, 's1'), load(tag, reg, 's0')
    if not s1 or not s0: return None
    # rows: the dump's first row is h = 0 (launch) if present; take h = 1..12 by the 'h' column
    d = {int(float(a['h'])): 100 * (math.log(float(a['AU_HH_COR'])) - math.log(float(b['AU_HH_COR']))) for a, b in zip(s1, s0)}
    return [d[h] for h in range(1, 13)]
def term(tag, reg):
    s0 = load(tag, reg, 's0')
    if not s0 or 'X_AU_RPREF' not in s0[0]: return None
    out = []
    for prev, cur in zip(s0[:-1], s0[1:]):
        rp = (float(prev['AU_P_M_L']) - float(prev['AU_P_C_L'])) / 100
        out.append(abs(math.log(1 + 0.5146111234838946 * float(prev['AU_M']) * (math.exp(rp) - math.exp(float(cur['X_AU_RPREF']))) / float(prev['AU_HH_YPOT']))))
    return max(out[:200]) if out else None
ct, lt = sys.argv[1], sys.argv[2]
print(f'DB5.3 PURPOSE TEST -- arm {ARM} (imported fuel +10 % held 8 q, rule off); consumption % dev, h1..h12 and the mean')
res = {}
for reg in ('R0', 'HY', 'MCE'):
    for lab, tag in (('record', lt), ('clone', ct)):
        c = cons(tag, reg)
        if c is None: print(f'  {reg:3s} {lab:6s} (no dump)'); continue
        res[(reg, lab)] = sum(c) / 12
        print(f'  {reg:3s} {lab:6s} ' + ' '.join(f'{x:+.4f}' for x in c) + f' | mean {sum(c)/12:+.5f} | min {min(c):+.4f} @h{c.index(min(c))+1}')
ctl = res.get(('R0', 'record')); pur = res.get(('R0', 'clone'))
if ctl is None or pur is None: print('PURPOSE: NOT MEASURED (a dump is missing)'); sys.exit(2)
print(f'CONTROL (record R0 mean) {ctl:+.5f} -- the bar measures something only if > 0: {ctl > 0}')
print(f'PURPOSE (clone R0 mean < 0): {pur:+.5f} : {"PASS" if (ctl > 0 and pur < 0) else ("UNDECIDED (control not positive)" if ctl <= 0 else "FAIL")}')
for reg in ('R0', 'HY', 'MCE'):
    t = term(ct, reg)
    if t is not None: print(f'  the term on the {reg} NO-SHOCK path, max |value| over 200 q (log points of the income anchor): {t:.3e}')
