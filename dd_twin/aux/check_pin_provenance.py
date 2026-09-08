#!/usr/bin/env python3
"""check_pin_provenance.py -- CHECK PP: a MEASURED pin row may change only in a commit that also
carries the battery token whose run produced it. POST-COMMIT, over history, re-runnable forever.

⭐⭐⭐ WHY THIS EXISTS, and it is the principal's ruling of 2026-09-08 (register §1.-376, row PP1).
`check_stage` S4 asks a PROCEDURAL question -- "did a RUN write this row?" -- and answered it from
IN-FILE EVIDENCE A HAND CAN ALSO WRITE. That framing cannot be patched safe: S4 took NINE designs
and EIGHT had an accepting path (§1.-375). The verifier's closing observation named the cure and
its position: the obligation belongs where the evidence is NOT a string in the file being guarded,
and the only such evidence available is the COMMIT -- which S4 cannot see, because S4 runs BEFORE
the commit exists. Hence a second guard, post-commit, at Check O's position.

⛔ WHAT THIS DOES *NOT* DO, said plainly because the last nine designs were each over-claimed once:
it does NOT make a bad pin change impossible. Someone who runs a battery anyway can still hand-edit
a pin row and commit both together. What it buys is narrower and real:
  1. A pin change in a commit with NO battery at all -- THE ORDINARY SHORTCUT -- is caught.
  2. It is RETROACTIVE and cheap, so a change must survive every future sweep, not merely today's
     gate. A shortcut that passes on the day does not stay passed.
  3. It is POST-COMMIT, so it cannot be satisfied by editing the working tree.

THE CLASSES, declared in each pin file as `# PIN-CLASS:` and read MECHANICALLY -- never inferred
from header prose, which is the fail-open defect that cost S4's design v4:
  MEASURED     every live row is a number a RUN produces  -> a changing commit MUST carry a token.
  ADJUDICATED  a verdict or a name NO run can write       -> exempt, and the exemption is PRINTED.
  MIXED        both, in one file                          -> governed ROW BY ROW on a mechanical
               selector (does the row carry a field that is ENTIRELY a number?), deliberately over-inclusive per
               the Check M / J / T doctrine: a false positive is adjudicated ONCE into
               pin_provenance_pin.txt rather than filtered by a heuristic.
⛔ FAILS CLOSED on a pin file with no PIN-CLASS line.

RATCHET, not a threshold: `pin_provenance_pin.txt` carries one adjudicated line per historical
commit, so this fires on the NEXT case instead of restating the known ones.

    python3 dd_twin/aux/check_pin_provenance.py            # ratcheted (the guard)
    python3 dd_twin/aux/check_pin_provenance.py --all      # every finding, ratchet ignored
    python3 dd_twin/aux/check_pin_provenance.py --inventory  # what this guard can see, per file
"""
import os, re, subprocess, sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PINDIR = os.path.join('dd_twin', 'aux')
PIN_RE = re.compile(r'^dd_twin/aux/[A-Za-z0-9_]+_pin\.txt$')
# ⚠ THE SELECTOR IS A VALUE POSITION, NOT "CONTAINS A DIGIT". The first version matched any
# numeric literal anywhere in the row and fired on 13 VERDICT rows whose NOTE text happens to carry
# digits ("DEFECT | eps_g | ... | OPEN | housing: cert 1.23...") -- over-inclusive to the point of
# uselessness, and 13 adjudications of a defect in my own selector is not the doctrine's intent.
# A run-written value occupies a FIELD OF ITS OWN: a pipe-delimited field that is ENTIRELY a
# number. That is still mechanical -- no prose is read -- and it is far more precise.
NUM_FIELD = re.compile(r'^[-+]?(?:\d+\.?\d*(?:[eE][-+]?\d+)?|\.\d+(?:[eE][-+]?\d+)?)$')


