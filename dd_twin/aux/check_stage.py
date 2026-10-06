#!/usr/bin/env python3
"""check_stage.py -- the LEAN ladder's PRE-BATTERY gate (NEXT_SESSION_PROMPT_LEAN_PRODUCTION.md §1.3).

WHY IT EXISTS. Until 2026-09-07 a fresh-context verifier agent read every stage's diff before its
battery. That read was worth having -- it caught real defects -- but four of the five things it
checked are MECHANICAL, and an agent doing mechanical work costs a context window. This script does
those four; the agent's ONE remaining read moves to AFTER the run, where it catches the things a
script cannot (a false narrative claim, a mislabelled unit, an over-claimed header).

WHAT IT CHECKS, from research/model_build/dd_twin_port/lean/ROW_<id>.md's own declarations:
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
  S5  archive/ is clean -- it is READ-ONLY and a production defect is a ticket, never an edit.

USAGE:  python3 dd_twin/aux/check_stage.py <row-id>      # e.g. 3.3b, rulings, 4b-M1
EXIT:   0 all pass, 1 any fail. Prints one line per section.
"""
import os, re, subprocess, sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CLAUSES = os.path.join('dd_twin', 'aux', 'STANDING_CLAUSES.md')
# Paths a stage is ALWAYS allowed to touch: the ladder's own bookkeeping. Check O's S1 requires
# the ledger row and the plan paragraph to exist BEFORE the row does, so a prereg that declares
# "only my two files" is routinely wrong by these -- that was a real disclosure on 2026-09-07.
BOOKKEEPING = ('research/model_build/dd_twin_port/lean/', 'research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md',
               'research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/SYNTHESIS_AND_WORKFLOW.md',
               'research/open project issues.md', 'research/sessions_archive/workflow_sep2.md',
               'research/model_build/dd_twin_port/ecb_ladder_2026-09-02/')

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
    rowf = os.path.join('research', 'model_build/dd_twin_port/lean', 'ROW_%s.md' % rid)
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
        if not m:
            fails.append('S2: clause sha (none) != live %s' % live[:12])
        elif live.startswith(m.group(1)):
            print('  + S2 clauses cited at %s (live %s)' % (m.group(1), live[:12]))
        else:
            # ⭐ 2026-09-12, ledger row 7.3. STANDING_CLAUSES.md is APPEND-ONLY by its own header,
            # and row 7.3 appended v2 to it. A prereg WRITTEN AND ADJUDICATED under v1 must not be
            # retroactively falsified by a later append -- that would make S2 punish the very
            # discipline it exists to enforce. So a cited sha that is a PAST VERSION of the file in
            # git history is ACCEPTED and PRINTED AS SUCH, with the v1/v2 distinction visible.
            # ⛔ NOT a blanket relaxation: the sha must be a real blob of THIS file that git can
            # produce, so an invented or edited-in sha still fails, and the row's own verdict must
            # say which clause set it was scored under.
            hist = git('log', '--format=%H', '--follow', '--', CLAUSES).stdout.split()
            past = []
            for h in hist:
                b = git('rev-parse', '%s:%s' % (h, CLAUSES)).stdout.strip()
                if b and b not in past:
                    past.append(b)
            hit = [b for b in past if b.startswith(m.group(1))]
            if hit:
                print('  + S2 clauses cited at %s -- a PAST version of %s (live %s). ACCEPTED as a'
                      ' prereg written under the earlier clause set; the row\'s verdict must name'
                      ' which set it was scored under.' % (m.group(1), CLAUSES, live[:12]))
            else:
                fails.append('S2: clause sha %s is neither the live %s nor any version of %s in git'
                             ' history' % (m.group(1), live[:12], CLAUSES))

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
        if tag and os.path.exists(os.path.join(REPO, 'dd_twin', 'ledger', '%s.done' % tag)):
            keep = []
            for p_ in extra:
                if p_.startswith(BATTERY_OUTPUTS) and p_.endswith(BATTERY_SUFFIX):
                    batt.append(p_)
                else:
                    keep.append(p_)
            extra = keep
            print('  + S1 battery %s ran (dd_twin/ledger/%s.done present): %d generated report(s)/artefact(s)'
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
        # ⚠ DELETING THE WHOLE FILE is the same move one level up from deleting a row, and until
        # 2026-09-08 it made check_stage CRASH (FileNotFoundError, exit 1) rather than report. That
        # failed loud and closed, so nothing could be laundered -- but it aborted the WHOLE check, so
        # S1/S2/S3/S5 never reported, and "check_stage is broken" is a more corrodible message under
        # pressure than "check_stage FAILED". Same reasoning as the row deletion, one level up.
        if not os.path.exists(os.path.join(REPO, p)):
            fails.append('S4: PIN FILE DELETED -- %s is gone from the working tree; a deleted pin is '
                         'a deleted ratchet' % p)
            continue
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
                # ⭐⭐⭐ S4 COULD NOT SEE THE ONE THING IT DEMANDED (ladder row 1.2b, §1.-374,
                # PRINCIPAL RULING 2). S4's rule is right -- "a changed row must be written BY A
                # RUN" -- but until 2026-09-08 it had NO WAY TO OBSERVE THAT, so it failed
                # identically on a hand edit and on a row a battery had just written. Row 1.2b hit
                # both faces: `equivalence_pin.txt`, which NO script writes (so the condition was
                # unsatisfiable and Check Q's re-pins were reverted), and the two HY FX pins, which
                # a run now DOES write via repin_hy_row.m. This is NOT a relief like S1's: the run
                # PROVES it wrote the row, by printing `RE-PIN WRITTEN BY THIS RUN ... <file> HY row
                # <old> -> <new>` into a tracked report, and S4 VERIFIES that claim names this file
                # ⭐⭐⭐ THE PROOF MUST BE DURABLE *AND* NOT ACCIDENTALLY AVAILABLE, AND THE FIRST
                # TWO VERSIONS OF THIS CHECK FAILED ONE EACH (2026-09-08, row R1R2).
                #   v1 hunted the report's one-time `RE-PIN WRITTEN BY THIS RUN` line -- TOO
                #      EPHEMERAL: the next UNARMED battery overwrote that report, and S4 then failed
                #      the very rows a run had written.
                #   v2 accepted any report line carrying the value near the word `measured` -- TOO
                #      AVAILABLE: the unarmed note prints `pinned P held, measured M` at 12 s.f.
                #      precisely so a human can read it, so a hand edit that simply COPIED the
                #      printed measurement was ACCEPTED -- and the line cited as proof said in its
                #      own text that the run had written nothing. My negative control had only ever
                #      tried a WRONG value; the realistic hand edit is a COPIED one.
                # => v3 reads the PIN FILE'S OWN provenance comment, written by repin_hy_row.m at
                #   re-pin time: durable (it travels with the pin forever, and gives the file a
                #   re-pin history) and emitted by no unarmed run.
                # WARNING -- ITS HONEST LIMIT, RESTATED AFTER THE DIRECTION FIX BELOW: a determined
                #   hand could still forge both the row and a matching NEWEST comment -- but only in
                #   the ratchet's ALLOWED direction, because (ii) rejects a move in the file's
                #   declared-forbidden direction whatever the provenance says. The residue is a
                #   FORGED TIGHTENING, the harmless half. Stated rather than claimed away.
                # ⛔⭐⭐⭐ AND THE RE-PIN HISTORY IS ITSELF AN ATTACK SURFACE (found by the verifier,
                # 2026-09-08, third accepting path). Matching `-> <val>` against ANY `# RE-PIN` line
                # made EVERY VALUE THE PIN HAS EVER HELD permanently hand-writable, using genuine,
                # run-written provenance and no forgery at all -- and for these ratchets a roll-back
                # to an older value is an UPWARD move, exactly what repin_hy_row.m's R3 refuses.
                # R3 lives in the WRITER and is never consulted by a hand edit, so S4 was licensing
                # the one move R3 exists to forbid, and the hole WIDENED with every legitimate
                # re-pin. Two fixes, belt and braces:
                #   (i)  only the NEWEST `# RE-PIN` line counts -- history proves history, not now;
                #   (ii) DIRECTION IS ENFORCED HERE, WHATEVER THE PROVENANCE SAYS. Where the pin
                #        file's own header declares "may not GROW", a changed row that moved UP
                #        fails outright. The guard reads the file's declared semantics rather than
                #        assuming them, so a pin with different semantics is not silently governed.
                # ⛔⭐⭐⭐ FOUR DESIGNS, FOUR ACCEPTING PATHS -- AND THE FOURTH SHOWED THE SHAPE OF
                # THE MISTAKE. v1 was too ephemeral, v2 too available, v3 unanchored to the current
                # row, and v4 gated the direction rule on the phrase "may not GROW" read out of the
                # pin file's own HEADER -- which S4 constrains not at all, so rewording it to "may
                # not INCREASE" disarmed the rule SILENTLY and an upward hand edit was accepted.
                # That is the same defect this row removed from C-H9: behaviour hinging on an
                # unprinted, hand-editable constant, FAILING OPEN.
                # ⇒ v5 changes the architecture rather than patching again:
                #   (i)   THE RULE IS A FACT THE RUN ESTABLISHES, not prose -- repin_hy_row.m writes
                #         `| dir NO-GROW` into the stamp, recording the rule its own R3 enforced.
                #   (ii)  S4 FAILS CLOSED: a changed live row whose newest stamp declares no
                #         direction is REJECTED, never silently ungoverned.
                #   (iii) the value match is ANCHORED to the HY segment (`split('|')[0]`); before
                #         this, the row could be hand-set to the target of the stamp's *tol* arrow
                #         and was accepted (measured).
                #   (iv)  "newest" is by TIMESTAMP, not file order, so a stamp appended below the
                #         row cannot win.
                #   (v)   an ADDED tag absent at HEAD has no prior value to compare, so it is
                #         REJECTED rather than skipping the direction check.
                # ⚠ THE HONEST GUARANTEE, and it is not "unforgeable": in-file evidence is
                #   hand-writable BY CONSTRUCTION. S4's threat model is a shortcut taken under
                #   pressure, not an adversary, so what it buys is that the shortcut is VISIBLE and
                #   EFFORTFUL. ⛔ EARLIER VERSIONS OF THIS NOTE ALSO CLAIMED IT "cannot move a pin
                #   in the forbidden direction"; that was FALSIFIED THREE TIMES (v4 prose reword, v5
                #   unknown token, v6 deletion) and is WITHDRAWN rather than re-hedged. Binding acceptance
                #   to the commit that carries the battery token would be stronger, but S4 runs
                #   BEFORE that commit exists -- filed for the principal, not decided here.
                # ⛔⭐⭐⭐ FIVE OF THE SIX HOLES WERE IN THE ACCEPTANCE LOGIC; THIS ONE WAS IN THE
                # CHANGE DETECTION THAT FEEDS IT, AND IT PREDATES THIS ROW. S4 has always reasoned
                # about `added` and computed `removed` without using it, so DELETING a live ratchet
                # row fell through in TOTAL SILENCE -- not accepted, UNEXAMINED: `lo != ln` skips the
                # byte-identical branch, `added` is empty so the accept/reject loop never runs, and
                # the file is not mentioned at all. Worse than a bypass, because the consequence is a
                # full ratchet RESET: with no live HY row, hyb_monetary_irf.m's first-write branch
                # (`if ~any(hy_is_hy)` -> `fopen(...,'a')`) silently re-pins to whatever the model
                # now produces, IN ANY DIRECTION, bypassing repin_hy_row.m entirely -- no R2 breach
                # check, no R3 direction check, no R5 tolerance check, no stamp. An edit EASIER than
                # a legitimate one. ⇒ enumerate the KINDS of change and assert each is handled, in
                # the same style the whitelist handles direction:
                #   MODIFIED  -> same tag in both `removed` and `added`: the provenance path below.
                #   ADDED     -> tag only in `added`: rejected (no HEAD value, direction unverifiable).
                #   REMOVED   -> tag only in `removed`: rejected HERE, a deletion is a change.
                #   REORDERED -> live rows equal as a set: caught by the `lo != ln` guard above.
                # ⛔⭐⭐⭐ AND THE DELETION GUARD WAS ITSELF GATED ON A PIPE. Written against the two
                # FX pin files, `if '|' in l` silently skipped every pin whose rows carry no `|` --
                # and an INVENTORY of all 19 `dd_twin/aux/*_pin.txt` (the thing missing for eight
                # review rounds) says that is 202 live rows in TWO files: minted_loadings_pin.txt
                # (123, Check MJ) and provenance_pin.txt (79, Check V). Deleting one was silent.
                # Third time the same shape: a fix correct for the objects it was written against
                # that did not generalise to the adjacent one (`added`->`removed`, value->tolerance,
                # piped->pipe-less), and each generalisation was available from the FILE INVENTORY
                # rather than from the demonstrated case. ⇒ key on the whole line when there is no
                # pipe, and PRINT the coverage so what this guard can see is a fact in the artefact
                # rather than something discovered on the ninth review.
                key = lambda l: (l.split('|')[0].strip() if '|' in l else l.strip())
                add_tags = {key(l) for l in added}
                npipe = sum(1 for l in ln if '|' not in l)
                # ⚠ "presence-guarded ONLY" understated it and could be read as "content may change
                # silently", which is false: for a pipe-less row an ADDITION has no tag/val so it
                # lands in `unproven` and FAILS, and a MODIFICATION is caught twice -- as a deletion
                # of the old text and as an unprovable addition of the new. Every change KIND is
                # rejected; what pipe-less rows lack is a way to be PROVEN, not a way to be CAUGHT.
                print('  ~ S4 coverage %s: %d live row(s), %d piped (field-guarded), %d pipe-less '
                      '(presence- and identity-guarded: any change is rejected, none can be proven)'
                      % (p, len(ln), len(ln) - npipe, npipe))
                for l in removed:
                    if key(l) not in add_tags:
                        fails.append('S4: LIVE pin row DELETED from %s (%s) -- a deletion is a change, '
                                     'and an empty ratchet lets a first-write path re-pin it in ANY '
                                     'direction with no R2/R3/R5 check and no stamp'
                                     % (p, l.strip()[:60]))
                proven, unproven = [], []
                def _ts(l):
                    m = re.search(r'# RE-PIN (\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2})', l)
                    return m.group(1) if m else ''
                prov = sorted([l for l in new if l.lstrip().startswith('# RE-PIN ')], key=_ts)
                newest = prov[-1] if prov else None
                # ⚠ EQUAL TIMESTAMPS RESOLVE TO FILE ORDER under a stable sort, which is exactly the
                # property the timestamp rule was added to remove. Two stamps in the same second are
                # AMBIGUOUS, so they fail closed rather than being decided by position.
                if newest is not None and sum(1 for l in prov if _ts(l) == _ts(newest)) > 1:
                    print('  - S4 FAILS CLOSED: %s has %d provenance stamps sharing the newest '
                          'timestamp %s -- ambiguous, and file order is not an ordering'
                          % (p, sum(1 for l in prov if _ts(l) == _ts(newest)), _ts(newest) or '(none)'))
                    newest = None
                head_seg = newest.split('|')[0] if newest else ''
                # ⛔⭐⭐⭐ ENUMERATE WHAT IS ACCEPTED, NOT WHAT IS REJECTED. v5 "failed closed" only on
                # the ABSENCE of `| dir`; an UNRECOGNISED token fell through both branches and was
                # accepted ungoverned -- and that path is CHEAPER than v4's, because a forger must
                # write the stamp anyway to match `-> val`, so declaring `| dir FREE` instead of
                # `NO-GROW` costs nothing: no header reword, no second edit. Measured. This is the
                # fourth time a redesign closed the demonstrated case and left the ADJACENT one
                # open (v3 unanchored row, v4 editable prose, v5 unwhitelisted token), so the rule
                # is now a WHITELIST: unknown ≡ absent ≡ rejected.
                # ⚠ `| dir` is a property of the FILE, so its stamps must agree; only `newest` is
                # read, which is correct, but a file whose stamps DISAGREE would be silently governed
                # by the newest with no notice. Say so.
                _dirs = {m.group(1) for m in (re.search(r'\|\s*dir\s+(\S+)', l) for l in prov) if m}
                if len(_dirs) > 1:
                    print('  ~ S4 NOTE: %s carries stamps declaring DIFFERENT directions %s -- the '
                          'newest governs, which is the rule, but the disagreement is not silent'
                          % (p, sorted(_dirs)))
                KNOWN_DIR = {'NO-GROW'}
                declared = re.search(r'\|\s*dir\s+(\S+)', newest) if newest else None
                if declared and declared.group(1) not in KNOWN_DIR:
                    declared = None
                oldvals = {}
                for l in lo:
                    if '|' in l:
                        oldvals[l.split('|')[0].strip()] = l.split('|')[1].strip()
                # ⛔⭐⭐⭐ ENUMERATE THE FIELDS OF A PIN ROW, TOO. Paths 6 and 7 were the SAME mistake
                # on adjacent objects: `added` guarded / `removed` ignored, then field 2 guarded /
                # field 3 ignored. Widening ONLY the tolerance was invisible -- field 2 untouched, so
                # the genuine stamp's arrow still matched and the direction check compared equal to
                # equal -- and `tol = 1.000e-01` against a pin of -3.4559e-02 KILLS the ratchet
                # outright, since `written > pinned + tol` can never be true again. repin_hy_row.m
                # says why in its own words: "A ratchet is (value, tolerance); widening either is a
                # widening" -- and R5 enforced that only in the WRITER, which no hand edit consults,
                # exactly as R3 did before it moved here. The evidence was already being written and
                # simply was not read: the stamp carries `| tol <old> -> <new>`.
                #   FIELD 1 tag   -- guarded: matched between `removed` and `added` (kinds, above).
                #   FIELD 2 value -- guarded: must be the newest stamp's HY arrow target, and may not
                #                    move in the file's run-declared forbidden direction.
                #   FIELD 3 tol   -- guarded HERE: must be the newest stamp's tol arrow target, and
                #                    may not LOOSEN, compared at the %.3e resolution it is stored at
                #                    (the same test R5 performs in the writer).
                #   FIELD 4 prod  -- guarded HERE: fixed context per both file headers ("production's
                #                    own s_gap(Q1)", "production's REGIME=0 gate value ... as fixed
                #                    context"), never a measurement that moves, so it must be
                #                    UNCHANGED from HEAD. Fails safe: a legitimate re-derivation of
                #                    production's number is rejected until someone says so.
                oldrow = {}
                for l in lo:
                    if '|' in l:
                        oldrow[l.split('|')[0].strip()] = [f.strip() for f in l.split('|')]
                for line in added:
                    fld = [f.strip() for f in line.split('|')] if '|' in line else []
                    tag = fld[0] if fld else None
                    val = fld[1] if len(fld) > 1 else None
                    hit = newest if (val and newest and ('-> ' + val) in head_seg) else None
                    if hit and len(fld) > 2:
                        tol_seg = newest.split('|')[1] if newest.count('|') >= 1 else ''
                        if ('-> ' + fld[2]) not in tol_seg:
                            print('  - S4 FIELD 3: %s row %s tol %s is not the newest stamp\'s tol '
                                  'arrow target -- a ratchet is (value, tolerance)' % (p, tag, fld[2]))
                            hit = None
                        elif tag in oldrow and len(oldrow[tag]) > 2:
                            try:
                                if float(fld[2]) > float(oldrow[tag][2]):
                                    print('  - S4 FIELD 3: %s row %s tol LOOSENED %s -> %s -- widening '
                                          'either half of a ratchet is a widening'
                                          % (p, tag, oldrow[tag][2], fld[2]))
                                    hit = None
                            except ValueError:
                                hit = None
                    if hit and len(fld) > 3 and tag in oldrow and len(oldrow[tag]) > 3:
                        if fld[3] != oldrow[tag][3]:
                            print('  - S4 FIELD 4: %s row %s production comparator changed %s -> %s '
                                  '-- fixed context per this file\'s own header, not a measurement'
                                  % (p, tag, oldrow[tag][3], fld[3]))
                            hit = None
                    if hit and not declared:
                        print('  - S4 FAILS CLOSED: %s row %s has no `| dir` in its newest stamp -- '
                              'the direction rule must be written BY THE RUN, never read from prose'
                              % (p, tag))
                        hit = None
                    if hit and tag not in oldvals:
                        print('  - S4 FAILS CLOSED: %s row %s is ADDED (no value at HEAD), so its '
                              'direction cannot be verified' % (p, tag))
                        hit = None
                    if hit and declared and declared.group(1) == 'NO-GROW':
                        try:
                            if float(val) > float(oldvals[tag]):
                                print('  - S4 DIRECTION: %s row %s moved UP %s -> %s under a '
                                      'run-declared NO-GROW rule -- provenance does not license it'
                                      % (p, tag, oldvals[tag], val))
                                hit = None
                        except ValueError:
                            hit = None
                    (proven if hit else unproven).append((line, hit))
                for line, hit in proven:
                    print('  + S4 pin row in %s WRITTEN BY A RUN, proven by its own newest stamp: %s'
                          % (p, hit.strip()[:120]))
                if unproven:
                    fails.append('S4: LIVE pin rows changed in %s without a run-written stamp that '
                                 'names this value and declares its direction rule: %s'
                                 % (p, ' ; '.join(l.strip()[:60] for l, _ in unproven)))
        else:
            print('  + S4 %s: live rows byte-identical (comments may differ)' % p)
    if not pins:
        print('  + S4 no pin file modified')

    # ---- S5 archive/ is read-only ------------------------------------------------
    dyn = [p for p in mod if p.startswith('archive/')]
    if dyn:
        fails.append('S5: archive/ is READ-ONLY, modified: %s' % ', '.join(dyn))
    else:
        print('  + S5 archive/ clean')

    if fails:
        print('CHECK STAGE: FAIL (%d)' % len(fails))
        for f in fails:
            print('  - ' + f)
        return 1
    print('CHECK STAGE: PASS')
    return 0


if __name__ == '__main__':
    sys.exit(main())
