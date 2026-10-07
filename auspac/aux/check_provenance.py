#!/usr/bin/env python3
"""check_provenance.py -- CHECK V: every LIVE auspac coefficient carries a provenance tag, and
the tag is attached to the value that is actually live.

WHY THIS EXISTS (roadmap stage 4, scoping §7; register §1.-102)
Stage 4's exit criterion is "every live auspac coefficient carries a provenance tag
(estimated-in-auspac / imposed-with-citation / ported-pending), none left silently ported".
Until now that was a sentence. AUSPAC's block reports DO label their parameters -- each
prints `estimated:` / `imposed (disclosed):` / `ported (READ)` / `minted ...` sections --
but nothing read those sections back against what reaches the joint model, so a parameter
could be (a) live and absent from every report (a silent port), or (b) reported under a
label with a value that is no longer the live one (a stale provenance claim). Both are the
repo's dominant failure mode, staleness, in the one place the coefficient policy lives.

WHAT IT CHECKS
Section 1. THE LIVE SET is read from auspac/simulation/estimation/<block>/parameter-values.inc
  -- the cherrypicked values `aggregate()` writes into consumption_joint.mod. That is the
  authoritative "what is live", never a block's .mod placeholder and never prose.
Section 2. EACH LIVE PARAMETER is classified from the block reports
  (auspac/blocks/*_block_report.txt). A report line `  <name> = <value>` inherits the class
  of the most recent section header above it:
      ESTIMATED  'estimated'                       (dyn_ols / sur / pac.estimate.nls here)
      IMPOSED    'imposed'                         (theory target, disclosed)
      PORTED     'ported' / 'READ from'            (production's compiled value, read not typed)
      DERIVED    'derived'                         (computed from ported/estimated inputs)
      MINTED     'minted'                          (the Design II h-vector / GN scalars --
                                                    their guard is the mint bijection wall)
  h_pac_* and pac_*_growth_neutrality_correction are MINTED by name. A parameter matched in
  NO report is UNTAGGED -- the silent port this check exists for.
Section 3. THE VALUE BEHIND THE TAG must be the live one: |report - live| <= 1e-8 relative
  (reports print 10 decimals). A tag on a stale value is a stale claim, not a tag.
Section 4. A RATCHET over auspac/aux/provenance_pin.txt: an UNTAGGED parameter FAILS unless
  it carries a hand-adjudicated verdict there (the Check M / Check T doctrine -- adjudicate
  once, fire on the NEXT case). Verdicts: ESTIMATED / IMPOSED / PORTED / DERIVED / MINTED
  (an adjudicated class, with the reason), or OPEN (a live silent port -- FAILS).
  ⚠ A pin is the second-best place for a tag; the block report is the right one. The
  advisory lists pinned parameters so the debt stays visible.

NEGATIVE CONTROLS (a guard that cannot be seen failing proves nothing, §1.-56):
  NC1 a synthetic live parameter injected into a temporary copy of the live set must surface
      UNTAGGED; NC2 a synthetic report line carrying a WRONG value for a live parameter must
      surface as a value mismatch. Both run through the same classifier.

STATED LIMITS: the classifier reads section HEADERS, so a report that labels a parameter in
running prose only ("au_binv_ygap ... ESTIMATED") is read by the nearest header above it;
mis-classifications are adjudicated in the pin, never filtered heuristically. It checks that a
tag EXISTS and is attached to the live value -- it does not judge whether an imposition is
justified (that is the coefficient policy and the register's business).

Exit 0 = every live parameter tagged (in a report or, advisory, in the pin), every tagged
value live, both controls fire. Usage: python3 auspac/aux/check_provenance.py [--verbose]
"""
import os
import re
import sys
import glob

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
AUSPAC = os.path.join(REPO, 'auspac')
EST = os.path.join(AUSPAC, 'simulation', 'estimation')
REPORTS = os.path.join(AUSPAC, 'blocks')
PIN = os.path.join(AUSPAC, 'aux', 'provenance_pin.txt')
RELTOL = 1e-8

