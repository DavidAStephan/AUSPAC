#!/usr/bin/env python3
"""magnitude_scope.py -- completion workflow TIER 6 scoping (research/lean/ROW_T6.md): HOW WRONG IS THE SIZE?

WHY IT EXISTS. The workflow's §G Tier 6: "89 of 92 tier-3 comparators sit outside the band" and the twin
"ships with NO BLOCKING TEST THAT ITS RESPONSES ARE THE RIGHT SIZE" (phase_attribution_report.txt, §1.-120).
Two rulings bound what can be done about it: R14(i) (§1.-343) made certified-quarter magnitude a PRINTED
DIAGNOSTIC, not a kill; R-CUT (§1.-357) ruled the twin STAYS A PORT, so magnitude may not be bought by
re-estimating it away from production. A scoping row must therefore MEASURE, not tune. This writes the
measurement; it decides nothing and is wired into no gate.

READS  dd_twin/parity/equivalence_legs.csv (verdict, cert, twin, lr = ln|twin/cert| where sign-correct)
       dd_twin/parity/shock_battery_report.txt (its own TIER 3 line, parsed)
WRITES dd_twin/aux/magnitude_scope_report.txt
"""
import csv, collections, math, os, re, statistics

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
LEGS = os.path.join(ROOT, 'parity', 'equivalence_legs.csv')
SB = os.path.join(ROOT, 'parity', 'shock_battery_report.txt')
OUT = os.path.join(HERE, 'magnitude_scope_report.txt')
BANDS = (('certificate  7 %', math.log(1.07)), ('diagnostic 36 %', math.log(1.36)), ('factor 2', math.log(2.0)))


def f(x):
    try:
        v = float(x)
        return None if math.isnan(v) else v
    except (TypeError, ValueError):
        return None


rows = list(csv.DictReader(open(LEGS, encoding='utf-8')))
scored = [r for r in rows if not r['verdict'].startswith(('NULL', 'CERT-NEGLIGIBLE', 'OBJECT-MISMATCH'))]
sc = [r for r in scored if f(r['lr']) is not None]                     # sign-correct: lr is defined
sw = [r for r in scored if f(r['lr']) is None]                         # sign-wrong at the reported extremum
out = []
P = out.append
P('MAGNITUDE SCOPE -- completion workflow Tier 6 (research/lean/ROW_T6.md). GENERATED; decides nothing.')
P('legs: %d in equivalence_legs.csv ; %d scored (NULL / CERT-NEGLIGIBLE / OBJECT-MISMATCH excluded) ;'
  ' %d sign-correct (ln-ratio defined) ; %d sign-wrong at the reported extremum' % (len(rows), len(scored), len(sc), len(sw)))
lr = sorted(abs(f(r['lr'])) for r in sc)
q = statistics.quantiles(lr, n=4)
P('|ln(twin/cert)| over the %d sign-correct legs: Q1 %.3f (x%.2f) · MEDIAN %.3f (x%.2f) · Q3 %.3f (x%.2f) · max %.3f (x%.1f)'
  % (len(lr), q[0], math.exp(q[0]), q[1], math.exp(q[1]), q[2], math.exp(q[2]), lr[-1], math.exp(lr[-1])))
worst = max(sc, key=lambda r: abs(f(r['lr'])))                          # name the max, so no row quotes a label the report lacks
P('  max leg: %s/%s (lr %+.3f: twin %s than certified)'
  % (worst['shock'], worst['leg'], f(worst['lr']), 'LARGER' if f(worst['lr']) > 0 else 'SMALLER'))
for name, b in BANDS:
    n = sum(x <= b for x in lr)
    P('  within the %-16s : %3d of %3d sign-correct legs (%4.1f %%) ; %3d of %3d scored legs' % (name, n, len(lr), 100 * n / len(lr), n, len(scored)))
over = sum(f(r['lr']) > 0 for r in sc)
P('direction among sign-correct legs: twin LARGER than certified on %d, SMALLER on %d' % (over, len(sc) - over))
P('')
P('BY SHOCK (sign-correct legs: median |ln ratio| ; count ; sign-wrong count)')
by = collections.defaultdict(list)
for r in sc:
    by[r['shock']].append(abs(f(r['lr'])))
swb = collections.Counter(r['shock'] for r in sw)
for s in sorted(set(by) | set(swb)):
    v = by.get(s, [])
    P('  %-13s median %s  n %2d  sign-wrong %2d' % (s, ('%.3f (x%.2f)' % (statistics.median(v), math.exp(statistics.median(v)))) if v else '   -          ', len(v), swb[s]))
P('')
m = re.search(r'TIER 3 MAGNITUDE.*?(\d+) of (\d+) legs outside the ([0-9.e+-]+) band', open(SB, encoding='utf-8').read())
P('shock battery TIER 3 (PARSED): %s of %s legs outside its %s band -- a RELATIVE band of 1 %%, printed and never a flag (§1.-120)'
  % (m.group(1), m.group(2), m.group(3)) if m else 'shock battery TIER 3 line NOT FOUND -- refusing to quote it')
P('')
P('CANDIDATE, NOT WIRED: a no-grow ratchet on the MEDIAN above (%.4f), in the TOTALGAP / INSIDE family -- it would'
  ' forbid a stage from making the typical leg worse without making magnitude a per-leg kill (R14(i)).' % q[1])
open(OUT, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
print('\n'.join(out))
