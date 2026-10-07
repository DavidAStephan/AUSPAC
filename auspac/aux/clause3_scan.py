#!/usr/bin/env python3
"""clause3_scan.py -- score STANDING_CLAUSES.md's clause 3 MECHANICALLY, before and after a stage.

WHY IT EXISTS. Clause 3 is the ladder's kill rule and it has been applied BY EYE at every stage,
against a 24-column csv, with two written qualifications (R8, and the §1.-299 refinement) that turn
on fields a reader has to hold in their head: `t1_label`, `t1b_sign_ok` BEFORE and AFTER, the lobe
ratio, and whether the R8 block is empty. §1.-351's cause column was wrong twice for want of a side
test; this is the same class of work and it should not be eyeballed either.

WHAT IT DOES. Compares `auspac/parity/biphasic_legs.csv` at a GIT REF (default HEAD, i.e. the
pre-stage state) against the live file, and classifies TWO kinds of movement.

(1) every leg whose `t1b_sign_ok` moved (the sign at production's own peak quarter):

  1 -> 0, |auspac| < NEGL BOTH sides  knife-edge, NOT a kill      (row KE2: the sign flipped
                                    between two rounding errors; BOTH-sides closes the loophole)
  1 -> 0, label INVERTED            CLAUSE-3(b) KILL          (the §1.-299 refinement's own trigger)
  1 -> 0, label LOBE-ORDER          pinned OPEN, NOT a kill   (clause 3(b) first sentence)
  1 -> 0, label T1b-NEGL            left the scored set, NOT a kill (row KE1: production says
                                    nothing happens -- certified |peak| < NEGL = 1e-2)
  1 -> 0, label (none), argmax wrong-signed BEFORE and sign-correct AFTER
                                    R14(ii), NOT a kill (adopted §1.-343; implemented §1.-385, R26)
  1 -> 0, anything else             KILL (catch-all)
  0 -> 1                            IMPROVEMENT (TOWARD)      obliges a pin re-note, never a kill
  already 0, INVERTED, ratio>=KNIFE knife-edge (row 0.7)      pinned OPEN with both lobes' numbers

  ⛔ ROW T2.1 (2026-09-11): THE KNIFE-EDGE TEST WAS UNREACHABLE FOR AN INVERTED FLIP. The INVERTED
  branch used to come FIRST, so row 3.1's leg -- labelled INVERTED, -0.000752 -> +0.00504 against
  cert -0.1276, the very case row KE2 was built for and §1.-378 ruled -- was still scored a KILL.
  The helper `_both_negligible` was correct and its control passed 7/7; the control drove the
  HELPER, never this PATH. The test is unchanged; it now runs before the INVERTED kill.

(2) ⭐ ROW T2.1: every leg whose ARGMAX (`reported` -- MEASURED equal, on all 135 shared legs at HEAD
    2026-09-11, to the `auspac` column of equivalence_legs.csv that diff_legs.py flips on) crossed
    the certified sign -- the L34A class. §1.-321 reverted L34A on `eps_g/exports_pct` flipping
    AWAY at argmax with `t1b_sign_ok` 0 -> 0 (INVERTED, ratio 0.6645), and §1.-343 REFUSED R14(iii)
    because it "would exempt the leg class that reverted L34A". Until T2.1 this scanner skipped every
    leg whose t1b_sign_ok did not move, so that ruled kill was INVISIBLE to it. An AWAY flip is
    scored against a WHITELIST (trap 3: enumerate what you ACCEPT; unknown = rejected):
        R8 member                                   NOT a kill (R8; the block is empty today)
        post label LOBE-ORDER with t1b_sign_ok = 1  NOT a kill (clause 3(b))
        post label INVERTED, t1b before = 0,
          lobe ratio >= KNIFE                       NOT a kill (§1.-299 sentence 2, row 0.7)
        post label T1b-NEGL                         NOT a kill (row KE1)
        a t1b 1 -> 0 on the same leg                deferred to (1) -- scored ONCE, there
        anything else                               ⛔ CLAUSE-3 KILL (§1.-321; R14(iii) refused)
    A TOWARD flip is printed as an improvement.

⚖ R14(ii) IS IMPLEMENTED (row DR1, §1.-385, ruling R26 -- the principal delegated the call on
2026-09-11). §1.-343 adopted "a bare t1b_sign_ok 1 -> 0 with label (none) and a TOWARD argmax is NOT
a kill"; rows T2.1-DR1 printed the match and still killed, because the completion workflow's §J
authorised no exemption beyond §C1's two. Scope is EXACTLY `r14ii()`'s: t1b 1 -> 0, NO label after,
and the argmax wrong-signed BEFORE and sign-correct AFTER. An INVERTED / LOBE-ORDER / T1b-NEGL label,
an argmax already sign-correct before, or an argmax flipping AWAY is NOT this case and is scored as
before. Controls P7, P9-P12 and N2 in clause3_knife_edge_control.py; H1 there replays the history.

⛔ THE R8 SENTENCE EXEMPTS NOTHING TODAY. STANDING_CLAUSES.md: "THE R8 BLOCK IS EMPTY (0 members),
emptied by §1.-323 and standing empty per §1.-324 ... a battery revert does NOT undo a register
entry; only a register entry can refill it." The scan READS the block out of equivalence_pin.txt
and refuses to apply the exemption unless a member is actually there -- so a row cannot claim it by
assertion.

⭐ AND IT PRINTS THE LEGS A ROW PRE-REGISTERED AS ITS KILL RISK, whether or not they moved, because
"the leg I predicted would flip did not" is a result and a silent absence is not.

USAGE:  python3 auspac/aux/clause3_scan.py [--ref HEAD] [--pre FILE] [--post FILE] [--watch shock/leg ...]
        --pre/--post score two saved CSVs instead of (git ref, live file) -- a REPLAY, never evidence
        about the working tree (auspac/aux/revert_replay.py uses them).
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


# ⚠ THE KNIFE-EDGE LOBE RATIO, READ FROM equivalence_battery.m's `KNIFE = ...;` -- the file that labels
# the legs this scanner reads. It was typed here as 0.95 (the ALREADY-0 listing) and row T2.1's argmax
# whitelist needs it again; a second typed copy is the defect §H trap 6 names. Refuses rather than guesses.
def _knife():
    p = os.path.join(ROOT, 'parity', 'equivalence_battery.m')
    m = re.search(r'^KNIFE\s*=\s*([0-9.]+)\s*;', open(p).read(), re.M)
    if not m:
        raise SystemExit('clause3_scan: cannot read KNIFE from %s -- refusing to guess' % p)
    return float(m.group(1))


NEGL = _negl_floor()
KNIFE = _knife()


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


def _sgn(x):
    return 0 if (x is None or x == 0) else (1 if x > 0 else -1)


def r14ii(o, n):
    """§1.-343 R14(ii)'s case, EXACTLY as posed at ADJUDICATION_3_1_3_2_L34A.md:216-221: t1b 1 -> 0,
    label (none) after, and the argmax WRONG-signed before and SIGN-CORRECT after (a TOWARD flip).
    An argmax that was already sign-correct and did not flip is NOT this case."""
    c = _sgn(f(n.get('cert')))
    return (o['t1b_sign_ok'].strip() == '1' and n['t1b_sign_ok'].strip() == '0'
            and not (n['t1_label'] or '').strip() and c != 0
            and _sgn(f(o.get('reported'))) == -c and _sgn(f(n.get('reported'))) == c)


def classify_t1b(k, o, n, R8):
    """(text, is_kill) for a leg whose t1b_sign_ok moved; None if it did not."""
    so, sn = o['t1b_sign_ok'].strip(), n['t1b_sign_ok'].strip()
    if so == sn:
        return None
    lab = (n['t1_label'] or '').strip()
    if so == '1' and sn == '0':
        if k in R8:
            return 'SIGN-NOT-LICENSED (R8 member) -- NOT a kill', False
        if 'INVERTED' in lab and not _both_negligible(o, n):
            return '⛔ CLAUSE-3(b) KILL (new inversion, 1 -> 0)', True
        if 'LOBE-ORDER' in lab:
            return 'lobe-order switch, pinned OPEN -- NOT a kill', False
        if _both_negligible(o, n):
            # ⭐⭐⭐ THE AUSPAC-SIDE KNIFE-EDGE (row KE2, §1.-378). §1.-377 refused an AUSPAC-side
            # floor because "drive a leg to zero and it can never be killed". That loophole is
            # real for a floor on the AFTER value alone. It is CLOSED by requiring BOTH sides:
            # a stage cannot manufacture its own exemption, because the BEFORE value is HEAD's
            # and no stage can change it. A collapse from material to negligible leaves BEFORE
            # material, so a flip on the next stage is still killable.
            # ⚠ RESIDUAL, STATED: a TWO-STEP evasion survives -- collapse a leg in one stage
            # (no flip, no kill), flip it in the next (both sides now negligible). Not free:
            # step 1 degrades the magnitude verdict and moves the TOTALGAP / INSIDE ratchets,
            # which are separately guarded. Recorded rather than claimed away.
            # ⛔ ROW T2.1: until 2026-09-11 this branch sat AFTER an unconditional INVERTED kill,
            # so it was UNREACHABLE for row 3.1's leg (eps_g/real_exchange_rate_pct, labelled
            # INVERTED, -0.000752 -> +0.00504 against cert -0.1276) -- the case it was built for.
            # The INVERTED branch above now defers to this test; the test itself is unchanged.
            return ('KNIFE-EDGE, NOT a kill: |auspac@certQ| below the floor %.0e on BOTH sides (%s -> %s)'
                    % (NEGL, _peak(o['auspac_at_cert_peak']), _peak(n['auspac_at_cert_peak'])), False)
        if 'T1b-NEGL' in lab:
            # ⭐ THE LEG LEFT THE SIGN-SCORED SET (row KE1, §1.-377). Its CERTIFIED peak is below
            # equivalence_battery.m's own NEGL = 1e-2, i.e. production says nothing happens, and
            # that file's VERDICT already withholds the tier-1 flag for it. Without this branch
            # the 1 -> 0 transition would fall to the catch-all below and KILL -- which is how a
            # stage could be reverted on a leg whose certified response is 0.0004.
            return ('NO LONGER SIGN-SCORED (certified peak below the harness\'s own '
                    'negligibility floor) -- NOT a kill'), False
        if r14ii(o, n):
            # ⚖ R26 (§1.-385): R14(ii) implemented. Until row DR1 this branch KILLED and printed the
            # match (§J authorised no exemption); the principal delegated the call on 2026-09-11.
            return ('R14(ii) MATCH -- NOT a kill: §1.-343 ADOPTED "a bare t1b 1 -> 0 with label (none) and '
                    'a TOWARD argmax is NOT a kill"; implemented §1.-385 (R26)'), False
        return '⛔ CLAUSE-3 KILL (sign flip AWAY, no qualification applies)', True
    if so == '0' and sn == '1':
        return '✅ IMPROVEMENT (TOWARD) -- the pin row must be re-noted, never a kill', False
    return '⚠ UNCLASSIFIED transition -- adjudicate by hand', False


def classify_argmax(k, o, n, R8):
    """(text, is_kill, direction) for a leg whose ARGMAX crossed the certified sign; None if not."""
    c = _sgn(f(n.get('cert')))
    ro, rn = _sgn(f(o.get('reported'))), _sgn(f(n.get('reported')))
    if c == 0:
        return None
    if ro == -c and rn == c:
        return '✅ ARGMAX TOWARD -- an improvement, never a kill', False, 'TOWARD'
    if not (ro == c and rn == -c):
        return None
    so, sn = o['t1b_sign_ok'].strip(), n['t1b_sign_ok'].strip()
    lab = (n['t1_label'] or '').strip()
    ratio = f(n.get('auspac_lobe_ratio'))
    if so == '1' and sn == '0':
        return 'AWAY, and t1b 1 -> 0 on the same leg -- scored ONCE, in the t1b section above', False, 'DEFER'
    if k in R8:
        return 'AWAY -- SIGN-NOT-LICENSED (R8 member), NOT a kill', False, 'AWAY'
    if lab == 'LOBE-ORDER' and sn == '1':
        return 'AWAY -- LOBE-ORDER with t1b_sign_ok = 1, pinned OPEN (clause 3(b)), NOT a kill', False, 'AWAY'
    if lab == 'INVERTED' and so == '0' and ratio is not None and ratio >= KNIFE:
        return ('AWAY -- already-0 INVERTED on a FRAGILE path (ratio %.4f >= %.2f), the row 0.7 knife-edge '
                '(§1.-299 sentence 2), pinned OPEN, NOT a kill' % (ratio, KNIFE)), False, 'AWAY'
    if lab == 'T1b-NEGL':
        return 'AWAY -- T1b-NEGL, certified peak below the floor (row KE1), NOT a kill', False, 'AWAY'
    return ('⛔ CLAUSE-3 KILL (argmax AWAY; label %s, t1b %s -> %s, ratio %s; no whitelisted qualification -- '
            '§1.-321, R14(iii) refused §1.-343)' % (lab or '(none)', so, sn,
                                                     ('%.4f' % ratio) if ratio is not None else 'NaN')), True, 'AWAY'


def scan_pair(OLD, NEW, R8):
    """Structured result for a (pre, post) pair -- the API revert_replay.py drives."""
    out = {'t1b': [], 'argmax': [], 'kills': []}
    for k in sorted(set(OLD) & set(NEW)):
        r = classify_t1b(k, OLD[k], NEW[k], R8)
        if r:
            out['t1b'].append((k, r[0], r[1]))
            if r[1]:
                out['kills'].append(k)
        a = classify_argmax(k, OLD[k], NEW[k], R8)
        if a:
            out['argmax'].append((k, a[0], a[1], a[2]))
            if a[1] and k not in out['kills']:
                out['kills'].append(k)
    return out


def _peak(s):
    """auspac_at_cert_peak FOR PRINT ONLY. ROW DR2 (§1.-395): the three print sites sliced the csv string
    ([:12] kill row, [:11] watch row and knife-edge text), so a value the csv writes in scientific notation
    lost its exponent -- row 3.2b's eps_pop_bar/RER -8.31e-05 printed as -8.311425917. Scoring never read
    these strings (t1b_sign_ok and _both_negligible's full float() decide), so no verdict changes."""
    try:
        return '%.6g' % float(s)
    except (TypeError, ValueError):
        return (s or '?').strip() or '?'



# ============================================================================== CLAUSE 3' (v2)
# ⭐⭐⭐ 2026-09-12, ledger row 7.3, register §1.-405. STANDING_CLAUSES.md v2 replaces clause 3's
# PRODUCTION-CERTIFICATE sign test with a CLASS-CONSENSUS one. Everything above this line still
# runs and still prints -- it is the production-parity DISCLOSURE (clause 2's class) and the
# evidence trail for six reverts -- but it no longer decides. `res['kills']` is now computed HERE.
#
# ⛔ WHY THE OLD MACHINERY IS KEPT AND NOT DELETED. CLAUDE.md: "a superseded tool that still runs
#    is a hazard; one that checks itself against the authoritative artefact is not." The R8 block,
#    the FRAGILE/lobe machinery and the §1.-299 refinement were all QUALIFICATIONS OF THE CLAUSE
#    BEING REPLACED. Deleting them would make §1.-321, §1.-369, §1.-378, §1.-385, §1.-394 and
#    §1.-396 unreadable. They are demoted to disclosure, in place, with this paragraph beside them.

CLASS_BANDS = os.path.join(ROOT, 'parity', 'class_bands.txt')


def class_signs():
    """(shock, leg) -> (SIGN, n1, source) from class_bands.txt v2's SIGN column AND its #SIGN block.

    ⛔ READ, never typed, and the file is the SAME one check_three_regime.py's D3 reads, so the
    stage gate and the scoreboard cannot disagree about what the class says.
    """
    out = {}
    try:
        txt = open(CLASS_BANDS, encoding='utf-8').read()
    except OSError:
        return out
    for l in txt.split('\n'):
        t = l.strip()
        if t.startswith('#SIGN '):
            fs = [x.strip() for x in t[len('#SIGN '):].split('|')]
            if len(fs) >= 3:
                out.setdefault((fs[0], fs[1]), (fs[2], 'n=1' in fs[-1], 'sign-only'))
            continue
        if not t or t.startswith('#'):
            continue
        fs = [x.strip() for x in t.split('|')]
        if len(fs) < 6 or not fs[0].startswith('eps_'):
            continue
        base = re.sub(r'@.*$', '', fs[1])
        out[(fs[0], base)] = (fs[4], 'n=1' in fs[-1], 'band')
    return out


def scan_class_sign(OLD, NEW, CS):
    """Clause 3': KILL only where the class AGREEs on a sign and THE STAGE LOSES IT.

    A sign AUSPAC NEVER had is a standing OPEN disclosure, not a kill the next unrelated stage
    inherits -- otherwise every row after the first would die on somebody else's leg.
    """
    kills, lost, standing, split, lobe = [], [], [], 0, []
    for k in sorted(set(OLD) & set(NEW)):
        want, n1, src = CS.get(k, (None, False, None))
        if want not in ('AGREE+', 'AGREE-'):
            if want is not None:
                split += 1
            continue
        vo, vn = f(OLD[k]['reported'], 0.0), f(NEW[k]['reported'], 0.0)
        if _both_negligible(OLD[k], NEW[k]):
            continue                      # clause 3' item 3: a flip between two rounding errors
        ok_o = (vo > 0) == (want == 'AGREE+') if vo else True
        ok_n = (vn > 0) == (want == 'AGREE+') if vn else True
        if ok_n:
            continue
        row = (k, want, vo, vn, n1, src)
        if ok_o:
            # ⚖⚖ R50 (2026-09-13, §1.-409): THE LOBE RULE, the same test check_three_regime.py's D3
            # applies, on the same KNIFE, so the stage gate and the scoreboard cannot disagree.
            # Clause 3′ tests the sign of the ARGMAX OF |·|; on a biphasic path that extremum can
            # cross lobes while the path barely moves. The OLD clause 3 had explicit lobe machinery
            # for this and 3′ inherited the sign test without it (§1.-165, §1.-299).
            # MEASURED by two independent rows on one cell: HY eps_s/policy_rate_ann_pp goes
            # −0.2042 @Q9 → +0.2077/+0.2091 @Q29 — twenty quarters, ≤ 2.4 % of magnitude.
            # A loss is LOBE-CROSSING (pinned OPEN, not a kill) when the magnitudes are within
            # KNIFE **and** the argmax quarter moved. Same quarter, or magnitudes outside KNIFE,
            # is a real flip and stays a kill.
            qo, qn = f(OLD[k].get('reported_q')), f(NEW[k].get('reported_q'))
            ratio = (min(abs(vo), abs(vn)) / max(abs(vo), abs(vn))) if (vo and vn) else 0.0
            moved = (qo is not None and qn is not None and qo != qn)
            if ratio >= KNIFE and moved:
                lobe.append(row + (ratio, qo, qn))
            else:
                lost.append(row); kills.append(k)
        else:
            standing.append(row)
    return kills, lost, standing, split, lobe


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--ref', default='HEAD')
    ap.add_argument('--pre', default=None, help='a saved PRE csv instead of --ref (replay)')
    ap.add_argument('--post', default=None, help='a saved POST csv instead of the live file (replay)')
    ap.add_argument('--watch', nargs='*', default=[])
    a = ap.parse_args()
    if a.pre:
        old_src, OLD = a.pre, rows(open(a.pre, encoding='utf-8').read())
    else:
        old_txt = subprocess.run(['git', 'show', '%s:%s' % (a.ref, REL)], cwd=REPO,
                                 capture_output=True, text=True)
        if old_txt.returncode:
            print('clause3_scan: cannot read %s:%s' % (a.ref, REL)); return 1
        old_src, OLD = a.ref, rows(old_txt.stdout)
    post = a.post or CSV
    NEW = rows(open(post, encoding='utf-8').read())
    R8 = r8_members()
    res = scan_pair(OLD, NEW, R8)
    print('CLAUSE 3 SCAN -- %s (pre) vs %s (post)'
          % (old_src, 'the live biphasic_legs.csv' if not a.post else a.post))
    # ⛔ THE PROVENANCE IN THIS LINE IS ITSELF A CLAIM (§1.-354's class, caught at a verifier
    # read): it once said 'READ from equivalence_pin.txt' while the reader had been corrected
    # to STANDING_CLAUSES.md -- a guard lying about its own source.
    print("  legs: %d pre, %d post ; R8 block members READ from STANDING_CLAUSES.md's own"
          " status line (never the pin note): %d %s"
          % (len(OLD), len(NEW), len(R8), R8 if R8 else '(empty -- the R8 sentence exempts nothing)'))
    for k, text, kill in res['t1b']:
        o, n = OLD[k], NEW[k]
        ratio = f(n['auspac_lobe_ratio'])
        print('  %-13s %-24s t1b_sign_ok %s -> %s  label %-14s lobe_ratio %-7s '
              'auspac_at_cert_peak %-12s cert %s   => %s'
              % (k[0], k[1], o['t1b_sign_ok'].strip() or '-', n['t1b_sign_ok'].strip() or '-',
                 (n['t1_label'] or '').strip() or '(none)',
                 ('%.4f' % ratio) if ratio is not None else 'NaN',
                 _peak(n['auspac_at_cert_peak']), n['cert'], text))
    if not res['t1b']:
        print('  no leg changed t1b_sign_ok')
    print('')
    print('  ARGMAX SIGN FLIPS (row T2.1 -- the `reported` column, diff_legs.py\'s object; §1.-321):')
    for k, text, kill, d in res['argmax']:
        o, n = OLD[k], NEW[k]
        print('    %-13s %-24s reported %+.6g -> %+.6g  cert %s  => %s'
              % (k[0], k[1], f(o['reported'], 0.0), f(n['reported'], 0.0), n['cert'], text))
    if not res['argmax']:
        print('    no leg\'s argmax crossed the certified sign')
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
                  '(FRAGILE >= %.2f)' % KNIFE if (r is not None and r >= KNIFE) else ''))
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
                     _peak(o['auspac_at_cert_peak']), _peak(n['auspac_at_cert_peak'])))
    # ------------------------------------------------------------------- CLAUSE 3' (the KILL)
    CS = class_signs()
    ckills, lost, standing, nsplit, lobe = scan_class_sign(OLD, NEW, CS)
    print('')
    print("  ⭐ CLAUSE 3' -- THE SIGN TEST AGAINST THE CLASS CONSENSUS (STANDING_CLAUSES.md v2,")
    print("     §1.-405). %d leg(s) carry a class AGREE sign; %d are SPLIT/NA and are WARNINGS only."
          % (len([1 for k in set(OLD) & set(NEW)
                  if CS.get(k, (None,))[0] in ('AGREE+', 'AGREE-')]), nsplit))
    if not CS:
        print('     ⛔ class_bands.txt UNREADABLE -- clause 3\' is NOT MEASURED, never "not tripped".')
    for (k, want, vo, vn, n1, src) in lost:
        print('     ⛔ KILL  %-13s %-24s class %s%s [%s]: %+.6g -> %+.6g  THE STAGE LOST THE SIGN'
              % (k[0], k[1], want, '  (n=1: a consensus of ONE model)' if n1 else '', src, vo, vn))
    for (k, want, vo, vn, n1, src, ratio, qo, qn) in lobe:
        print('     ~ LOBE  %-13s %-24s class %s%s [%s]: %+.6g @Q%s -> %+.6g @Q%s'
              % (k[0], k[1], want, '  (n=1)' if n1 else '', src, vo, qo, vn, qn))
        print('             ⚖ R50 LOBE-CROSSING, NOT A KILL: magnitudes within KNIFE %.2f (ratio'
              ' %.4f) and the argmax MOVED. Pinned OPEN; adjudication owed.' % (KNIFE, ratio))
    for (k, want, vo, vn, n1, src) in standing:
        print('     o OPEN  %-13s %-24s class %s%s [%s]: %+.6g -> %+.6g  standing, NOT this stage\'s'
              % (k[0], k[1], want, '  (n=1)' if n1 else '', src, vo, vn))
    if not lost and not standing and not lobe:
        print('     no leg is on the wrong side of a class consensus')
    if lobe:
        print('     ⚠ R50 reads the extremum''s VALUE and QUARTER, not the two lobes'' ratio:')
        print('       biphasic_legs.csv decomposes lobes for R0 only, so this is evidence of a')
        print('       crossing rather than a decomposition of it.')
    # ⛔ THE v1 KILLS ARE DEMOTED, NOT DISCARDED: printed as the production-parity disclosure.
    v1kills = res['kills']
    if v1kills:
        print('')
        print('  ⚠ %d leg(s) WOULD HAVE BEEN a v1 clause-3 kill against PRODUCTION\'S CERTIFICATE'
              ' and are now a DISCLOSURE (clause 2\'s class, §1.-405): %s'
              % (len(v1kills), ', '.join('%s/%s' % k for k in v1kills)))
        print('    ⇒ adjudicate them in the landing verdict. They stop nothing.')
    print('')
    print("CLAUSE 3': %s" % ('PASS -- no kill' if not ckills else
                             'KILL (%d): %s' % (len(ckills), ', '.join('%s/%s' % k for k in ckills))))
    return 1 if ckills else 0


if __name__ == '__main__':
    sys.exit(main())