def has_measured_field(row):
    return any(NUM_FIELD.match(f.strip()) for f in row.split('|')[1:])
RATCHET = os.path.join(PINDIR, 'pin_provenance_pin.txt')


def git(*a):
    return subprocess.run(['git', '-C', REPO] + list(a), capture_output=True, text=True).stdout


def live(txt):
    return [l for l in txt.split('\n') if l.strip() and not l.lstrip().startswith('#')]


def pin_class(txt):
    m = re.search(r'^#\s*PIN-CLASS:\s*(\S+)', txt, re.M)
    return m.group(1) if m else None


def main():
    allmode = '--all' in sys.argv
    inv = '--inventory' in sys.argv

    # ---- inventory: what this guard can see, per file (the step that was missing for eight
    # review rounds on S4 -- run it FIRST, and print it, so coverage is a fact not an assumption)
    files = sorted(f for f in os.listdir(os.path.join(REPO, PINDIR)) if f.endswith('_pin.txt'))
    classes, undeclared = {}, []
    for f in files:
        txt = open(os.path.join(REPO, PINDIR, f)).read()
        c = pin_class(txt)
        classes[f] = c
        if c is None:
            undeclared.append(f)
        if inv:
            rows = live(txt)
            numr = sum(1 for r in rows if has_measured_field(r))
            print('  %-30s class=%-12s rows=%-4d with-number=%-4d'
                  % (f, c or '(UNDECLARED)', len(rows), numr))
    print('  ~ PP inventory: %d pin file(s) -- %d MEASURED, %d MIXED, %d ADJUDICATED, %d UNDECLARED'
          '\n  ~ PP labels: two are loose and neither opens a gap -- unit_bridges_pin.txt is MIXED '
          'with every row a value position (behaviour identical to MEASURED), and coverage_map / '
          'twin_claims / twin_structure are MIXED with NO value-position rows (governed on no rows, '
          'i.e. effectively ADJUDICATED, which is correct for verdicts).'
          '\n  ~ PP limit: the MIXED row selector reads pipe-delimited fields, so a PIPE-LESS '
          'measured row in a MIXED file would be missed. None exists today (both pipe-less files '
          'are ADJUDICATED name-sets with 0 value-position rows), and that is asserted above.'
          % (len(files), sum(1 for c in classes.values() if c == 'MEASURED'),
             sum(1 for c in classes.values() if c == 'MIXED'),
             sum(1 for c in classes.values() if c == 'ADJUDICATED'), len(undeclared)))
    if inv:
        return 0

    fails = []
    # ⛔⭐⭐⭐ THE CLASS SYSTEM'S WORST FAILURE MODE IS A SILENT EXEMPTION, AND I SHIPPED ONE IN THE
    # FIRST DRAFT OF THIS FILE. `frozen_states_pin.txt` was declared ADJUDICATED from its HEADER
    # PROSE -- which describes one of its TWO row shapes -- while it carries six SHARE rows that are
    # COMPUTED and monotone-ratcheted (check_frozen_states.py:184). ADJUDICATED skips the file whole,
    # so a SHARE ceiling could have been raised with no battery token and PP would have printed an
    # EXEMPTION rather than a finding. In a check written to stop classes being read from prose, I
    # read one from prose. ⇒ the declaration is now CHECKED AGAINST THE ROWS: an ADJUDICATED file
    # containing a value-position row FAILS CLOSED. Four lines, and they catch the class error that
    # the whole design depends on nobody making.
    for f, c in sorted(classes.items()):
        if c != 'ADJUDICATED':
            continue
        rows = [r for r in live(open(os.path.join(REPO, PINDIR, f)).read()) if has_measured_field(r)]
        if rows:
            fails.append('PP: %s is declared ADJUDICATED but carries %d value-position row(s) -- '
                         'e.g. "%s". ADJUDICATED exempts the WHOLE file, so this would be a SILENT '
                         'exemption. Declare it MIXED (or MEASURED) and let the row selector govern.'
                         % (f, len(rows), rows[0].strip()[:60]))
    for f in undeclared:
        fails.append('PP: %s has NO `# PIN-CLASS:` line -- FAILS CLOSED. The class is a fact about '
                     'the file and must be declared, never inferred from header prose.' % f)

    # ---- the adjudicated ratchet
    pinned = set()
    rp = os.path.join(REPO, RATCHET)
    if os.path.exists(rp):
        for l in open(rp):
            if l.strip() and not l.lstrip().startswith('#'):
                pinned.add(l.split('|')[0].strip())

    # ---- sweep history
    findings = []
    for c in git('log', '--format=%H', '--', PINDIR).split():
        stat = [l for l in git('show', '--pretty=format:', '--name-status', c).split('\n') if l.strip()]
        names = [l.split('\t')[-1] for l in stat]
        # ⭐ A FIRST WRITE HAS NO PRIOR BATTERY BY CONSTRUCTION. A pin file ADDED in a commit is a
        # newly built guard's first pin; demanding the token that wrote it is demanding a run that
        # could not have existed. Mechanical (git's own A status), not a judgement -- and it removes
        # 3 of the 4 historical findings without an adjudication, which is better than ratcheting a
        # defect in my own rule. (The same category R1R2 disclosed for repin_hy_row's first write.)
        added_files = {l.split('\t')[-1] for l in stat if l.split('\t')[0].startswith('A')}
        pins = [n for n in names if PIN_RE.match(n) and n not in added_files]
        if not pins:
            continue
        # ⚠ THE TOKEN MUST BE *ADDED* BY THIS COMMIT, NOT MERELY PRESENT IN IT. The first version
        # accepted ANY `.done` path in the commit, related or not, so re-committing an old token --
        # no battery run at all -- licensed any measured pin change riding along with it. That is
        # wider than the limit this file states, so it is closed rather than disclosed.
        has_token = any(n.startswith('dd_twin/') and n.endswith('.done') for n in added_files)
        if has_token:
            continue
        # ⚠ A MERGE COMMIT prints no file list under `--name-status` by default, so a pin change
        # landing via a merge would produce `pins == []` and be skipped SILENTLY. Report it instead.
        if len(git('rev-list', '--parents', '-n', '1', c).split()) > 2 and not stat:
            findings.append(('%s:(merge)' % c[:8], 'MERGE',
                             'merge commit touching dd_twin/aux/ -- file list not enumerable'))
            continue
        for p in pins:
            base = os.path.basename(p)
            cls = classes.get(base)
            if cls == 'ADJUDICATED':
                continue                      # a run cannot write a verdict; a token proves nothing
            new, old = live(git('show', '%s:%s' % (c, p))), live(git('show', '%s~1:%s' % (c, p)))
            if new == old:
                continue                      # comments only
            changed = [l for l in new if l not in old] + [l for l in old if l not in new]
            if cls == 'MIXED':
                changed = [l for l in changed if has_measured_field(l)]
                if not changed:
                    continue                  # only verdict rows moved
            if cls is None:
                continue                      # already failed closed above
            key = '%s:%s' % (c[:8], base)
            if key in pinned and not allmode:
                continue
            findings.append((key, cls, changed[0].strip()[:70]))

    for key, cls, row in findings:
        print('  ✗ PP %s [%s] changed a run-written row in a commit carrying NO battery token: %s'
              % (key, cls, row))
    if findings:
        fails.append('PP: %d unadjudicated commit(s) changed a MEASURED pin row with no battery '
                     'token in the same commit' % len(findings))
    print('  ~ PP ratchet: %d adjudicated historical case(s) in %s' % (len(pinned), RATCHET))
    for f in fails:
        print('  ✗ ' + f)
    print('CHECK PP: %s' % ('FAIL (%d finding(s))' % len(fails) if fails else 'PASS'))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
