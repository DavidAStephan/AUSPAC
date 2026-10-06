#!/usr/bin/env python3
"""apply_N3_1.py -- ROW N3.1: THE INFLATION TARGET BECOMES AN EXOGENOUS POLICY VARIABLE (LR4, monetary superneutrality).

AU_PITAR_DEV = the inflation target's deviation from au_pi_ss, %/q. IDENTICALLY ZERO in history and on every baseline, so every
substitution below is "+ 0" and the default model is BYTE-IDENTICAL BY CONSTRUCTION. Only an experiment that shocks it moves anything.

MEASURED FIRST, in R0, with dd_twin/probes/r0_supply_diag.m (register §1.-491). On a permanent +1 pp target change the status quo
fails 20 walls: AU_KB_NM +6.5 %, AU_IH -4.7 % and falling, real wage +1.98 %, real policy rate -0.46. ONE defect under three symptoms:
  * AU_PQ_NM_CYC de-trends the price level by the CONSTANT au_piss_au and sits inside the price ECM, so any steady inflation other than
    the OLD pi_ss makes that level grow without bound and the ECM drags inflation back. CPI inflation rises +0.096 for an anchor +0.204;
    wages follow the anchor, so the real wage parks at (0.204-0.096)/au_ecm_pac_w = 1.96 % -- measured +1.98 %.
  * De-trending by AU_PIBAR instead was TESTED AND IS WORSE: the anchor partly follows actual inflation (omega = 0.3), so the model loses
    its nominal anchor and inflation OVERSHOOTS (+0.41 for +0.30, still rising). The constant-path price level IS the nominal anchor.
  * ECB-BASE's Fisher intercept alone was TESTED AND IS NOT ENOUGH: a nominal level shift then reads as a REAL one to every rate reader
    (capital +1.4 %, debt-service gap +1.4) and au_lam_ibar_dom = 0.985 makes the transition a century long.
THE DESIGN THAT WORKS (diagnostic, target shifted by parameter, R0 Q200): anchor +0.24997, CPI inflation +0.24995, nominal policy rate
+0.24939 -- all for +0.25 -- with GDP +0.03, consumption +0.04, non-mining capital -0.04, real wage +0.002, u-gap +0.001.
  (1) the price-level paths, the anchor's attractor and the fiscal discount reference the TARGET;
  (2) nominal LEVELS move one-for-one and AT ONCE: AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_DEV. AU_IBAR is left as the REAL-neutral
      carrier, so the hash-guarded long-rate literal (AU_IBAR(-1) - au_iss_dom) is NOT edited and needs no lag and no new state;
  (3) every reader of a nominal rate LEVEL against a constant is expressed NET of the target: AU_I_COE_GAP, AU_I_DEP_GAP, and the three
      readers of (AU_I_LH - au_lh_anchor) -- au_omega_lh == 1 is asserted live in financial.m, so that anchor shifts one-for-one.
NOT EDITED, deliberately: the three frozen expectation literals (AU_PI_M(-1) - au_pi_ss) -- hash-guarded, and worth 0.0001 %/q.
Files: data/build_dbase.m, blocks/{policy,financial,fiscal,dwelling,prices}.mod. Anchors asserted EXACTLY ONCE. --root REQUIRED.
"""
import os, sys
if '--root' not in sys.argv: sys.exit('apply_N3_1.py: --root <repo root> is required')
ROOT = os.path.abspath(sys.argv[sys.argv.index('--root') + 1]); APPLY = '--apply' in sys.argv
assert os.path.isfile(os.path.join(ROOT, 'dd_twin', 'model', 'consumption_joint.mod')), 'not a repo root: %s' % ROOT
VX = "AU_PITAR_DEV   // ROW N3.1: the inflation target's deviation from au_pi_ss, %/q -- IDENTICALLY ZERO in history and on every baseline\n"
E = []
for b in ['policy', 'financial', 'fiscal', 'dwelling', 'prices']:
    E.append(('dd_twin/blocks/%s.mod' % b, "\nvarexo\n", "\nvarexo\n" + VX))