CLASSES = ('ESTIMATED', 'IMPOSED', 'PORTED', 'DERIVED', 'MINTED')
# header keyword -> class; order matters where a header names two (e.g. "ported (READ) +
# PV-anchor weights (derived)" is a PORTED section whose derived members are still
# production-sourced arithmetic -- the pin adjudicates the few that matter).
HEADER_RULES = [
    (re.compile(r'minted', re.I), 'MINTED'),
    (re.compile(r'comparator', re.I), None),          # a comparator section tags nothing
    (re.compile(r'perceived', re.I), None),           # a PERCEIVED companion law is NOT the live
                                                      # law (README: pval vs pval_block) -- its
                                                      # value line is not a claim about the live one
    (re.compile(r'\bimposed\b', re.I), 'IMPOSED'),
    (re.compile(r'\bestimated\b', re.I), 'ESTIMATED'),
    (re.compile(r'\bported\b|READ from', re.I), 'PORTED'),
    (re.compile(r'\bderived\b', re.I), 'DERIVED'),
]
VALLINE = re.compile(r'^\s{2,}([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([-+]?[0-9]*\.?[0-9]+(?:[eE][-+]?[0-9]+)?)')
INCLINE = re.compile(r'^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([-+]?[0-9]*\.?[0-9]+(?:[eE][-+]?[0-9]+)?)\s*;')


def read(path):
    with open(path, encoding='utf-8', errors='replace') as fh:
        return fh.read()


def live_set(est_root=EST):
    """name -> (value, block) from every parameter-values.inc."""
    out = {}
    for inc in sorted(glob.glob(os.path.join(est_root, '*', 'parameter-values.inc'))):
        block = os.path.basename(os.path.dirname(inc))
        for line in read(inc).split('\n'):
            m = INCLINE.match(line)
            if m:
                out[m.group(1)] = (float(m.group(2)), block)
    return out


def classify_reports(report_paths):
    """name -> list of (class, value, report, lineno) for every tagged value line."""
    tags = {}
    for rp in report_paths:
        mode = None
        for ln, line in enumerate(read(rp).split('\n'), 1):
            m = VALLINE.match(line)
            if m:
                # an INLINE tag on the value line itself wins over the section header --
                # "(ESTIMATED; production CALIBRATES ...)" inside an imposed section is estimated
                cls = mode
                tail = line[m.end():]
                for rx, c in HEADER_RULES:
                    if rx.search(tail):
                        cls = c
                        break
                if cls is not None:
                    tags.setdefault(m.group(1), []).append((cls, float(m.group(2)), os.path.relpath(rp, REPO), ln))
                continue
            # a header/prose line may move the mode; a blank line does not
            if not line.strip():
                continue
            for rx, cls in HEADER_RULES:
                if rx.search(line):
                    mode = cls
                    break
    return tags


def by_name_class(name):
    if name.startswith('h_pac_') or name.endswith('_growth_neutrality_correction'):
        return 'MINTED'
    return None


def load_pin():
    out = {}
    if not os.path.isfile(PIN):
        return out
    for raw in read(PIN).split('\n'):
        line = raw.split('#', 1)[0].strip()
        if not line:
            continue
        parts = line.split(None, 1)
        if len(parts) == 2:
            out[parts[1].strip()] = parts[0].strip()
    return out


def evaluate(live, tags):
    """Return (untagged, mismatched, classed) over the live set."""
    untagged, mismatched, classed = [], [], {}
    for name, (val, block) in sorted(live.items()):
        cls = by_name_class(name)
        entries = tags.get(name, [])
        if cls is None and not entries:
            untagged.append((name, val, block))
            continue
        if cls is None:
            cls = entries[0][0]            # the formal section list comes first in every report
        classed[name] = cls
        for (c, rv, rp, ln) in entries:
            if abs(rv - val) > RELTOL * max(1.0, abs(val)):
                mismatched.append((name, val, rv, rp, ln))
    return untagged, mismatched, classed


