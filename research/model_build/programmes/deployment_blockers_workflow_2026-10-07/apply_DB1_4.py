#!/usr/bin/env python3
"""apply_DB1_4.py -- ROW DB1.4, remedy (i) (register §1.-739; rule R190 confirmed the double count at §1.-738): the seven stationary gap
components of the four confirmed composite hosts are declared `kind dl` instead of `kind ll` in their block files, so the minted
h-vector forecasts the component's future CHANGES (BDT A.74) while the EC on the full target keeps the level pull (§1.-74 unchanged).
Every component is a LEVEL member of its block's var_model (the README's condition for dl). Dwellings (not confirmed) and mining
(already dl) are untouched. Anchors asserted exactly once each; a sentinel refuses a second run. The joint .mod is NOT edited: the
pilot re-mints h_pac_* and rebuilds it (WALL 5/5b). Usage: apply_DB1_4.py [--root <auspac dir>] [--dry]"""
import sys, os
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', 'auspac')
if '--root' in sys.argv: root = sys.argv[sys.argv.index('--root') + 1]
dry = '--dry' in sys.argv
EDITS = {  # block file -> [(component, auxname)]
    'consumption.mod': [('AU_I_GAP', 'pe_i_gap'), ('AU_PI_GAP', 'pe_pi_gap'), ('AU_YH_RATIO', 'pe_yh'), ('AU_TAU_PAYG_GAP', 'pe_c_tau')],
    'employment.mod': [('AU_N_HAT', 'pe_n_hat')],
    'business_inv.mod': [('AU_IB_NM_HAT', 'pe_ibhat')],
    'prices.mod': [('AU_PQ_HAT', 'pe_pq_hat')],
}
n = 0
for f, comps in EDITS.items():
    p = os.path.join(root, 'blocks', f); s = open(p).read()
    assert 'ROW DB1.4' not in s, f'apply_DB1_4: sentinel ROW DB1.4 already in {f} -- refusing a second run'
    for comp, aux in comps:
        a = f"  component {comp};\n    auxname {aux};\n    kind ll;\n"
        b = (f"  component {comp};\n    auxname {aux};\n"
             f"    kind dl;   // ROW DB1.4 (register §1.-739): was ll. A level member of this block's var_model; dl mints the forecast of its\n"
             f"               // future CHANGES (BDT A.74), the EC on the full target keeps its level pull (§1.-74). The ll form double-counted\n"
             f"               // the gap (S > 0 at §1.-738); the mining host's own dl form is the precedent (archive/aux/aux_business_inv_m.mod:238-245).\n")
        k = s.count(a); assert k == 1, f'apply_DB1_4: anchor for {comp} in {f} found {k} times'
        s = s.replace(a, b); n += 1
    if not dry: open(p, 'w').write(s)
print(f'apply_DB1_4: {"DRY RUN -- " if dry else ""}{n} component(s) ll -> dl in {len(EDITS)} block file(s) under {root}')
