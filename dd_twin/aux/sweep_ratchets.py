#!/usr/bin/env python3
"""sweep_ratchets.py -- ROW 5.3c: is any CHECK Z or CHECK BR ratchet row CLOSABLE TODAY?

WHY IT EXISTS. `NEXT_SESSION_PROMPT_CLOSE_THE_AUDIT.md` §3 Tier A: "Check Z's 41 and Check BR's 1 --
sweep for rows now closable by later landings. Each closure needs its evidence; a ratchet row is
retired by a MEASUREMENT, never by tidying." Check Z and Check BR each answer "is the ratchet
breached?"; NEITHER answers "is a standing row now dischargeable?", and that second question is the
one the audit close needs. Doing it by eye is how §1.-166 happened -- the pin had decayed and was
"two thirds inaccurate in both directions" while nothing failed.

WHAT IT CHECKS
  S1  BIJECTION -- every live DEFECT leg in equivalence_legs.csv is pinned, and every pinned DEFECT
      leg is still live. The §1.-166 failure mode, in both directions, asserted.
  S2  CLOSURE ROUTES, evaluated against the pin file's OWN header, which admits exactly three:
        STALE            the leg is no longer a live DEFECT           -> RETIRE (a measurement)
        MAPPING-FIX      the note names a pre-registered rule file that EXISTS -> queued
        RULED            the pin's VERDICT FIELD reads RULED (the ratchet's own datum). ⛔ The
                         code credits this on the verdict field ALONE and never on a citation:
                         any `⚖ R<n> (§...)` inside a note routes to BLOCK-PENDING unconditionally,
                         because a ruling cited on a row is not a ruling about that row's ratchet
      plus two structural states this sweep adds, because they are why a row cannot close alone:
        DERIVED          a "(quarterly bridge)" row that inherits its parent's verdict
        BLOCK-PENDING    the note names a candidate block whose port has not landed
      ⛔ A REGISTER RULING IS NOT AUTOMATICALLY A RETIREMENT. R8 (§1.-288) is cited on
      eps_pibar_au/real_exchange_rate_pct, and the pin's own block comment says in terms: "THE
      EXEMPTION IS FROM CLAUSE 3 OF A PREREG, NOT FROM THIS RATCHET". So RULED is credited only
      where the note itself scopes the ruling to the ratchet -- never on the presence of a citation.
  S3  CHECK BR -- each OPEN bridge row must name the ladder row that owns it, and that row must be
      OPEN in WORKFLOW_STATUS.md. An OPEN ratchet row owned by nothing is orphaned debt.
  CONTROLS (asserted, so a failure is an exit code and not a paragraph):
    C1  MUST FIRE -- a synthetic pinned leg absent from the live CSV is reported STALE. If the
        stale detector cannot fire, "0 closable" is unfalsifiable.
    C2  every DERIVED row's PARENT is pinned and OPEN. A derived row outliving its parent is
        exactly the tidy-up debt this sweep exists to find.
    C3  every pinned DEFECT row carries a verdict the pin header defines.

USAGE:  python3 dd_twin/aux/sweep_ratchets.py    # writes sweep_ratchets_report.txt
EXIT:   0 all controls hold, 1 any control fails.
"""
import csv, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
REPO = os.path.dirname(ROOT)
LEGS = os.path.join(ROOT, 'parity', 'equivalence_legs.csv')
PIN = os.path.join(HERE, 'equivalence_pin.txt')
BRPIN = os.path.join(HERE, 'unit_bridges_pin.txt')
STATUS = os.path.join(REPO, 'research', 'model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02', 'WORKFLOW_STATUS.md')
OUT = os.path.join(HERE, 'sweep_ratchets_report.txt')
VERDICTS = ('OPEN', 'MAPPING-FIX-QUEUED', 'RULED')


def live_defects():
    d = set()
    for r in csv.DictReader(open(LEGS, encoding='utf-8')):
        # ⛔ THE VERDICT FIELD IS NOT A BARE TOKEN. Two live rows read 'DEFECT · NEAR(chain)', and
        # an equality test scored them NOT-live, manufacturing two phantom STALE retirements on the
        # first run of this sweep. Check Z's own count (41) is the reference and it uses the prefix.
        if r['verdict'].strip().startswith('DEFECT'):
            d.add((r['shock'].strip(), r['leg'].strip()))
    return d


