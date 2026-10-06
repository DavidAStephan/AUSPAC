#!/usr/bin/env python3
"""check_stage.py -- the LEAN ladder's PRE-BATTERY gate (NEXT_SESSION_PROMPT_LEAN_PRODUCTION.md §1.3).

WHY IT EXISTS. Until 2026-09-07 a fresh-context verifier agent read every stage's diff before its
battery. That read was worth having -- it caught real defects -- but four of the five things it
checked are MECHANICAL, and an agent doing mechanical work costs a context window. This script does
those four; the agent's ONE remaining read moves to AFTER the run, where it catches the things a
script cannot (a false narrative claim, a mislabelled unit, an over-claimed header).

WHAT IT CHECKS, from research/lean/ROW_<id>.md's own declarations:
  S1  every anchor in the `Files:` list is a real tracked path, and the working tree modifies
      EXACTLY that set (no more, no less) -- the scope claim a prereg makes is usually wrong by
      the ledger row it also had to touch, so ledger/plan/register paths are ALLOWED and PRINTED.
  S2  the `Clauses:` citation's sha matches dd_twin/aux/STANDING_CLAUSES.md -- a stronger
      guarantee than the hand diff of a pasted clause, at one line instead of thirty.
  S3  the snapshot named by `Snapshot:` exists, carries HASHES.txt, and every file it snapshots
      hashes equal to that file's CURRENT HEAD blob (so a revert can restore to a known state).
  S4  no LIVE pin ROW is edited. Pin files may gain comment lines (a disclosure); a changed or
      added non-comment row must be written BY A RUN, never by a build, so at pre-battery time
      the live rows must be byte-identical to HEAD.
  S5  dynare/ is clean -- it is READ-ONLY and a production defect is a ticket, never an edit.

USAGE:  python3 dd_twin/aux/check_stage.py <row-id>      # e.g. 3.3b, rulings, 4b-M1
EXIT:   0 all pass, 1 any fail. Prints one line per section.
"""
import os, re, subprocess, sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CLAUSES = os.path.join('dd_twin', 'aux', 'STANDING_CLAUSES.md')
# Paths a stage is ALWAYS allowed to touch: the ladder's own bookkeeping. Check O's S1 requires
# the ledger row and the plan paragraph to exist BEFORE the row does, so a prereg that declares
# "only my two files" is routinely wrong by these -- that was a real disclosure on 2026-09-07.
BOOKKEEPING = ('research/lean/', 'research/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md',
               'research/dd_twin_ecb_audit_2026-09-02/SYNTHESIS_AND_WORKFLOW.md',
               'research/open project issues.md', 'research/workflow_sep2.md',
               'research/ecb_ladder_2026-09-02/')

# ⭐ BATTERY OUTPUTS (2026-09-07, ladder row 5.4 -- the LEAN ladder's first battery row). S1 was
# built for probe-only rows, where the touched set is two or three files. A BATTERY legitimately
# rewrites ~50 tracked reports, and a `Files:` list naming all of them would be noise that hides
# the row's actual edits -- the opposite of what S1 is for. So a row whose `Tag:` names a battery
# token that EXISTS on disk (dd_twin/<TAG>.done, i.e. the battery really ran in this row) may also
# touch the battery's own output set, and those files are PRINTED, never passed silently.
# ⛔ NOT a blanket exemption: it needs a real .done token, covers only generated reports and the
# exported model object, and anything else must still be declared. A row claiming a tag it did not
# run gets no relief, because the token would not be there.
BATTERY_OUTPUTS = ('dd_twin/blocks/', 'dd_twin/gates/', 'dd_twin/parity/', 'dd_twin/probes/',
                   'dd_twin/data/', 'dd_twin/aux/twin_model_object.json')
BATTERY_SUFFIX = ('.txt', '.csv', '.json')


def git(*a):
    return subprocess.run(['git'] + list(a), cwd=REPO, capture_output=True, text=True)


