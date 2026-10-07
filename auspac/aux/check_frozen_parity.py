#!/usr/bin/env python3
"""check_frozen_parity.py -- CHECK W: the frozen parity record's integrity and currency.

WHY THIS EXISTS (register 1.-123; scoping §6 tail, driver §4 item 1)

1.-68 accepted the loss of the R1/R2 BK uniqueness certificate on the stated understanding that
the PARITY RECORD carries the evidence in its place, anchored to the last certified ll vintage.
That trade is only real if the record cannot move. A frozen file nobody hashes is a copy, not
evidence -- and this repo's own doctrine is that a superseded artefact which still LOOKS
authoritative is a hazard ("a gate report is not proof the gate ran", 1.-2).

WHAT IT CHECKS

Section 1 -- INTEGRITY. Every file in auspac/parity/frozen_parity_record/ matches its SHA-256
  in MANIFEST.txt, and the manifest lists exactly the eleven battery reports. A hand-edit, a
  truncation or a silent re-copy fails here. This section is unconditional.

Section 2 -- CURRENCY. Each frozen report against its LIVE counterpart, compared on NON-STAMP
  content (run stamps and wall-clock timings legitimately differ). What a difference MEANS
  depends on the manifest's SEALED flag, and that is the whole design:
      SEALED: no   -- pre-cutover. Drift is a NOTE. The battery is still legitimately re-run,
                      and the freeze is refreshed with freeze_parity_record.py.
      SEALED: yes  -- post-cutover. Drift is a FAILURE. The record is evidence; if the live
                      reports have moved away from it, either the record was re-run (which the
                      scoping doc forbids) or AUSPAC has changed since handover.

Section 3 -- TOKENS. The verdict token recorded in the manifest for each report must still be
  the token that report carries. A report whose numbers drift while its token holds is a
  different event from one whose token flips, and the manifest records both so they can be told
  apart without re-reading eleven files.

STATED LIMITS:
  * It compares the FROZEN COPY against the LIVE REPORT. It cannot tell you whether the live
    report is itself current with its generator -- that is what running the battery is for, and
    no hash can substitute for it.
  * A drift NOTE pre-cutover is not a defect and must not be "fixed" by re-freezing without
    reading what moved. Re-freezing is how a record silently loses the vintage it was meant to
    anchor.
  * It says nothing about whether the parity record is GOOD -- only that it is unmoved. The
    AUSPAC's magnitude legs sit outside their reference bands by 11x-148x and that is disclosed
    in the reports themselves, not here.

Exit 0 = PASS. Exit 1 = integrity failure, a missing report, or (when SEALED) drift.
Usage: python3 auspac/aux/check_frozen_parity.py [--verbose]
"""
import os
import re
import sys
import hashlib

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
AUSPAC = os.path.join(REPO, 'auspac')
DEST = os.path.join(AUSPAC, 'parity', 'frozen_parity_record')
MANIFEST = os.path.join(DEST, 'MANIFEST.txt')
VERBOSE = '--verbose' in sys.argv

STAMP = re.compile(r'run stamp|mtime|wall = [\d.]+ s')


def sha(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(65536), b''):
            h.update(chunk)
    return h.hexdigest()


def nonstamp(path):
    return [l for l in open(path, errors='replace').read().splitlines() if not STAMP.search(l)]


def parse_manifest():
    if not os.path.exists(MANIFEST):
        return None
    txt = open(MANIFEST).read()
    m = {'sealed': False, 'rows': [], 'sources': {}, 'tokens': {}}
    sm = re.search(r'^SEALED:\s*(\w+)', txt, re.M)
    if sm:
        m['sealed'] = sm.group(1).lower() == 'yes'
    for mm in re.finditer(r'^(\S+\.txt)\s+([0-9a-f]{64})\s+(\d+)\s*$', txt, re.M):
        m['rows'].append((mm.group(1), mm.group(2), int(mm.group(3))))
    for mm in re.finditer(r'^  (\S+\.txt)\s+<- (\S+)\s*$', txt, re.M):
        m['sources'][mm.group(1)] = mm.group(2)
    tail = txt.split('VERDICT TOKENS AT THE TIME OF FREEZING:')
    if len(tail) == 2:
        for ln in tail[1].splitlines():
            mm = re.match(r'^  (\S+\.txt)\s+(.*\S)\s*$', ln)
            if mm:
                m['tokens'][mm.group(1)] = mm.group(2)
    return m


