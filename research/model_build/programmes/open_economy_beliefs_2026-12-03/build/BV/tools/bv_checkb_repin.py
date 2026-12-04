#!/usr/bin/env python3
"""bv_checkb_repin.py -- row BV, Check B after adoption (PROVISIONAL DECISION of 2026-12-03, built in by the BV fixer; BV_SPEC section 11).
Usage:  python3 bv_checkb_repin.py --root <tree> [--set A|B] [--write]

Check B (auspac/aux/check_belief_fidelity.py) scores the minted h-vectors against the reference's FROZEN literals and ratchets, per block, the
REPRODUCED weight and the sign-agreement counts (auspac/aux/belief_fidelity_pin.txt). A re-estimated belief core re-mints every h, so every
ratio moves on adoption. The provisional decision: after adoption the pin is RE-PINNED against the new mint (a self-consistency pin, not a
fidelity gain), and the re-pin is DISCLOSED in the pin file itself.

How: the tree's own checker, verdicts, resync file, archive/au_pac.mod and joint are copied into build/BV/tmp/bv_scratch/checkb/ WITHOUT the pin;
the checker's own no-pin branch (check_belief_fidelity.py:536-547) then writes the current measurement as a baseline there. Its data rows are
compared with the tree's pin, row by row.
  dry run (default; bv_ws.sh W5 runs it in the workspace): prints every row old -> new; writes nothing in the tree.
      Token 'CHECKB REPIN: DRY RUN DONE (<n> of <m> rows would change)'.
  --write (the landing tail, on the tree being landed): the tree's pin keeps every comment line (its PIN-CLASS header among them), each data
      row is replaced by the measured one, a '# ROW BV2 RE-PIN' disclosure line (with the superseded rows) is inserted above the first data
      row; then the tree's checker must print 'CHECK B: PASS'. Token 'CHECKB REPIN: DONE' -- never after a failed re-check ('CHECKB REPIN: STOP').
The checker's negative control NC4 opens a temporary file: TMPDIR is pointed at build/BV/tmp/ so nothing lands in the system temp directory."""
import argparse, datetime, os, shutil, subprocess, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'lib'))
import bv_lib as L

COPY = [os.path.join('auspac', 'aux', 'check_belief_fidelity.py'), os.path.join('auspac', 'aux', 'belief_fidelity_verdicts.txt'),
        os.path.join('auspac', 'aux', 'prod_h_resync.json'), os.path.join('archive', 'au_pac.mod'), L.JOINT_REL]
PIN = os.path.join('auspac', 'aux', 'belief_fidelity_pin.txt')


def rows(text):
    out = {}
    for ln in text.splitlines():
        if ln.startswith('#') or not ln.strip():
            continue
        k = ln.split('|')[0].strip()
        assert k not in out, 'bv_checkb_repin: block %s pinned twice' % k
        out[k] = ln
    return out


def measure(tree, sc, env):
    """The checker's current measurement of a tree, as pin rows: the tree's inputs copied to sc WITHOUT the pin, so the copy's own no-pin
    branch writes a baseline there."""
    if os.path.isdir(sc):
        shutil.rmtree(sc)
    for rel in COPY:
        src = os.path.join(tree, rel)
        if not os.path.isfile(src):
            assert rel.endswith('prod_h_resync.json'), 'bv_checkb_repin: %s is absent' % src
            continue
        os.makedirs(os.path.dirname(os.path.join(sc, rel)), exist_ok=True)
        shutil.copy2(src, os.path.join(sc, rel))
    out = run_check(sc, env)
    assert 'NO PIN -- writing the current measurement' in out and os.path.isfile(os.path.join(sc, PIN)), \
        'bv_checkb_repin: the checker copy did not write a baseline:\n' + out[-1500:]
    return rows(L.rd(os.path.join(sc, PIN)))


def run_check(tree, env):
    r = subprocess.run([sys.executable, os.path.join(tree, 'auspac', 'aux', 'check_belief_fidelity.py')], capture_output=True, text=True, env=env)
    return r.stdout + r.stderr


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--root', required=True)
    ap.add_argument('--set', default='?')
    ap.add_argument('--write', action='store_true')
    a = ap.parse_args()
    root = os.path.abspath(a.root)
    tmpd = os.path.join(L.B, 'tmp')
    os.makedirs(tmpd, exist_ok=True)
    env = dict(os.environ, TMPDIR=tmpd)
    sc = os.path.join(os.environ.get('BV_SCRATCH') or L.SCRATCH, 'checkb')
    new = measure(root, os.path.join(sc, 'tree'), env)
    recm = measure(L.REPO, os.path.join(sc, 'record'), env)   # the record's own measurement: separates the record's slack from the adoption's moves
    pin_text = L.rd(os.path.join(root, PIN))
    old = rows(pin_text)
    assert set(new) == set(old), 'bv_checkb_repin: the measured blocks %s are not the pinned blocks %s' % (sorted(new), sorted(old))
    ch = [k for k in old if [x.strip() for x in old[k].split('|')] != [x.strip() for x in new[k].split('|')]]
    norm = lambda s: [x.strip() for x in s.split('|')]
    for k in sorted(old):
        why = '' if k not in ch else ('   <- MOVES with the adoption' if norm(new[k]) != norm(recm.get(k, '')) else
                                      '   <- the RECORD already measures this (pre-existing ratchet slack, not the adoption)')
        print('  %-8s pinned            %s\n  %-8s record measures  %s\n  %-8s tree measures    %s%s' % (k, old[k], '', recm.get(k), '', new[k], why))
    if not a.write:
        na = sum(1 for k in ch if norm(new[k]) != norm(recm.get(k, '')))
        print('CHECKB REPIN: DRY RUN DONE (%d of %d rows would change, %d of them moved by the adoption; nothing written in %s)' % (len(ch), len(old), na, root))
        return 0
    lines, done = [], False
    for ln in pin_text.splitlines():
        if not ln.startswith('#') and ln.strip():
            if not done:
                lines.append('# ROW BV2 RE-PIN (programme OB, register 1.-1238; provisional decision 2026-12-03; set %s; %s): a SELF-CONSISTENCY re-pin '
                             'against the re-minted belief core -- every h moved with the re-estimated core, so this is NOT a fidelity gain or loss. '
                             'tools/bv_checkb_repin.py. [superseded] %s' % (a.set, datetime.date.today().isoformat(),
                                                                         ' ; '.join(old[k] for k in sorted(ch)) if ch else 'none (no row moved)'))
                done = True
            lines.append(new[ln.split('|')[0].strip()])
        else:
            lines.append(ln)
    L.wr(os.path.join(root, PIN), '\n'.join(lines) + '\n')
    chk = run_check(root, env)
    if 'CHECK B: PASS' not in chk:
        print(chk[-2000:])
        print('CHECKB REPIN: STOP (the re-pinned tree does not pass Check B; the pin in %s was rewritten -- restore it from the record)' % root)
        return 1
    print('CHECKB REPIN: DONE (%d of %d rows re-pinned in %s; CHECK B: PASS on the re-pinned tree)' % (len(ch), len(old), os.path.join(root, PIN)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