def main():
    verbose = '--verbose' in sys.argv
    live = live_set()
    reports = sorted(glob.glob(os.path.join(REPORTS, '*_block_report.txt')))
    tags = classify_reports(reports)
    untagged, mismatched, classed = evaluate(live, tags)
    pin = load_pin()

    print('CHECK V -- AUSPAC coefficient PROVENANCE guard (roadmap stage 4 exit criterion)')
    print('  live set    : %d parameters from %d parameter-values.inc' % (len(live), len(glob.glob(os.path.join(EST, '*', 'parameter-values.inc')))))
    print('  reports     : %d block reports, %d tagged value lines' % (len(reports), sum(len(v) for v in tags.values())))
    counts = {c: sum(1 for v in classed.values() if v == c) for c in CLASSES}
    print('  classes     : ' + '  '.join('%s %d' % (c, counts[c]) for c in CLASSES) + '  UNTAGGED %d' % len(untagged))
    if verbose:
        for name in sorted(classed):
            print('    [%-9s] %-60s %+.10g' % (classed[name], name, live[name][0]))

    # ------------------------------------------------------------ negative controls
    import tempfile, shutil
    tmp = tempfile.mkdtemp()
    try:
        shutil.copytree(EST, os.path.join(tmp, 'est'))
        with open(os.path.join(tmp, 'est', 'consumption', 'parameter-values.inc'), 'a') as fh:
            fh.write('\nzz_control_untagged = 0.123;\n')
        ctrl_live = live_set(os.path.join(tmp, 'est'))
        ctrl_rep = os.path.join(tmp, 'zz_control_block_report.txt')
        with open(ctrl_rep, 'w') as fh:
            fh.write('estimated:\n  au_taylor_rho            = +0.5000000000\n')
        ctrl_tags = classify_reports(reports + [ctrl_rep])
        u2, m2, _ = evaluate(ctrl_live, ctrl_tags)
    finally:
        shutil.rmtree(tmp)
    nc1 = any(u[0] == 'zz_control_untagged' for u in u2)
    nc2 = any(m[0] == 'au_taylor_rho' and abs(m[2] - 0.5) < 1e-12 for m in m2)
    print('  NEGATIVE CONTROL NC1: a synthetic live parameter with no report tag surfaces UNTAGGED : %s' % nc1)
    print('  NEGATIVE CONTROL NC2: a synthetic report line tagging au_taylor_rho at 0.5 surfaces as a')
    print('    value mismatch against the live %.10f : %s' % (live['au_taylor_rho'][0], nc2))

    ok = True
    still_open, pinned = [], []
    for name, val, block in untagged:
        v = pin.get(name)
        if v is None or v == 'OPEN':
            still_open.append((name, val, block, v))
        else:
            pinned.append((name, val, block, v))
    if pinned:
        print('  ADVISORY: %d live parameter(s) tagged ONLY in the pin (the block report is the right\n'
              '    place for a tag; a pin is the ratchet, not the home):' % len(pinned))
        for name, val, block, v in pinned:
            print('      %-10s %-40s %+.10g  (%s)' % (v, name, val, block))
    dead = sorted(k for k in pin if k in classed)
    if dead:
        print('  ADVISORY: %d pin entr%s now tagged in a report and can be pruned: %s'
              % (len(dead), 'y' if len(dead) == 1 else 'ies', ', '.join(dead)))
    if still_open:
        ok = False
        print('\nFAIL -- %d LIVE parameter(s) with NO provenance tag in any block report and no\n'
              '  adjudicated pin entry (a SILENT PORT until tagged):' % len(still_open))
        for name, val, block, v in still_open:
            print('  %-40s = %+.10g   (reaches the joint model via %s)%s' % (name, val, block, '  [pinned OPEN]' if v == 'OPEN' else ''))
        print('  pin line format, once adjudicated:   ESTIMATED|IMPOSED|PORTED|DERIVED|MINTED   <name>   # why')
    if mismatched:
        ok = False
        print('\nFAIL -- %d report value(s) that are NOT the live value (a tag on a stale number):' % len(mismatched))
        for name, val, rv, rp, ln in mismatched:
            print('  %-40s live %+.10g  report %+.10g  at %s:%d' % (name, val, rv, rp, ln))
    if not (nc1 and nc2):
        ok = False
        print('\nFAIL -- a negative control did NOT fire; a passing run would mean nothing.')
    print('\nCHECK V: %s' % ('PASS' if ok else 'FAIL'))
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
