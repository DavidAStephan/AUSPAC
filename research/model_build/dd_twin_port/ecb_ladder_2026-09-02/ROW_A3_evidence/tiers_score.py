"""tiers_score.py -- ROW A3: WHAT A MAGNITUDE-AWARE CLAUSE-2 RATCHET WOULD HAVE SCORED.

A(iii) (§1.-398, FILED, the principal's) was motivated by `tiers_missed` FALLING 3587 -> 3251 under row
3.7 while the count ratchet ROSE. This scores every historical revert attempt that has a committed
(pre, post) `equivalence_legs.csv` pair, under FOUR candidate clause-2 ratchets, and reports which
verdicts would change.

⛔ THE CENTRAL INSTRUMENT FINDING, ESTABLISHED HERE RATHER THAN ASSERTED. `tiers_missed` is NOT a
magnitude and NOT a count: `equivalence_battery.m:187-191` builds it by CONCATENATING tier IDs --
'1' if the sign misses, '2' if |dq| > DQ_CERT, '3' if |lr| > LX_CERT -- and every other reader treats
it as a CHARACTER SET (`any(need=='1')`). So a leg missing all three tiers contributes 123 and a leg
missing magnitude alone contributes 3. Summing it is arithmetic over labels, and P1 proves the
positional decode exactly.

NOTHING IS TYPED THAT CAN BE READ. The RECORDED clause-2 pairs every attempt must reproduce (control
C2) are PARSED out of `dd_twin/aux/revert_replay_report.txt`, never re-keyed; so are each attempt's
counted clauses and the per-row states. The tier thresholds are irrelevant here because the tier
decision is already encoded in the committed `tiers_missed` field.

USAGE:  python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_A3_evidence/tiers_score.py     (from the repo root)
EXIT:   0 if every control passes, 1 otherwise.
"""
import csv, io, math, os, re, subprocess, sys

E = 'research/model_build/dd_twin_port/ecb_ladder_2026-09-02/'
EQREL = 'dd_twin/parity/equivalence_legs.csv'
REPORT = 'dd_twin/aux/revert_replay_report.txt'

# (tag, ledger rows) -> (pre, post). IDENTICAL to revert_replay.py's EQV, which is the precedent.
EQV = {
    'L31C': (E + 'equivalence_legs_BEFORE_3_1.csv', E + 'equivalence_legs_AFTER_3_1_L31C.csv'),
    'L34A': (E + 'equivalence_legs_BEFORE_3_1_3_2.csv', E + 'L34A_reports/equivalence_legs_L34A.csv'),
    'L35B': (E + 'equivalence_legs_BEFORE_3_1_3_2_3_3.csv', E + 'L35B_reports/equivalence_legs_L35B.csv'),
    'L54A': ('git:70f08062^', E + 'L54A_evidence/parity/equivalence_legs.csv'),
    'L55A': ('git:da0719e0^', E + 'L55A_evidence/equivalence_legs.csv'),
    'L26A': (E + 'equivalence_legs_BEFORE_2_5.csv', E + 'equivalence_legs_AFTER_2_5_L26A.csv'),
}
ORDER = ['L31C', 'L34A', 'L35B', 'L54A', 'L55A', 'L26A']
# Attempts with NO scored csv -- named so they are visibly UNSCORED rather than silently absent.
NOCSV = {'L14A': '1.4', 'L38D': '4b-M6'}
# Post-T2.1 reverts, scored as CONTEXT (they are not in T2.1's historical set).
CONTEXT = [('3.7 (L67A)', 'dd_twin/parity/equivalence_legs.csv',
            E + 'ROW_3_7_evidence/dryrun_clause3/equivalence_legs.csv'),
           ('3.2b (L67A)', 'dd_twin/parity/equivalence_legs.csv',
            E + 'ROW_3_2b_evidence/dryrun/equivalence_legs.csv'),
           ('B2 (L65B)', 'dd_twin/parity/equivalence_legs.csv',
            E + 'ROW_B2_evidence/dryrun/equivalence_legs.csv')]

