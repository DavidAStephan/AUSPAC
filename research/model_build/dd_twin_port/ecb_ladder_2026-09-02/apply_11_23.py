#!/usr/bin/env python3
"""apply_11_23.py -- ROW 11.23 (re-scoped by measurement, register §1.-435): the 100x UNIT SEAM on the transfers gap's slack leg.
MEASURED (ROW_11_23/p1123_m3_report.txt): on eps_i the auspac's AU_TR_H_REAL_GAP rises +8.77 % @Q10 against production's tr_H_real_gap +0.05 %.
Production (au_pac.mod:3380) writes alpha_tr_u * u_gap(-1) with u_gap FRACTION; fiscal.mod:785 writes au_alpha_tr_u*AU_U_GAP(-1) with AU_U_GAP PERCENT
(= 100*(...)) and the coefficient ported 1:1 -- NO bridge. That transfers spike lifts AU_YH_INC_AGG, which makes every c_hat composition tilt
(beta_cl/beta_cp/au_c_w x (component - YH_INC_AGG)) collapse, which is the auspac's consumption target falling -1.17 % @Q10 vs production -0.17 %
(p1123_prod/p1123_cons) -- the R58-implausible eps_i consumption response. The same raw form stands on AU_WT_H_REAL_GAP's slack leg, INERT today
(alpha_wtH_u = 0 both sides), bridged too so the seam cannot arm the day production estimates it. fiscal.m's history recursion gets the same /100
(Check H). Both coefficients enter Check BR's registry. Usage: python3 apply_11_23.py [--apply]"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
J = lambda *p: os.path.join(REPO, 'auspac', *p)
EDITS = {
 J('blocks', 'fiscal.mod'): [
  ("                   + au_alpha_wth_u*AU_U_GAP(-1)\n",
   "                   + au_alpha_wth_u*AU_U_GAP(-1)/100   // ROW 11.23: PERCENT -> FRACTION bridge (production u_gap is FRACTION); inert at 0 today\n"),
  ("                   + au_alpha_tr_u*AU_U_GAP(-1)\n",
   "                   + au_alpha_tr_u*AU_U_GAP(-1)/100    // ⭐ ROW 11.23: the /100 WAS MISSING -- the leg ran 100x production (eps_i transfers +8.77 % vs +0.05 %)\n"),
 ],
 J('blocks', 'fiscal.m'): [
  ("            + pval('au_alpha_wth_u')*ug1 + pval('au_alpha_wth_payg')*E2.AU_TAU_PAYG_GAP(t-1);",
   "            + pval('au_alpha_wth_u')*(ug1/100) + pval('au_alpha_wth_payg')*E2.AU_TAU_PAYG_GAP(t-1);   % ROW 11.23: same bridge as fiscal.mod"),
  ("    trh(t)  = pval('au_rho_tr')*trh(t-1) + pval('au_alpha_tr_u')*ug1 ...",
   "    trh(t)  = pval('au_rho_tr')*trh(t-1) + pval('au_alpha_tr_u')*(ug1/100) ...   % ROW 11.23: same bridge as fiscal.mod"),
 ],
 J('aux', 'unit_bridges_pin.txt'): [
  ("au_s_rho   | rho_s      |",
   "au_alpha_tr_u  | alpha_tr_u  | frac | frac | pct  | frac | 1     | EXPECTED | ROW 11.23 (§1.-435): 1:1, the PERCENT->FRACTION /100 is VISIBLE on AU_U_GAP(-1) in fiscal.mod; was MISSING until this row (transfers ran 100x)\n"
   "au_alpha_wth_u | alpha_wtH_u | frac | frac | pct  | frac | 1     | EXPECTED | ROW 11.23: 1:1, the /100 VISIBLE on AU_U_GAP(-1) in fiscal.mod; inert at 0 both sides, bridged so it cannot arm raw\n"
   "au_s_rho   | rho_s      |"),
 ],
}
ap = '--apply' in sys.argv; n = 0
for path, subs in EDITS.items():
    s = open(path, encoding='utf-8').read()
    for a, b in subs:
        if s.count(b) == 1: print('NOOP', os.path.basename(path)); continue
        assert s.count(a) == 1, '%s anchor count %d: %r' % (os.path.basename(path), s.count(a), a[:60])
        s = s.replace(a, b); n += 1; print('OK  ', os.path.basename(path))
    if ap: open(path, 'w', encoding='utf-8').write(s)
print('%s %d' % ('APPLIED' if ap else 'DRY RUN', n))
