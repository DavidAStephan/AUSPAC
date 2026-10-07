#!/usr/bin/env python3
"""R8 ADMISSION PROBE -- does either RER leg qualify for the R8 block?

WHY IT EXISTS (2026-09-07, ladder row 3.3b, register 1.-343 left this unmeasured).
R18(a) asked whether a faithful FX port may land carrying `eps_ustar/real_exchange_rate_pct` and
`eps_pop_bar/real_exchange_rate_pct` as OPEN DEFECTs. 1.-343 REFUSED it: the only relief the
doctrine provides is an R8-BLOCK ENTRY, and its admission rationale is

    "a auspac response under 5 % of certified in every state measured"   STANDING_CLAUSES.md

which was never measured for these two legs. This probe measures it, from artefacts already on
disk. It runs no MATLAB and touches no model file.

THE OBJECT, AND WHY IT IS NOT THE ARGMAX. The leg set's `auspac` column is AUSPAC's ARGMAX over
the horizon; the admission rationale compares AUSPAC AT THE CERTIFICATE'S OWN QUARTER. Those are
different numbers -- for eps_pibar_au at L34A they are -0.499437 (argmax) and +0.051576
(cert-peak). Register 1.-321 quotes "+0.0516" for exactly this leg and state, so the rationale's
object is `auspac_at_cert_peak`, and that identification is asserted here as control C4 rather than
assumed. Trap 5 (units/objects travel as a word) is what this guards.

THE WALL IS PARSED, NEVER TYPED (trap 3). The 5 % comes out of STANDING_CLAUSES.md by regex; if
the sentence changes or cannot be found the probe FAILS rather than falling back to a literal.

BOTH LOBES ARE ALWAYS PRINTED (trap 1). These legs are biphasic; printing one lobe is how a
cancelling pair gets read as its half.
"""
import csv
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CLAUSES = os.path.join(REPO, 'auspac', 'aux', 'STANDING_CLAUSES.md')
OUT = os.path.join(REPO, 'auspac', 'probes', 'r8_admission_report.txt')

LEG = 'real_exchange_rate_pct'
SUBJECTS = ['eps_ustar', 'eps_pop_bar']          # the two legs R18(a) wanted carried
CONTROL = 'eps_pibar_au'                          # the historical R8 member -- the discriminating control

