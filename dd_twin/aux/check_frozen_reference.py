#!/usr/bin/env python3
"""check_frozen_reference.py -- CHECK FZ: the FEATURE REFERENCE archive/au_pac.mod is FROZEN (register §1.-695, 2026-09-29).

WHY. Since the cutover (2026-09-26, §1.-614/-615) the dd-form model in dd_twin/ is the model of record and au_pac.mod is the
feature reference it was ported from. au_pac.mod had not changed since 2026-08-20, yet CLAUDE.md still told every session that
register §3 items 1-10 were its standing battery. Two models kept "live" is the staleness hazard CLAUDE.md names as this project's
dominant failure mode: a battery nobody needs to run goes stale, and a stale report reads as evidence. The fix is to make the
freeze SELF-ASSERTING, not a sentence: the reference, its minting inputs and its two record artefacts are pinned by git blob
hash here, the pre-commit hook blocks a commit that changes any of them, and the dd-form guard sweep runs this check.

WHAT IS FROZEN (frozen_reference_pin.txt beside this file):
  the model            archive/au_pac.mod, archive/au_pac_model_data.csv
  its minting inputs   archive/aux/aux_*.mod (the belief satellites whose h-vectors are pasted into au_pac.mod), build_pv_var.m
  its record           archive/aux/model_object.json and archive/pins/CURRENT_IRF_PINS.txt (the certified ll IRFs), AND their
                       copies in dd_twin/ported/, which the dd-form model reads (PORTED parameter values in the blocks; Checks
                       G/I for prose that describes the reference; the comparator columns). Since §1.-714 the reference is
                       ARCHIVED in archive/ (it was dynare/); a copy that differs from its original fails this check.
Gate REPORTS (archive/gates/*_report.txt) are not frozen: re-running a gate on a frozen model rewrites a report, which is harmless.

CONSEQUENCE. A frozen model cannot drift, so its consumer-side checks (register §3 items 7-10: Appendix C/D, Appendix B, Check I,
Check J) stay valid without re-running the MATLAB battery (items 1-6). The battery is owed again only after an UNFREEZE.

UNFREEZE. A change is allowed only against a register entry that rules it: the heading `### 1.-NNN` must exist in
research/open project issues.md and contain the word UNFREEZE. Then:
  AUSPAC_UNFREEZE=1.-NNN git commit ...                         # the hook lets the frozen files through, citing the entry
  python3 dd_twin/aux/check_frozen_reference.py --repin 1.-NNN   # re-pins the new hashes, citing the same entry
and the full register §3 battery (items 1-10) is owed on the changed reference before the commit.

USAGE
  python3 dd_twin/aux/check_frozen_reference.py              # working tree vs the pin (the sweep form)
  python3 dd_twin/aux/check_frozen_reference.py --staged     # the index vs the pin, for staged frozen paths (the hook form)
  python3 dd_twin/aux/check_frozen_reference.py --repin 1.-NNN
Exit 0 PASS / 1 FAIL / 2 cannot run. The last printed line starts with "CHECK FZ:".
"""
import glob, os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
PIN = os.path.join(HERE, 'frozen_reference_pin.txt')
REGISTER = os.path.join(REPO, 'research', 'open project issues.md')
# Since §1.-714 (2026-10-01) the reference lives in archive/ (it was dynare/), and the dd model reads its two inputs from COPIES in
# dd_twin/ported/. The originals and the copies are all frozen, so the copies can never drift from the archived record.
FIXED = ['archive/au_pac.mod', 'archive/au_pac_model_data.csv', 'archive/aux/build_pv_var.m',
         'archive/aux/model_object.json', 'archive/pins/CURRENT_IRF_PINS.txt',
         'dd_twin/ported/model_object.json', 'dd_twin/ported/CURRENT_IRF_PINS.txt']
PATTERNS = [r'^archive/aux/aux_[^/]*\.mod$']


def git(*args, check=True):
    r = subprocess.run(['git', *args], cwd=REPO, capture_output=True, text=True)
    if check and r.returncode != 0:
        raise RuntimeError('git %s: %s' % (' '.join(args), r.stderr.strip()))
    return r.stdout


def frozen_set_on_disk():
    s = set(FIXED)
    for p in glob.glob(os.path.join(REPO, 'archive', 'aux', 'aux_*.mod')):
        s.add(os.path.relpath(p, REPO))
    return sorted(s)


def is_frozen_path(p):
    return p in FIXED or any(re.match(rx, p) for rx in PATTERNS)


def read_pin():
    if not os.path.isfile(PIN):
        return None, {}
    hdr, rows = [], {}
    for line in open(PIN, encoding='utf-8'):
        line = line.rstrip('\n')
        if line.startswith('#') or not line.strip():
            hdr.append(line); continue
        sha, path = line.split(None, 1)
        rows[path.strip()] = sha
    return hdr, rows