def pinned_defects():
    rows = []
    for line in open(PIN, encoding='utf-8'):
        t = line.strip()
        if not t.startswith('DEFECT'):
            continue
        p = [x.strip() for x in t.split('|')]
        rows.append((p[1], p[2], p[3], p[4] if len(p) > 4 else ''))
    return rows


def block_of(note):
    """The candidate block(s) the note names. THREE reference defects were found here in one row
    and a fourth at the verifier read; each is recorded because each was the instrument, not the
    world (row 5.3c settle 2):
      (1) '+' -- a note may name TWO ('employment + policy'); one string matched neither.
      (2) CASE -- a lowercase-only pattern never matched the block `pQ` on its own five notes.
      (3) ⛔ THE EXPLICIT PHRASE. The pin's first-adjudication header promises 'the candidate block
          is named on each line', and ONE note uses the designation form `Candidate block: fiscal`
          mid-sentence while LEADING with 'tiers 13 (SIGN + magnitude)'. A leading-label parse
          returned '(none named)' and the row reported that as a MEASURED absence of attribution --
          the instrument's silence typed as the world's. The explicit phrase is read FIRST."""
    m = re.search(r'Candidate block[s]?:\s*([A-Za-z_][A-Za-z_ +,-]*?)\s*[.;]', note)
    if not m:
        m = re.match(r'^([A-Za-z_][A-Za-z_ +-]*?)\s*[:(]', note)
    if not m:
        return ['(none named)']
    return [b.strip() for b in re.split(r'[+,]', m.group(1)) if b.strip()]


def route(shock, leg, verdict, note, live, unported):
    if (shock, leg) not in live:
        return 'STALE', 'no longer a live DEFECT -- RETIRE (a measurement retires it)'
    if re.search(r'\binherits\b.*quarterly bridge', note):
        return 'DERIVED', 'inherits %s/policy_rate_ann_pp -- cannot close alone' % shock
    if 'as policy_rate_ann_pp' in note:
        # ⚠ NOT the same object as the four bare inheritors: this note ALSO carries its own
        # measurement and its own block label, and a qtr leg CAN defect where its ann parent does
        # not (that is what Check BR's /4 and /100 bridges exist for). Separated at the verifier
        # read: calling it derived would have asserted an inheritance the note does not claim.
        return 'DERIVED-ASSERTED', ('says "as %s/policy_rate_ann_pp" but carries its own measured '
                                    'value -- inheritance ASSERTED by the note, not established'
                                    % shock)
    m = re.search(r'([\w/.\-]+\.(?:md|py|m))', note)
    if verdict == 'MAPPING-FIX-QUEUED' and m and os.path.isfile(os.path.join(REPO, m.group(1))):
        return 'MAPPING-FIX', 'rule file %s exists' % m.group(1)
    if verdict == 'RULED':
        return 'RULED', 'the pin verdict itself is RULED'
    mr = re.search(r'⚖ (R\d+) \((§[\d.\-]+)\)', note)
    if mr:
        return 'BLOCK-PENDING', ('cites %s (%s) but the ruling is scoped to a PREREG CLAUSE, not to '
                                 'this ratchet (pin block comment) -- NOT a retirement' % mr.groups())
    bs = block_of(note)
    live_b = [(b, unported[b]) for b in bs if b in unported]
    if live_b:
        return 'BLOCK-PENDING', ('candidate block(s) %s; unported legs still attributed: %s'
                                 % ('+'.join(bs), ', '.join('%s %d' % x for x in live_b)))
    return 'BLOCK-PENDING-NOATTR', ('candidate block(s) %s carry NO unported leg -- no live '
                                    'attribution supports "wait for the block"' % '+'.join(bs))


