#!/usr/bin/env python3
"""diff_legs.py -- DIFF THE LEG VERDICTS, NOT THE TOTALS.

⭑⭑⭑ WHY THIS EXISTS, and it is a trap this project paid for twice.
M3 STAGE C raised `c` from 83.30 % to 99.20 % WHILE INVERTING A TIER-1 IRF LEG, and
`TOTALGAP` and `INSIDE` were BOTH UNCHANGED across the change -- one leg of 136 moved and no
aggregate showed it (FINDINGS_M3_STAGE_C.md §7.3, WORKFLOW_dd_auspac_M4_...md §6.3). Earlier,
M3 STAGE B's own defect landed INSIDE a net improvement (DEFECT 31 -> 29) and nothing pointed
at it: a regression that arrives inside a net improvement is INVISIBLE TO A RATCHET.

⛔ TOTALGAP IS NOT INJECTIVE. Two legs moving in opposite directions leave it unchanged. The
only safe read is leg by leg.

    python3 auspac/aux/diff_legs.py                     # working tree vs git HEAD
    python3 auspac/aux/diff_legs.py BEFORE.csv          # working tree vs a saved snapshot
    python3 auspac/aux/diff_legs.py BEFORE.csv AFTER.csv

Exit 0 always -- this is an INSTRUMENT, not a gate. It reports; the rule adjudicates.
"""
import csv, io, os, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
REL  = 'auspac/parity/equivalence_legs.csv'
SIGN_FLIP = '⛔ SIGN FLIP'


def load(src):
    if src is None:
        txt = subprocess.check_output(['git', '-C', ROOT, '--no-pager', 'show', f'HEAD:{REL}'],
                                      text=True, stdin=subprocess.DEVNULL)
        label = 'git HEAD'
    else:
        txt, label = open(src).read(), src
    rows = {}
    for r in csv.DictReader(io.StringIO(txt)):
        rows[(r['shock'], r['leg'])] = r
    return rows, label


def num(r, k):
    try:
        return float(r[k])
    except (TypeError, ValueError):
        return float('nan')


def main():
    a = sys.argv[1] if len(sys.argv) > 1 else None
    b = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, REL)
    old, ol = load(a)
    new, nl = load(b)

    print(f"LEG-VERDICT DIFF   before: {ol}   after: {nl}")
    print(f"  {len(old)} leg(s) before, {len(new)} after\n")

    gone = sorted(set(old) - set(new))
    added = sorted(set(new) - set(old))
    moved, flips = [], []
    for k in sorted(set(old) & set(new)):
        o, n = old[k], new[k]
        vch = o['verdict'] != n['verdict']
        qch = o['auspac_q'] != n['auspac_q']
        to, tn = num(o, 'auspac'), num(n, 'auspac')
        vch_num = not (to == tn or (to != to and tn != tn))
        if vch or qch or vch_num:
            flip = (to == to and tn == tn and to * tn < 0)
            moved.append((k, o, n, flip))
            if flip:
                flips.append(k)

    if not moved and not gone and not added:
        print("  no leg changed -- verdict, peak quarter or value. IDENTICAL.")
        return 0

    print(f"  {len(moved)} leg(s) changed"
          + (f", ⛔ {len(flips)} SIGN FLIP(S)" if flips else ", 0 sign flips") + "\n")
    hdr = f"  {'shock/leg':44} {'auspac before':>13} {'auspac after':>13} {'@Q':>9}  verdict"
    print(hdr)
    print("  " + "-" * (len(hdr) - 2))
    # sign flips first: they are the class a magnitude gate cannot see
    for k, o, n, flip in sorted(moved, key=lambda x: (not x[3], x[0])):
        vt = o['verdict'] if o['verdict'] == n['verdict'] else f"{o['verdict']} -> {n['verdict']}"
        q = o['auspac_q'] if o['auspac_q'] == n['auspac_q'] else f"{o['auspac_q']}->{n['auspac_q']}"
        mark = SIGN_FLIP + '  ' if flip else ''
        print(f"  {k[0] + '/' + k[1]:44} {num(o,'auspac'):+13.6f} {num(n,'auspac'):+13.6f} {q:>9}  {mark}{vt}")
    for k in gone:
        print(f"  {k[0] + '/' + k[1]:44} {'':13} {'GONE':>13}")
    for k in added:
        print(f"  {k[0] + '/' + k[1]:44} {'NEW':>13} {num(new[k],'auspac'):+13.6f}")

    if flips:
        print("\n  ⛔⛔ A SIGN FLIP PASSES EVERY MAGNITUDE GATE. CLAUDE.md says so, and the "
              "production-VAR\n     pin carried a wrong-signed FX response across several "
              "re-pin cycles before anything\n     tested it. Adjudicate each one explicitly; "
              "do NOT let a tier count speak for it.")
    return 0


if __name__ == '__main__':
    sys.exit(main())
