#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""check_pin_freshness.py — CHECK Q. DO CHECK Z'S PIN NOTES STILL DESCRIBE THE LEGS THEY ADJUDICATE?

⭐⭐⭐ WHY THIS EXISTS. `check_equivalence.py` (Check Z) verifies that every DEFECT leg carries a
pin LINE with a VERDICT. It never reads the pin note's CONTENT, so a note may quote numbers the
leg no longer has and nothing fails. That is the §1.-166 decay class -- "THE PIN HAD DECAYED THE
WAY THE LEDGER DID (Check L, §1.-155) AND NOTHING FAILED" -- and §1.-166 fixed the LIST without
building anything that would catch the next drift. On 2026-09-01 the SAME decay was found by hand
again: NINE of the twenty rows that quote a number were describing a leg the model no longer has,
two of them DENYING the very defect they now carry (`eps_wdr/business_investment_pct` read "a
PHASE defect, NOT a sign one" against a live tiers-123 sign miss). THIS FILE IS THAT MISSING
GUARD.

WHAT IT DOES. Every `<value> @Q<quarter>` pair written in a DEFECT pin note is matched against
that leg's live `cert`/`auspac` values in `auspac/parity/equivalence_legs.csv`, and GRADED --
because "not equal" spans two different things and scoring them alike buries the ones that matter:

    MATCH  quarter equal AND value within the precision it was written to
    DRIFT  a stale DIGIT -- quarter within one (or 5 %) and value within 5 %; the story is intact
    STALE  the quarter or the magnitude has MOVED -- the note's STORY is in question

Only HARD-STALE fails. DRIFT is printed and disclosed: a pin whose digits lag by 2 % is untidy,
a pin that says "overshoots" about a leg that undershoots is misinformation.

⚠ WHAT IT IS NOT, and this is a real limit. It reads NUMBERS, not prose. A note whose numbers are
right and whose story is wrong PASSES here. Only a human reading catches that, and the 2026-09-01
pass found exactly one such case.

   python3 auspac/aux/check_pin_freshness.py              (and in run_guard_sweep.sh, as CHECK Q)
   python3 auspac/aux/check_pin_freshness.py --selftest   ⭐ the controls, which must FAIL on cue
"""
import csv, re, sys, os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))  # aux -> auspac -> repo
PIN  = os.path.join(ROOT, 'auspac', 'aux', 'equivalence_pin.txt')
CSVF = os.path.join(ROOT, 'auspac', 'parity', 'equivalence_legs.csv')

# the notes use a UNICODE MINUS as often as ASCII; normalise before parsing. A character-class
# difference is a SILENT parse failure, not an error -- it would make this guard read zero pairs
# and report PASS, which is the worst way for a freshness guard to be wrong.
NORM    = lambda s: s.replace('−', '-').replace('–', '-')
PAIR    = re.compile(r'([+-]?\d+\.\d+)\s*@\s*Q(\d+)')

# ⭐ SQUARE BRACKETS ARE THE SUPERSEDED-QUOTE CHANNEL, and they had to be something. §G requires a
# corrected note to KEEP THE WRONG VERSION VISIBLE ("...[RE-MEASURED 2026-09-01; was +0.2278
# @Q14...]"). A freshness audit that read every number in the file would then flag the very
# history that rule demands, making the two rules unsatisfiable together. So the pin adopts
# CLAUDE.md's own convention for exactly this problem -- Check G's `[superseded]` marker -- in the
# form a single pin line can carry: a `<value> @Q<q>` INSIDE [...] is a deliberate historical
# quote and is NOT checked. ⚠ The count of skipped pairs is PRINTED, so the channel cannot be used
# to park a live claim out of sight without that being visible in the guard's own output.
BRACKET = re.compile(r'\[[^\]]*\]')


def grade(v, q, ref, refq):
    """MATCH / DRIFT / None(=not this side). Pure, so the self-test can drive it directly."""
    dec = len(str(v).split('.')[1]) if '.' in str(v) else 0
    tol = 0.5 * 10 ** (-dec) * 1.001
    # ⚠ THE QUARTER TOLERANCE IS PROPORTIONATE, and it has to be. A note reading "@Q191" against a
    # live "@Q192" is a DIGIT that moved; a note reading "@Q17" against a live "@Q200" is a
    # different story about the model. An exact-match rule scores both as wrong and buries the
    # second in the first.
    if abs(q - refq) > max(1, round(0.05 * refq)):
        return None
    if q == refq and abs(v - ref) <= tol:
        return 'MATCH'
    return 'DRIFT' if abs(v - ref) / max(abs(ref), 1e-12) <= 0.05 else None


def scan(rows, legs, emit=print):
    """rows: [(shock, leg, verdict, note)]; legs: {(shock,leg): dict}. Returns a counts dict."""
    n = dict(pairs=0, nonmatch=0, rows_any=0, rows_hard=0, nonote=0, superseded=0, missing=0)
    for shock, leg, verdict, note in rows:
        r = legs.get((shock, leg))
        if r is None:
            n['missing'] += 1
            emit(f"  ⛔ {shock}/{leg}: pinned but NOT IN THE LIVE LEG SET")
            continue
        cert, cq = float(r['cert']), int(r['cert_q'])
        auspac, tq = float(r['auspac']), int(r['auspac_q'])
        note = NORM(note)
        live_note = BRACKET.sub('', note)
        n['superseded'] += len(PAIR.findall(note)) - len(PAIR.findall(live_note))
        pairs = PAIR.findall(live_note)
        if not pairs:
            n['nonote'] += 1
            continue
        bad = []
        for vs, qs in pairs:
            v, q = float(vs), int(qs)
            n['pairs'] += 1
            g = grade(v, q, cert, cq) or grade(v, q, auspac, tq)
            if g == 'MATCH':
                continue
            n['nonmatch'] += 1
            bad.append((v, q, g or 'STALE'))
        if bad:
            n['rows_any'] += 1
            hard = any(b[2] == 'STALE' for b in bad)
            if hard:
                n['rows_hard'] += 1
            emit(f"  {'⛔ STALE' if hard else '⚠  DRIFT'} {shock}/{leg}")
            emit(f"       live   cert {cert:+.6f} @Q{cq}   auspac {auspac:+.6f} @Q{tq}   tiers {r['tiers_missed'] or '-'}")
            for v, q, g in bad:
                emit(f"       quoted {v:+.6f} @Q{q}   [{g}]")
    return n


def load_pin():
    rows = []
    for ln in open(PIN, encoding='utf-8'):
        if ln.startswith('DEFECT'):
            p = [x.strip() for x in ln.split('|')]
            rows.append((p[1], p[2], p[3], p[4] if len(p) > 4 else ''))
    return rows


def load_legs():
    with open(CSVF) as f:
        return {(r['shock'], r['leg']): r for r in csv.DictReader(f)}


def selftest():
    """⭐ THE CONTROLS. §1.-56: a control that does not visibly FAIL proves nothing."""
    L = {('eps_zz', 'l1'): dict(cert='0.500000', cert_q='10', auspac='0.250000', auspac_q='20',
                                tiers_missed='23')}
    quiet = lambda *a, **k: None
    ok = True

    # C1  a note quoting a value/quarter the leg does NOT have must be HARD-STALE.
    n = scan([('eps_zz', 'l1', 'OPEN', 'auspac +1.900000 @Q99 against certified +0.5 @Q10')], L, quiet)
    c1 = n['rows_hard'] == 1
    print(f"  C1 a planted STALE pair -> HARD-STALE : {c1}"); ok &= c1

    # C2  the SAME pair inside [...] must be skipped -- the superseded channel really works, and
    #     is not just swallowing everything (which would make C1 pass for the wrong reason).
    n = scan([('eps_zz', 'l1', 'OPEN', 'auspac +0.250000 @Q20 [was +1.900000 @Q99]')], L, quiet)
    c2 = n['rows_hard'] == 0 and n['superseded'] == 1 and n['pairs'] == 1
    print(f"  C2 the same pair inside [...] -> skipped, and only it : {c2}"); ok &= c2

    # C3  a 2 % move at the same quarter is DRIFT, not STALE -- the grading is not a rebranded
    #     equality test.
    n = scan([('eps_zz', 'l1', 'OPEN', 'auspac +0.255000 @Q20')], L, quiet)
    c3 = n['rows_hard'] == 0 and n['rows_any'] == 1
    print(f"  C3 a 2 % move at the same quarter -> DRIFT not STALE : {c3}"); ok &= c3

    # C4  an EXACT quote must be MATCH and raise nothing -- otherwise the guard fails everything
    #     and its PASS carries no information.
    n = scan([('eps_zz', 'l1', 'OPEN', 'auspac +0.250000 @Q20 vs certified +0.500000 @Q10')], L, quiet)
    c4 = n['rows_any'] == 0 and n['pairs'] == 2
    print(f"  C4 an exact quote -> MATCH, nothing raised : {c4}"); ok &= c4

    # C5  the UNICODE MINUS must parse. If it did not, every negative note would silently vanish
    #     and this guard would report PASS on a file it never read.
    L2 = {('eps_zz', 'l2'): dict(cert='-0.500000', cert_q='10', auspac='-0.250000', auspac_q='20',
                                 tiers_missed='23')}
    n = scan([('eps_zz', 'l2', 'OPEN', 'auspac −0.250000 @Q20')], L2, quiet)
    c5 = n['pairs'] == 1 and n['rows_any'] == 0
    print(f"  C5 a UNICODE MINUS parses and MATCHES : {c5}"); ok &= c5

    print(f"\nCHECK Q SELFTEST: {'PASS' if ok else 'FAIL'}")
    return 0 if ok else 1


def main():
    if '--selftest' in sys.argv:
        return selftest()
    rows, legs = load_pin(), load_legs()
    print(f"CHECK Q -- Check Z pin-note freshness: {len(rows)} DEFECT rows against {len(legs)} live legs\n")
    n = scan(rows, legs)
    print(f"\n  rows with a quoted (value @ quarter) pair    : {len(rows) - n['nonote'] - n['missing']} of {len(rows)}")
    print(f"  pairs checked                               : {n['pairs']}")
    print(f"  pairs SKIPPED as superseded (inside [...])  : {n['superseded']}")
    print(f"  non-MATCH pairs                             : {n['nonmatch']}")
    print(f"  rows with any non-MATCH pair                : {n['rows_any']}")
    print(f"  ⛔ rows carrying a HARD-STALE pair (story in question) : {n['rows_hard']}")
    bad = n['rows_hard'] or n['missing']
    print(f"\nCHECK Q: {'FAIL' if bad else 'PASS'} ({n['rows_hard']} hard-stale, "
          f"{n['rows_any'] - n['rows_hard']} drift-only, {n['missing']} not-in-leg-set)")
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