def main():
    if len(sys.argv) != 2:
        print(__doc__.strip().split('USAGE:')[1].strip()); return 1
    rid = sys.argv[1]
    rowf = os.path.join('research', 'lean', 'ROW_%s.md' % rid)
    ap = os.path.join(REPO, rowf)
    if not os.path.isfile(ap):
        print('CHECK STAGE: FAIL -- %s does not exist' % rowf); return 1
    txt = open(ap).read()
    fails = []
    print('CHECK STAGE -- row %s (%s)' % (rid, rowf))

    def field(name):
        m = re.search(r'^%s:\s*(.+)$' % name, txt, re.M)
        return m.group(1).strip() if m else None

    # ---- S2 the clause citation -------------------------------------------------
    cl = field('Clauses')
    live = git('hash-object', CLAUSES).stdout.strip()
    if not cl:
        fails.append('S2: no `Clauses:` citation line')
    else:
        m = re.search(r'([0-9a-f]{8,40})', cl)
        if not m or not live.startswith(m.group(1)):
            fails.append('S2: clause sha %s != live %s' % (m.group(1) if m else '(none)', live[:12]))
        else:
            print('  + S2 clauses cited at %s (live %s)' % (m.group(1), live[:12]))

    # ---- S1 the declared file set vs the working tree ---------------------------
    decl = [p.strip() for p in (field('Files') or '').split(',') if p.strip()]
    st = git('status', '--porcelain').stdout.splitlines()
    mod = [l[3:].strip().strip('"') for l in st if l[:2].strip() and not l.startswith('??')]
    book = [p for p in mod if p.startswith(BOOKKEEPING)]
    real = [p for p in mod if not p.startswith(BOOKKEEPING)]
    if not decl:
        fails.append('S1: no `Files:` list')
    else:
        untracked = [l[3:].strip().strip('"') for l in st if l.startswith('??')]
        newfiles = []
        for p in decl:
            if git('ls-files', '--error-unmatch', p).returncode != 0:
                # a NEW file the row creates: allowed, but it must actually exist on disk and
                # show as untracked, or the row is declaring something it never wrote.
                if os.path.isfile(os.path.join(REPO, p)) and any(
                        p == u or p.startswith(u) for u in untracked):
                    newfiles.append(p)
                else:
                    fails.append('S1: declared file neither tracked nor a new untracked file: %s' % p)
        if newfiles:
            print('    NEW files this row creates (untracked, allowed): %s' % ', '.join(newfiles))
        missing = [p for p in decl if p not in real and p not in newfiles]
        extra = [p for p in real if p not in decl]
        # A BATTERY row: if the row's Tag names a token that EXISTS, the battery really ran here,
        # so its own generated reports are expected output rather than undeclared edits. Printed,
        # never silent; anything outside that set still has to be declared.
        batt = []
        tagm = re.search(r'^Tag:\s*(\S+)', txt, re.M)
        tag = tagm.group(1).strip() if tagm else ''
        if tag and os.path.exists(os.path.join(REPO, 'dd_twin', '%s.done' % tag)):
            keep = []
            for p_ in extra:
                if p_.startswith(BATTERY_OUTPUTS) and p_.endswith(BATTERY_SUFFIX):
                    batt.append(p_)
                else:
                    keep.append(p_)
            extra = keep
            print('  + S1 battery %s ran (dd_twin/%s.done present): %d generated report(s)/artefact(s)'
                  ' rewritten, allowed and counted' % (tag, tag, len(batt)))
        if extra:
            fails.append('S1: modified but NOT declared: %s' % ', '.join(extra))
        if missing:
            print('  ~ S1 declared but not yet modified (fine pre-build): %s' % ', '.join(missing))
        if not extra:
            print('  + S1 scope clean: %d declared, %d modified, %d bookkeeping' % (len(decl), len(real), len(book)))
    if book:
        print('    bookkeeping touched (allowed, printed): %s' % ', '.join(book))

    # ---- S3 the snapshot --------------------------------------------------------
    sn = field('Snapshot')
    if not sn:
        fails.append('S3: no `Snapshot:` line')
    else:
        sd = os.path.join(REPO, sn)
        hf = os.path.join(sd, 'HASHES.txt')
        if not os.path.isfile(hf):
            fails.append('S3: %s/HASHES.txt missing' % sn)
        else:
            n = 0
            for line in open(hf):
                # The path may be QUOTED: the register is `research/open project issues.md`
                # and a bare \S+ can never express a path with spaces (hit on the first
                # real row, 2026-09-07). Quoted form first, bare form unchanged after it.
                m = re.match(r'"([^"]+)"\s+.*?([0-9a-f]{40})\s*$', line.strip()) \
                    or re.match(r'(\S+)\s+.*?([0-9a-f]{40})\s*$', line.strip())
                if not m:
                    continue
                path, sha = m.group(1), m.group(2)
                head = git('rev-parse', 'HEAD:%s' % path).stdout.strip()
                if head != sha:
                    fails.append('S3: %s snapshot %s != HEAD %s' % (path, sha[:12], head[:12]))
                n += 1
            if n == 0:
                # A row that creates ONLY new files has nothing to restore to, so an empty
                # snapshot is correct rather than missing -- but say so, and only accept it when
                # every declared file really is new. Otherwise a forgotten snapshot passes as one.
                if decl and all(git('ls-files', '--error-unmatch', p).returncode != 0 for p in decl):
                    print('  + S3 snapshot %s: EMPTY BY CONSTRUCTION (every declared file is new;'
                          ' nothing pre-existing to restore)' % sn)
                else:
                    fails.append('S3: HASHES.txt lists no <path> ... <sha40> lines, but this row '
                                 'edits a pre-existing file -- a revert would have nothing to restore to')
            else:
                print('  + S3 snapshot %s: %d file(s) == HEAD' % (sn, n))

    # ---- S4 no LIVE pin row edited ---------------------------------------------
    # ⭐ VERDICT PINS ARE NOT VALUE PINS (2026-09-07, ladder row M10). S4's rule -- "a changed or
    # added non-comment row must be written BY A RUN" -- is right for a file whose rows are
    # MEASURED (a value, a hash, a count). It is wrong for a file whose rows are ADJUDICATED: no
    # run can write a verdict. Check T's own output ends "pin line to add, once adjudicated" and
    # prints the exact line, so a row that adjudicates a candidate it raised is the SANCTIONED
    # path, not a hand-edit of a measurement. Narrow by construction: only these files, and only
    # for rows that OPEN with a verdict token -- anything else in them still fails, and every
    # accepted line is PRINTED, never passed silently.
    VERDICT_PINS = {'dd_twin/aux/twin_claims_pin.txt': ('TRUE', 'SUPERSEDED', 'SCOPED')}
    pins = [p for p in real if p.startswith('dd_twin/aux/') and p.endswith('_pin.txt')]
    for p in pins:
        old = git('show', 'HEAD:%s' % p).stdout.splitlines()
        new = open(os.path.join(REPO, p)).read().splitlines()
        lo = [l for l in old if l.strip() and not l.lstrip().startswith('#')]
        ln = [l for l in new if l.strip() and not l.lstrip().startswith('#')]
        if lo != ln:
            toks = VERDICT_PINS.get(p)
            added = [l for l in ln if l not in lo]
            removed = [l for l in lo if l not in ln]
            if toks and not removed and added and all(l.split()[0] in toks for l in added):
                for l in added:
                    print('  + S4 ADJUDICATED verdict row in %s (a verdict cannot be written by a '
                          'run): %s' % (p, l.strip()[:110]))
            else:
                fails.append('S4: LIVE pin rows changed in %s at BUILD time -- a row is written BY A RUN' % p)
        else:
            print('  + S4 %s: live rows byte-identical (comments may differ)' % p)
    if not pins:
        print('  + S4 no pin file modified')

    # ---- S5 dynare/ is read-only ------------------------------------------------
    dyn = [p for p in mod if p.startswith('dynare/')]
    if dyn:
        fails.append('S5: dynare/ is READ-ONLY, modified: %s' % ', '.join(dyn))
    else:
        print('  + S5 dynare/ clean')

    if fails:
        print('CHECK STAGE: FAIL (%d)' % len(fails))
        for f in fails:
            print('  - ' + f)
        return 1
    print('CHECK STAGE: PASS')
    return 0


if __name__ == '__main__':
    sys.exit(main())