out = []
P = out.append


def text_of(src, rel=EQREL):
    if src.startswith('git:'):
        r = subprocess.run(['git', 'show', '%s:%s' % (src[4:], rel)], capture_output=True, text=True)
        assert r.returncode == 0, 'cannot read %s' % src
        return r.stdout
    return open(src, encoding='utf-8').read()


def rows(text):
    return {(r['shock'], r['leg']): r for r in csv.DictReader(io.StringIO(text))}


def isgap(v):
    return v.startswith('DEFECT') or 'unported' in v


def code(r):
    c = (r['tiers_missed'] or '').strip()
    return '' if c in ('', 'NaN') else c


def lr(r):
    try:
        v = float(r['lr'])
        return v if math.isfinite(v) else None
    except (TypeError, ValueError):
        return None


def stats(R):
    """Every candidate clause-2 statistic, from ONE pass over a vintage."""
    gap = [r for k, r in R.items() if isgap(r['verdict'])]
    return dict(
        TOTALGAP=len(gap),
        INSIDE=sum(r['verdict'].startswith('INSIDE') for r in R.values()),
        SUMINT=sum(int(code(r)) for r in R.values() if code(r)),          # A(iii) as filed
        SUMLEN=sum(len(code(r)) for r in R.values() if code(r)),          # C3's rival decode
        T1=sum('1' in code(r) for r in R.values()),
        T2=sum('2' in code(r) for r in R.values()),
        T3=sum('3' in code(r) for r in R.values()),
        NOLR=sum(1 for r in gap if lr(r) is None),
    )


def paired_absLR(O, N):
    """Sum |lr| over legs finite on BOTH sides -- unpaired sums would move with MEMBERSHIP, which is
    the very confound this metric is offered to avoid. Returns (pre, post, n_paired, n_dropped)."""
    both = [k for k in (set(O) & set(N)) if lr(O[k]) is not None and lr(N[k]) is not None]
    drop = len(set(O) & set(N)) - len(both)
    return (sum(abs(lr(O[k])) for k in both), sum(abs(lr(N[k])) for k in both), len(both), drop)


# ---------------------------------------------------------------- the record, PARSED not typed
rep = open(REPORT, encoding='utf-8').read()
RECORDED, COUNTED, ROWSTATE, NAMING, RECONLY = {}, {}, {}, {}, {}
for m in re.finditer(r'^== (\S+).*?(?=^== |\Z)', rep, re.S | re.M):
    tag, body = m.group(1), m.group(0)
    c2 = re.search(r'clause 2: TOTALGAP (\d+) -> (\d+) ; INSIDE (\d+) -> (\d+)', body)
    if c2:
        RECORDED[tag] = tuple(int(x) for x in c2.groups())
    cc = re.search(r'=> (STILL REVERTS|EXONERATED|UNDETERMINED)(?: -- counted: (.*))?$', body, re.M)
    if cc:
        COUNTED[tag] = (cc.group(1), cc.group(2) or '')
    # ⭐⭐⭐ WHICH HALF OF CLAUSE 2 TRIPPED -- and this is the row's whole answer. Clause 2 has TWO
    # halves: a COUNT half (TOTALGAP rose / INSIDE fell) and a CHECK-Z NAMING half (a new finding the
    # row's own record does not NAME). A magnitude-aware ratchet can only replace the COUNT half.
    # ⛔ THE FIRST VERSION OF THIS PARSER HUNTED revert_replay's INTERNAL phrase "Check Z grew
    # UNADJUDICATED", WHICH THE REPORT NEVER PRINTS. It would have scored L54A's NAMING trip as a
    # COUNT trip and MANUFACTURED AN EXONERATION -- the one outcome this row must not invent. The
    # report prints the naming half PER LEG as "NAMED NOWHERE in the row's record", and prints the
    # count movement as "clause 2 (RECORDED, NOT COUNTED)". Read what the artefact prints.
    NAMING[tag] = re.findall(r'^   clause 2 (\S+)/(\S+) \[[^\]]*\] : ⛔ NAMED NOWHERE', body, re.M)
    RECONLY[tag] = bool(re.search(r'clause 2 \(RECORDED, NOT COUNTED\)', body))