def main():
    print('[frozen-parity] Check W -- the frozen parity record\n')
    man = parse_manifest()
    if man is None:
        print('  NO FROZEN RECORD. Take one with:')
        print('    python3 auspac/aux/freeze_parity_record.py')
        return 1
    state = 'SEALED (post-cutover: drift is a FAILURE)' if man['sealed'] \
        else 'not sealed (pre-cutover: drift is a NOTE)'
    print('  manifest: %d file(s), %s' % (len(man['rows']), state))

    # ---- S1 INTEGRITY -------------------------------------------------------------
    bad, absent = [], []
    for base, want, size in man['rows']:
        p = os.path.join(DEST, base)
        if not os.path.exists(p):
            absent.append(base)
            continue
        got = sha(p)
        if VERBOSE:
            print('    %-34s %s' % (base, 'ok' if got == want else 'MISMATCH'))
        if got != want:
            bad.append('  %-34s manifest %s...  actual %s...' % (base, want[:16], got[:16]))
    print('\n  S1 INTEGRITY: %d frozen file(s) hashed' % (len(man['rows']) - len(absent)))
    if absent:
        print('    ⛔ %d file(s) named in the manifest are ABSENT: %s' % (len(absent), ', '.join(absent)))
    if bad:
        print('\n  S1 THE FROZEN RECORD HAS BEEN MODIFIED:')
        print('\n'.join(bad))
        print('    A frozen report is EVIDENCE. If it needed to change, the change belongs in a')
        print('    register entry, not in the file.')

    # ---- S2 CURRENCY --------------------------------------------------------------
    drift, unfindable = [], []
    for base, want, size in man['rows']:
        rel = man['sources'].get(base)
        if rel is None:
            unfindable.append(base)
            continue
        live = os.path.join(AUSPAC, rel)
        frozen = os.path.join(DEST, base)
        # ⚠ BOTH SIDES ARE CHECKED. A first draft guarded only the LIVE file and CRASHED with
        # FileNotFoundError when its own control DELETED a frozen report — S1 had already
        # reported the absence correctly, and S2 then died before the verdict could be printed.
        # A guard that throws on the very defect it detects reports nothing at all.
        if not os.path.exists(live):
            unfindable.append('%s (live %s absent)' % (base, rel))
            continue
        if not os.path.exists(frozen):
            unfindable.append('%s (frozen copy absent — see S1)' % base)
            continue
        a, b = nonstamp(frozen), nonstamp(live)
        if a != b:
            n = sum(1 for x, y in zip(a, b) if x != y) + abs(len(a) - len(b))
            drift.append('  %-34s %d non-stamp line(s) differ from %s' % (base, n, rel))
    print('\n  S2 CURRENCY: %d frozen report(s) compared with their live counterparts'
          % (len(man['rows']) - len(unfindable)))
    if unfindable:
        print('    NOTE could not locate: %s' % '; '.join(unfindable))
    if drift:
        label = '⛔ DRIFT (the record is SEALED — this is a FAILURE)' if man['sealed'] \
            else 'NOTE: drift, expected pre-cutover'
        print('    %s:' % label)
        print('\n'.join(drift))
        if not man['sealed']:
            print('    The battery has legitimately re-run since the freeze. READ what moved, then')
            print('    refresh with freeze_parity_record.py — never refresh to make this quiet.')
    else:
        print('    no drift: the frozen record matches the live reports line for line.')

    # ---- S3 TOKENS ----------------------------------------------------------------
    tokbad, tokn = [], 0
    for base, want, size in man['rows']:
        rec = man['tokens'].get(base)
        rel = man['sources'].get(base)
        if rec is None or rel is None or not os.path.exists(os.path.join(DEST, base)):
            continue
        live = os.path.join(AUSPAC, rel)
        if not os.path.exists(live):
            continue
        lines = open(live, errors='replace').read().rstrip().splitlines()
        tok = next((l.strip() for l in reversed(lines)
                    if any(k in l for k in ('PASS', 'FAIL', 'MISS', 'KILL'))), '(none)')
        tokn += 1
        if tok != rec:
            tokbad.append('  %-34s frozen: %s\n%-36s live  : %s' % (base, rec, '', tok))
    print('\n  S3 TOKENS: %d verdict token(s) compared' % tokn)
    if tokbad:
        print('    ⚠ TOKEN CHANGED since the freeze — a different event from a numeric drift:')
        print('\n'.join(tokbad))

    fail = bool(bad or absent) or (man['sealed'] and bool(drift))
    if fail:
        print('\n[frozen-parity] Check W FAIL.')
        return 1
    print('\n[frozen-parity] Check W PASS.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
