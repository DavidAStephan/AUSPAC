"""apply_N2_1.py -- ROW N2.1 (research/model_build/dd_twin_port/lean/ROW_N2.1.md + ROW_N2.1_SCOPING.md), attempt 1 of 2.

ADAPTED FROM research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_3_7.py, which is LEFT UNTOUCHED as the evidence artefact it is.
Seven of its eight financial.mod anchors still match today's tree; ONE had drifted (A2, the varexo-block terminator,
because ladder row 3.2b inserted the AU_BS_* belief slots after AU_TAU_CIT_GAP). That anchor is re-cut below and
marked [N2.1 RE-CUT]. Everything else is byte-identical to the proven port.

⚠ CORRECTION TO ROW_N2.1_SCOPING.md §"WHAT DOES NOT CARRY": I predicted the script would fail because AU_S_GAP's
UIP term changed (AU_I10Y_GAP*au_s_uip -> au_s_uip*100*AU_PV_I_UIP). THAT WAS THE WRONG REASON -- the FEER leg is
appended at the equation's TAIL, which has not changed, so anchor A4 still matches exactly. The conclusion (adapt,
do not replay) was right; the diagnosis was not. Recorded rather than quietly fixed.

⭐ --root SUPPORT ADDED (feedback_apply_script_clone_path): apply_3_7.py resolved REPO from __file__, so running it
from a scratch clone edited the REAL tree. This one takes --root and defaults to the real repo only when none given.

ORIGINAL HEADER FOLLOWS.
=========================================================================================================
apply_3_7.py -- ladder ROW 3.7 (research/model_build/dd_twin_port/lean/ROW_3.7.md; rulings R32, R35, R36): PRODUCTION'S NFA BLOCK
(au_pac.mod:2934-2938: tb_gap, inc_out_gap, nfa_gdp) and the FEER leg of s_gap,
    -(1 - rho_s)*alpha_s_nfa*(nfa_gdp(-1) - nfa_bar(-1))                        (au_pac.mod:2878)
ported into auspac/blocks/financial.mod, which already carries production's nfa_bar as AU_NFA_BAR ([H4], read by
nothing until now). NOT kappa_nfa (the wealth leg, CLOSED at 0, au_pac.mod:3392/:4124) -- untouched.

Unit classes (b37_openloop.py's C2 re-derives the [H4] law with the same x100 pcom bridge to 2.45e-13):
  AU_S_GAP is PERCENT (= 100*s_gap), so the leg enters x100 and production's 100*(s_gap - s_gap(-1)) is
  AU_S_GAP - AU_S_GAP(-1); x_gap / m_gap / q_m_gap FRACTION both sides; pcom PERCENT in production, a raw log level
  here (x100 + au_pcom_norm, the [H4] class); nfa PERCENT of GDP both sides.
The import leg reads the auspac's ONE aggregate import gap AU_M_O - log(AU_M) for production's w_m_ne*m_ne_gap +
w_m_e*m_e_gap (w_m_ne + w_m_e = 1, asserted in financial.m) -- an aggregation, disclosed (R32).
Histories (ruling R36): the gap nfa_gdp - nfa_bar is ZERO on history (AU_NFA_GDP := AU_NFA_BAR, same NaN pattern),
AU_TB_GAP = AU_INC_OUT_GAP = 0; each law carries one residual that calibrateresiduals solves.
Every anchor asserted EXACTLY ONCE. DRY RUN by default; --apply to write.
"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
if '--root' in sys.argv:
    REPO = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
else:
    REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
FMOD = os.path.join(REPO, 'auspac', 'blocks', 'financial.mod')
FM = os.path.join(REPO, 'auspac', 'blocks', 'financial.m')
APPLY = '--apply' in sys.argv
n_mod = 0
n_m = 0


def sub(s, old, new):
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
    return s.replace(old, new)


fmod = open(FMOD, encoding='utf-8').read()
fm = open(FM, encoding='utf-8').read()

# ---- A. financial.mod ------------------------------------------------------------------------------------------
# A1 -- the three new endogenous, beside the anchor they read.
fmod = sub(fmod,
"AU_NFA_BAR\n// ---- M6 STAGE 7 STEP I",
"AU_NFA_BAR\n"
"// ---- LADDER ROW 3.7 (2026-09-12; R32): production's NFA block, au_pac.mod:2934-2938 -- the trade-balance gap\n"
"// and foreign dividend outflow (PERCENT of GDP per quarter) and the NIIP/GDP gap accumulator (PERCENT of GDP).\n"
"AU_TB_GAP\n"
"AU_INC_OUT_GAP\n"
"AU_NFA_GDP\n"
"// ---- M6 STAGE 7 STEP I")
n_mod += 1

# A2 -- the four states this block never read before (endogenous in the joint model; trap 35/41: a block compiles
# against its OWN .mod) and one residual per new law.
fmod = sub(fmod,
"AU_BS_YHAT_US\nAU_PI_M\nAU_DPCOM\n;\n",   # [N2.1 RE-CUT] row 3.2b put the AU_BS_* slots after AU_TAU_CIT_GAP
"AU_BS_YHAT_US\nAU_PI_M\nAU_DPCOM\n"   # [N2.1 RE-CUT]
"// ---- LADDER ROW 3.7 / ROW N2.1: the NFA block's reads from the trade and supply blocks (foreign reads only, trap 35/41),\n"
"// and one residual per new law (production has none; calibrateresiduals needs them -- histories: ruling R36).\n"
"AU_X_GAP\n"
"AU_M_O\n"
"AU_M\n"
"AU_QM_GAP\n"
"res_AU_TB_GAP\n"
"res_AU_INC_OUT_GAP\n"
"res_AU_NFA_GDP\n"
";\n")
n_mod += 1

# A3 -- parameters. au_w_x / au_w_m / au_w_x_res are the SHARED names supply.mod already declares (the multi-block
# pattern au_i_ss uses); financial.m sets all five from the compiled model and asserts them.
fmod = sub(fmod,
"au_i_ss au_tp_ss au_pcom_norm\n",
"au_i_ss au_tp_ss au_pcom_norm\n"
"// ---- LADDER ROW 3.7. READ from model_object.json by financial.m, asserted to 1e-12; au_s_nfa = (1-rho_s)*alpha_s_nfa.\n"
"au_s_nfa au_nfa_reval au_w_x au_w_m au_w_x_res\n")
n_mod += 1

fmod = sub(fmod,
"au_omega_coe = 0.15; au_i_ss = 1.0491; au_tp_ss = 0.3; au_pcom_norm = 0.0;\n",
"au_omega_coe = 0.15; au_i_ss = 1.0491; au_tp_ss = 0.3; au_pcom_norm = 0.0;\n"
"// LADDER ROW 3.7 placeholders -- financial.m overwrites every one from the compiled model.\n"
"au_s_nfa = 0.0001899; au_nfa_reval = 0.45; au_w_x = 0.25; au_w_m = 0.23; au_w_x_res = 0.515788;\n")
n_mod += 1

# A4 -- the FEER leg in AU_S_GAP: two ADDITIVE regressors sharing one parameter (the dyn_ols-safe idiom documented
# in this equation's own comment), the S_BRIDGE x100 visible.
fmod = sub(fmod,
"  - au_s_pi*AU_PI_US_GAP\n  + res_AU_S_GAP;",
"  - au_s_pi*AU_PI_US_GAP\n"
"  // ⭑⭑⭑ LADDER ROW 3.7 (R32): PRODUCTION'S FEER LEG, -(1-rho_s)*alpha_s_nfa*(nfa_gdp(-1) - nfa_bar(-1))\n"
"  // (au_pac.mod:2878). au_s_nfa = (1-rho_s)*alpha_s_nfa is ONE constant set in financial.m; the x100 is the\n"
"  // S_BRIDGE (s_gap FRACTION -> AU_S_GAP PERCENT; nfa PERCENT of GDP both sides). NFA up -> appreciation.\n"
"  // On history the gap is ZERO (R36), so these two terms add exactly nothing to dyn_ols or to res_AU_S_GAP.\n"
"  - au_s_nfa*(100*AU_NFA_GDP(-1))\n"
"  + au_s_nfa*(100*AU_NFA_BAR(-1))\n"
"  + res_AU_S_GAP;")
n_mod += 1

# A5 -- the three laws, after the anchor they accumulate toward.
fmod = sub(fmod,
"             - au_phi_fo*au_wqn_m*100*(AU_PCOM_BAR - au_pcom_norm);\n",
"             - au_phi_fo*au_wqn_m*100*(AU_PCOM_BAR - au_pcom_norm);\n"
"\n"
"  // [H5] ⭑⭑⭑ LADDER ROW 3.7 (2026-09-12; rulings R32/R36): PRODUCTION'S NFA BLOCK, au_pac.mod:2934-2938, the stock\n"
"  // the FEER leg of AU_S_GAP reads. Every bridge visible:\n"
"  //   x_gap, m_gap, q_m_gap FRACTION both sides. AU_X_GAP = AU_X_O - log(AU_X) is production's ln_x_eq - ln_x_level;\n"
"  //   the auspac's ONE import equation's gap AU_M_O - log(AU_M) stands for production's w_m_ne*m_ne_gap +\n"
"  //   w_m_e*m_e_gap (w_m_ne + w_m_e = 1, asserted in financial.m) -- an AGGREGATION, disclosed.\n"
"  //   pcom PERCENT in production, a raw log level here: x100 and the au_pcom_norm normalisation ([H4]'s class).\n"
"  //   s_gap FRACTION in production, AU_S_GAP PERCENT here: production's 100*(s_gap - s_gap(-1)) IS\n"
"  //   AU_S_GAP - AU_S_GAP(-1), so no bridge is left to write on the revaluation term.\n"
"  //   nfa_gdp_ss = 0 (asserted), so production's -theta_nfa*(nfa_gdp(-1) - nfa_gdp_ss) is -au_theta_nfa*AU_NFA_GDP(-1).\n"
"  // One residual per law (production has none): the histories are the gap-zero construction of ruling R36, so each\n"
"  // residual is solved by calibrateresiduals on history and is zero on every forward path.\n"
"  [name='AU_TB_GAP']\n"
"  AU_TB_GAP = 100*(-au_w_x*AU_X_GAP + au_w_m*(AU_M_O - log(AU_M)))\n"
"            + au_w_x_res*au_w_x*100*(AU_PCOM_L - AU_PCOM_BAR)\n"
"            + res_AU_TB_GAP;\n"
"\n"
"  [name='AU_INC_OUT_GAP']\n"
"  AU_INC_OUT_GAP = au_phi_fo*au_wqn_m*(100*(AU_PCOM_L - au_pcom_norm) + 100*AU_QM_GAP)\n"
"                 - au_chi_nfa_i*((au_i_ss + au_tp_ss)/100)*AU_NFA_GDP(-1)\n"
"                 + res_AU_INC_OUT_GAP;\n"
"\n"
"  [name='AU_NFA_GDP']\n"
"  AU_NFA_GDP = AU_NFA_GDP(-1) - au_theta_nfa*AU_NFA_GDP(-1)\n"
"             + AU_TB_GAP - AU_INC_OUT_GAP\n"
"             + au_nfa_reval*(AU_S_GAP - AU_S_GAP(-1))\n"
"             + res_AU_NFA_GDP;\n")
n_mod += 1

# A6 -- the two comments this row makes false.
fmod = sub(fmod,
"  //   alpha_s_nfa   0.000844 -> S-3, NOT PORTED: the auspac carries no NFA stock (disclosed)\n",
"  //   alpha_s_nfa   0.000844 -> [superseded] \"S-3, NOT PORTED: the auspac carries no NFA stock\". LADDER ROW 3.7:\n"
"  //                                         PORTED -- au_s_nfa = (1-rho_s)*alpha_s_nfa on (AU_NFA_GDP(-1) -\n"
"  //                                         AU_NFA_BAR(-1)), x100 S_BRIDGE; the stock is [H5] below\n")
n_mod += 1
fmod = sub(fmod,
"  // ⭑ nfa_bar's only production reader is s_gap's alpha_s_nfa leg, which is NOT ported (S-3);\n",
"  // ⭑ nfa_bar's only production reader is s_gap's alpha_s_nfa leg -- [superseded] \"which is NOT ported (S-3)\";\n"
"  // LADDER ROW 3.7 ported it, so AU_NFA_BAR is no longer a sink (the \"ALL FOUR ARE SINKS\" line above is now three);\n")
n_mod += 1

# ---- B. financial.m ----------------------------------------------------------------------------------------------
# B1 -- ports, shares and the gap-zero histories, straight after STEP H builds AU_NFA_BAR and BEFORE the dyn_ols calls
# (which now parse AU_NFA_GDP(-1) and AU_NFA_BAR(-1) out of AU_S_GAP -- trap 17's new-regressor dependency).
R37_BLOCK = (
"assert(h7_nfa_std > 1e-10, 'financial STEP H: CONTROL — AU_NFA_BAR inert (std %.3e)', h7_nfa_std);\n"
"\n"
"% ---- ⭑⭑⭑ LADDER ROW 3.7 (2026-09-12, research/model_build/dd_twin_port/lean/ROW_3.7.md; rulings R32, R36): PRODUCTION'S NFA BLOCK AND ITS\n"
"% FEER LEG (au_pac.mod:2878, :2934-2938). Every coefficient READ from the compiled model, never typed.\n"
"r37map = {'w_x','au_w_x'; 'w_m','au_w_m'; 'w_x_res','au_w_x_res'; 'nfa_reval','au_nfa_reval'};\n"
"for k = 1:size(r37map,1), set_param_value(r37map{k,2}, pprod(r37map{k,1})); end\n"
"set_param_value('au_s_nfa', (1 - pprod('rho_s'))*pprod('alpha_s_nfa'));   % ONE constant: production's (1-rho_s)*alpha_s_nfa\n"
"r37worst = max([cellfun(@(p, t) abs(pval(t) - pprod(p)), r37map(:,1), r37map(:,2)); ...\n"
"                abs(pval('au_s_nfa') - (1 - pprod('rho_s'))*pprod('alpha_s_nfa'))]);\n"
"assert(r37worst < 1e-12, 'financial ROW 3.7 (C-37a): port failed, worst |diff| %.3e', r37worst);\n"
"assert(abs(pprod('rho_s') - pval('au_s_rho')) < 1e-12 || ~isempty(getenv('AUSPAC_R1_NATIVE')), ...\n"
"    'financial ROW 3.7 (C-37a): au_s_nfa is built on production''s rho_s, which must equal the ported au_s_rho');\n"
"% the aggregate import gap stands for production's share-weighted pair ONLY because the shares sum to one\n"
"assert(abs(pprod('w_m_ne') + pprod('w_m_e') - 1) < 1e-12, 'financial ROW 3.7 (C-37b): w_m_ne + w_m_e ~= 1');\n"
"assert(pprod('nfa_gdp_ss') == 0, 'financial ROW 3.7 (C-37b): nfa_gdp_ss ~= 0 -- the stock-EC term needs its anchor');\n"
"% HISTORIES (ruling R36). nfa_gdp is an UNOBSERVED gap accumulator (SS 0) and the FEER leg reads only the GAP\n"
"% nfa_gdp - nfa_bar, so the history is the gap at ZERO: AU_NFA_GDP := AU_NFA_BAR (the SAME NaN pattern, so\n"
"% auspac_baseline's all-finite launch quarter cannot move) and AU_TB_GAP = AU_INC_OUT_GAP = 0. Each law's residual\n"
"% absorbs its history and is zero on every forward path. Production's certified IRFs start every state at SS 0.\n"
"r37_nb = dbase.AU_NFA_BAR.data;\n"
"r37_z = zeros(size(r37_nb)); r37_z(~isfinite(r37_nb)) = NaN;\n"
"dbase.AU_NFA_GDP     = dseries(r37_nb, dbase.dates(1), 'AU_NFA_GDP');\n"
"dbase.AU_TB_GAP      = dseries(r37_z,  dbase.dates(1), 'AU_TB_GAP');\n"
"dbase.AU_INC_OUT_GAP = dseries(r37_z,  dbase.dates(1), 'AU_INC_OUT_GAP');\n"
"r37_gap = dbase.AU_NFA_GDP.data - dbase.AU_NFA_BAR.data;\n"
"assert(max(abs(r37_gap(isfinite(r37_gap)))) == 0, 'financial ROW 3.7 (C-37c): the NFA gap is not zero on history');\n"
"% ⛔ THE dyn_ols RANGE, AND C-37d MEASURED IT RATHER THAN ASSUMING IT (the ROW 2.4b ADDENDUM A2 case, exactly):\n"
"% the block OLS range runs to 2026Q1, but AU_NFA_BAR exists only over STEP H's own window (its inputs end a quarter\n"
"% earlier), so AU_S_GAP's OLS -- which now PARSES the two new regressors -- must run on the range cut to the last\n"
"% quarter they exist, for THIS equation only. The shipped AU_S_GAP coefficients are unaffected: au_s_rho is PORTED\n"
"% and au_s_uip is the P64 CALIBRATION; what moves is the printed NATIVE COMPARATOR, disclosed in the row.\n"
"r37_fin = isfinite(dbase.AU_NFA_GDP.data) & isfinite(dbase.AU_NFA_BAR.data);\n"
"r37_last = dbase.dates(find(r37_fin, 1, 'last'));\n"
"rangeS37 = rangeOLS(1):min(rangeOLS(end), r37_last + 1);   % the leg reads (-1), so the last usable quarter is r37_last+1\n"
"r37_chk = (rangeS37(1) - 1):(rangeS37(end) - 1);\n"
"assert(all(isfinite(dbase.AU_NFA_GDP(r37_chk).data)) && all(isfinite(dbase.AU_NFA_BAR(r37_chk).data)), ...\n"
"    'financial ROW 3.7 (C-37d): AU_NFA_GDP / AU_NFA_BAR not finite over (rangeS37-1) -- dyn_ols would read NaN');\n"
"assert(rangeS37(1) == rangeOLS(1) && numel(rangeS37) >= numel(rangeOLS) - 1, ...\n"
"    'financial ROW 3.7 (C-37d): the AU_S_GAP OLS range lost more than one quarter to the NFA histories');\n"
"fprintf('financial ROW 3.7: au_s_nfa = (1-rho_s)*alpha_s_nfa = %.6e ; au_nfa_reval %.4f ; NFA gap on history = 0 (C-37c); AU_S_GAP OLS range %s..%s vs block %s..%s (C-37d)\\n', ...\n"
"        pval('au_s_nfa'), pval('au_nfa_reval'), char(rangeS37(1)), char(rangeS37(end)), char(rangeOLS(1)), char(rangeOLS(end)));\n")
fm = sub(fm, "assert(h7_nfa_std > 1e-10, 'financial STEP H: CONTROL — AU_NFA_BAR inert (std %.3e)', h7_nfa_std);\n", R37_BLOCK)
n_m += 1

# B2 -- cherrypick the three laws (RULE 15: an uncherrypicked law is not in the joint model).
fm = sub(fm,
"     'AU_TP_GAP', 'AU_LEV_NFC_GAP', 'AU_I_COE_GAP', 'AU_NFA_BAR', ...        % M6 S7H\n",
"     'AU_TP_GAP', 'AU_LEV_NFC_GAP', 'AU_I_COE_GAP', 'AU_NFA_BAR', ...        % M6 S7H\n"
"     'AU_TB_GAP', 'AU_INC_OUT_GAP', 'AU_NFA_GDP', ...                        % LADDER ROW 3.7\n")
n_m += 1

# B3/B4 -- the two report lines this row makes false.
fm = sub(fm,
"fprintf(fid, '     alpha_s_nfa   %+.6f  multiplies an NFA stock the auspac has no series for\\n', pprod('alpha_s_nfa'));\n",
"fprintf(fid, '     [superseded] alpha_s_nfa \"multiplies an NFA stock the auspac has no series for\" -- PORTED at ROW 3.7 (below)\\n');\n")
n_m += 1
fm = sub(fm,
"fprintf(fid, '  NOT PORTED, S-3: alpha_s_nfa %+.6f (the auspac carries no NFA stock).\\n', pprod('alpha_s_nfa'));\n",
"fprintf(fid, '  PORTED (LADDER ROW 3.7): alpha_s_nfa %+.6f -> au_s_nfa = (1-rho_s)*alpha_s_nfa = %+.6e on 100*(AU_NFA_GDP(-1) - AU_NFA_BAR(-1));\\n', ...\n"
"        pprod('alpha_s_nfa'), pval('au_s_nfa'));\n"
"fprintf(fid, '    the stock: AU_TB_GAP / AU_INC_OUT_GAP / AU_NFA_GDP (au_pac.mod:2934-2938), import leg on the aggregate gap, disclosed.\\n');\n")
n_m += 1

# [N2.1 RE-CUT] ROW 3.2 RETIRED au_s_uip FROM THIS OLS (it is now PORTED and parses as a FIXED term), so the
# 3.7-vintage anchor {{'au_s_rho', 'au_s_uip'}} no longer exists; today's call estimates au_s_rho ALONE.
# ⚠ THIS is where AU_S_GAP's UIP change actually bites -- the ESTIMATION call, not the equation, whose tail
# (anchor A4) is unchanged. The scoping note's diagnosis is corrected in this file's header.
fm = sub(fm,
"dyn_ols(dbase, {}, {'AU_S_GAP'},   {}, {{'au_s_rho'}},       rangeOLS);",
"dyn_ols(dbase, {}, {'AU_S_GAP'},   {}, {{'au_s_rho'}},       rangeS37);   % ROW N2.1 (C-37d): rangeOLS cut to where the NFA histories exist\n%")
n_m += 1
# [N2.1 RE-CUT] the SECOND dyn_ols call 3.7 patched -- dyn_ols(... {{'au_s_uip'}} ...) -- NO LONGER EXISTS
# (row 3.2 deleted it with the retirement). The edit is DROPPED rather than re-pointed at something else:
# there is nothing left to cut its range. Recorded so the missing edit is not read as an oversight.

print(f'[financial.mod] {n_mod} anchors; [financial.m] {n_m} anchors. {"APPLIED" if APPLY else "DRY RUN (use --apply)"}')
if APPLY:
    open(FMOD, 'w', encoding='utf-8').write(fmod)
    open(FM, 'w', encoding='utf-8').write(fm)