for m in re.finditer(r'^   (\S+)\s+(L\S+)\s+(STILL REVERTS|EXONERATED|UNDETERMINED)(?: -- (.*))?$', rep, re.M):
    ROWSTATE[m.group(1)] = (m.group(2), m.group(3), m.group(4) or '')

P('ROW A3 -- A MAGNITUDE-AWARE CLAUSE-2 RATCHET, SCORED ON THE HISTORICAL SET. GENERATED; never hand-edited.')
P('Recorded pairs, counted clauses and row states are PARSED from %s.' % REPORT)
P('')

# ---------------------------------------------------------------- P1 the decode identity
HEAD = rows(text_of(EQREL))
from collections import Counter
cnt = Counter(code(r) for r in HEAD.values() if code(r))
terms = ' + '.join('%d*%s' % (n, c) for c, n in sorted(cnt.items(), key=lambda kv: -int(kv[0])))
lhs = sum(int(c) * n for c, n in cnt.items())
rhs = stats(HEAD)['SUMINT']
p1 = (lhs == rhs == 3587)
P('P1 DECODE IDENTITY at HEAD: %s = %d ; SUMINT = %d ; == 3587 : %s'
  % (terms, lhs, rhs, 'PASS' if p1 else 'FAIL'))
P('   distinct codes: %s  (a SET of tier ids rendered as digits, not a count or a magnitude)'
  % ', '.join('%s x%d' % (c, n) for c, n in sorted(cnt.items())))
P('   => a leg missing tiers {1,2,3} contributes 123; one missing {3} alone contributes 3.')
P('')

# ---------------------------------------------------------------- C1 comparability
base = set(HEAD)
c1bad = []
allsrc = [('HEAD', EQREL)] + [(t + ' ' + s, p) for t in ORDER for s, p in zip(('pre', 'post'), EQV[t])] \
         + [(t, p) for t, _, p in CONTEXT]
for tag, p in allsrc:
    k = set(rows(text_of(p)))
    if k != base:
        c1bad.append((tag, len(k - base), len(base - k)))
P('C1 COMPARABILITY: %d endpoint(s) checked against HEAD\'s %d (shock,leg) keys -- %s'
  % (len(allsrc), len(base), 'ALL IDENTICAL' if not c1bad else 'DIFFER: %s' % c1bad))
P('')

# ---------------------------------------------------------------- the table
P('== PER ATTEMPT. "filed" = SUM of int(tiers_missed), the A(iii) statistic. "|lr|" is PAIRED.')
P('%-6s %-14s %-12s %-14s %-13s %-19s %s' % ('tag', 'TOTALGAP', 'INSIDE', 'filed SUMINT',
                                             'tier1 legs', 'paired sum|lr|', 'no-lr gap legs'))
c2bad, table = [], {}
for tag in ORDER:
    O, N = rows(text_of(EQV[tag][0])), rows(text_of(EQV[tag][1]))
    a, b = stats(O), stats(N)
    lo, ln_, npair, ndrop = paired_absLR(O, N)
    table[tag] = (a, b, lo, ln_, npair, ndrop, O, N)
    rec = RECORDED.get(tag)
    got = (a['TOTALGAP'], b['TOTALGAP'], a['INSIDE'], b['INSIDE'])
    if rec != got:
        c2bad.append((tag, rec, got))
    P('%-6s %-14s %-12s %-14s %-13s %-19s %s'
      % (tag, '%d -> %d' % (a['TOTALGAP'], b['TOTALGAP']), '%d -> %d' % (a['INSIDE'], b['INSIDE']),
         '%d -> %d' % (a['SUMINT'], b['SUMINT']), '%d -> %d' % (a['T1'], b['T1']),
         '%.3f -> %.3f' % (lo, ln_), '%d -> %d (paired %d, dropped %d)' % (a['NOLR'], b['NOLR'], npair, ndrop)))