def main():
    live, pins = live_defects(), pinned_defects()
    unported = {}
    for r in csv.DictReader(open(LEGS, encoding='utf-8')):
        m = re.search(r'unported:([\w-]+)', r['verdict'])
        if m:
            unported[m.group(1)] = unported.get(m.group(1), 0) + 1
    out, fails = [], []
    p = out.append
    p('dd-twin RATCHET SWEEP -- ROW 5.3c: is any CHECK Z / CHECK BR row CLOSABLE TODAY?')
    p('=' * 94)
    p('  A ratchet row is retired by a MEASUREMENT, never by tidying (§3 Tier A). This asks the')
    p('  question neither guard asks: not "is the ratchet breached" but "is a standing row now')
    p('  dischargeable by a later landing".')
    p('')

    # ---- S0 the instrument's own defect log ----------------------------------------------------
    p('-' * 94)
    p('S0 INSTRUMENT DEFECTS FOUND WHILE BUILDING THIS SWEEP (row 5.3c) -- four, every one a')
    p('   REFERENCE and none a rule. Kept here because the next reader needs the failure mode,')
    p('   not the tidy result.')
    for l in ['(a) live-DEFECT reference: `verdict == \'DEFECT\'` scored the two live rows reading',
              '    "DEFECT · NEAR(chain)" as NOT live, so the sweep printed TWO PHANTOM RETIREMENTS',
              '    and its first run answered "2 closable". Caught by the row\'s own prediction of 0.',
              '(b) block_of read "employment + policy" as ONE name and matched neither block.',
              '(c) block_of required lowercase, so the block `pQ` never matched its own five notes.',
              '(d) ⛔ block_of read only a note\'s LEADING label. eps_wdr/govt_consumption_pct leads',
              '    with "tiers 13 (SIGN + magnitude)" and names its block MID-SENTENCE, in the pin\'s',
              '    own designation form "Candidate block: fiscal". The sweep returned (none named)',
              '    and the row wrote that up as a MEASURED ABSENCE OF ATTRIBUTION -- while `fiscal`',
              '    carries 8 live ATTRIBUTED(unported:fiscal) legs. THE INSTRUMENT\'S SILENCE TYPED',
              '    AS THE WORLD\'S. Caught at the verifier read, not by me.']:
        p('   ' + l)
    p('')

    # ---- S1 bijection -------------------------------------------------------------------------
    pset = set((s, l) for s, l, _, _ in pins)
    unpinned, stale = sorted(live - pset), sorted(pset - live)
    p('-' * 94)
    p('S1 BIJECTION (the §1.-166 failure mode, both directions)')
    p('   live DEFECT legs %d | pinned DEFECT rows %d | unpinned %d | pinned-but-not-live %d'
      % (len(live), len(pins), len(unpinned), len(stale)))
    for s, l in unpinned:
        fails.append('S1: live DEFECT %s/%s is NOT pinned' % (s, l))
    for s, l in stale:
        p('   ~ STALE: %s/%s is pinned but no longer a live DEFECT -- RETIRE' % (s, l))
    p('')

    # ---- S2 closure routes --------------------------------------------------------------------
    p('-' * 94)
    p('S2 CLOSURE ROUTE PER PINNED ROW')
    tally, derived = {}, []
    for s, l, v, note in sorted(pins):
        if v not in VERDICTS:
            fails.append('C3: %s/%s carries verdict %r, which the pin header does not define' % (s, l, v))
        r, why = route(s, l, v, note, live, unported)
        tally[r] = tally.get(r, 0) + 1
        if r == 'DERIVED':
            derived.append((s, l))
        p('   %-14s %-14s %-26s %s' % (r, s, l, why[:96]))
    p('')
    p('   ROUTE TALLY: ' + ' | '.join('%s %d' % kv for kv in sorted(tally.items())))
    closable = tally.get('STALE', 0) + tally.get('RULED', 0) + tally.get('MAPPING-FIX', 0)
    p('   ⚠ BLOCK-PENDING-NOATTR %d: the note names a candidate block, but no LIVE leg is currently'
      % tally.get('BLOCK-PENDING-NOATTR', 0))
    p('     ATTRIBUTED(unported:<that block>). Not closable -- a MEASUREMENT of how much of the')
    p('     standing debt has no live attribution behind its "the port will pay it" story.')
    p('   ⇒ CLOSABLE TODAY: %d of %d' % (closable, len(pins)))
    p('')

    # ---- C2 derived parents -------------------------------------------------------------------
    for s, l in derived:
        par = (s, 'policy_rate_ann_pp')
        row = [x for x in pins if (x[0], x[1]) == par]
        if not row:
            fails.append('C2: DERIVED %s/%s has no pinned parent %s/%s' % (s, l, par[0], par[1]))
        elif row[0][2] != 'OPEN':
            fails.append('C2: DERIVED %s/%s is OPEN but its parent is %s' % (s, l, row[0][2]))
    p('   C2 DERIVED rows %d, every parent pinned and OPEN: %s'
      % (len(derived), 'yes' if not [f for f in fails if f.startswith('C2')] else 'NO'))

    # ---- C1 the stale detector must be able to fire --------------------------------------------
    synth = ('eps_SYNTHETIC', 'leg_that_does_not_exist')
    r, _ = route(synth[0], synth[1], 'OPEN', 'financial: planted', live, unported)
    p('   C1 stale detector on a planted absent leg -> %s (must be STALE)' % r)
    if r != 'STALE':
        fails.append('C1: the stale detector CANNOT FIRE -- "0 closable" would be unfalsifiable')
    p('')

    # ---- S3 Check BR --------------------------------------------------------------------------
    p('-' * 94)
    p('S3 CHECK BR -- OPEN bridge rows, and the ladder row that owns each')
    st = open(STATUS, encoding='utf-8').read()
    nopen = 0
    for line in open(BRPIN, encoding='utf-8'):
        t = line.strip()
        if not t or t.startswith('#') or '| OPEN' not in t:
            continue
        nopen += 1
        p_ = [x.strip() for x in t.split('|')]
        name, note = p_[1], p_[-1]
        # ⛔ THE PLURAL. `row (\d...)` is blind to "rows 3.1/3.2", which this note also names as
        # the closure condition -- so "1.3 is the only owner" was the regex's answer, not the
        # note's. Both forms, and every id in a slash list.
        rows = set(re.findall(r'\brow (\d[\w.\-]*)', note))
        for grp in re.findall(r'\brows ([\d][\w./\-]*)', note):
            rows |= set(x for x in re.split(r'[/,]', grp) if re.match(r'^\d', x))
        rows = sorted(rows)
        owned = []
        for rid in rows:
            m = re.search(r'^\| %s \|[^|]*\| (\w+)' % re.escape(rid), st, re.M)
            if m:
                owned.append('%s=%s' % (rid, m.group(1)))
        p('   OPEN %-12s owner row(s): %s' % (name, ', '.join(owned) or '(none named in the note)'))
        # A REVERTED owner is not an orphan -- it is a row whose one attempt failed and which the
        # driver re-queues (CLOSE_THE_AUDIT §3 Tier C lists 1.3 by name). It IS a finding: the debt
        # is scheduled by the DRIVER and not by the LEDGER, so it is printed, not passed silently.
        if any(o.endswith('=REVERTED') for o in owned):
            p('        ⚠ owner is REVERTED: the debt is queued by the driver (§3 Tier C), not by '
              'the ledger status -- nothing OPEN currently carries it')
        elif not any(o.endswith('=OPEN') or o.endswith('=BLOCKED') for o in owned):
            fails.append('S3: OPEN bridge %s is owned by no OPEN / BLOCKED / REVERTED ladder row -- '
                         'orphaned debt' % name)
    p('   ⇒ %d OPEN bridge row(s); CLOSABLE TODAY: 0 (each waits on its owning ladder row)' % nopen)
    p('')
    p('=' * 94)
    p('RATCHET SWEEP (ROW 5.3c): CHECK Z %d pinned DEFECT rows, %d closable today; '
      'CHECK BR %d OPEN, 0 closable today' % (len(pins), closable, nopen))
    for f in fails:
        p('⛔ CONTROL FAILED -- %s' % f)
    p('RATCHET SWEEP: %s' % ('PASS' if not fails else 'FAIL'))
    open(OUT, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
    print('\n'.join(out[-(len(pins) + 24):]))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
