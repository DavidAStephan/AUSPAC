#!/usr/bin/env python3
"""apply_PRUNE_TWIN_CLAIMS.py -- PIN CHANGE for the principal (ruling R124, register 1.-657): prune the Check T ratchet's
DEAD entries -- the 36 rows of dd_twin/aux/twin_claims_pin.txt that check_twin_claims.py's own ADVISORY reports as matching
no live candidate ("the prose was rewritten or removed. Safe to prune"). Two of them (prices.mod AU_PI_AU_EN/FOOD 6d5db99281,
TRUE) were already factually stale (register 1.-652); the rest are cruft left when NL7-F2 and earlier rows rewrote prose.

Safety: the list is RE-DERIVED from the checker at run time and must equal the 36 keys reviewed below, or nothing is written.
Only lines whose key is in that set are removed. Afterwards Check T is re-run and must read PASS with no ADVISORY.
A dead entry is inert (the key is prose-text-hashed, so it can never re-match), so pruning changes no verdict.
Run from the repo root:  python3 research/model_build/programmes/nonlinear_scope_2026-09-26/apply_PRUNE_TWIN_CLAIMS.py"""
import pathlib, re, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parents[2]
PIN = ROOT / 'dd_twin' / 'aux' / 'twin_claims_pin.txt'
CHK = ['python3', str(ROOT / 'dd_twin' / 'aux' / 'check_twin_claims.py'), '--verbose']
REVIEWED = {
    'dd_twin/blocks/business_inv.mod|AU_Y_GAP|bee0d2e9a2', 'dd_twin/blocks/dwelling.mod|AU_PI_IH|3a9913c798',
    'dd_twin/blocks/dwelling.mod|AU_P_C_L|3a9913c798', 'dd_twin/blocks/dwelling.mod|AU_P_IH_L|3a9913c798',
    'dd_twin/blocks/dwelling.mod|AU_P_IH_STAR_L|3a9913c798', 'dd_twin/blocks/dwelling.m|AU_I_GAP|3aec0204b5',
    'dd_twin/blocks/employment.mod|AU_Y_GAP|122f517e15', 'dd_twin/blocks/employment.m|AU_DPOP_BAR|3ae2f86224',
    'dd_twin/blocks/exports.mod|AU_XDD|aedc175707', 'dd_twin/blocks/exports.mod|AU_X_GAP|e9945f568e',
    'dd_twin/blocks/exports.mod|AU_X_O|e9945f568e', 'dd_twin/blocks/exports.mod|AU_X|e9945f568e',
    'dd_twin/blocks/fiscal.mod|AU_YHAT_NMK_DEM|ae743b8b33', 'dd_twin/blocks/imports.mod|no-supply-block|1fda1c46e5',
    'dd_twin/blocks/imports.m|AU_IB_NM|7eb0223f4b', 'dd_twin/blocks/prices.mod|AU_PIBAR|b224e54814',
    'dd_twin/blocks/prices.mod|AU_PI_AU_EN|6d5db99281', 'dd_twin/blocks/prices.mod|AU_PI_AU_FOOD|6d5db99281',
    'dd_twin/blocks/prices.mod|AU_PI_C|77e258b07a', 'dd_twin/blocks/prices.mod|AU_QM_GAP|b224e54814',
    'dd_twin/blocks/prices.mod|AU_S_GAP|b224e54814', 'dd_twin/blocks/prices.mod|AU_Y_GAP|122f517e15',
    'dd_twin/blocks/prices.m|AU_PI_AU_EN|7515aace90', 'dd_twin/blocks/prices.m|AU_PI_AU_EN|fcdc93cdc3',
    'dd_twin/blocks/prices.m|AU_PI_AU_FOOD|7515aace90', 'dd_twin/blocks/prices.m|AU_PI_AU_FOOD|fcdc93cdc3',
    'dd_twin/blocks/prices.m|AU_PI_IB|18dde8a23c', 'dd_twin/blocks/prices.m|AU_P_IB_L|18dde8a23c',
    'dd_twin/blocks/supply.mod|AU_Q_NMK_DEM_L|727dab5cf6', 'dd_twin/blocks/supply.mod|AU_YHAT_NMK_DEM|150c94a4de',
    'dd_twin/blocks/supply.m|AU_N_LEVEL_AGG|e446dce0e7', 'dd_twin/blocks/supply.m|AU_QN_NM_L|eea197b7f1',
    'dd_twin/blocks/supply.m|AU_Q_NMK_DEM_L|7be256d51a', 'dd_twin/blocks/supply.m|AU_Q_NMK_DEM_L|afc8b62e45',
    'dd_twin/data/build_dbase.m|AU_IB_NM|a37f43f7e2', 'dd_twin/model/pf_termpe.m|AU_ELS_L|48229ebcba',
}
assert len(REVIEWED) == 36


def advisory():
    out = subprocess.run(CHK, cwd=ROOT, capture_output=True, text=True).stdout
    dead = set()
    on = False
    for ln in out.splitlines():
        if 'ADVISORY:' in ln:
            on = True
            continue
        if on:
            m = re.match(r'^\s{6}(TRUE|SCOPED|SUPERSEDED|\S+)\s+(\S+\|\S+\|\S+)\s*$', ln)
            if m:
                dead.add(m.group(2))
            elif ln.strip() and not ln.strip().startswith('or removed'):
                on = False
    return dead, out


dead, _ = advisory()
if not dead:
    sys.exit('apply_PRUNE_TWIN_CLAIMS: no dead entries -- already pruned')
if dead != REVIEWED:
    sys.exit('apply_PRUNE_TWIN_CLAIMS: the live ADVISORY list differs from the 36 reviewed keys (extra %s, missing %s) -- nothing written'
             % (sorted(dead - REVIEWED), sorted(REVIEWED - dead)))
lines = PIN.read_text().splitlines(keepends=True)
keep, gone = [], []
for ln in lines:
    f = ln.split()
    if len(f) >= 2 and not ln.lstrip().startswith('#') and f[1] in REVIEWED:
        gone.append(f[1])
    else:
        keep.append(ln)
if sorted(gone) != sorted(REVIEWED):
    sys.exit('apply_PRUNE_TWIN_CLAIMS: matched %d lines, expected exactly one per key (36) -- nothing written' % len(gone))
PIN.write_text(''.join(keep))
dead2, out2 = advisory()
if dead2 or 'CHECK T: PASS' not in out2:
    sys.exit('apply_PRUNE_TWIN_CLAIMS: after pruning, Check T is not a clean PASS -- inspect (git diff dd_twin/aux/twin_claims_pin.txt):\n' + out2[-800:])
print('apply_PRUNE_TWIN_CLAIMS: removed 36 dead entries from dd_twin/aux/twin_claims_pin.txt; Check T PASS, no ADVISORY')
