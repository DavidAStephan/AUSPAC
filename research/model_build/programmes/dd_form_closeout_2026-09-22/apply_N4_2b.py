#!/usr/bin/env python3
"""apply_N4_2b.py -- ROW N4.2 AMENDMENT (same day): the FEER's fundamental is read against an EXOGENOUS REFERENCE, AU_WDR_DD_BAR, equal to AU_WDR_DD on
history and held at its launch value on the projection (twin_baseline holds every non-res_ exogenous at launch). MEASURED reason: on history AU_WDR_DD
is a cumulant against the SAMPLE-MEAN drift and reads -0.163 at launch (the post-GFC world-trade slowdown), so a launch-normalised leg swung AU_S_BAR
by ~10 pp through the sample and prices.m's B-C5 (S_BAR mean zero) refused it; it would also have rewritten AU_E_L / AU_PCM_AUD_L / AU_RER_PQ_GAP
on history. With the reference the leg is IDENTICALLY ZERO on history and on the no-shock path, and moves only when world demand is shocked.
Runs on the tree apply_N4_2.py left. Anchors asserted once."""
import os, sys
R = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.getcwd()
def edit(rel, pairs):
    p = os.path.join(R, rel); s = open(p, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, (rel, old[:70], s.count(old))
        s = s.replace(old, new, 1)
    open(p, 'w', encoding='utf-8').write(s); print('edited', rel)

edit('dd_twin/blocks/financial.mod', [
 ("au_theta_feer au_feer_launch   // ROW N4.2: DERIVED in financial.m (feer_theta.m) and the launch value of AU_WDR_DD\n",
  "au_theta_feer   // ROW N4.2: DERIVED in financial.m (feer_theta.m)\n"),
 ("au_theta_feer = 0.0; au_feer_launch = 0.0;   // ROW N4.2: cold-build placeholders, SET in financial.m",
  "au_theta_feer = 0.0;   // ROW N4.2: cold-build placeholder, SET in financial.m"),
 ("res_AU_PI_US_GAP\nres_AU_I_US\n",
  "res_AU_PI_US_GAP\nres_AU_I_US\nAU_WDR_DD_BAR   // ROW N4.2: the FEER's REFERENCE -- equal to AU_WDR_DD on history, held at launch on the projection (NOT res_: never zeroed)\n"),
 ("  // (feer_theta.m: 0.59 % appreciation per +1 % of world demand); au_feer_launch is AU_WDR_DD at the launch quarter (the rebase doctrine's\n"
  "  // level normalisation, au_rpk_launch's class), so the leg is ZERO on the no-shock path and on every arm that does not move world demand.\n",
  "  // (feer_theta.m: 0.59 % appreciation per +1 % of world demand). The fundamental is read against the EXOGENOUS REFERENCE AU_WDR_DD_BAR, equal to\n"
  "  // AU_WDR_DD on history and held at its launch value on the projection, so the leg is IDENTICALLY ZERO on history (AU_S_BAR's history and every\n"
  "  // history built from it are unchanged), ZERO on the no-shock path, and live only on an arm that moves world demand. ⚠ MEASURED WHY (same day):\n"
  "  // AU_WDR_DD is a cumulant against the sample-mean drift and reads -0.163 at launch (the post-GFC world-trade slowdown); a launch-normalised\n"
  "  // leg swung AU_S_BAR ~10 pp through the sample and prices.m's B-C5 refused it.\n"),
 ("           - au_theta_feer * 100 * (AU_WDR_DD - au_feer_launch);",
  "           - au_theta_feer * 100 * (AU_WDR_DD - AU_WDR_DD_BAR);"),
])
edit('dd_twin/blocks/financial_anchors.m', [
 ("% ROW N4.2: the FEER leg on the SAME series and the SAME formula financial.m uses (feer_theta.m; launch = AU_WDR_DD's last finite quarter).\n"
  "% SB-N1 above is asserted on the COMMODITY leg alone: the launch normalisation is not the sample mean, so the SUM is not mean-zero.\n"
  "h24b_wdd = h24b_db.AU_WDR_DD.data; h24b_fl = find(isfinite(h24b_wdd), 1, 'last');\n"
  "% AU_WDR_DD is a cumulant and starts ONE quarter after AU_PCOM_BAR (1993Q2 vs 1993Q1); the leg is held at its first finite value on the quarters\n"
  "% before, so AU_S_BAR keeps the NaN pattern every downstream builder (prices.m's AU_E_L recursion seeds on it) has always seen.\n"
  "h24b_f1 = find(isfinite(h24b_wdd), 1); h24b_wdd(1:h24b_f1-1) = h24b_wdd(h24b_f1);\n"
  "h24b_thf = feer_theta(h24b_pp); h24b_sbar = h24b_sbar - h24b_thf * 100 * (h24b_wdd - h24b_wdd(h24b_fl));\n",
  "% ROW N4.2: the FEER leg -au_theta_feer*100*(AU_WDR_DD - AU_WDR_DD_BAR) is IDENTICALLY ZERO on history (the reference equals the fundamental\n"
  "% there, build_dbase.m), so AU_S_BAR's history is the commodity leg alone, unchanged. theta is printed for the record (feer_theta.m).\n"
  "h24b_thf = feer_theta(h24b_pp);\n"),
 ("fprintf('financial_anchors (row 2.4b): AU_PIBAR_US (pi_ss_us %.6f) and AU_S_BAR (theta_rer_com %.6f, norm %.6f; ROW N4.2 theta_feer %.6f, launch %.6f) built ahead of mining/prices; financial runs at 7c-ii\\n', ...\n        h24b_piss_us, h24b_theta, h24b_norm, h24b_thf, h24b_wdd(h24b_fl));",
  "fprintf('financial_anchors (row 2.4b): AU_PIBAR_US (pi_ss_us %.6f) and AU_S_BAR (theta_rer_com %.6f, norm %.6f; ROW N4.2 theta_feer %.6f, leg zero on history) built ahead of mining/prices; financial runs at 7c-ii\\n', ...\n        h24b_piss_us, h24b_theta, h24b_norm, h24b_thf);"),
])
edit('dd_twin/blocks/financial.m', [
 ("% ⭐ ROW N4.2 (2026-09-22): THE FEER LEG. theta DERIVED (feer_theta.m, Marshall-Lerner on production's trade elasticities), the launch value READ\n"
  "% from the series; both SET on the block model so cherrypick carries them. The history is the law evaluated on the two fundamentals (trap 2).\n"
  "[n42_theta, n42_parts] = feer_theta(pprod);\n"
  "n42_wdd = dbase.AU_WDR_DD.data; n42_fl = find(isfinite(n42_wdd), 1, 'last'); n42_launch = n42_wdd(n42_fl);\n"
  "n42_f1 = find(isfinite(n42_wdd), 1); n42_wdd(1:n42_f1-1) = n42_wdd(n42_f1);   % held at the first finite value before 1993Q2 (financial_anchors.m does the same)\n"
  "set_param_value('au_theta_feer', n42_theta); set_param_value('au_feer_launch', n42_launch);\n"
  "assert(abs(pval('au_theta_feer') - n42_theta) < 1e-12 && abs(pval('au_feer_launch') - n42_launch) < 1e-12, 'financial ROW N4.2: the FEER parameters did not land');\n"
  "n42_leg = -n42_theta * 100 * (n42_wdd - n42_launch);\n"
  "assert(abs(n42_leg(n42_fl)) < 1e-12, 'financial ROW N4.2: the FEER leg is not zero at launch');\n"
  "assert(max(abs(n42_wdd(isfinite(n42_wdd)))) < 1, 'financial ROW N4.2: AU_WDR_DD max|.| = %.3f -- expected a FRACTION log level (< 1); the 100* bridge would be a 100x error', max(abs(n42_wdd(isfinite(n42_wdd)))));\n"
  "fprintf('financial ROW N4.2 (FEER): theta_feer = %.6f = w_x*x_wdr_eff/(w_x*gamma_x - w_m*(g_m_ne_w*(1-beta0_pm) + g_m_e_w*beta0_pm_e)) = %.4f*%.6f/%.6f; launch AU_WDR_DD %.6f; leg range on history %+.3f..%+.3f pp\\n', ...\n"
  "        n42_theta, pprod('w_x'), n42_parts.x_wdr_eff, n42_parts.den, n42_launch, min(n42_leg(isfinite(n42_leg))), max(n42_leg(isfinite(n42_leg))));\n"
  "dbase.AU_S_BAR = dseries(-port_sb.au_theta_rer_com * 100 * (sb_pcb - sb_norm) + n42_leg, ...\n                         dbase.dates(1), 'AU_S_BAR');\n",
  "% ⭐ ROW N4.2 (2026-09-22): THE FEER LEG. theta DERIVED (feer_theta.m, Marshall-Lerner on production's trade elasticities) and SET on the block\n"
  "% model so cherrypick carries it. The leg reads AU_WDR_DD against the exogenous reference AU_WDR_DD_BAR, which build_dbase.m sets EQUAL to it on\n"
  "% history -- so the leg is identically zero there and AU_S_BAR's history is the commodity leg alone (trap 2: the law and the history agree).\n"
  "[n42_theta, n42_parts] = feer_theta(pprod);\n"
  "set_param_value('au_theta_feer', n42_theta);\n"
  "assert(abs(pval('au_theta_feer') - n42_theta) < 1e-12, 'financial ROW N4.2: au_theta_feer did not land');\n"
  "n42_wdd = dbase.AU_WDR_DD.data; n42_ref = dbase.AU_WDR_DD_BAR.data; n42_ok = isfinite(n42_wdd) & isfinite(n42_ref);\n"
  "assert(any(n42_ok) && max(abs(n42_wdd(n42_ok) - n42_ref(n42_ok))) == 0, 'financial ROW N4.2: AU_WDR_DD_BAR is not equal to AU_WDR_DD on history -- the FEER leg would not be zero there');\n"
  "assert(isequal(isfinite(n42_wdd), isfinite(n42_ref)), 'financial ROW N4.2: AU_WDR_DD_BAR has a different NaN pattern from AU_WDR_DD');\n"
  "assert(max(abs(n42_wdd(n42_ok))) < 1, 'financial ROW N4.2: AU_WDR_DD max|.| = %.3f -- expected a FRACTION log level (< 1); the 100* bridge would be a 100x error', max(abs(n42_wdd(n42_ok))));\n"
  "fprintf('financial ROW N4.2 (FEER): theta_feer = %.6f = w_x*x_wdr_eff/(w_x*gamma_x - w_m*(g_m_ne_w*(1-beta0_pm) + g_m_e_w*beta0_pm_e)) = %.4f*%.6f/%.6f; leg identically zero on history (reference = fundamental); AU_WDR_DD at launch %.6f\\n', ...\n"
  "        n42_theta, pprod('w_x'), n42_parts.x_wdr_eff, n42_parts.den, n42_wdd(find(n42_ok, 1, 'last')));\n"
  "dbase.AU_S_BAR = dseries(-port_sb.au_theta_rer_com * 100 * (sb_pcb - sb_norm), ...\n                         dbase.dates(1), 'AU_S_BAR');\n"),
])
# ---- the reference series, built beside AU_WDR_DD and registered as an EXOGENOUS of the database
edit('dd_twin/data/build_dbase.m', [
 ("         'AU_KB_NM', 'AU_WDR_DD', 'AU_WDR_CAP', 'AU_QN_NM_L', ...   % M5 STEP A\n",
  "         'AU_KB_NM', 'AU_WDR_DD', 'AU_WDR_DD_BAR', 'AU_WDR_CAP', 'AU_QN_NM_L', ...   % M5 STEP A; AU_WDR_DD_BAR ROW N4.2\n"),
 ("                 AU_KB_NM AU_WDR_DD AU_WDR_CAP AU_QN_NM_L ...   % M5 STEP A",
  "                 AU_KB_NM AU_WDR_DD AU_WDR_DD_BAR AU_WDR_CAP AU_QN_NM_L ...   % M5 STEP A; AU_WDR_DD_BAR ROW N4.2"),
 ("AU_WDR_CAP = nan(size(AU_WDR_DD));\nAU_WDR_CAP(i0w) = AU_WDR_DD(i0w);\n",
  "% ROW N4.2 (2026-09-22): the FEER's REFERENCE -- an EXOGENOUS equal to AU_WDR_DD on history, so financial.mod's leg -theta*100*(AU_WDR_DD -\n"
  "% AU_WDR_DD_BAR) is identically zero here; twin_baseline holds it at launch on the projection (it is not res_*), where AU_WDR_DD moves only if\n"
  "% world demand is shocked. Registered in the EXOGENOUS list of the database, never in the endogenous one.\n"
  "AU_WDR_DD_BAR = AU_WDR_DD;\nAU_WDR_CAP = nan(size(AU_WDR_DD));\nAU_WDR_CAP(i0w) = AU_WDR_DD(i0w);\n"),
])
