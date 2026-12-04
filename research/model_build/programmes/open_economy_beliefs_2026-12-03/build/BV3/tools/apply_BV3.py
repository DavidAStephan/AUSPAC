#!/usr/bin/env python3
"""apply_BV3.py -- row BV3's LANDING edit (programme OB, stage 5 LAND, batch BV): the ADOPTED survivors' speeds written into the LIVE tree's block
drivers, exactly the workspace reads' edits (bv3_editlib.py) with the landing marker 'ROW BV3', so the landed pilot re-mints the same model the read
measured. NOT for RUN-1: the main session runs it only after WF-2's adjudication names the adopted runs.

USAGE
  python3 apply_BV3.py --live <candidates file> <run[,run...]>          # the live tree (the repository)
  python3 apply_BV3.py --root <copy of a tree> <candidates file> <runs>  # a dry run on a copy outside the repository or under build/BV3/tmp/
  runs: W1 (business investment), W2 (price), W3 (consumption), W6 (dwellings), W4K (hours speed), W4 (hours set); W4 and W4K are exclusive.
Every value is read from the candidates file (OWED required); every anchor asserted exactly once; a file already carrying 'ROW BV3' is refused.
The price landing keeps prices.m's AU2.B1-C1 literal half at the NEW au_pq_rer (the workspace read dropped it) and rewrites the control's message.
After it: the landing's own disclosures (disclosure 30, KNOWN_LIMITATIONS 'The behavioural speeds are the class's', the reopened rulings) are owed
by hand; this script writes none of them. Token 'APPLY BV3: DONE'."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bv3_editlib as E

argv = sys.argv[1:]
if '--live' in argv:
    root = E.REPO; argv.remove('--live')
elif '--root' in argv:
    # fix round 2 (2026-12-04): a dry run may also target a copy under build/BV3/tmp/ (the only scratch allowed inside the repository); anywhere
    # else inside the repository is still refused by bv3_editlib.workspace
    i = argv.index('--root'); rr = os.path.realpath(argv[i + 1])
    BV3TMP = os.path.realpath(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'tmp'))
    if rr.startswith(BV3TMP + os.sep) and os.path.isdir(os.path.join(rr, 'auspac', 'blocks')):
        root = rr
    else:
        root = E.workspace(argv[i + 1])
    del argv[i:i + 2]
else:
    sys.exit(__doc__)
if len(argv) != 2:
    sys.exit(__doc__)
cfile, runs = argv[0], [r.strip() for r in argv[1].split(',') if r.strip()]
if 'W4' in runs and 'W4K' in runs:
    E.die('W4 and W4K both edit the hours speed; adopt one')
bad = [r for r in runs if r not in ('W1', 'W2', 'W3', 'W6', 'W4K', 'W4')]
if bad or not runs:
    E.die(f'unknown or empty run list: {bad or runs}')
kvs = {r: E.candidate(cfile, r) for r in runs}   # every value read and checked before any file is touched
M = E.LIVE_MARK


def apply_all(root):
    for r in runs:
        apply_one(root, r)


def apply_one(root, r):
    kv = kvs[r]
    if r == 'W1':
        E.edit_binv(root, kv['au_ecm_pac_binv'], M)
    elif r == 'W2':
        E.edit_pq(root, kv['au_ecm_pac_pq'], M, live=True)
    elif r == 'W3':
        E.edit_cons(root, kv['au_ecm_pac_consumption'], M)
    elif r == 'W6':
        E.edit_ih(root, kv['au_ecm_pac_ih'], M)
    elif r == 'W4K':
        E.edit_hours_k(root, kv['au_ecm_pac_l'], M)
    elif r == 'W4':
        E.edit_hours_set(root, kv['au_ecm_pac_l'], kv['au_l_pac_L1'], kv['au_l_dy'], M)


# a rehearsal on a temporary copy of the files first, so a missing anchor in a later file cannot leave the tree half-applied. The copy lives under
# build/BV3/tmp/ (fix round 2026-12-03, finding BV3.5: not the system temp directory) and is removed afterwards.
import shutil
tmp = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'tmp', f'apply_rehearsal_{os.getpid()}')
if os.path.exists(tmp):
    E.die(f'{tmp} exists (a crashed rehearsal); remove it first')
try:
    os.makedirs(os.path.join(tmp, 'auspac', 'blocks')); os.makedirs(os.path.join(tmp, 'auspac', 'ported'))
    for f in ('business_inv.m', 'prices.m', 'prices.mod', 'consumption.m', 'dwelling.m', 'employment.m'):
        shutil.copy(os.path.join(root, 'auspac', 'blocks', f), os.path.join(tmp, 'auspac', 'blocks', f))
    shutil.copy(os.path.join(root, 'auspac', 'ported', 'model_object.json'), os.path.join(tmp, 'auspac', 'ported', 'model_object.json'))
    print('APPLY BV3: rehearsal on a temporary copy')
    apply_all(tmp)
finally:
    shutil.rmtree(tmp, ignore_errors=True)
print('APPLY BV3: rehearsal passed; applying')
apply_all(root)
print(f'APPLY BV3: {",".join(runs)} applied to {root}')
print('APPLY BV3: DONE')
