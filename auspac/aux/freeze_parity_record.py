#!/usr/bin/env python3
"""freeze_parity_record.py -- take (or refresh) the frozen parity record.

Scoping §6 tail, driver §4 item 1: "Freeze the parity record as evidence -- never re-run
post-cutover." The parity record is what anchors AUSPAC to the last CERTIFIED ll vintage.
§1.-68 accepted the loss of the R1/R2 BK uniqueness certificate on the understanding that the
parity record carries the evidence instead; if that record can be silently re-run or edited
after cutover, nothing carries it.

WHAT THIS DOES. Copies the eleven battery reports into auspac/parity/frozen_parity_record/
and writes MANIFEST.txt with a SHA-256 per file, AUSPAC model's own hash, the register entry
and the date.

⚠ THE FREEZE IS DATED AND REFRESHABLE UNTIL CUTOVER, THEN SEALED. Taking it today captures a
PRE-cutover state, which is correct -- but the battery will legitimately be re-run again before
cutover, and a freeze that silently goes stale is worse than none. So MANIFEST.txt carries a
SEALED flag:
    SEALED: no   -- drift against the live reports is a NOTE (refresh with --refresh)
    SEALED: yes  -- drift is a FAILURE; the record is evidence and must not move
Set it at cutover, in the same commit as the handover register entry, with --seal.

Usage:
  python3 auspac/aux/freeze_parity_record.py            # take/refresh (refuses if SEALED)
  python3 auspac/aux/freeze_parity_record.py --seal     # seal it (cutover only)
"""
import os
import sys
import shutil
import hashlib
import datetime

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
AUSPAC = os.path.join(REPO, 'auspac')
DEST = os.path.join(AUSPAC, 'parity', 'frozen_parity_record')
MANIFEST = os.path.join(DEST, 'MANIFEST.txt')

# The eleven battery reports, in the driver §7 order. The list is EXPLICIT: a glob would
# silently widen or narrow the record as files come and go, and the record's whole value is
# that its contents are stated.
RECORD = [
    'probes/pf_phase0_report.txt',
    'probes/pf_phase2_report.txt',
    'parity/pf_monetary_irf_report.txt',
    'parity/pf_e2_e3_report.txt',
    'gates/pf_gates_auspac_report.txt',
    'gates/pilot_gate_report.txt',
    'parity/monetary_irf_report.txt',
    'parity/tot_parking_report.txt',
    'parity/govt_shock_report.txt',
    'parity/cutover_package_report.txt',
    'probes/rb3a_probe_report.txt',
]


def sha(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(65536), b''):
            h.update(chunk)
    return h.hexdigest()


def sealed():
    if not os.path.exists(MANIFEST):
        return False
    for ln in open(MANIFEST):
        if ln.startswith('SEALED:'):
            return ln.split(':', 1)[1].strip().lower() == 'yes'
    return False


