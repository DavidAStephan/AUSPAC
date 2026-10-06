#!/usr/bin/env python3
"""ct_diff.py -- the class table, CELL BY CELL, before vs after (charter §9: "read the class-table diff cell by cell against the
previous battery of record before any sentence about what moved"; equal counts hide offsetting moves).

    python3 ct_diff.py                    # git HEAD's dd_twin/probes/class_table_report.txt vs the working tree
    python3 ct_diff.py REV                # that git revision vs the working tree
    python3 ct_diff.py BEFORE.txt AFTER.txt
Prints every (shock, leg, regime) whose value moved by more than --tol (default 0.005), every verdict change (INSIDE/OUTSIDE/NA),
every SIGN change, and cells present on one side only. Parses with check_three_regime.parse_table -- the scoreboard's own parser.
Exit 0 always: an instrument, not a gate."""
import os, subprocess, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'dd_twin', 'aux'))
import check_three_regime as C  # noqa: E402
REL = 'dd_twin/probes/class_table_report.txt'
args = [a for a in sys.argv[1:] if not a.startswith('--')]
tol = 0.005
for a in sys.argv[1:]:
    if a.startswith('--tol='): tol = float(a.split('=', 1)[1])
def git_show(rev): return subprocess.check_output(['git', '-C', ROOT, '--no-pager', 'show', f'{rev}:{REL}'], text=True)
if len(args) == 2: before, after = open(args[0]).read(), open(args[1]).read()
else: before, after = git_show(args[0] if args else 'HEAD'), open(os.path.join(ROOT, REL)).read()
A, B = C.parse_table(before), C.parse_table(after)
REG = [('R0', 'R0'), ('MCE', 'PF'), ('HY', 'HY')]
moved = vch = sch = 0
for key in sorted(set(A) | set(B)):
    if key not in A: print('  + NEW CELL   %s/%s  band %s' % (key[0], key[1], B[key]['band'])); continue
    if key not in B: print('  - GONE CELL  %s/%s' % key); continue
    for rn, col in REG:
        (va, da), (vb, db) = A[key][col], B[key][col]
        if va is None or vb is None:
            if (va is None) != (vb is None): print('  ~ %-4s %s/%s  %s -> %s' % (rn, key[0], key[1], va, vb))
            continue
        tags = []
        if abs(vb - va) > tol: tags.append('moved %+.4f' % (vb - va)); moved += 1
        if da != db: tags.append('VERDICT %s -> %s' % (da, db)); vch += 1
        if (va > 0) != (vb > 0) and va != 0 and vb != 0: tags.append('⛔ SIGN'); sch += 1
        if tags:
            print('  %-4s %-34s %+9.4f @Q%-4s -> %+9.4f @Q%-4s  band %-14s %s' % (rn, key[0] + '/' + key[1], va, A[key]['q'][col], vb, B[key]['q'][col], B[key]['band'], '; '.join(tags)))
print('ct_diff: %d cell(s) before, %d after; %d moved > %g, %d verdict change(s), %d sign change(s)' % (len(A), len(B), moved, tol, vch, sch))