P('')
P('C2 REPRODUCE THE RECORD: %s' % ('ALL %d attempts match the recorded TOTALGAP/INSIDE' % len(ORDER)
                                   if not c2bad else 'MISMATCH %s  => STOP' % c2bad))
for tag, r in sorted(NOCSV.items()):
    P('   %-5s (row %-6s) NO SCORED CSV -- cannot be scored by ANY clause-2 ratchet, magnitude or count'
      % (tag, r))
P('')

# ---------------------------------------------------------------- the four ratchets
P('== WOULD CLAUSE 2 TRIP? four candidate ratchets, each stated as its own rule')
P('   R_count  (status quo, counts) : TOTALGAP rose OR INSIDE fell')
P('   R_sum    (A(iii) as filed)    : SUM int(tiers_missed) rose')
P('   R_tier1  (membership)         : the number of legs MISSING TIER 1 rose')
P('   R_mag    (true magnitude)     : paired SUM |lr| rose')
P('%-6s %-9s %-9s %-9s %-9s %s' % ('tag', 'R_count', 'R_sum', 'R_tier1', 'R_mag', 'agree?'))
trips = {}
for tag in ORDER:
    a, b, lo, ln_, _, _, _, _ = table[tag]
    t = dict(R_count=(b['TOTALGAP'] > a['TOTALGAP'] or b['INSIDE'] < a['INSIDE']),
             R_sum=b['SUMINT'] > a['SUMINT'],
             R_tier1=b['T1'] > a['T1'],
             R_mag=ln_ > lo + 1e-12)
    trips[tag] = t
    P('%-6s %-9s %-9s %-9s %-9s %s' % (tag, t['R_count'], t['R_sum'], t['R_tier1'], t['R_mag'],
                                       'ALL AGREE' if len(set(t.values())) == 1 else 'DISAGREE'))
P('')

# ---------------------------------------------------------------- C3 the negative control
P('== C3 NEGATIVE CONTROL, MUST BE SEEN TO FAIL: decode the field as a COUNT (len(code)) instead')
dis = []
for tag in ORDER:
    a, b, *_ = table[tag]
    dint, dlen = b['SUMINT'] - a['SUMINT'], b['SUMLEN'] - a['SUMLEN']
    same = (dint > 0) == (dlen > 0)
    if not same:
        dis.append(tag)
    P('   %-6s d(SUM int) %+6d   d(SUM len) %+4d   same sign: %s' % (tag, dint, dlen, same))
c3 = bool(dis)
P('   C3: %s -- the two decodings disagree in sign on %s'
  % ('PASS' if c3 else 'FAIL (the category-error claim would be EMPTY)', ', '.join(dis) or 'nothing'))
P('')

# ---------------------------------------------------------------- P4 the mechanism, named legs
P('== P4 MECHANISM, where the filed sum FELL while the counts WORSENED: the legs that drive it')
for tag in ORDER:
    a, b, *_rest = table[tag]
    O, N = table[tag][6], table[tag][7]
    if not (b['SUMINT'] < a['SUMINT'] and trips[tag]['R_count']):
        continue
    P('   %s: SUMINT %d -> %d (%+d) while R_count TRIPS (TOTALGAP %d->%d, INSIDE %d->%d)'
      % (tag, a['SUMINT'], b['SUMINT'], b['SUMINT'] - a['SUMINT'], a['TOTALGAP'], b['TOTALGAP'],
         a['INSIDE'], b['INSIDE']))
    deltas = []
    for k in sorted(set(O) & set(N)):
        co, cn = code(O[k]), code(N[k])
        if co != cn:
            deltas.append((int(cn or 0) - int(co or 0), k, co or '-', cn or '-'))
    for d, k, co, cn in sorted(deltas)[:8]:
        P('       %+5d  %-13s %-28s code %s -> %s' % (d, k[0], k[1], co, cn))
    P('       (%d legs changed code; the %d largest falls are shown)' % (len(deltas), min(8, len(deltas))))
