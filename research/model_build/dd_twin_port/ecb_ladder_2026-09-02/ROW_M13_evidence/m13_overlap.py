"""m13_overlap.py -- ROW M13 (research/model_build/dd_twin_port/lean/ROW_M13.md): DO ROWS 3.7 AND 3.8C MOVE THE SAME LEGS IN OPPOSITE
DIRECTIONS? A measurement from ARCHIVED artefacts only -- no MATLAB, no battery, no model change, nothing applied.

WHY. Row 3.7 (§1.-396) reverted on an argmax flip of `eps_tot_perm/unemployment_{gap,rate}_pp`, two legs whose HEAD
verdict is ATTRIBUTED(unported:employment). Row 3.8C (§1.-369, R24) reverted on five legs, TWO of which are the RER
legs 3.7 repairs (`eps_pop_bar/RER`, `eps_ustar/RER`). That is the whole re-ordering question: does the employment
host repair what the FEER leg breaks, and does the FEER leg repair what the employment host breaks?

⛔ SCOPE, AND IT IS THE POINT OF THE ROW RATHER THAN A CAVEAT. This compares TWO SEPARATE BUILDS measured against
THE SAME BASE. It does NOT measure the joint build: the two rows' leg moves are not additive, because each changes
the path every other equation reads (row 3.1's suppressed-channel trap, §1.-367, and the "disjoint routes" over-claim
the verifier struck at §1.-369). What it CAN establish is whether the two rows' kill sets OVERLAP or are disjoint,
and the SIGN and SIZE of each row's move on the other's killed legs -- which is what decides whether a joint build is
worth a principal's authorisation, not whether it would pass.

SOURCES (all committed, none regenerated):
  HEAD   auspac/parity/biphasic_legs.csv                                    (git show HEAD:...)
  3.8C   research/model_build/dd_twin_port/ecb_ladder_2026-09-02/L55A_evidence/biphasic_legs.csv      (battery L55A, ABORTED at the PF leg)
  3.7    research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_3_7_evidence/dryrun_clause3/biphasic_legs.csv   (dry run, no battery)
CONTROL C1: the three files carry the same leg set and the same `cert` column -- else the comparison is across
different objects. CONTROL C2: the kill sets are NOT re-derived here -- they are read from the SHIPPED scorer
(`clause3_scan.py --pre <head csv> --post <side csv>`, outputs `scan_head_to_3_8C.txt` / `scan_head_to_3_7.txt`),
because a hand-rolled classifier would miss the knife-edge floor, TOWARD improvements, already-0 INVERTED legs,
R14(ii), the R8 block and the argmax whitelist. ⚠ Today's scorer is STRICTER than the one 3.8C ran against
(R26/R14(ii) at DR1 §1.-385, R28, the §1.-321 argmax rule), so re-scoring 3.8C's archived CSV gives MORE kills
than its row records -- recorded here, never re-adjudicated: 3.8C is already REVERTED and the clauses apply forward.
Run from the repo root.
"""
import csv, subprocess, sys

HEADCSV = subprocess.run(['git', 'show', 'HEAD:auspac/parity/biphasic_legs.csv'], capture_output=True, text=True).stdout
P38 = open('research/model_build/dd_twin_port/ecb_ladder_2026-09-02/L55A_evidence/biphasic_legs.csv', encoding='utf-8').read()
P37 = open('research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_3_7_evidence/dryrun_clause3/biphasic_legs.csv', encoding='utf-8').read()


def rows(txt):
    return {(r['shock'], r['leg']): r for r in csv.DictReader(txt.splitlines())}


H, C38, C37 = rows(HEADCSV), rows(P38), rows(P37)
# ---- C1: same objects on all three sides
assert set(H) == set(C38) == set(C37), 'C1: leg sets differ'
cert_bad = [k for k in H if not (H[k]['cert'] == C38[k]['cert'] == C37[k]['cert'])]
assert not cert_bad, 'C1: cert column differs on %d legs, e.g. %r' % (len(cert_bad), cert_bad[:3])
print('C1 PASS: %d legs, identical cert column on all three sides (HEAD / 3.8C L55A / 3.7 dry run)' % len(H))


def f(x):
    try:
        return float(x)
    except (TypeError, ValueError):
        return float('nan')


def t1b(r):
    return (r['t1b_sign_ok'] or '').strip()


