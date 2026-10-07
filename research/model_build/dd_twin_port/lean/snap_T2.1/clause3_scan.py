#!/usr/bin/env python3
"""clause3_scan.py -- score STANDING_CLAUSES.md's clause 3 MECHANICALLY, before and after a stage.

WHY IT EXISTS. Clause 3 is the ladder's kill rule and it has been applied BY EYE at every stage,
against a 24-column csv, with two written qualifications (R8, and the §1.-299 refinement) that turn
on fields a reader has to hold in their head: `t1_label`, `t1b_sign_ok` BEFORE and AFTER, the lobe
ratio, and whether the R8 block is empty. §1.-351's cause column was wrong twice for want of a side
test; this is the same class of work and it should not be eyeballed either.

WHAT IT DOES. Compares `auspac/parity/biphasic_legs.csv` at a GIT REF (default HEAD, i.e. the
pre-stage state) against the live file, and classifies every leg whose `t1b_sign_ok` moved:

  1 -> 0, label INVERTED            CLAUSE-3(b) KILL          (the §1.-299 refinement's own trigger)
  1 -> 0, label LOBE-ORDER          pinned OPEN, NOT a kill   (clause 3(b) first sentence)
  1 -> 0, |auspac| < NEGL BOTH sides  knife-edge, NOT a kill      (row KE2: the sign flipped
                                    between two rounding errors; BOTH-sides closes the loophole)
  1 -> 0, label T1b-NEGL            left the scored set, NOT a kill (row KE1: production says
                                    nothing happens -- certified |peak| < NEGL = 1e-2)
  0 -> 1                            IMPROVEMENT (TOWARD)      obliges a pin re-note, never a kill
  already 0, INVERTED, ratio>=0.95  knife-edge (row 0.7)      pinned OPEN with both lobes' numbers

⛔ THE R8 SENTENCE EXEMPTS NOTHING TODAY. STANDING_CLAUSES.md: "THE R8 BLOCK IS EMPTY (0 members),
emptied by §1.-323 and standing empty per §1.-324 ... a battery revert does NOT undo a register
entry; only a register entry can refill it." The scan READS the block out of equivalence_pin.txt
and refuses to apply the exemption unless a member is actually there -- so a row cannot claim it by
assertion.

⭐ AND IT PRINTS THE LEGS A ROW PRE-REGISTERED AS ITS KILL RISK, whether or not they moved, because
"the leg I predicted would flip did not" is a result and a silent absence is not.

USAGE:  python3 auspac/aux/clause3_scan.py [--ref HEAD] [--watch shock/leg ...]
EXIT:   0 no clause-3 kill, 1 at least one.
"""
import argparse, csv, io, os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
REPO = os.path.dirname(ROOT)
CSV = os.path.join(ROOT, 'parity', 'biphasic_legs.csv')
PIN = os.path.join(HERE, 'equivalence_pin.txt')
REL = 'auspac/parity/biphasic_legs.csv'


# ⚠ READ THE FLOOR FROM THE SINGLE SOURCE, never typed here. auspac/parity/negl_floor.m is the one
# definition; this PARSES it, so the two cannot drift apart silently. Refuses rather than guesses.
def _negl_floor():
    p = os.path.join(ROOT, 'parity', 'negl_floor.m')
    m = re.search(r'^\s*v\s*=\s*([0-9.eE+-]+)\s*;', open(p).read(), re.M)
    if not m:
        raise SystemExit('clause3_scan: cannot read the floor from %s -- refusing to guess' % p)
    return float(m.group(1))


NEGL = _negl_floor()


def _both_negligible(o, n):
    """True when |auspac at the certified peak| is below the floor BEFORE *and* AFTER."""
    try:
        return abs(float(o['auspac_at_cert_peak'])) < NEGL and abs(float(n['auspac_at_cert_peak'])) < NEGL
    except (TypeError, ValueError, KeyError):
        return False


def rows(text):
    return {(r['shock'], r['leg']): r for r in csv.DictReader(io.StringIO(text))}