def main():
    do_seal = '--seal' in sys.argv
    # ⭐ --refreeze: the VERSIONED re-freeze R6 (register §1.-343) ruled for ladder row 5.4.
    # WHY IT EXISTS. The refusal below is right -- a post-cutover re-take IS a register decision
    # -- but until now there was no verb for one, so the only route was hand-editing `SEALED: yes`
    # to `no`, which is exactly the silent edit this record exists to prevent. Worse, `--seal`
    # alone does NOT copy the fresh reports (`if not do_seal: shutil.copy2` below), so sealing a
    # drifted record would have sealed the STALE copies while claiming to be current; and the
    # `--refresh` this file's own docstring promises was never parsed. --refreeze copies fresh AND
    # re-seals in one auditable step, and REQUIRES --register= so the citation cannot go stale the
    # way the §1.-232 vintage's did.
    do_refreeze = '--refreeze' in sys.argv
    if do_refreeze:
        if not [a for a in sys.argv if a.startswith('--register=')]:
            sys.exit('freeze_parity_record: --refreeze REQUIRES --register="<entry + date>". A '
                     're-freeze without its deciding entry is the stale-citation defect this '
                     'flag exists to avoid.')
        do_seal = False          # copy fresh below ...
    if sealed() and not do_seal and not do_refreeze:
        sys.exit('freeze_parity_record: the record is SEALED. It is evidence and must not be\n'
                 '  re-taken. If a post-cutover re-run is genuinely needed, that is a register\n'
                 '  decision, not a command-line flag.')
    if do_seal and not os.path.exists(MANIFEST):
        sys.exit('freeze_parity_record: nothing to seal -- take the freeze first.')

    os.makedirs(DEST, exist_ok=True)
    rows, missing = [], []
    for rel in RECORD:
        src = os.path.join(AUSPAC, rel)
        if not os.path.exists(src):
            missing.append(rel)
            continue
        dst = os.path.join(DEST, os.path.basename(rel))
        if not do_seal:
            shutil.copy2(src, dst)
        rows.append((os.path.basename(rel), rel, sha(dst), os.path.getsize(dst)))
    if missing:
        sys.exit('freeze_parity_record: FATAL, %d report(s) absent -- run the battery first:\n  %s'
                 % (len(missing), '\n  '.join(missing)))

    mod = os.path.join(AUSPAC, 'model', 'consumption_joint.mod')
    with open(MANIFEST, 'w') as f:
        f.write('MANIFEST -- the AUSPAC FROZEN PARITY RECORD\n')
        f.write('=' * 78 + '\n\n')
        f.write('WHY THIS EXISTS. §1.-68 accepted the loss of the R1/R2 BK uniqueness certificate\n')
        f.write('on the understanding that the PARITY RECORD carries the evidence in its place,\n')
        f.write('anchored to the last certified ll vintage. A record that can be silently re-run or\n')
        f.write('edited after cutover carries nothing. These hashes are what make it evidence.\n\n')
        f.write('SEALED: %s\n' % ('yes' if (do_seal or do_refreeze) else 'no'))
        if do_refreeze:
            f.write('  -- RE-FROZEN and re-sealed under the register entry cited below (a versioned\n')
            f.write('     re-freeze, not a fresh take). Drift against the live reports is again a FAILURE.\n')
        elif do_seal:
            f.write('  -- sealed at cutover. Any drift against the live reports is now a FAILURE.\n')
        else:
            f.write('  -- NOT yet sealed: this is a dated pre-cutover snapshot, refreshable while the\n')
            f.write('     battery legitimately re-runs. Drift is a NOTE, not a failure. Seal it at\n')
            f.write('     cutover, in the same commit as the handover register entry.\n')
        f.write('taken:  %s\n' % datetime.date.today().isoformat())
        f.write('auspac model consumption_joint.mod sha256: %s\n' % sha(mod))
        # The register citation is the freeze's provenance and MUST move with each
        # re-freeze (the first vintage hardcoded §1.-122 and the line went stale at the
        # §1.-232 re-freeze -- CLAUDE.md's staleness doctrine). Passed on the command
        # line so a refresh cannot silently reuse the old citation.
        regarg = [a.split('=', 1)[1] for a in sys.argv if a.startswith('--register=')]
        if not do_seal and not regarg:
            sys.exit('freeze_parity_record: pass --register="<register entry + date>" -- the '
                     'freeze citation must name the decision that took it.')
        if regarg:
            f.write('register: %s\n\n' % regarg[0])
        else:
            f.write('register: (unchanged from the freeze; see the taking entry above)\n\n')
        f.write('%-34s %-64s %10s\n' % ('file', 'sha256', 'bytes'))
        for base, rel, h, n in rows:
            f.write('%-34s %-64s %10d\n' % (base, h, n))
        f.write('\nsource paths (under auspac/):\n')
        for base, rel, h, n in rows:
            f.write('  %-34s <- %s\n' % (base, rel))
        f.write('\nVERDICT TOKENS AT THE TIME OF FREEZING:\n')
        for base, rel, h, n in rows:
            txt = open(os.path.join(DEST, base), errors='replace').read().rstrip().splitlines()
            tok = next((l for l in reversed(txt) if any(
                k in l for k in ('PASS', 'FAIL', 'MISS', 'KILL'))), '(no token found)')
            f.write('  %-34s %s\n' % (base, tok.strip()))
    print('freeze_parity_record: %s %d report(s) -> %s'
          % ('SEALED' if do_seal else 'froze', len(rows), os.path.relpath(DEST, REPO)))
    print('  manifest: %s' % os.path.relpath(MANIFEST, REPO))
    return 0


if __name__ == '__main__':
    sys.exit(main())