P('')

# ---------------------------------------------------------------- P2/P5 the row-level answer
P('== P2/P5 ROW LEVEL: which verdicts would a magnitude-aware clause 2 change?')
P('   A row can only change if clause 2 is its ONLY counted trip. Counted clauses are the record\'s.')
changed = []
for row, (tag, state, why) in sorted(ROWSTATE.items()):
    cl = re.findall(r'clause (\S+)', why)
    only2 = (cl == ['2'])
    unnamed = NAMING.get(tag) or []
    if not only2:
        note = 'another clause counts (%s) -- clause 2 is not decisive here' % (', '.join(cl) or 'none')
    elif unnamed:
        note = ('clause 2 tripped on its CHECK-Z **NAMING** half -- %d leg(s) NAMED NOWHERE in the '
                'row\'s record (%s). A magnitude ratchet replaces the COUNT half, so it CANNOT clear '
                'this%s' % (len(unnamed), ', '.join('%s/%s' % u for u in unnamed),
                            ' (the count movement is logged RECORDED, NOT COUNTED)' if RECONLY.get(tag) else ''))
    else:
        t = trips.get(tag, {})
        note = ('clause 2 tripped on the COUNT half -- a magnitude ratchet COULD replace it ; '
                'R_sum %s, R_tier1 %s, R_mag %s' % (t.get('R_sum'), t.get('R_tier1'), t.get('R_mag')))
        if t and not any((t['R_sum'], t['R_tier1'], t['R_mag'])):
            changed.append(row)
    P('   %-6s %-5s %-14s only-clause-2: %-5s %s' % (row, tag, state, only2, note))
P('')
P('   => ROWS WHOSE VERDICT A MAGNITUDE-AWARE CLAUSE 2 WOULD CHANGE: %s'
  % (', '.join(changed) if changed else 'NONE'))
P('')

# ---------------------------------------------------------------- context rows
P('== CONTEXT: the three post-T2.1 reverts (NOT in T2.1\'s historical set), pre = HEAD')
for tag, pre, post in CONTEXT:
    O, N = rows(text_of(pre)), rows(text_of(post))
    a, b = stats(O), stats(N)
    lo, ln_, npair, ndrop = paired_absLR(O, N)
    P('   %-12s TOTALGAP %d->%d  INSIDE %d->%d  SUMINT %d->%d  tier1 %d->%d  paired sum|lr| %.3f->%.3f'
      % (tag, a['TOTALGAP'], b['TOTALGAP'], a['INSIDE'], b['INSIDE'], a['SUMINT'], b['SUMINT'],
         a['T1'], b['T1'], lo, ln_))
P('')

# ---------------------------------------------------------------- C4 the blind spot
P('== C4 THE BLIND SPOT, PRINTED RATHER THAN AVERAGED OVER')
P('   `m.lr = NaN` whenever the sign misses (equivalence_battery.m:186), so R_mag is UNDEFINED on every')
P('   TIER-1 leg -- the most serious class. Per attempt, gap legs with no finite lr are in the table above.')
hs = stats(HEAD)
P('   At HEAD: %d gap legs, %d of them with NO finite lr (%.0f %%).'
  % (hs['TOTALGAP'], hs['NOLR'], 100.0 * hs['NOLR'] / hs['TOTALGAP']))
P('')

ok = p1 and not c1bad and not c2bad and c3
P('CONTROLS: P1 %s ; C1 %s ; C2 %s ; C3 %s' % ('PASS' if p1 else 'FAIL', 'PASS' if not c1bad else 'FAIL',
                                               'PASS' if not c2bad else 'FAIL', 'PASS' if c3 else 'FAIL'))
P('TIERS SCORE: %s' % ('PASS' if ok else 'FAIL'))
print('\n'.join(out))
sys.exit(0 if ok else 1)
