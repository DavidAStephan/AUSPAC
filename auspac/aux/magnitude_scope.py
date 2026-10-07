#!/usr/bin/env python3
"""magnitude_scope.py -- completion workflow TIER 6 scoping (research/model_build/dd_twin_port/lean/ROW_T6.md): HOW WRONG IS THE SIZE?

WHY IT EXISTS. The workflow's §G Tier 6: "89 of 92 tier-3 comparators sit outside the band" and AUSPAC
"ships with NO BLOCKING TEST THAT ITS RESPONSES ARE THE RIGHT SIZE" (phase_attribution_report.txt, §1.-120).
Two rulings bound what can be done about it: R14(i) (§1.-343) made certified-quarter magnitude a PRINTED
DIAGNOSTIC, not a kill; R-CUT (§1.-357) ruled AUSPAC STAYS A PORT, so magnitude may not be bought by
re-estimating it away from production. A scoping row must therefore MEASURE, not tune. This writes the
measurement; it decides nothing and is wired into no gate.

READS  auspac/parity/equivalence_legs.csv (verdict, cert, auspac, lr = ln|auspac/cert| where sign-correct)
       auspac/parity/shock_battery_report.txt (its own TIER 3 line, parsed)
WRITES auspac/aux/magnitude_scope_report.txt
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
P('MAGNITUDE SCOPE -- completion workflow Tier 6 (research/model_build/dd_twin_port/lean/ROW_T6.md). GENERATED; decides nothing.')
P('legs: %d in equivalence_legs.csv ; %d scored (NULL / CERT-NEGLIGIBLE / OBJECT-MISMATCH excluded) ;'
  ' %d sign-correct (ln-ratio defined) ; %d sign-wrong at the reported extremum' % (len(rows), len(scored), len(sc), len(sw)))
lr = sorted(abs(f(r['lr'])) for r in sc)
q = statistics.quantiles(lr, n=4)
P('|ln(auspac/cert)| over the %d sign-correct legs: Q1 %.3f (x%.2f) · MEDIAN %.3f (x%.2f) · Q3 %.3f (x%.2f) · max %.3f (x%.1f)'
  % (len(lr), q[0], math.exp(q[0]), q[1], math.exp(q[1]), q[2], math.exp(q[2]), lr[-1], math.exp(lr[-1])))
worst = max(sc, key=lambda r: abs(f(r['lr'])))                          # name the max, so no row quotes a label the report lacks
P('  max leg: %s/%s (lr %+.3f: auspac %s than certified)'
  % (worst['shock'], worst['leg'], f(worst['lr']), 'LARGER' if f(worst['lr']) > 0 else 'SMALLER'))
for name, b in BANDS:
    n = sum(x <= b for x in lr)
    P('  within the %-16s : %3d of %3d sign-correct legs (%4.1f %%) ; %3d of %3d scored legs' % (name, n, len(lr), 100 * n / len(lr), n, len(scored)))
over = sum(f(r['lr']) > 0 for r in sc)
P('direction among sign-correct legs: auspac LARGER than certified on %d, SMALLER on %d' % (over, len(sc) - over))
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
# ---------------------------------------------------------------------------------------------
# ⚖ THE MEDIAN RATCHET, WIRED AS A *DISCLOSURE* RATCHET (R41, row DR6 §1.-403).
# R29's stated reversal path is "a register entry wiring the no-grow ratchet", and §1.-357's lesson is
# that a ruling with no payload is a sentence -- so it ships wired. ⛔ IT IS NOT A WALL, BY DESIGN AND
# BY CONTROL: a rise PRINTS and obliges an adjudication in the landing verdict; this script ALWAYS
# exits 0. R14(i) (magnitude is a printed diagnostic, not a kill) stays intact, and DR6's control C3
# asserts the exit status in both arms precisely so that making it block becomes visible.
# WHY NOT BLOCKING: magnitude is two-signed (AUSPAC larger on 55 legs, smaller on 48) and 22 of 125 legs
# are sign-wrong, so a legitimate SIGN repair can worsen the median; a revert clause would create
# pressure to buy size, which R-CUT-1 forbids.
# ⚠ FIRST-WRITE ONCE, THEREAFTER READ-ONLY -- never auto-rewritten. That is fx_q1_pos_pin.txt's own
# documented doctrine ("printed, never auto-rewritten -- adjudicate, then re-pin") and it avoids the
# routine-writer "slow leak" repin_hy_row.m's R3 refuses. A later re-pin is a ruling, not a run.
# ⚠ NO TOLERANCE IS INVENTED: the comparison is at the STORED %.4f precision, the same idiom
# check_stage S4 uses for field 3 (compare at the resolution the number is stored at).
PIN = os.environ.get('AUSPAC_MAGNITUDE_PIN') or os.path.join(HERE, 'magnitude_pin.txt')
med = q[1]
P('')
if not os.path.isfile(PIN):
    with open(PIN, 'w', encoding='utf-8') as fh:
        fh.write('# magnitude_pin.txt -- R41 (register §1.-403) no-grow ratchet on the MEDIAN |ln(auspac/cert)|\n'
                 '# over the sign-correct scored legs, measured by magnitude_scope.py (ROW_T6, §1.-383).\n'
                 '# PIN-CLASS: MEASURED\n'
                 '# PIN-CLASS-WHY: the one live row is a run-produced statistic over equivalence_legs.csv\n'
                 '# ⛔ NOT A WALL. A rise is PRINTED and must be ADJUDICATED in the landing verdict; it is\n'
                 '#    never a kill (R14(i) stands, R29 wired by R41). The generator NEVER auto-rewrites\n'
                 '#    this row -- adjudicate, then re-pin by hand, exactly as fx_q1_pos_pin.txt requires.\n'
                 '# Format: MEDIAN | median_abs_ln_ratio | n_sign_correct_legs\n'
                 'MEDIAN | %.4f | %d\n' % (med, len(lr)))
    P('MEDIAN RATCHET: WRITTEN (first pin) -- MEDIAN %.4f over %d sign-correct legs -> %s'
      % (med, len(lr), os.path.basename(PIN)))
else:
    rows_pin = [l for l in open(PIN, encoding='utf-8').read().splitlines()
                if l.strip() and not l.lstrip().startswith('#')]
    live = [l for l in rows_pin if l.split('|')[0].strip() == 'MEDIAN']
    if len(live) != 1:
        P('MEDIAN RATCHET: FAILS CLOSED -- %s carries %d live MEDIAN rows, expected exactly 1; no verdict'
          % (os.path.basename(PIN), len(live)))
    else:
        fld = [x.strip() for x in live[0].split('|')]
        # ⛔ A MALFORMED VALUE MUST NOT RAISE. The verifier (row DR6) found that `float(fld[1])` on a
        # non-numeric pin raised an uncaught ValueError and EXITED 1 -- which would have made this
        # script a wall on that one path, contradicting R41's "exits 0 unconditionally" and breaching
        # R14(i) by accident rather than by ruling. It now FAILS CLOSED in the same shape as the
        # multiple-row case: no verdict, said out loud, exit 0.
        try:
            pinned = float(fld[1])
        except (IndexError, ValueError):
            pinned = None
        if pinned is None:
            P('MEDIAN RATCHET: FAILS CLOSED -- %s row 1 carries a non-numeric value %r; no verdict'
              % (os.path.basename(PIN), fld[1] if len(fld) > 1 else ''))
        # compare at the precision the pin is STORED at, so float noise is not a "rise"
        elif round(med, 4) > pinned:
            P('MEDIAN RATCHET: ⛔ ROSE -- ADJUDICATION REQUIRED. MEDIAN %.4f > pinned %.4f (+%.4f, x%.3f of'
              ' pinned). The landing verdict MUST adjudicate this; it is NOT a kill (R14(i), R41).'
              % (med, pinned, med - pinned, med / pinned if pinned else float('inf')))
        elif round(med, 4) < pinned:
            P('MEDIAN RATCHET: IMPROVED -- MEDIAN %.4f < pinned %.4f (%.4f better). RE-PIN CANDIDATE, printed'
              ' and NEVER auto-rewritten: adjudicate, then re-pin by hand.' % (med, pinned, pinned - med))
        else:
            P('MEDIAN RATCHET: HOLDS -- MEDIAN %.4f == pinned %.4f at the stored precision' % (med, pinned))
        P('  pinned over %s sign-correct legs; measured over %d' % (fld[2] if len(fld) > 2 else '?', len(lr)))
open(OUT, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
print('\n'.join(out))
# ⛔ EXIT 0 UNCONDITIONALLY -- asserted by DR6's control C3. This script MEASURES and DISCLOSES; it
# decides nothing. If a future change makes it exit non-zero, magnitude has become a kill and R14(i)
# has been breached without a ruling.
raise SystemExit(0)