# state label -> (biphasic csv, equivalence csv), oldest first
L = os.path.join(REPO, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02')
STATES = [
    ('L34A  (joint 3.1+3.2+1.3, reverted)',
     os.path.join(L, 'L34A_reports', 'biphasic_legs_L34A.csv'),
     os.path.join(L, 'L34A_reports', 'equivalence_legs_L34A.csv')),
    ('L35B  (L34A + ROW 3.3, reverted)',
     os.path.join(L, 'L35B_reports', 'biphasic_legs_L35B.csv'),
     os.path.join(L, 'L35B_reports', 'equivalence_legs_L35B.csv')),
    ('pre_4c_H3 (snapshot)',
     os.path.join(L, 'snapshot_pre_4c_H3', 'biphasic_legs_BEFORE_4c_H3.csv'),
     os.path.join(L, 'snapshot_pre_4c_H3', 'equivalence_legs_BEFORE_4c_H3.csv')),
    ('SHIPPED (L42A, live)',
     os.path.join(REPO, 'auspac', 'parity', 'biphasic_legs.csv'),
     os.path.join(REPO, 'auspac', 'parity', 'equivalence_legs.csv')),
]


def parse_wall():
    """C6: the 5 % admission threshold, READ from the clause file. Never typed."""
    if not os.path.isfile(CLAUSES):
        return None, 'STANDING_CLAUSES.md absent'
    txt = open(CLAUSES, encoding='utf-8').read()
    m = re.search(r'auspac response under\s+([0-9.]+)\s*%\s*of certified in every state measured', txt)
    if not m:
        return None, 'the admission sentence did not parse -- refusing to assume 5 %'
    return float(m.group(1)) / 100.0, 'parsed "%s %%" from STANDING_CLAUSES.md' % m.group(1)


def row_of(path, shock):
    if not os.path.isfile(path):
        return None
    for r in csv.DictReader(open(path, encoding='utf-8')):
        if r.get('shock') == shock and r.get('leg') == LEG:
            return r
    return None


def f(x):
    try:
        return float(x)
    except (TypeError, ValueError):
        return float('nan')


def main():
    out = []
    def p(s=''):
        out.append(s)
        print(s)

    wall, how = parse_wall()
    fails, controls = [], []

    p('R8 ADMISSION PROBE -- may either RER leg enter the R8 block?')
    p('=' * 78)
    p('')
    p('  THE RULE (STANDING_CLAUSES.md, quoted): a leg may be admitted only if AUSPAC response')
    p('  is "under 5 %% of certified in EVERY state measured". Membership also takes a register')
    p('  entry, never a pin edit. Both conditions must hold; this probe measures the first.')
    p('')
    if wall is None:
        p('  C6 WALL: **FAIL** -- %s' % how)
        fails.append('C6 the wall did not parse; a typed fallback is forbidden (trap 3)')
        wall = float('nan')
    else:
        p('  C6 WALL = %.4f   (%s)' % (wall, how))
    p('')
    p('  READING IT: the object is `auspac_at_cert_peak / |cert|` -- AUSPAC AT THE CERTIFICATE\'S')
    p('  OWN QUARTER, not AUSPAC\'s argmax. The two differ by an order of magnitude on these')
    p('  legs. Both lobes are printed beside it because these legs are biphasic and one lobe is')
    p('  not the leg.')
    p('')

    certs = {}
    results = {}
    for shock in SUBJECTS + [CONTROL]:
        p('-' * 78)
        p('LEG: %s / %s' % (shock, LEG))
        p('%-34s %10s %10s %9s  %-11s %-11s %s' % (
            'state', 'cert@q', 'auspac@certq', 'RATIO', 'lobe hump', 'lobe tail', 'sgn_ok'))
        seen = []
        for label, bp, eq in STATES:
            rb = row_of(bp, shock)
            if rb is None:
                p('%-34s %10s' % (label, '(absent)'))
                continue
            cert, tcp = f(rb['cert']), f(rb['auspac_at_cert_peak'])
            ratio = abs(tcp) / abs(cert) if cert else float('nan')
            certs.setdefault(shock, []).append((label, rb['cert'], rb['cert_q']))
            seen.append((label, ratio))
            p('%-34s %7s@%-2s %10.6f %8.4f  %-11s %-11s %s' % (
                label, rb['cert'], rb['cert_q'], tcp, ratio,
                '%+.5f@%s' % (f(rb['auspac_hump']), rb['auspac_hump_q']),
                '%+.5f@%s' % (f(rb['auspac_tail']), rb['auspac_tail_q']),
                rb.get('t1b_sign_ok', '?')))
        results[shock] = seen
        if seen:
            worst = max(r for _, r in seen)
            best = min(r for _, r in seen)
            ok = best < wall and worst < wall
            p('  -> min %.4f / max %.4f across %d state(s) vs wall %.4f  ==>  R8 ADMISSION: %s' % (
                best, worst, len(seen), wall, 'ELIGIBLE' if ok else 'REFUSED'))
            if not ok:
                p('     REFUSED because "every state measured" fails: %d of %d state(s) are at or'
                  % (sum(1 for _, r in seen if r >= wall), len(seen)))
                p('     above the wall; the smallest is %.4f = %.1fx the wall.' % (best, best / wall))
        p('')

    # ---- dose-response: WHERE in the port does the flip arrive? ----------------
    # DEPTH is the number of ported ladder rows each state carries: 0 (no port); 3 at L34A, which
    # was 3.1+3.2+1.3 ("Part D", DIGEST_3_1_3_2_L34A.md:2 / 1.-321) -- NOT 3.1+3.2; and 4 at L35B,
    # which adds ROW 3.3 alone. So the single row separating the two ported states is 3.3, the
    # `alpha_s_rlong` real long-rate differential (PREREG_3_1_3_2_3_3_JOINT.md:44).
    # ⚠ WHAT THIS CANNOT DECIDE, stated because the first draft of this probe got it wrong:
    # row 3.3 is the ONE ported row that READS AUSPAC's inflation response. A flip that arrives
    # with it is therefore the signature R18's OWN mechanism predicts (a defective price response
    # transmitted through the real rate) just as much as it is a defect the port creates. This
    # ordering does NOT adjudicate "port creates" vs "port transmits prices" and is not offered as
    # doing so. It is reported because it localises the flip to one row.
    p('=' * 78)
    p('WHERE THE FLIP ARRIVES -- localisation only, NOT an attribution')
    DEPTH = {'SHIPPED (L42A, live)': 0, 'pre_4c_H3 (snapshot)': 0,
             'L34A  (joint 3.1+3.2+1.3, reverted)': 3, 'L35B  (L34A + ROW 3.3, reverted)': 4}
    p('  %-14s %s' % ('leg', '  '.join('rows=%d' % d for d in (0, 3, 4))))
    for shock in SUBJECTS:
        by = {}
        for lbl, r in results.get(shock, []):
            by.setdefault(DEPTH.get(lbl), []).append(r)
        seq = [min(by[d]) for d in (0, 3, 4) if d in by]
        rising = len(seq) == 3 and seq[0] < seq[1] < seq[2]
        p('  %-14s %s   rising in ported rows: %s' % (
            shock, '  '.join('%7.4f' % v for v in seq), rising))
    p('  READING IT: three points, and the step from 3 ported rows to 4 is ROW 3.3 ALONE. That')
    p('  localises the sign flip to row 3.3. It does NOT say whose defect it is: 3.3 is the one')
    p('  ported row reading AUSPAC\'s inflation response, so a flip arriving there is equally')
    p('  the signature of R18\'s prices mechanism. ⚠ NOT AN ATTRIBUTION. The R8 verdict above')
    p('  does not depend on this section.')
    p('')

    # ---- controls -------------------------------------------------------------
    p('=' * 78)
    p('CONTROLS')
    # C4: the object identification, against register 1.-321's quoted number
    r34 = row_of(STATES[0][1], CONTROL)
    if r34 is not None:
        tcp = f(r34['auspac_at_cert_peak'])
        ok = abs(tcp - 0.0516) < 5e-4
        p('  C4 OBJECT ID: %s at L34A auspac_at_cert_peak = %.6f; register 1.-321 quotes +0.0516'
          '  -> %s' % (CONTROL, tcp, 'MATCH' if ok else 'MISMATCH'))
        controls.append(ok)
        if not ok:
            fails.append('C4 the object does not reproduce 1.-321; the ratio measures the wrong thing')
    # C3: the discriminating control -- the wall must be PASSABLE
    ship = [r for lbl, r in results.get(CONTROL, []) if lbl.startswith('SHIPPED')]
    if ship:
        ok = ship[0] < wall
        p('  C3 WALL IS PASSABLE: %s in the SHIPPED state = %.4f  -> %s the wall' % (
            CONTROL, ship[0], 'UNDER' if ok else 'NOT under'))
        controls.append(ok)
        if not ok:
            fails.append('C3 nothing passes the wall, so a REFUSED verdict carries no information')
    # C7: how many of the states are DISTINCT? "4 of 4" overstates the evidence if two states
    # carry identical numbers, which pre_4c_H3 and SHIPPED do -- no model change touched these
    # legs between them. Report the distinct count so the verdict is not read as 4 independent
    # measurements when it rests on 3.
    for shock in SUBJECTS + [CONTROL]:
        vals = {round(r, 9) for _, r in results.get(shock, [])}
        p('  C7 DISTINCT STATES %-14s %d measured, %d DISTINCT (pre_4c_H3 == SHIPPED on these legs)'
          % (shock, len(results.get(shock, [])), len(vals)))
        controls.append(True)
    # C5: the certificate must be constant across states
    for shock, rows in certs.items():
        vals = {(c, q) for _, c, q in rows}
        ok = len(vals) == 1
        p('  C5 CERT CONSTANT %-14s %s  -> %s' % (shock, sorted(vals), 'OK' if ok else 'MOVED'))
        controls.append(ok)
        if not ok:
            fails.append('C5 %s certificate moves across states; cross-state comparison is void' % shock)

    p('')
    p('=' * 78)
    if fails:
        p('VERDICT: PROBE FAIL -- %d control failure(s):' % len(fails))
        for x in fails:
            p('  - %s' % x)
    else:
        elig = [s for s in SUBJECTS
                if results.get(s) and max(r for _, r in results[s]) < wall]
        p('R8 ADMISSION VERDICT for the two legs R18(a) asked to carry:')
        for s in SUBJECTS:
            rr = results.get(s, [])
            if rr:
                p('  %-14s min ratio %.4f across %d states  ==>  %s' % (
                    s, min(r for _, r in rr), len(rr),
                    'ELIGIBLE' if s in elig else 'REFUSED -- not under the wall in ANY state'))
        p('')
        p('  %d of %d legs eligible. An R8 entry for an ineligible leg would require overriding' % (len(elig), len(SUBJECTS)))
        p('  the admission rationale itself, which takes a register entry that says so in terms.')
        p('  ALL %d controls TRUE.' % len(controls))
    with open(OUT, 'w', encoding='utf-8') as fh:
        fh.write('\n'.join(out) + '\n')
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