E += [
 ('dd_twin/data/build_dbase.m', "AU_G_QNM = m5.g_qnm * ones(numel(AU_YER), 1);\n",
  "AU_G_QNM = m5.g_qnm * ones(numel(AU_YER), 1);\nAU_PITAR_DEV = zeros(numel(AU_YER), 1);   % ROW N3.1: the inflation target's deviation from pi_ss, %/q -- ZERO on history BY DEFINITION\n"),
 ('dd_twin/data/build_dbase.m', "         'AU_G_QNM', ...     % S10 (Stage 2): the demand identity's ONE rate series, %/q\n",
  "         'AU_G_QNM', ...     % S10 (Stage 2): the demand identity's ONE rate series, %/q\n         'AU_PITAR_DEV', ...   % ROW N3.1\n"),
 ('dd_twin/data/build_dbase.m', "                 AU_G_QNM ...     % S10 (Stage 2): the demand identity's ONE rate series, %/q\n",
  "                 AU_G_QNM ...     % S10 (Stage 2): the demand identity's ONE rate series, %/q\n                 AU_PITAR_DEV ...   % ROW N3.1\n"),
 ('dd_twin/blocks/policy.mod', "           + (1 - au_lambda_pibar)*((1 - au_omega_pibar)*au_pi_ss\n",
  "           + (1 - au_lambda_pibar)*((1 - au_omega_pibar)*(au_pi_ss + AU_PITAR_DEV)   // ROW N3.1: the anchor's attractor IS the target\n"),
 ('dd_twin/blocks/financial.mod', "  AU_I_AU = AU_I_GAP + AU_IBAR;\n",
  "  // ROW N3.1: the nominal LEVEL moves one-for-one with the target, AT ONCE. AU_IBAR stays the REAL-neutral carrier, so the long-rate\n"
  "  // literal's (AU_IBAR(-1) - au_iss_dom) is untouched and no lag or new state is needed (ECB-BASE eq. 48's content, without its lag).\n"
  "  AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_DEV;\n"),
 ('dd_twin/blocks/financial.mod', "  - au_rkb_fisher*(AU_PIBAR - au_pi_ss)\n", "  - au_rkb_fisher*(AU_PIBAR - au_pi_ss - AU_PITAR_DEV)   // ROW N3.1: expected inflation against the TARGET\n"),
 ('dd_twin/blocks/financial.mod', "  AU_I_COE_GAP = au_omega_coe*(AU_I_AU - au_i_ss)\n", "  AU_I_COE_GAP = au_omega_coe*(AU_I_AU - au_i_ss - AU_PITAR_DEV)   // ROW N3.1: a nominal level, NET of the target\n"),
 ('dd_twin/blocks/fiscal.mod', "  AU_W_G_GAP = exp(-(au_g_y + au_pi_ss)/100)*AU_W_G_GAP(-1) + AU_B_G;\n",
  "  AU_W_G_GAP = exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100)*AU_W_G_GAP(-1) + AU_B_G;   // ROW N3.1: nominal growth at the TARGET\n"),
 ('dd_twin/blocks/fiscal.mod', "  AU_W_G_RES = exp(-(au_g_y + au_pi_ss)/100)*AU_W_G_RES(-1)\n", "  AU_W_G_RES = exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100)*AU_W_G_RES(-1)   // ROW N3.1\n"),
 ('dd_twin/blocks/fiscal.mod', "               + (1 - au_rho_idep)*(au_omega_dep*(AU_I_AU - au_i_ss)\n",
  "               + (1 - au_rho_idep)*(au_omega_dep*(AU_I_AU - au_i_ss - AU_PITAR_DEV)   // ROW N3.1\n"),
 ('dd_twin/blocks/fiscal.mod', "             + (1 - au_rho_blr)*(AU_I_LH - au_lh_anchor)\n",
  "             + (1 - au_rho_blr)*(AU_I_LH - au_lh_anchor - AU_PITAR_DEV)   // ROW N3.1: au_omega_lh == 1 (asserted live, financial.m), so one-for-one\n"),
 ('dd_twin/blocks/fiscal.mod', "             + (1 - au_rho_dsr)*au_d2y_ss*(AU_I_LH - au_lh_anchor)\n",
  "             + (1 - au_rho_dsr)*au_d2y_ss*(AU_I_LH - au_lh_anchor - AU_PITAR_DEV)   // ROW N3.1\n"),
 ('dd_twin/blocks/dwelling.mod', "  AU_UC_H_GAP = (AU_I_LH - au_lh_anchor)/100\n", "  AU_UC_H_GAP = (AU_I_LH - au_lh_anchor - AU_PITAR_DEV)/100   // ROW N3.1: the REAL user cost -- the mortgage rate net of the target\n"),
 ('dd_twin/blocks/prices.mod', "  AU_P_STAR_L = AU_P_STAR_L(-1) + (AU_PIBAR - au_piss_au);\n", "  AU_P_STAR_L = AU_P_STAR_L(-1) + (AU_PIBAR - au_piss_au - AU_PITAR_DEV);   // ROW N3.1\n"),
 ('dd_twin/blocks/prices.mod', "  AU_PQ_NM_CYC = AU_PQ_NM_CYC(-1) + 100*diff(log(AU_PQ_NM)) - au_piss_au;\n",
  "  // ROW N3.1: THE ONE THAT MATTERS. This level sits inside the price ECM, so its path IS the nominal anchor: de-trended by a CONSTANT it\n"
  "  // forces inflation back to the OLD pi_ss whatever the target; de-trended by AU_PIBAR (tested) the model loses its anchor and overshoots.\n"
  "  AU_PQ_NM_CYC = AU_PQ_NM_CYC(-1) + 100*diff(log(AU_PQ_NM)) - au_piss_au - AU_PITAR_DEV;\n"),
]
for v, pi in [('AU_P_IB_L','AU_PI_IB'),('AU_P_IH_L','AU_PI_IH'),('AU_P_C_L','AU_PI_C'),('AU_P_X_L','AU_PI_X'),('AU_P_M_L','AU_PI_M'),
              ('AU_P_M_NE_L','AU_PI_M_NE'),('AU_P_M_E_L','AU_PI_M_E'),('AU_P_EN_L','AU_PI_AU_EN'),('AU_P_FOOD_L','AU_PI_AU_FOOD'),('AU_P_QG_L','AU_PI_G')]:
    E.append(('dd_twin/blocks/prices.mod', "  %s = %s(-1) + (%s - AU_PIBAR) + au_piss_au;\n" % (v, v, pi),
              "  %s = %s(-1) + (%s - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;   // ROW N3.1: the level trends at the TARGET\n" % (v, v, pi)))
touched = {}
for rel, old, new in E:
    p = os.path.join(ROOT, rel); s = touched.get(p) or open(p, encoding='utf-8').read(); n = s.count(old)
    assert n == 1, '%s: anchor found %d times, expected exactly once: %r' % (rel, n, old[:90]); touched[p] = s.replace(old, new)
print('[%s] %d anchors across %d files%s' % ('APPLY' if APPLY else 'DRY RUN', len(E), len(touched), '' if APPLY else ' -- nothing written'))
if APPLY:
    for p, s in touched.items(): open(p, 'w', encoding='utf-8').write(s)
    print('APPLIED')
