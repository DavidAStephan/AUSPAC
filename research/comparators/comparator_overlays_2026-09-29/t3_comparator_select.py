#!/usr/bin/env python3
"""t3_comparator_select.py <TAG> -- THE T3 COMPARATOR TRIM (ruling R417, register §1.-1145; auspac/BATTERY_TIERS.md §3, §4).

WHY. The full comparator re-run (84 arms x 3 regimes, 2-3 h) was owed at every phase close whatever had moved. R417: at a phase close, run the
sentinel (run_rerun_sentinel.sh <TAG>: one arm per family, all three regimes, ~20-30 min) and re-run IN FULL only the families whose sentinel arm
moved; the other families' record rows are CITED and the citation is written down (comparator_provenance.txt), never implied.

THE RULE. A family is MOVED when its sentinel arm, in any regime and any variable the record carries:
  - has a row the sentinel lacks or a sentinel row the record lacks (a refusal, a new variable), or
  - differs from the record at any common horizon by more than max(ABS_TOL, REL_TOL x the record's peak |value| for that variable)
    (ABS_TOL 0.01 in the variable's own unit, REL_TOL 2 %: below what an overlay figure can show, far above the solver floor 1e-6).
An arm whose family has no sentinel arm (UNMAPPED below) is ALWAYS re-run: nothing measured it.
Prints the verdict per family, then two lines a driver reads: 'RERUN_ARMS <a,b,...>' and 'CITED_FAMILIES <f,...>'. Writes nothing.
"""
import csv, glob, os, sys
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
ABS_TOL, REL_TOL = 0.01, 0.02
# family by arm prefix; the sentinel arm of each family is run_rerun_sentinel.sh's default set (keep the two in step)
FAMILY = [('mon_', 'mon'), ('fg_', 'mon'), ('fisc_', 'fisc'), ('wdr_', 'wdr'), ('fx_', 'fx'), ('oil_', 'oil'), ('tp_', 'tp'), ('prod_', 'prod'),
          ('costpush_', 'costpush')]
SENTINEL = {'mon': 'mon_100bp', 'fisc': 'fisc_1pct_sustained_fxfix', 'wdr': 'wdr_1pct_permanent', 'fx': 'fx_10pct_8q_ruleoff',
            'oil': 'oil_10pct_8q_ruleoff', 'tp': 'tp_100bp_rho06', 'prod': 'prod_1pct_sustained_fxfix', 'costpush': 'costpush_1pct_ruleoff'}


def family(arm):
    for p, f in FAMILY:
        if arm.startswith(p): return f
    return None


def load(paths):
    d = defaultdict(dict)
    for p in paths:
        with open(p, newline='', encoding='utf-8') as fh:
            for r in csv.DictReader(fh):
                try: d[(r['source_ref'], r['variant'], r['variable'], r['unit'])][int(float(r['h']))] = float(r['value'])
                except (ValueError, KeyError): pass
    return d


def main(tag):
    rec = load([os.path.join(HERE, 'auspac_ddform.csv')])
    sp = sorted(glob.glob(os.path.join(HERE, 'auspac_ddform_sent_%s_*.csv' % tag)))
    if len(sp) != 3:
        print('T3 SELECT: STOP -- expected the three sentinel CSVs auspac_ddform_sent_%s_{r0,mce,hy}.csv, found %d' % (tag, len(sp))); return 1
    sen = load(sp)
    arms = sorted({k[0] for k in rec})
    moved, cited = [], []
    for f, sa in sorted(SENTINEL.items()):
        rk = {k for k in rec if k[0] == sa}; sk = {k for k in sen if k[0] == sa}
        why = []
        if not sk: why.append('the sentinel ran no row for %s' % sa)
        for k in sorted(rk ^ sk)[:3]: why.append('row set differs: %s/%s/%s' % (k[1], k[2], 'record only' if k in rk else 'sentinel only'))
        worst = (0.0, None)
        for k in rk & sk:
            peak = max(abs(v) for v in rec[k].values()) if rec[k] else 0.0; tol = max(ABS_TOL, REL_TOL*peak)
            for h in set(rec[k]) & set(sen[k]):
                dlt = abs(sen[k][h] - rec[k][h])
                if dlt/tol > worst[0]: worst = (dlt/tol, (k[1], k[2], h, rec[k][h], sen[k][h], tol))
        if worst[0] > 1: why.append('%s %s h%d record %+.4f sentinel %+.4f (tol %.4f)' % worst[1])
        line = '  %-9s sentinel %-28s worst |d|/tol %6.2f  %s' % (f, sa, worst[0], ('MOVED -- ' + '; '.join(why)) if why else 'CITED')
        print(line); (moved if why else cited).append(f)
    unmapped = [a for a in arms if family(a) is None]
    rerun = [a for a in arms if family(a) in moved] + unmapped
    print('  unmapped arms (always re-run): %s' % (', '.join(unmapped) or 'none'))
    print('T3 SELECT %s: %d of %d families MOVED, %d arms to re-run of %d' % (tag, len(moved), len(SENTINEL), len(rerun), len(arms)))
    print('RERUN_ARMS ' + ','.join(rerun))
    print('CITED_FAMILIES ' + ','.join(cited))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]) if len(sys.argv) > 1 else 2)