def r8_members():
    """The R8 block, READ from the STANDING CLAUSES -- never from the pin note.
    ⛔ THE FIRST VERSION OF THIS READER WAS WRONG AND IT WAS LOAD-BEARING. It matched the R8 marker
    inside `equivalence_pin.txt`'s DEFECT note and returned ONE member -- but the block is a
    REGISTER-LEVEL construct: STANDING_CLAUSES.md says "THE R8 BLOCK IS EMPTY (0 members), emptied
    by register entry §1.-323 and standing empty per §1.-324 ... only a register entry can refill
    it", and the pin note's R8 sentence is HISTORY that a battery revert does not undo. Had
    eps_pibar_au/real_exchange_rate_pct flipped, the old reader would have EXEMPTED A KILL.
    The membership is now read from the clause file's own status line, which is where it lives."""
    txt = open(os.path.join(HERE, 'STANDING_CLAUSES.md'), encoding='utf-8').read()
    m = re.search(r'THE R8 BLOCK IS EMPTY \((\d+) members\)', txt)
    assert m, ('clause3_scan: STANDING_CLAUSES.md carries no R8 block status line -- the membership '
               'cannot be read, and it must never be assumed')
    n = int(m.group(1))
    assert n == 0, ('clause3_scan: the R8 block reports %d members; list them here from the '
                    'register entry that refilled it, never from a pin note' % n)
    return []