def same_sign(a, b):
    return (a > 0) == (b > 0)


def scanned_kills(path):
    """the kill set AS THE SHIPPED SCORER PRINTS IT (auspac/aux/clause3_scan.py, run against the same two CSVs).
    ⛔ NEVER re-implemented here: the scorer carries the qualifications a hand-rolled version would miss -- the
    knife-edge floor, TOWARD improvements, already-0 INVERTED legs, R14(ii), the R8 block and the argmax whitelist.
    Row 3.1's own lesson (§1.-367) is that a second scorer is a second answer."""
    line = [l for l in open(path, encoding='utf-8') if l.startswith('CLAUSE 3:')]
    assert len(line) == 1, 'no single CLAUSE 3 line in %s' % path
    txt = line[0].split(':', 1)[1].strip()
    if txt.startswith('PASS'):
        return set(), txt
    legs = txt.split(':', 1)[1] if ':' in txt else ''
    out = set()
    for item in legs.split(','):
        item = item.strip()
        if '/' in item:
            sh, lg = item.split('/', 1)
            out.add((sh.strip(), lg.strip()))
    return out, txt


K38, S38 = scanned_kills('research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_M13_evidence/scan_head_to_3_8C.txt')
K37, S37 = scanned_kills('research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_M13_evidence/scan_head_to_3_7.txt')
print('\nKILL SETS, from the SHIPPED scorer on these same CSVs (C2):')
print('  HEAD -> 3.8C : %s' % S38)
print('  HEAD -> 3.7  : %s' % S37)
assert K38 and K37, 'C2: a side scored no kill -- the comparison has nothing to overlap'

print('\nOVERLAP OF THE TWO KILL SETS: %s' % (sorted(K38 & K37) or 'EMPTY -- the two rows are killed by DIFFERENT legs'))


def show(title, legs):
    print('\n%s' % title)
    print('  %-13s %-24s %9s   %-21s %-21s %-21s %s'
          % ('shock', 'leg', 'cert', 'HEAD @certQ/argmax', '3.8C (L55A)', '3.7 (dry run)', 't1b H->3.8C->3.7'))
    for k in sorted(legs):
        h, s8, s7 = H[k], C38[k], C37[k]
        print('  %-13s %-24s %+9.5f   %+10.5f/%+10.5f  %+10.5f/%+10.5f  %+10.5f/%+10.5f   t1b %s->%s->%s'
              % (k[0], k[1], f(h['cert']), f(h['auspac_at_cert_peak']), f(h['reported']),
                 f(s8['auspac_at_cert_peak']), f(s8['reported']), f(s7['auspac_at_cert_peak']), f(s7['reported']),
                 t1b(h) or '-', t1b(s8) or '-', t1b(s7) or '-'))


show("WHAT 3.8C BREAKS, AND WHAT 3.7 DOES TO THE SAME LEGS:", K38)
show("WHAT 3.7 BREAKS, AND WHAT 3.8C DOES TO THE SAME LEGS:", K37)

# ---- the two questions, answered leg by leg on SIGN only (the scored object), never on additivity
print('\nTHE TWO QUESTIONS (sign at the certified quarter / argmax, per leg; NOT a joint-build claim):')
for label, legs, other, oname in (('3.8C-killed legs under 3.7', K38, C37, '3.7'),
                                  ('3.7-killed legs under 3.8C', K37, C38, '3.8C')):
    good = bad = 0
    for k in sorted(legs):
        h, o = H[k], other[k]
        c = f(h['cert'])
        oc = f(o['auspac_at_cert_peak']) if t1b(h) == '1' else f(o['reported'])
        keeps = oc == oc and c == c and oc != 0 and same_sign(oc, c)
        good += keeps
        bad += not keeps
        print('   %-13s %-24s under %-5s keeps the certified sign: %s' % (k[0], k[1], oname, 'YES' if keeps else 'no'))
    print('   => %s: %d of %d legs keep the certified sign under %s' % (label, good, good + bad, oname))
print('\n⛔ NOT MEASURED HERE, AND NOT CLAIMABLE FROM IT: what a JOINT 3.7+3.8C build would score. Each row\'s move is')
print('   conditional on the other being absent; a leg that keeps its sign under each row separately can still flip')
print('   under both, and vice versa. Only a joint build measures that, and 3.8C\'s built state was never committed.')
sys.exit(0)
