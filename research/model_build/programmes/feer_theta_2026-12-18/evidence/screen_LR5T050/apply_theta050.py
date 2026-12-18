#!/usr/bin/env python3
"""Clone-only edit for the LR5 screen (2026-12-18, diagnosis of the permanent world-demand arm): au_theta_feer 0.5895 -> 0.50.
Two edits, each anchor asserted exactly once. Refuses to run on the live tree."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
assert 'Documents/AUSPAC' not in str(root), f'refusing to edit the live tree: {root}'

def edit(rel, old, new):
    p = root / rel; t = p.read_text()
    assert t.count(old) == 1, f'{rel}: anchor found {t.count(old)} times'
    p.write_text(t.replace(old, new)); print(f'APPLY {rel}: OK')

edit('auspac/blocks/feer_theta.m',
     "theta = pp('w_x')*x_wdr_eff/den;\n",
     "theta = pp('w_x')*x_wdr_eff/den;\n"
     "theta = 0.50;   % SCREEN LR5 (2026-12-18, clone only): calibrated so the permanent world-demand and supply arms close the output gap in R0 (Tier D LR5TH0p50)\n")
edit('auspac/model/apply_review_rows.m',
     "assert(abs(rv4_p('au_theta_feer') - 0.5894640047284505) < 1e-9,",
     "assert(abs(rv4_p('au_theta_feer') - 0.50) < 1e-9,")
print('APPLY THETA050: DONE')