def f(x, d=None):
    try:
        return float(x)
    except (TypeError, ValueError):
        return d


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--ref', default='HEAD')
    ap.add_argument('--watch', nargs='*', default=[])
    a = ap.parse_args()
    old_txt = subprocess.run(['git', 'show', '%s:%s' % (a.ref, REL)], cwd=REPO,
                             capture_output=True, text=True)
    if old_txt.returncode:
        print('clause3_scan: cannot read %s:%s' % (a.ref, REL)); return 1
    OLD, NEW = rows(old_txt.stdout), rows(open(CSV, encoding='utf-8').read())
    R8 = r8_members()
    kills, moves = [], []
    print('CLAUSE 3 SCAN -- %s (pre) vs the live biphasic_legs.csv (post)' % a.ref)
    # ⛔ THE PROVENANCE IN THIS LINE IS ITSELF A CLAIM (§1.-354's class, caught at a verifier
    # read): it once said 'READ from equivalence_pin.txt' while the reader had been corrected
    # to STANDING_CLAUSES.md -- a guard lying about its own source.
    print("  legs: %d pre, %d post ; R8 block members READ from STANDING_CLAUSES.md's own"
          " status line (never the pin note): %d %s"
          % (len(OLD), len(NEW), len(R8), R8 if R8 else '(empty -- the R8 sentence exempts nothing)'))
    for k in sorted(set(OLD) & set(NEW)):
        o, n = OLD[k], NEW[k]
        so, sn = o['t1b_sign_ok'].strip(), n['t1b_sign_ok'].strip()
        lab = (n['t1_label'] or '').strip()
        ratio = f(n['auspac_lobe_ratio'])
        if so == sn:
            continue
        moves.append(k)
        line = ('  %-13s %-24s t1b_sign_ok %s -> %s  label %-14s lobe_ratio %-7s '
                'auspac_at_cert_peak %-12s cert %s'
                % (k[0], k[1], so or '-', sn or '-', lab or '(none)',
                   ('%.4f' % ratio) if ratio is not None else 'NaN',
                   (n['auspac_at_cert_peak'] or '')[:12], n['cert']))
        if so == '1' and sn == '0':
            if k in R8:
                print(line + '   => SIGN-NOT-LICENSED (R8 member) -- NOT a kill')
            elif 'INVERTED' in lab:
                print(line + '   => ⛔ CLAUSE-3(b) KILL (new inversion, 1 -> 0)')
                kills.append(k)
            elif 'LOBE-ORDER' in lab:
                print(line + '   => lobe-order switch, pinned OPEN -- NOT a kill')
            elif _both_negligible(o, n):
                # ⭐⭐⭐ THE AUSPAC-SIDE KNIFE-EDGE (row KE2, §1.-378). §1.-377 refused a auspac-side
                # floor because "drive a leg to zero and it can never be killed". That loophole is
                # real for a floor on the AFTER value alone. It is CLOSED by requiring BOTH sides:
                # a stage cannot manufacture its own exemption, because the BEFORE value is HEAD's
                # and no stage can change it. A collapse from material to negligible leaves BEFORE
                # material, so a flip on the next stage is still killable.
                # ⚠ RESIDUAL, STATED: a TWO-STEP evasion survives -- collapse a leg in one stage
                # (no flip, no kill), flip it in the next (both sides now negligible). Not free:
                # step 1 degrades the magnitude verdict and moves the TOTALGAP / INSIDE ratchets,
                # which are separately guarded. Recorded rather than claimed away.
                # ⭐ THIS IS ROW 3.1's CASE: eps_g/real_exchange_rate_pct -0.000752 -> +0.00504
                # against cert -0.1276 -- a stage reverted on a flip between two rounding errors.
                print(line + '   => KNIFE-EDGE, NOT a kill: |auspac@certQ| below the floor %.0e on '
                             'BOTH sides (%s -> %s)' % (NEGL, (o['auspac_at_cert_peak'] or '?')[:11],
                                                        (n['auspac_at_cert_peak'] or '?')[:11]))
            elif 'T1b-NEGL' in lab:
                # ⭐ THE LEG LEFT THE SIGN-SCORED SET (row KE1, §1.-377). Its CERTIFIED peak is below
                # equivalence_battery.m's own NEGL = 1e-2, i.e. production says nothing happens, and
                # that file's VERDICT already withholds the tier-1 flag for it. Without this branch
                # the 1 -> 0 transition would fall to the catch-all below and KILL -- which is how a
                # stage could be reverted on a leg whose certified response is 0.0004.
                print(line + '   => NO LONGER SIGN-SCORED (certified peak below the harness\'s own '
                             'negligibility floor) -- NOT a kill')
            else:
                print(line + '   => ⛔ CLAUSE-3 KILL (sign flip AWAY, no qualification applies)')
                kills.append(k)
        elif so == '0' and sn == '1':
            print(line + '   => ✅ IMPROVEMENT (TOWARD) -- the pin row must be re-noted, never a kill')
        else:
            print(line + '   => ⚠ UNCLASSIFIED transition -- adjudicate by hand')
    if not moves:
        print('  no leg changed t1b_sign_ok')
    print('')
    print('  ALREADY-0 INVERTED legs (the row 0.7 knife-edge class -- NOT kills, listed so a reader')
    print('  does not mistake a standing inversion for a new one):')
    ne = 0
    for k in sorted(NEW):
        n = NEW[k]
        if n['t1b_sign_ok'].strip() == '0' and 'INVERTED' in (n['t1_label'] or ''):
            r = f(n['auspac_lobe_ratio'])
            print('    %-13s %-24s lobe_ratio %s %s' % (k[0], k[1],
                  ('%.4f' % r) if r is not None else 'NaN',
                  '(FRAGILE >= 0.95)' if (r is not None and r >= 0.95) else ''))
            ne += 1
    if not ne:
        print('    (none)')
    if a.watch:
        print('')
        print('  PRE-REGISTERED KILL RISKS, printed whether or not they moved:')
        for w in a.watch:
            sh, lg = w.split('/', 1)
            o, n = OLD.get((sh, lg)), NEW.get((sh, lg))
            if not o or not n:
                print('    %-13s %-24s ABSENT from one side -- cannot be scored' % (sh, lg)); continue
            print('    %-13s %-24s t1b_sign_ok %s -> %s  label %-14s auspac_at_cert_peak %s -> %s'
                  % (sh, lg, o['t1b_sign_ok'], n['t1b_sign_ok'], (n['t1_label'] or '(none)').strip(),
                     (o['auspac_at_cert_peak'] or '')[:11], (n['auspac_at_cert_peak'] or '')[:11]))
    print('')
    print('CLAUSE 3: %s' % ('PASS -- no kill' if not kills else
                            'KILL (%d): %s' % (len(kills), ', '.join('%s/%s' % k for k in kills))))
    return 1 if kills else 0


if __name__ == '__main__':
    sys.exit(main())