def worktree_blob(path):
    full = os.path.join(REPO, path)
    if not os.path.isfile(full):
        return None
    return git('hash-object', '--', path).strip()


def staged_blob(path):
    out = git('ls-files', '-s', '--', path, check=False).split()
    return out[1] if len(out) >= 2 else None


def ruling_exists(ref):
    ref = ref.lstrip('§')
    if not re.fullmatch(r'1\.-\d+', ref):
        return False, 'the reference must look like 1.-NNN'
    try:
        txt = open(REGISTER, encoding='utf-8').read()
    except OSError as e:
        return False, 'register unreadable: %s' % e
    m = re.search(r'^### %s [^\n]*' % re.escape(ref), txt, re.M)
    if not m:
        return False, 'no register heading "### %s" in research/open project issues.md' % ref
    if 'UNFREEZE' not in m.group(0) and ref != '1.-695':
        return False, 'register heading %s does not contain the word UNFREEZE' % ref
    return True, m.group(0)[:160]


def repin(ref):
    ok, why = ruling_exists(ref)
    if not ok:
        print('CHECK FZ: REPIN REFUSED -- %s' % why); return 1
    rows = []
    for p in frozen_set_on_disk():
        b = worktree_blob(p)
        if b is None:
            print('CHECK FZ: REPIN REFUSED -- %s is missing' % p); return 1
        rows.append('%s  %s' % (b, p))
    with open(PIN, 'w', encoding='utf-8') as f:
        f.write('# frozen_reference_pin.txt -- CHECK FZ (dd_twin/aux/check_frozen_reference.py). git blob sha1 of every file of the\n')
        f.write('# FROZEN feature reference archive/au_pac.mod. Written ONLY by --repin, citing the register entry that rules it.\n')
        f.write('# PIN-CLASS: ADJUDICATED -- blob hashes written only by --repin citing an UNFREEZE register entry; no run writes them\n')
        f.write('# pinned under: §%s\n' % ref.lstrip('§'))
        f.write('\n'.join(rows) + '\n')
    print('CHECK FZ: REPINNED -- %d files under §%s' % (len(rows), ref.lstrip('§')))
    return 0


def main():
    args = sys.argv[1:]
    if '--repin' in args:
        i = args.index('--repin')
        if i + 1 >= len(args):
            print('CHECK FZ: usage --repin 1.-NNN'); return 2
        return repin(args[i + 1])
    hdr, pin = read_pin()
    if hdr is None:
        print('CHECK FZ: CANNOT RUN -- %s missing (create it with --repin 1.-695)' % os.path.relpath(PIN, REPO)); return 2
    under = next((h.split(':', 1)[1].strip().lstrip('§') for h in hdr if h.startswith('# pinned under:')), '?')
    staged_mode = '--staged' in args
    unfreeze = os.environ.get('AUSPAC_UNFREEZE', '').strip()
    bad = []
    if staged_mode:
        staged = [l.strip() for l in git('diff', '--cached', '--name-only', '--diff-filter=ACMD').splitlines() if l.strip()]
        paths = [p for p in staged if is_frozen_path(p)]
        for p in paths:
            b = staged_blob(p)
            if p not in pin:
                bad.append('%s is a NEW file in the frozen set' % p)
            elif b is None:
                bad.append('%s is DELETED in the index' % p)
            elif b != pin[p]:
                bad.append('%s changed (pinned %s, staged %s)' % (p, pin[p][:12], b[:12]))
        scope = '%d staged frozen path(s)' % len(paths)
    else:
        for p in sorted(set(pin) | set(frozen_set_on_disk())):
            b = worktree_blob(p)
            if p not in pin:
                bad.append('%s is a NEW file in the frozen set' % p)
            elif b is None:
                bad.append('%s is MISSING from the working tree' % p)
            elif b != pin[p]:
                bad.append('%s changed (pinned %s, working tree %s)' % (p, pin[p][:12], b[:12]))
        scope = '%d frozen files' % len(pin)
    if not bad:
        print('CHECK FZ: PASS -- %s match the pin (frozen under §%s)' % (scope, under)); return 0
    for m in bad:
        print('  FROZEN: ' + m)
    if unfreeze:
        ok, why = ruling_exists(unfreeze)
        if ok:
            print('CHECK FZ: PASS (UNFREEZE §%s: %s) -- %d change(s) admitted; re-pin with --repin %s and run register §3 items 1-10'
                  % (unfreeze.lstrip('§'), why, len(bad), unfreeze.lstrip('§')))
            return 0
        print('  AUSPAC_UNFREEZE=%s not accepted: %s' % (unfreeze, why))
    print('CHECK FZ: FAIL -- %d change(s) to the FROZEN feature reference (au_pac.mod; §1.-695). The model of record is dd_twin/. '
          'To change the reference, rule it in a register entry whose heading contains UNFREEZE and commit with '
          'AUSPAC_UNFREEZE=1.-NNN.' % len(bad))
    return 1


if __name__ == '__main__':
    sys.exit(main())
