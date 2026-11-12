#!/usr/bin/env python3
"""Review row 1.1 (finding A1), live apply. The mining VA deflator, the oil price and the fuel price follow the OBSERVED commodity
price level: `100*AU_DPCOM + 100*dAU_PCOM_BAR` -> `100*dAU_PCOM_L` in the three laws, and the history builders drop the second
(double) count, so history, estimation (R292's single-counted regressor) and simulation are one form.
Run from the repo root of the tree to change: python3 apply_row_1_1.py <root>"""
import sys, os
root = sys.argv[1]
def edit(rel, pairs):
    p = os.path.join(root, rel); t = open(p, encoding='utf-8').read()
    for old, new, n in pairs:
        assert t.count(old) == n, f'{rel}: anchor count {t.count(old)} != {n}: {old[:80]}'
        t = t.replace(old, new)
    open(p, 'w', encoding='utf-8').write(t); print('edited', rel)
T = '  // REVIEW ROW 1.1 (2026-11-10, research/audits_reviews/dynamics_review_2026-11-10, finding A1): the OBSERVED price level change. [superseded] 100*AU_DPCOM + 100*dAU_PCOM_BAR,\n  // which never followed AU_PCOM_L back to trend (a +10 % one-quarter rise left the level up for ever).\n'
edit('auspac/blocks/prices.mod', [
 ('            + au_pqm_alpha0*(100*AU_DPCOM + 100*(AU_PCOM_BAR - AU_PCOM_BAR(-1))\n',
  T + '            + au_pqm_alpha0*(100*(AU_PCOM_L - AU_PCOM_L(-1))\n', 1),
 ('            + au_pqm_alpha1*(100*AU_DPCOM(-1) + (AU_S_GAP(-1)',
  '            + au_pqm_alpha1*(100*(AU_PCOM_L(-1) - AU_PCOM_L(-2)) + (AU_S_GAP(-1)', 1)])
edit('auspac/blocks/prices.m', [
 ('(100*dpcom_f(t)   + m9_ra(t)   - m9_ra(t-1) + 100*eps_id(t)) ...',
  '(100*dpcom_f(t)   + m9_ra(t)   - m9_ra(t-1)) ...   % REVIEW ROW 1.1: dAU_PCOM_L once (dpcom_f IS it on history)', 3)])
edit('auspac/blocks/mining.mod', [
 ('                 + 100*AU_DPCOM\n                 + 100*(AU_PCOM_BAR - AU_PCOM_BAR(-1))\n',
  T + '                 + 100*(AU_PCOM_L - AU_PCOM_L(-1))\n', 1),
 ('                  + au_beta_fp*(100*AU_DPCOM + 100*(AU_PCOM_BAR - AU_PCOM_BAR(-1)))\n',
  '                  + au_beta_fp*(100*(AU_PCOM_L - AU_PCOM_L(-1)))   // REVIEW ROW 1.1\n', 1)])
edit('auspac/blocks/mining.m', [
 ('b1_oil_inc  = 100*b1_dpcom + 100*b1_eps;',
  'b1_oil_inc  = 100*b1_dpcom;   % REVIEW ROW 1.1 (2026-11-10): the law reads 100*dAU_PCOM_L, which AU_DPCOM is on history. [superseded] + 100*b1_eps', 1)])
