#!/usr/bin/env python3
"""apply_N4_2.py -- ROW N4.2, the FEER (research/model_build/programmes/dd_form_closeout_2026-09-22/ROW_N4_2_FEER_SPEC.md). Anchors asserted once; run from the repo root
(or pass the root). Companion file auspac/blocks/feer_theta.m is written separately (it is new, not an edit)."""
import os, sys
R = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.getcwd()
def edit(rel, pairs):
    p = os.path.join(R, rel); s = open(p, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, (rel, old[:70], s.count(old))
        s = s.replace(old, new, 1)
    open(p, 'w', encoding='utf-8').write(s); print('edited', rel)

# ---- 1. the block: declare the foreign read and the two parameters, extend the law
edit('auspac/blocks/financial.mod', [
 ("AU_PCOM_L\nAU_PCOM_BAR\n", "AU_PCOM_L\nAU_PCOM_BAR\nAU_WDR_DD   // ROW N4.2: the FEER's fundamental, supply.mod:577 (de-drifted world demand; FRACTION)\n"),
 ("au_theta_rer_com\n", "au_theta_rer_com\nau_theta_feer au_feer_launch   // ROW N4.2: DERIVED in financial.m (feer_theta.m) and the launch value of AU_WDR_DD\n"),
 ("au_omega_coe = 0.15; au_i_ss = 1.0491; au_tp_ss = 0.3; au_pcom_norm = 0.0;",
  "au_omega_coe = 0.15; au_i_ss = 1.0491; au_tp_ss = 0.3; au_pcom_norm = 0.0;\nau_theta_feer = 0.0; au_feer_launch = 0.0;   // ROW N4.2: cold-build placeholders, SET in financial.m"),
 ("  [name='AU_S_BAR']\n  AU_S_BAR = - au_theta_rer_com * 100 * (AU_PCOM_BAR - au_pcom_norm);",
  "  // ⭐ ROW N4.2 (2026-09-22, register 1.-518; the principal's option (a) of 1.-516): THE FEER LEG. AU_S_BAR is the level AU_E_L error-corrects to\n"
  "  // (the PPP leg), so it IS the auspac's equilibrium real exchange rate. It now reads the second fundamental a small open economy's equilibrium\n"
  "  // rate must read: WORLD DEMAND FOR ITS EXPORTS RELATIVE TO TREND (AU_WDR_DD, stationary on history, FLAT on the no-shock projection, moved by\n"
  "  // exactly one arm of the battery). au_theta_feer is Marshall-Lerner at internal balance, DERIVED from production's trade elasticities\n"
  "  // (feer_theta.m: 0.59 % appreciation per +1 % of world demand); au_feer_launch is AU_WDR_DD at the launch quarter (the rebase doctrine's\n"
  "  // level normalisation, au_rpk_launch's class), so the leg is ZERO on the no-shock path and on every arm that does not move world demand.\n"
  "  // UNITS: AU_WDR_DD is FRACTION, AU_S_BAR is PERCENT -- the 100* bridge is VISIBLE. A negative S_BAR is an appreciation, as for the commodity leg.\n"
  "  // ⚠ A DISCLOSED DEPARTURE FROM THE CLASS: ECB-MC has no exchange rate of its own and ECB-BASE's equilibrium real rate is a constant (1.-516).\n"
  "  // WHY: a permanent demand-composition shift left a permanent output gap, u-gap and policy-rate gap in R0/HY (1.-516) because the auspac's\n"
  "  // anchored price level, PPP leg and constant S_BAR each closed one route to the real appreciation the shock needs.\n"
  "  [name='AU_S_BAR']\n  AU_S_BAR = - au_theta_rer_com * 100 * (AU_PCOM_BAR - au_pcom_norm)\n           - au_theta_feer * 100 * (AU_WDR_DD - au_feer_launch);"),
])

# ---- 2. the two history builders (asserted identical by C2b)
edit('auspac/blocks/financial_anchors.m', [
 ("h24b_sbar  = -h24b_theta * 100 * (h24b_pcb - h24b_norm);\nassert(abs(mean(h24b_sbar(isfinite(h24b_sbar)))) < 1e-10, ...\n    'financial_anchors (SB-N1): AU_S_BAR mean is %.3e, not 0 -- the norm is off the wrong series', ...\n    mean(h24b_sbar(isfinite(h24b_sbar))));\n",
  "h24b_sbar  = -h24b_theta * 100 * (h24b_pcb - h24b_norm);\nassert(abs(mean(h24b_sbar(isfinite(h24b_sbar)))) < 1e-10, ...\n    'financial_anchors (SB-N1): AU_S_BAR mean is %.3e, not 0 -- the norm is off the wrong series', ...\n    mean(h24b_sbar(isfinite(h24b_sbar))));\n"
  "% ROW N4.2: the FEER leg on the SAME series and the SAME formula financial.m uses (feer_theta.m; launch = AU_WDR_DD's last finite quarter).\n"
  "% SB-N1 above is asserted on the COMMODITY leg alone: the launch normalisation is not the sample mean, so the SUM is not mean-zero.\n"
  "h24b_wdd = h24b_db.AU_WDR_DD.data; h24b_fl = find(isfinite(h24b_wdd), 1, 'last');\n"
  "h24b_thf = feer_theta(h24b_pp); h24b_sbar = h24b_sbar - h24b_thf * 100 * (h24b_wdd - h24b_wdd(h24b_fl));\n"),
 ("fprintf('financial_anchors (row 2.4b): AU_PIBAR_US (pi_ss_us %.6f) and AU_S_BAR (theta_rer_com %.6f, norm %.6f) built ahead of mining/prices; financial runs at 7c-ii\\n', ...\n        h24b_piss_us, h24b_theta, h24b_norm);",
  "fprintf('financial_anchors (row 2.4b): AU_PIBAR_US (pi_ss_us %.6f) and AU_S_BAR (theta_rer_com %.6f, norm %.6f; ROW N4.2 theta_feer %.6f, launch %.6f) built ahead of mining/prices; financial runs at 7c-ii\\n', ...\n        h24b_piss_us, h24b_theta, h24b_norm, h24b_thf, h24b_wdd(h24b_fl));"),
])
edit('auspac/blocks/financial.m', [
 ("dbase.AU_S_BAR = dseries(-port_sb.au_theta_rer_com * 100 * (sb_pcb - sb_norm), ...\n                         dbase.dates(1), 'AU_S_BAR');\n",
  "% ⭐ ROW N4.2 (2026-09-22): THE FEER LEG. theta DERIVED (feer_theta.m, Marshall-Lerner on production's trade elasticities), the launch value READ\n"
  "% from the series; both SET on the block model so cherrypick carries them. The history is the law evaluated on the two fundamentals (trap 2).\n"
  "[n42_theta, n42_parts] = feer_theta(pprod);\n"
  "n42_wdd = dbase.AU_WDR_DD.data; n42_fl = find(isfinite(n42_wdd), 1, 'last'); n42_launch = n42_wdd(n42_fl);\n"
  "set_param_value('au_theta_feer', n42_theta); set_param_value('au_feer_launch', n42_launch);\n"
  "assert(abs(pval('au_theta_feer') - n42_theta) < 1e-12 && abs(pval('au_feer_launch') - n42_launch) < 1e-12, 'financial ROW N4.2: the FEER parameters did not land');\n"
  "n42_leg = -n42_theta * 100 * (n42_wdd - n42_launch);\n"
  "assert(abs(n42_leg(n42_fl)) < 1e-12, 'financial ROW N4.2: the FEER leg is not zero at launch');\n"
  "assert(max(abs(n42_wdd(isfinite(n42_wdd)))) < 1, 'financial ROW N4.2: AU_WDR_DD max|.| = %.3f -- expected a FRACTION log level (< 1); the 100* bridge would be a 100x error', max(abs(n42_wdd(isfinite(n42_wdd)))));\n"
  "fprintf('financial ROW N4.2 (FEER): theta_feer = %.6f = w_x*x_wdr_eff/(w_x*gamma_x - w_m*(g_m_ne_w*(1-beta0_pm) + g_m_e_w*beta0_pm_e)) = %.4f*%.6f/%.6f; launch AU_WDR_DD %.6f; leg range on history %+.3f..%+.3f pp\\n', ...\n"
  "        n42_theta, pprod('w_x'), n42_parts.x_wdr_eff, n42_parts.den, n42_launch, min(n42_leg(isfinite(n42_leg))), max(n42_leg(isfinite(n42_leg))));\n"
  "dbase.AU_S_BAR = dseries(-port_sb.au_theta_rer_com * 100 * (sb_pcb - sb_norm) + n42_leg, ...\n                         dbase.dates(1), 'AU_S_BAR');\n"),
])
print('N4.2 applied')
