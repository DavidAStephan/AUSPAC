#!/usr/bin/env python3
"""ROW N3.4 (2026-09-21, R74, register 1.-499): the rate-level readers follow a PERCEIVED inflation target.
N3.1 moved every nominal rate LEVEL with the target AT ONCE (AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_DEV). MEASURED (R0, 1.-494): a +1 pp
target rise lifts the policy rate +1.00 pp at Q1 while inflation is +0.07 pp -- a ~0.9 pp real-rate shock, investment -5.4 %, non-mining
capital -1.9 % at Q40. Announcing a HIGHER target should not be contractionary. ECB-MC's long-term attractors are PERCEIVED states; so the
seven readers of a nominal rate LEVEL read AU_PITAR_EFF = lambda*AU_PITAR_EFF(-1) + (1-lambda)*AU_PITAR_DEV, smoothed at the anchor's OWN
speed au_lambda_pibar (no new parameter). IDENTICALLY ZERO on history and on every baseline => every ordinary shock is untouched.
NOT moved, deliberately: the twelve price-level paths, AU_PQ_NM_CYC (the nominal anchor), the anchor's attractor and the fiscal nominal-
growth discount keep AU_PITAR_DEV -- they describe where prices GO, not what rates are compared with.
Scratch measurement before the build: investment trough -5.4 -> -1.9 %, capital trough -1.9 -> -0.6 %, Q200 -0.089 -> -0.064.
Dry-run by default; --apply writes. Anchors asserted exactly once."""
import os, argparse
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); B = lambda f: os.path.join(R, 'dd_twin/blocks', f); E = []
VXD = "AU_PITAR_DEV   // ROW N3.1: the inflation target's deviation from au_pi_ss, %/q -- IDENTICALLY ZERO in history and on every baseline\n"
VXE = "AU_PITAR_EFF   // ROW N3.4: the PERCEIVED target deviation (policy block), %/q -- IDENTICALLY ZERO in history and on every baseline\n"
# data: the new state's history is zero by definition
D = os.path.join(R, 'dd_twin/data/build_dbase.m')
E.append((D, "AU_PITAR_DEV = zeros(numel(AU_YER), 1);", "AU_PITAR_EFF = zeros(numel(AU_YER), 1);   % ROW N3.4: the PERCEIVED target deviation -- zero on history by definition\nAU_PITAR_DEV = zeros(numel(AU_YER), 1);"))
E.append((D, "         'AU_PITAR_DEV', ...   % ROW N3.1\n", "         'AU_PITAR_DEV', ...   % ROW N3.1\n         'AU_PITAR_EFF', ...   % ROW N3.4\n"))
E.append((D, "                 AU_PITAR_DEV ...   % ROW N3.1\n", "                 AU_PITAR_DEV ...   % ROW N3.1\n                 AU_PITAR_EFF ...   % ROW N3.4\n"))
# policy: the state and its law
E.append((B('policy.mod'), "var AU_I_GAP AU_I_GAP_LAG AU_PIBAR AU_PI_GAP;", "var AU_I_GAP AU_I_GAP_LAG AU_PIBAR AU_PI_GAP AU_PITAR_EFF;   // ROW N3.4"))
E.append((B('policy.m'), "{'AU_I_GAP_RULE', 'AU_I_GAP_LAG', 'AU_PIBAR', 'AU_PI_GAP'}, false);", "{'AU_I_GAP_RULE', 'AU_I_GAP_LAG', 'AU_PIBAR', 'AU_PI_GAP', 'AU_PITAR_EFF'}, false);   % ROW N3.4"))
E.append((B('policy.mod'), "                                    + au_omega_pibar*(100*diff(log(AU_PQ(-1)))))\n           + res_AU_PIBAR;\n",
 "                                    + au_omega_pibar*(100*diff(log(AU_PQ(-1)))))\n           + res_AU_PIBAR;\n\n"
 "  // ROW N3.4: the PERCEIVED target deviation -- the announced target filtered at the anchor's OWN speed. RESIDUAL-FREE and zero on\n"
 "  // every baseline. Read by every nominal rate LEVEL (financial, fiscal, dwelling); the price-level paths keep AU_PITAR_DEV itself.\n"
 "  [name='AU_PITAR_EFF']\n  AU_PITAR_EFF = au_lambda_pibar*AU_PITAR_EFF(-1) + (1 - au_lambda_pibar)*AU_PITAR_DEV;\n"))
# financial: all three readers move => the block no longer reads AU_PITAR_DEV at all
E.append((B('financial.mod'), "\nvarexo\n" + VXD, "\nvarexo\n" + VXE))
E.append((B('financial.mod'), "  AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_DEV;\n", "  // ROW N3.4: the nominal level follows the PERCEIVED target (ECB-MC's attractors are perceived states), not the announcement.\n  AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_EFF;\n"))
E.append((B('financial.mod'), "  - au_rkb_fisher*(AU_PIBAR - au_pi_ss - AU_PITAR_DEV)   // ROW N3.1: expected inflation against the TARGET\n", "  - au_rkb_fisher*(AU_PIBAR - au_pi_ss - AU_PITAR_EFF)   // ROW N3.1/N3.4: expected inflation against the PERCEIVED target\n"))
E.append((B('financial.mod'), "  AU_I_COE_GAP = au_omega_coe*(AU_I_AU - au_i_ss - AU_PITAR_DEV)   // ROW N3.1: a nominal level, NET of the target\n", "  AU_I_COE_GAP = au_omega_coe*(AU_I_AU - au_i_ss - AU_PITAR_EFF)   // ROW N3.1/N3.4: a nominal level, NET of the PERCEIVED target\n"))
# fiscal: three rate readers move; the two nominal-growth discounts keep the target
E.append((B('fiscal.mod'), "\nvarexo\n" + VXD, "\nvarexo\n" + VXD + VXE))
E.append((B('fiscal.mod'), "(au_omega_dep*(AU_I_AU - au_i_ss - AU_PITAR_DEV)   // ROW N3.1\n", "(au_omega_dep*(AU_I_AU - au_i_ss - AU_PITAR_EFF)   // ROW N3.1/N3.4\n"))
E.append((B('fiscal.mod'), "(AU_I_LH - au_lh_anchor - AU_PITAR_DEV)   // ROW N3.1: au_omega_lh == 1", "(AU_I_LH - au_lh_anchor - AU_PITAR_EFF)   // ROW N3.1/N3.4: au_omega_lh == 1"))
E.append((B('fiscal.mod'), "*au_d2y_ss*(AU_I_LH - au_lh_anchor - AU_PITAR_DEV)   // ROW N3.1\n", "*au_d2y_ss*(AU_I_LH - au_lh_anchor - AU_PITAR_EFF)   // ROW N3.1/N3.4\n"))
# dwelling: its one reader moves
E.append((B('dwelling.mod'), "\nvarexo\n" + VXD, "\nvarexo\n" + VXE))
E.append((B('dwelling.mod'), "  AU_UC_H_GAP = (AU_I_LH - au_lh_anchor - AU_PITAR_DEV)/100   // ROW N3.1:", "  AU_UC_H_GAP = (AU_I_LH - au_lh_anchor - AU_PITAR_EFF)/100   // ROW N3.1/N3.4:"))
for f, o, n in E:
    s = open(f).read(); c = s.count(o); assert c == 1, (f, c, o[:80])
    if A.apply: open(f, 'w').write(s.replace(o, n, 1))
    print(('APPLIED ' if A.apply else 'DRY     ') + os.path.relpath(f, R))
