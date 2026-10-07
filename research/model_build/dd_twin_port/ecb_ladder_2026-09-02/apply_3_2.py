#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_3_2.py -- LADDER ROW 3.2 (AU_PV_I_UIP), SOLO BUILD. Extracted 2026-09-07 from
apply_3_1_3_2_joint.py / STAGE_SPEC_3_1_3_2_JOINT_v2.md's own A1/A4/A8/A8b/A9 (financial.mod)
and B2/B4/B5/B6/B8/B9/B12 (financial.m), dropping EVERY row-3.1 (AU_PV_I) and Part D (row 1.3,
au_s_pi/S_BRIDGE hoist) edit. Row 3.1 REVERTED at §1.-306 and stays reverted here: this script
builds against the CURRENT, UNMODIFIED tree (financial.mod/financial.m at HEAD), so every
anchor below was grep-verified against HEAD before this script was written, not assumed from
the joint script's line numbers.

WHY SOLO IS POSSIBLE: AU_PV_I_UIP (production's pv_i_uip, au_pac.mod:2864, PVMODE_iuip==0) reads
NO state AU_PV_I creates or that AU_I10Y_GAP's re-pointing (row 3.1's A5/A6/A7) would need to
exist first. Its regressors are: (AU_I_US - AU_IBAR_US) [both already `var`, M6 STAGE 5],
AU_G_GAP/AU_S_GAP/AU_S_GAP_LAG/AU_YHAT_NM/AU_QM_GAP/AU_YHAT_NMK_GAP/AU_YHAT_DW_GAP/AU_I_GAP/
AU_PI_GAP/AU_U_GAP/AU_YHAT_US/AU_PI_US_GAP/AU_PI_M/AU_DPCOM -- of these, AU_S_GAP, AU_S_GAP_LAG,
AU_I_GAP, AU_PI_GAP, AU_YHAT_US, AU_PI_US_GAP are already declared (var/varexo) in financial.mod
at HEAD; the remaining eight (AU_G_GAP, AU_YHAT_NM, AU_QM_GAP, AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP,
AU_U_GAP, AU_PI_M, AU_DPCOM) are exactly the joint script's own A1b varexo list -- ALL EIGHT are
read by AU_PV_I_UIP's own literal, so nothing is over- or under-declared by building 3.2 alone.
AU_S_GAP's UIP leg (A8) is re-pointed FROM AU_I10Y_GAP directly TO 100*AU_PV_I_UIP -- it never
reads AU_PV_I, so AU_I10Y_GAP's own law is untouched here and stays the pre-3.1 AR(2) form
(au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y) for the rest of this solo build.

OUT OF SCOPE, DELIBERATELY (per the driver's SCOPE list): Part D (row 1.3's au_s_pi/S_BRIDGE
hoist) is not built here. The joint script's "C. Other files" edits -- build_joint_mce.m
(AU_I10Y_GAP perceived-law pattern, row-3.1-only), monetary_irf.m / rkb_channel_probe.m /
fragility_probe.m (au_i10y_i0/i1 retirement plumbing, row-3.1-only), check_mce_form.py /
pf_gn_wedge_probe.m (same), and fx_q1_pos_pin.txt (the JOINT stage's combined Q1 re-pin,
dependent on Part D too) -- are ALL row-3.1/joint-stage-specific and are not touched: none of
them depend on AU_PV_I_UIP, and none was named in this row's scope.

ADAPTED FROM THE JOINT SCRIPT (see comments at each site for why):
  - A1/A1b comments no longer say "AU_PV_I/AU_PV_I_UIP" jointly -- AU_PV_I_UIP only.
  - A9's own comment dropped "the SAME set AU_PV_I carries (A7)" (A7 does not exist here);
    restated as a direct bridge list instead.
  - financial.m's history block carries ONLY the AU_PV_I_UIP half of the joint HISTORY_JOINT
    string (r32_* everything); the r31_* (AU_PV_I) variables, C13a (au_i_ss==au_iss_dom, which
    only AU_PV_I's dev_iss bridge needs), and the AU_PV_I mass/sd report lines are all dropped.
    r31_pi_ss (shared 'dev_piss' bridge source) is rebuilt here as r32_pi_ss so the block has no
    free variable reference into the dropped AU_PV_I half.
  - The B10 report section is rewritten AU_PV_I_UIP-only (REPORT_SOLO, below) rather than the
    joint's REPORT_JOINT, and drops the C-D1 [Part D] block and the C14 Q1-decomposition print
    (both joint/Part-D artefacts, not owed by this row alone).
  - B12's cherrypick tuple gains ONLY 'AU_PV_I_UIP' (not 'AU_PV_I').

Every anchor asserted EXACTLY ONCE. DRY RUN by default; --apply to write.
Prereg: (this row's own, TBD) -- built against STAGE_SPEC_3_1_3_2_JOINT_v2.md §1 A1/A4/A8/A8b/
A9/B2/B4/B5/B6/B8/B9/B12 as the source text, applied standalone.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
FMOD = os.path.join(REPO, 'auspac', 'blocks', 'financial.mod')
FM   = os.path.join(REPO, 'auspac', 'blocks', 'financial.m')
APPLY = '--apply' in sys.argv

n_mod_anchors = 0
n_m_anchors = 0


def sub(s, old, new):
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
    return s.replace(old, new)


fmod = open(FMOD, encoding='utf-8').read()
fm   = open(FM,   encoding='utf-8').read()

# =====================================================================================================
# ---- A. auspac/blocks/financial.mod -----------------------------------------------------------------
# =====================================================================================================

# A1 -- the AU_I10Y_GAP var declaration gains AU_PV_I_UIP ALONE (joint A1 declared AU_PV_I too;
# row 3.1 is not built here, so AU_PV_I never appears in this file).
fmod = sub(fmod,
"var\nAU_I10Y_GAP\n",
"var\nAU_I10Y_GAP\n"
"// ---- LADDER ROW 3.2 (SOLO, 2026-09-07; extracted from apply_3_1_3_2_joint.py / STAGE_SPEC_\n"
"// 3_1_3_2_JOINT_v2.md \xa7 1 A1 -- row 3.1's AU_PV_I is NOT built here, AU_I10Y_GAP keeps its\n"
"// pre-3.1 AR(2) law untouched): production's pv_i_uip (au_pac.mod:2864, PVMODE_iuip==0), the\n"
"// belief-companion VAR-PV literal for the UIP differential over the auspac's LIVE core states,\n"
"// PERCENT/q, SS 0 (no anchor, build_pv_var.m:42). RESIDUAL-FREE.\n"
"AU_PV_I_UIP\n")
n_mod_anchors += 1

# A1b -- the eight of AU_PV_I_UIP's regressors this block never read before (joint A1b lists the
# SAME eight for BOTH AU_PV_I and AU_PV_I_UIP; every one of them is read by AU_PV_I_UIP's own
# literal alone -- verified against A9 below -- so nothing is dropped or added for the solo build).
# trap 35/41: a block compiles against its OWN .mod, so a state another block owns must be
# declared varexo here too.
fmod = sub(fmod,
"AU_TAU_CIT_GAP\n;\n",
"AU_TAU_CIT_GAP\n"
"// ---- LADDER ROW 3.2 (SOLO): eight of AU_PV_I_UIP's regressors this block never read before --\n"
"// AU_G_GAP is the FROZEN varexo b_g_gap slot (frozen_states_pin.txt:15, contributes 0 to any\n"
"// IRF); the other seven are LIVE belief-core states owned by consumption.mod's @#include,\n"
"// declared here as foreign reads only (this block does not include belief_core_decl.inc).\n"
"AU_G_GAP\n"
"AU_YHAT_NM\n"
"AU_QM_GAP\n"
"AU_YHAT_NMK_GAP\n"
"AU_YHAT_DW_GAP\n"
"AU_U_GAP\n"
"AU_PI_M\n"
"AU_DPCOM\n"
";\n")
n_mod_anchors += 1

# A4 -- au_s_uip's declared PLACEHOLDER re-pointed to production's alpha_s_uip. Verbatim from the
# joint script's A4 -- it names only au_s_uip / financial.m's P64 calibration, no AU_PV_I
# dependency, so it is unchanged for the solo build.
fmod = sub(fmod,
"au_s_uip     = 1.00;   // ESTIMATED (not ported) — see the map above\n",
"au_s_uip     = 0.0185; // PORTED from alpha_s_uip (au_pac.mod:2878); the x100 class bridge is\n"
"                        // VISIBLE on the variable (100*AU_PV_I_UIP, A8/A9 below), not here.\n"
"                        // [superseded 2026-09-07, LADDER ROW 3.2 (SOLO): the 1.00 placeholder\n"
"                        // was overwritten by financial.m's P64 calibration to 0.3400358480 --\n"
"                        // both the placeholder and the calibration are RETIRED with this port.]\n")
n_mod_anchors += 1

# A8 -- AU_S_GAP's UIP leg RE-POINTED from AU_I10Y_GAP to 100*AU_PV_I_UIP. It never reads
# AU_PV_I, so this edit alone (no A5/A6/A7 needed) fully detaches AU_S_GAP from AU_I10Y_GAP.
fmod = sub(fmod,
"  - au_s_uip*AU_I10Y_GAP\n",
"  - au_s_uip*(100*AU_PV_I_UIP)\n")
n_mod_anchors += 1

# A8b -- the alpha_s_uip bullet in the s_gap map comment (immediately above) is now FALSE (it said
# "NOT PORTED (S-3)"); [superseded] restated rather than left contradicting the code two lines
# down. Verbatim from the joint script's A8b -- no AU_PV_I dependency.
fmod = sub(fmod,
"  //   alpha_s_uip   0.0185   -> ⛔ NOT PORTED (S-3). `pv_i_uip` is a BELIEF-COMPANION VAR-PV\n"
"  //                                         LITERAL over TWELVE belief states (au_pac.mod:2864 —\n"
"  //                                         b_u_gap -7.893, b_yhat_nm +2.049, b_i_gap +0.432, ...),\n"
"  //                                         NOT the long rate. `i_10y_eh = pv_i + tp + cp_gap`\n"
"  //                                         (:2833) is a DIFFERENT object and is what the\n"
"  //                                         alpha_s_rlong leg reads. AU_I10Y_GAP is the auspac's EH\n"
"  //                                         analogue of pv_i, so it is right for rlong and WRONG\n"
"  //                                         for uip. P65 pass 1 loaded it TWICE and flipped the\n"
"  //                                         §11.1 ruled 10y sign (rule P65 §4). au_s_uip stays the\n"
"  //                                         auspac's OWN estimate, an approximation of a different\n"
"  //                                         object, disclosed. The real leg is P67's (UP-belief).\n",
"  //   alpha_s_uip   0.0185   -> au_s_uip ⭐⭐⭐ PORTED, LADDER ROW 3.2 (2026-09-07, SOLO).\n"
"  //                                         [superseded 2026-09-07] the paragraph that stood here\n"
"  //                                         said \"NOT PORTED (S-3)\" because pv_i_uip was a\n"
"  //                                         belief-VAR PV literal the auspac did not carry. It now\n"
"  //                                         does: AU_PV_I_UIP (A9, below) is that exact literal\n"
"  //                                         over the auspac's LIVE core states, and au_s_uip is\n"
"  //                                         RE-PORTED to alpha_s_uip = 0.0185 with the x100 class\n"
"  //                                         bridge VISIBLE on the variable (A8): -au_s_uip*(100*\n"
"  //                                         AU_PV_I_UIP). AU_I10Y_GAP remains the DIFFERENT\n"
"  //                                         object alpha_s_rlong's AU half would read (row 3.3,\n"
"  //                                         not yet ported) -- no double-count either way.\n")
n_mod_anchors += 1

# A9 -- AU_PV_I_UIP, the 15-term literal, before [name='AU_S_GAP']. Coefficients BYTE-EQUAL to the
# joint script's A9 / STAGE_SPEC_3_1_3_2_JOINT_v2.md \xa7 1 A9. Comment ADAPTED: dropped "the SAME
# set AU_PV_I carries (A7)" self-reference (A7/AU_PV_I do not exist in this solo build) in favour
# of stating the bridge list directly.
PVI_UIP_LITERAL = (
"  // ⭑⭑⭑ LADDER ROW 3.2 (SOLO, 2026-09-07; STAGE_SPEC_3_1_3_2_JOINT_v2.md \xa7 1 A9, applied\n"
"  // standalone -- row 3.1's AU_PV_I is NOT built here): production's pv_i_uip (au_pac.mod:2864,\n"
"  // PVMODE_iuip==0), beta_uip = 0.92, flow selector e_{i_gap}, NO ANCHOR -> SS 0\n"
"  // (build_pv_var.m:42). Construction MINUS h_us = wt*e_us'((I-beta*Phi)^{-1}-I) (e_us(pi_us_gap)=\n"
"  // e_us(yhat_us)=0.5, build_pv_var.m:69-74), PLUS one contemporaneous REALISED term\n"
"  // -0.08*(i_us-ibar_us) (:75). Sixteen production terms; the auspac writes FIFTEEN (piQ dropped,\n"
"  // 0.00026 %% of Sigma|coef| = 11.133936).\n"
"  //\n"
"  // FIVE BRIDGES, VISIBLE ON THE VARIABLE (Check B's BRIDGE_CONST idiom, the AU_PV_YH precedent,\n"
"  // consumption.mod:611-615): AU_S_GAP, AU_S_GAP_LAG /100; AU_U_GAP /100; AU_YHAT_US /100;\n"
"  // AU_DPCOM *100. ASSERTED ABSENCE on the other ten: AU_G_GAP (frozen varexo, contributes 0),\n"
"  // AU_YHAT_NM, AU_QM_GAP, AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP, AU_I_GAP, AU_PI_GAP, AU_PI_M\n"
"  // (deviation only, no scale), and NAMED separately: NO bridge on AU_PI_US_GAP(-1) (both\n"
"  // PERCENT/q) or on (AU_I_US - AU_IBAR_US) (equal SS, SS-exact by construction, not a bridge).\n"
"  //\n"
"  // INHERITED SUBSTITUTION, DISCLOSED: production's pv_i_uip reads the INSULATED b_s_gap shadows\n"
"  // precisely to kill the i_gap -> pv -> s_gap resonance (build_pv_var.m:86); the auspac closes it\n"
"  // at lag 1, gain 1.85*0.010729372277/100 = 1.985e-4/q -- tiny; PILOT/BGP walls test it,\n"
"  // nothing here tunes it.\n"
"  //\n"
"  // AU_PV_I_UIP(Q1) = 0 on every auspac shock: both foreign inputs (AU_I_US, AU_IBAR_US) move only\n"
"  // via lagged/contemporaneous states that are themselves 0 at Q1 by their own laws, so the price\n"
"  // leg (au_s_pi*(AU_PI_GAP-AU_PI_US_GAP)) is the ONLY Q1 term in AU_S_GAP once this leg lands.\n"
"  //\n"
"  // SOLO-BUILD NOTE: AU_I10Y_GAP is UNCHANGED here (row 3.1 not built) -- it still reads\n"
"  // au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y, and A8 (above) means AU_S_GAP no\n"
"  // longer reads it at all, so nothing about this literal depends on row 3.1 landing.\n"
"  [name='AU_PV_I_UIP']\n"
"  AU_PV_I_UIP = -0.080000000000*(AU_I_US - AU_IBAR_US)\n"
"              + 0.253693928187*AU_G_GAP(-1)\n"
"              + 0.010729372277*(AU_S_GAP(-1)/100)\n"
"              - 0.038491623043*(AU_S_GAP_LAG(-1)/100)\n"
"              + 2.049440936593*AU_YHAT_NM(-1)\n"
"              + 0.055964094429*AU_QM_GAP(-1)\n"
"              + 0.068317768005*AU_YHAT_NMK_GAP(-1)\n"
"              + 0.114143322430*AU_YHAT_DW_GAP(-1)\n"
"              + 0.432276770508*AU_I_GAP(-1)\n"
"              + 0.034114627263*AU_PI_GAP(-1)\n"
"              - 7.892865301408*(AU_U_GAP(-1)/100)\n"
"              - 0.042706705601*(AU_YHAT_US(-1)/100)\n"
"              - 0.060167279357*AU_PI_US_GAP(-1)\n"
"              + 0.000762089630*(AU_PI_M(-1) - au_pi_ss)\n"
"              + 0.000232911872*(100*AU_DPCOM(-1));\n"
"\n"
)
fmod = sub(fmod,
"  [name='AU_S_GAP']\n"
"  AU_S_GAP = au_s_rho*AU_S_GAP(-1)\n",
PVI_UIP_LITERAL +
"  [name='AU_S_GAP']\n"
"  AU_S_GAP = au_s_rho*AU_S_GAP(-1)\n")
n_mod_anchors += 1

# =====================================================================================================
# ---- B. auspac/blocks/financial.m -------------------------------------------------------------------
# =====================================================================================================

# B2 -- THE HISTORY BLOCK, AU_PV_I_UIP ALONE (joint's HISTORY_JOINT carries AU_PV_I too; dropped
# here entire, along with C13a which only AU_PV_I's dev_iss bridge needed). r31_pi_ss (the shared
# 'dev_piss' source) is rebuilt here as r32_pi_ss so this block has no dangling reference into the
# dropped AU_PV_I half. Placed AFTER dbase.AU_I_US (:310, same site the joint script's spec v2 B2
# correction uses): AU_PV_I_UIP's (AU_I_US - AU_IBAR_US) term and AU_PI_US_GAP regressor are both
# built ABOVE this line, and AU_I_US is the LATEST of the four M6 STAGE 5 states this literal reads.
HISTORY_SOLO = (
"% ⭑⭑⭑ LADDER ROW 3.2 (SOLO, 2026-09-07; extracted from apply_3_1_3_2_joint.py's HISTORY_JOINT):\n"
"% AU_PV_I_UIP, production's belief-companion VAR-PV literal for the UIP differential\n"
"% (au_pac.mod:2864, PVMODE_iuip==0). Generated by ITS OWN LAW on the auspac's LIVE core states --\n"
"% residual-free, NaN wherever any lagged input is NaN, never filled. row 3.1's AU_PV_I is NOT\n"
"% built here (STAGE_SPEC_3_1.md, reverted \xa71.-306) -- this block stands alone.\n"
"%\n"
"% \xa0\xa0\xa0 DISCLOSED INHERITED FILL, NOT A NEW ONE: financial.m carries AU_I_US forward\n"
"% (iu(t) = iu(t-1), just above) wherever AU_YHAT_US is missing, so AU_PV_I_UIP's lag-0 foreign\n"
"% term inherits a carried value in those quarters. C1 below prints the count and dates; this is\n"
"% not \"fixed\" inside this stage.\n"
"\n"
"% ---- AU_PV_I_UIP (15 written terms of production's 16; r32_* is the ONE table shared with\n"
"% C2/C6/C7 and the .mod). Term 0, (AU_I_US - AU_IBAR_US), is CONTEMPORANEOUS (production's\n"
"% realised current US gap term, build_pv_var.m:75), so it is handled separately from the\n"
"% lag-1 loop below.\n"
"r32_names  = {'AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_YHAT_NM','AU_QM_GAP','AU_YHAT_NMK_GAP', ...\n"
"              'AU_YHAT_DW_GAP','AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_PI_US_GAP','AU_PI_M','AU_DPCOM'};\n"
"r32_coef   = [ +0.253693928187; +0.010729372277; -0.038491623043; +2.049440936593; +0.055964094429; ...\n"
"               +0.068317768005; +0.114143322430; +0.432276770508; +0.034114627263; -7.892865301408; ...\n"
"              -0.042706705601; -0.060167279357; +0.000762089630; +0.000232911872];\n"
"r32_bridge = {'none','div100','div100','none','none','none','none','none','none','div100','div100', ...\n"
"              'none','dev_piss','mul100'};\n"
"r32_c0 = -0.080000000000;   % the contemporaneous (AU_I_US - AU_IBAR_US) term, SS-exact (equal SS)\n"
"r32_pi_ss = h24c_tp0('pi_ss_au');   % au_pac.mod pin; SAME source as au_pi_ss (financial.m, set later)\n"
"\n"
"% C1 (AU_PV_I_UIP): first/last finite date of the 14 lagged regressors + the contemporaneous term.\n"
"fprintf('financial ROW 3.2 (C1): AU_PV_I_UIP regressor finite ranges (warm dbase, printed before the build):\\n');\n"
"r32_i0 = nan(numel(r32_names),1);\n"
"for k32 = 1:numel(r32_names)\n"
"    assert(any(strcmp(dbase.name, r32_names{k32})), ...\n"
"        'financial ROW 3.2 (C1): %s is not on the dbase -- AU_PV_I_UIP cannot be built here', r32_names{k32});\n"
"    r32_fin = isfinite(dbase.(r32_names{k32}).data);\n"
"    r32_i0(k32) = find(r32_fin, 1, 'first');\n"
"    fprintf('  %-16s %s .. %s\\n', r32_names{k32}, char(dbase.dates(r32_i0(k32))), char(dbase.dates(find(r32_fin,1,'last'))));\n"
"end\n"
"r32_us_fin = isfinite(dbase.AU_I_US.data) & isfinite(dbase.AU_IBAR_US.data);\n"
"fprintf('  %-16s %s .. %s (contemporaneous)\\n', '(AU_I_US-AU_IBAR_US)', char(dbase.dates(find(r32_us_fin,1,'first'))), char(dbase.dates(find(r32_us_fin,1,'last'))));\n"
"% \xa0\xa0 DISCLOSED INHERITED FILL: AU_I_US is carried forward (just above, iu(t)=iu(t-1)) wherever\n"
"% AU_YHAT_US(t-1) is missing. Print the COUNT and dates -- not fixed here, C1's own requirement.\n"
"r32_us_yv   = dbase.AU_YHAT_US.data;\n"
"r32_carried = find(~isfinite(r32_us_yv(1:end-1)) & isfinite(dbase.AU_I_US.data(2:end)));\n"
"fprintf('  AU_I_US carried-forward count = %d\\n', numel(r32_carried));\n"
"if ~isempty(r32_carried)\n"
"    fprintf('    dates: %s\\n', strjoin(cellstr(char(dbase.dates(r32_carried+1))), ', '));\n"
"end\n"
"\n"
"r32_nT = dbase.nobs;\n"
"r32_X  = nan(r32_nT, numel(r32_names));\n"
"for k32 = 1:numel(r32_names)\n"
"    v = dbase.(r32_names{k32}).data;\n"
"    switch r32_bridge{k32}\n"
"        case 'div100',  v = v/100;\n"
"        case 'mul100',  v = v*100;\n"
"        case 'dev_piss',v = v - r32_pi_ss;\n"
"    end\n"
"    r32_X(:,k32) = v;\n"
"end\n"
"r32_c0v = dbase.AU_I_US.data - dbase.AU_IBAR_US.data;\n"
"h32 = NaN(r32_nT, 1);\n"
"for t32 = 2:r32_nT\n"
"    row32 = r32_X(t32-1, :);\n"
"    if all(isfinite(row32)) && isfinite(r32_c0v(t32))\n"
"        h32(t32) = r32_c0*r32_c0v(t32) + row32 * r32_coef;\n"
"    end\n"
"end\n"
"dbase.AU_PV_I_UIP = dseries(h32, dbase.dates(1), 'AU_PV_I_UIP');\n"
"\n"
"% C2 (AU_PV_I_UIP): whole-series law sweep, every finite index, 1e-12.\n"
"r32_ix  = find(isfinite(h32));\n"
"r32_res = h32(r32_ix) - (r32_c0*r32_c0v(r32_ix) + sum(r32_X(r32_ix-1, :) .* r32_coef', 2));\n"
"assert(all(abs(r32_res) < 1e-12), 'financial ROW 3.2 (C2): AU_PV_I_UIP breaks its own law at %d of %d indices (max %.3e)', ...\n"
"       sum(abs(r32_res) >= 1e-12), numel(r32_ix), max(abs(r32_res)));\n"
"\n"
"% C3 (AU_PV_I_UIP): sd bound.\n"
"r32_sd = std(h32(isfinite(h32)));\n"
"assert(r32_sd > 0.05 && r32_sd < 6, 'financial ROW 3.2 (C3): sd(AU_PV_I_UIP) %.4f is out of the PERCENT/q band', r32_sd);\n"
"fprintf('financial ROW 3.2 (C1-C3): sd(AU_PV_I_UIP) = %.4f vs sd(AU_S_GAP) = %.4f\\n', ...\n"
"        r32_sd, std(dbase.AU_S_GAP.data(isfinite(dbase.AU_S_GAP.data))));\n"
"\n"
"% C6 (AU_PV_I_UIP): hand evaluation at three dates.\n"
"r32_ix_all   = find(isfinite(h32));\n"
"r32_c6_dates = [r32_ix_all(1), r32_ix_all(round(numel(r32_ix_all)/2)), r32_ix_all(end)];\n"
"for r32_d = r32_c6_dates\n"
"    r32_terms = [r32_c0*r32_c0v(r32_d), r32_X(r32_d-1, :) .* r32_coef'];\n"
"    r32_hand  = sum(r32_terms);\n"
"    assert(abs(r32_hand - h32(r32_d)) < 1e-12, ...\n"
"        'financial ROW 3.2 (C6): hand evaluation at %s differs from the built history by %.3e', ...\n"
"        char(dbase.dates(r32_d)), abs(r32_hand - h32(r32_d)));\n"
"    if r32_d == r32_c6_dates(end)\n"
"        fprintf('financial ROW 3.2 (C6): term contributions at %s:\\n', char(dbase.dates(r32_d)));\n"
"        fprintf('    %-20s %+.10f\\n', '(AU_I_US-AU_IBAR_US)', r32_terms(1));\n"
"        for k32 = 1:numel(r32_names)\n"
"            fprintf('    %-20s %+.10f\\n', r32_names{k32}, r32_terms(k32+1));\n"
"        end\n"
"    end\n"
"end\n"
"\n"
"% C7 (AU_PV_I_UIP): the five bridges VISIBLE, NO bridge on AU_PI_US_GAP or (AU_I_US-AU_IBAR_US).\n"
"r32_own   = fileread('financial.mod');\n"
"r32_start = strfind(r32_own, 'AU_PV_I_UIP = -0.080000000000');\n"
"assert(~isempty(r32_start), 'financial ROW 3.2 (C7): could not find the compiled AU_PV_I_UIP equation');\n"
"r32_semi  = strfind(r32_own(r32_start(1):end), ';');\n"
"r32_eqtxt = r32_own(r32_start(1) : r32_start(1) + r32_semi(1) - 1);\n"
"r32_bridge_present = {'(AU_S_GAP(-1)/100)', '(AU_S_GAP_LAG(-1)/100)', '(AU_U_GAP(-1)/100)', ...\n"
"                       '(AU_YHAT_US(-1)/100)', '(100*AU_DPCOM(-1))'};\n"
"for k32 = 1:numel(r32_bridge_present)\n"
"    assert(contains(r32_eqtxt, r32_bridge_present{k32}), ...\n"
"        'financial ROW 3.2 (C7): missing visible bridge %s', r32_bridge_present{k32});\n"
"end\n"
"assert(~contains(r32_eqtxt, 'AU_PI_US_GAP(-1)/100') && ~contains(r32_eqtxt, '100*AU_PI_US_GAP(-1)'), ...\n"
"    'financial ROW 3.2 (C7): unexpected bridge on AU_PI_US_GAP -- both PERCENT/q, none licensed');\n"
"assert(~contains(r32_eqtxt, '(AU_I_US - AU_IBAR_US)/100') && ~contains(r32_eqtxt, '100*(AU_I_US - AU_IBAR_US)'), ...\n"
"    'financial ROW 3.2 (C7): unexpected bridge on (AU_I_US - AU_IBAR_US) -- equal SS, none licensed');\n"
"fprintf('financial ROW 3.2 (C7): five bridges visible, none on AU_PI_US_GAP or (AU_I_US-AU_IBAR_US)\\n');\n"
"\n"
"% C4: AU_PV_I_UIP finite over the user-cost OLS range (rangeRKB is already in scope -- MATLAB\n"
"% scripts share one workspace, so a variable defined earlier in EXECUTION ORDER is visible\n"
"% regardless of where in the file the reading code sits).\n"
"r32_fin_rkb = dbase.AU_PV_I_UIP(rangeRKB).data;\n"
"assert(all(isfinite(r32_fin_rkb)), 'financial ROW 3.2 (C4): AU_PV_I_UIP is not finite over the user-cost OLS range');\n"
)
fm = sub(fm,
"dbase.AU_I_US = dseries(iu, dbase.dates(1), 'AU_I_US');\n",
"dbase.AU_I_US = dseries(iu, dbase.dates(1), 'AU_I_US');\n" + HISTORY_SOLO)
n_m_anchors += 1

# B4 -- port_s gains au_s_uip: PORTED, not estimated. Verbatim from the joint script.
fm = sub(fm,
"port_s = struct( ...\n"
"    'au_s_rho',    pprod('rho_s'), ...\n"
"    'au_s_tot',    pprod('beta_s_tot')    * S_BRIDGE * PCOM_BRIDGE);\n",
"port_s = struct( ...\n"
"    'au_s_rho',    pprod('rho_s'), ...\n"
"    'au_s_uip',    pprod('alpha_s_uip'), ...    % LADDER ROW 3.2 (2026-09-07, SOLO): RE-PORTED, not estimated -- the x100 bridge is on the VARIABLE (100*AU_PV_I_UIP, A8), not here\n"
"    'au_s_tot',    pprod('beta_s_tot')    * S_BRIDGE * PCOM_BRIDGE);\n")
n_m_anchors += 1

# B5 -- the au_s_rho/au_s_uip JOINT OLS drops au_s_uip (it is no longer free); C16 asserts the
# AU_S_GAP OLS now carries exactly one estimated parameter. Verbatim from the joint script.
fm = sub(fm,
"dyn_ols(dbase, {}, {'AU_S_GAP'},   {}, {{'au_s_rho', 'au_s_uip'}},       rangeOLS);\n"
"nat_s_rho = pval('au_s_rho'); nat_s_uip = pval('au_s_uip');\n",
"dyn_ols(dbase, {}, {'AU_S_GAP'},   {}, {{'au_s_rho'}},       rangeOLS);   % LADDER ROW 3.2:\n"
"                                                                          % au_s_uip RETIRED from\n"
"                                                                          % this OLS -- it is now\n"
"                                                                          % PORTED (B4, above).\n"
"nat_s_rho = pval('au_s_rho');   % nat_s_uip RETIRED with it (row 3.2)\n"
"% C16: the AU_S_GAP OLS now carries EXACTLY ONE estimated parameter (au_s_rho); au_s_uip*(100*\n"
"% AU_PV_I_UIP) parses as a FIXED term (the au_rkb_rpk*(AU_RP_K/100) precedent, financial.mod:555).\n"
"assert(numel(oo_.ols.AU_S_GAP.param_idxs) == 1, ...\n"
"    'financial ROW 3.2 (C16): AU_S_GAP OLS carries %d estimated parameters, expected exactly 1 (au_s_rho)', ...\n"
"    numel(oo_.ols.AU_S_GAP.param_idxs));\n")
n_m_anchors += 1

# B6 -- the au_s_uip free-estimate/CALIBRATE-from-P64 block RETIRED ENTIRE (the biggest landmine:
# :705's set_param_value('au_s_uip', uip_cal) would silently clobber the B4 port if left in).
# Verbatim from the joint script's UIP_FREE_BLOCK retirement -- no AU_PV_I dependency.
UIP_FREE_BLOCK = (
"% ⚠ au_s_uip RE-ESTIMATED CONDITIONAL ON THE PORTED COEFFICIENTS. Pass 1 shipped a value\n"
"% fitted jointly with a NATIVE rho_s of 0.942 while shipping a ported 0.775 — a split\n"
"% estimated pair, the R1 §3 refusal. Fixing every ported coefficient first and fitting\n"
"% au_s_uip alone against them makes the shipped equation internally coherent. dyn_ols moves\n"
"% the fixed regressors to the left-hand side (the imports.m au_m_abs pattern).\n"
"dyn_ols(dbase, {}, {'AU_S_GAP'}, {}, {{'au_s_uip'}}, rangeOLS);\n"
"uip_free = pval('au_s_uip');\n"
"iu = find(oo_.ols.AU_S_GAP.param_idxs == find(strcmp(M_.param_names,'au_s_uip')), 1);\n"
"uip_se = oo_.ols.AU_S_GAP.stderr(iu);\n"
"uip_t  = uip_free / uip_se;\n"
"fprintf('P65 MEASUREMENT: au_s_uip free, conditional on the ported legs = %+.6f (se %.6f, t %+.2f)\\n', ...\n"
"        uip_free, uip_se, uip_t);\n"
"\n"
"% ⚠⚠ THE UIP LEG IS NOW UNIDENTIFIED, AND IT IS CALIBRATED RATHER THAN ESTIMATED — DISCLOSED.\n"
"% Measured at P65 (rule §5/§6): with production's terms-of-trade channel in the equation, the\n"
"% free contemporaneous rate coefficient is -1.0439 at t = -1.33 — INSIGNIFICANT, and\n"
"% wrong-signed at the point estimate. The ToT leg absorbs the commodity-driven FX variation the\n"
"% rate leg was previously proxying, which is a coherent result and not a defect.\n"
"% Coefficient policy: \"impose theory targets, estimate speeds and short-run dynamics, CALIBRATE\n"
"% ONLY WHERE UNIDENTIFIED — and disclose when you calibrate.\" UIP's sign is a THEORY target and\n"
"% the estimate no longer identifies it, so the leg is calibrated. ⚠ The register's \"never impose\n"
"% a stylised fact against a SIGNIFICANT estimate\" (2026-06-14) does NOT bind: |t| = 1.33.\n"
"% THE VALUE IS NOT INVENTED — it is the auspac's OWN P64-shipped estimate, which WAS identified\n"
"% before the ToT leg entered this equation. Read from the preserved P64 auspac object, never typed.\n"
"P64OBJ = fullfile('..', '..', 'research', 'model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24', 'p64_step', ...\n"
"                  'twin_model_object_p64.json');\n"
"assert(isfile(P64OBJ), 'financial: the P64 auspac object is missing — au_s_uip''s calibration source');\n"
"PJ64 = jsondecode(fileread(P64OBJ));\n"
"uip_cal = PJ64.param(find(strcmp({PJ64.param.name}, 'au_s_uip'), 1)).value;\n"
"assert(uip_cal > 0, 'financial: the P64 au_s_uip calibration source is not positive');\n"
"set_param_value('au_s_uip', uip_cal);\n"
"assert(pval('au_s_uip') > 0, 'financial: au_s_uip must be positive — AU_S_GAP < 0 is an appreciation');\n"
)
fm = sub(fm, UIP_FREE_BLOCK,
"% ⛔ LADDER ROW 3.2 (2026-09-07, SOLO) RETIRES THIS WHOLE BLOCK ENTIRE: au_s_uip is no longer\n"
"% CALIBRATED from the preserved P64 auspac object -- it is PORTED to production's own alpha_s_uip\n"
"% (B4, above), and the free-estimate/P64OBJ/set_param_value sequence that stood here is\n"
"% [superseded 2026-09-07, row 3.2]. ⚠ uip_free/uip_se/uip_t/P64OBJ/uip_cal are GONE -- any later\n"
"% reference to them is now a NameError by design, not a silent stale read (:705's\n"
"% set_param_value would otherwise silently CLOBBER the B4 port -- the stage's biggest landmine).\n"
"assert(pval('au_s_uip') > 0, 'financial: au_s_uip must be positive -- AU_S_GAP < 0 is an appreciation');\n"
"assert(pval('au_s_uip') == pprod('alpha_s_uip'), ...\n"
"    'financial ROW 3.2 (C13b): au_s_uip did not land on production''s alpha_s_uip');\n")
n_m_anchors += 1

# B8 -- the au_s_uip CALIBRATED-from-P64 disclosure paragraph, restated as PORTED. Verbatim from
# the joint script's B8 -- no AU_PV_I reference in either the anchor or the replacement.
fm = sub(fm,
"fprintf(fid, '  %-16s = %+.10f   ⛔ NOT PORTED — CALIBRATED (disclosed), see below\\n', 'au_s_uip', pval('au_s_uip'));\n"
"fprintf(fid, '     free estimate conditional on the ported legs: %+.6f (se %.6f, t %+.2f) —\\n', uip_free, uip_se, uip_t);\n"
"fprintf(fid, '     INSIGNIFICANT and wrong-signed at the point estimate. Production''s ToT channel\\n');\n"
"fprintf(fid, '     absorbs the commodity-driven FX variation this leg was proxying, so it is no\\n');\n"
"fprintf(fid, '     longer identified. Coefficient policy: CALIBRATE where unidentified, disclose.\\n');\n"
"fprintf(fid, '     The value is the auspac''s OWN P64-shipped estimate (%+.6f), identified BEFORE the\\n', uip_cal);\n"
"fprintf(fid, '     ToT leg entered — read from p64_step/twin_model_object_p64.json, never typed.\\n');\n"
"fprintf(fid, '     ⚠ \"Never impose against a SIGNIFICANT estimate\" does NOT bind here: |t| = %.2f.\\n', abs(uip_t));\n"
"fprintf(fid, '                              coefficients. production alpha_s_uip = %+.6f multiplies pv_i_uip,\\n', pprod('alpha_s_uip'));\n"
"fprintf(fid, '                              a BELIEF-VAR PV over twelve belief states (au_pac.mod:2864), NOT the\\n');\n"
"fprintf(fid, '                              long rate. AU_I10Y_GAP is the auspac''s analogue of pv_i and is the\\n');\n"
"fprintf(fid, '                              alpha_s_rlong leg''s object; loading it for BOTH (P65 pass 1) flipped\\n');\n"
"fprintf(fid, '                              the §11.1 ruled 10y sign. The real leg is P67''s (UP-belief). S-3.\\n');\n",
"fprintf(fid, '  %-16s = %+.10f   PORTED (row 3.2, 2026-09-07, SOLO), == alpha_s_uip exactly (C13b)\\n', 'au_s_uip', pval('au_s_uip'));\n"
"fprintf(fid, '     [superseded 2026-09-07, row 3.2]: the paragraph that stood here CALIBRATED this\\n');\n"
"fprintf(fid, '     value from the preserved P64 auspac object because pv_i_uip was a belief-VAR PV\\n');\n"
"fprintf(fid, '     the auspac did not carry. It now does -- AU_PV_I_UIP (financial.mod) is that exact\\n');\n"
"fprintf(fid, '     literal, 15 of 16 production terms bit-equal (piQ dropped, DATA-absent) -- so\\n');\n"
"fprintf(fid, '     au_s_uip reads production''s own alpha_s_uip directly, x100 bridge VISIBLE on\\n');\n"
"fprintf(fid, '     the variable: -au_s_uip*(100*AU_PV_I_UIP). AU_I10Y_GAP remains the DIFFERENT\\n');\n"
"fprintf(fid, '     object alpha_s_rlong''s AU half would read (row 3.3, not yet ported).\\n');\n")
n_m_anchors += 1

# B9 -- the nat_s_uip native-fit comparator, retired with it. Verbatim from the joint script.
fm = sub(fm,
"fprintf(fid, '    au_s_uip JOINT native fit (with the native rho) %+.6f ; re-fitted against the\\n', nat_s_uip);\n"
"fprintf(fid, '      ported coefficients %+.6f — the shipped value (a split pair would be R1 §3)\\n', pval('au_s_uip'));\n",
"fprintf(fid, '    au_s_uip: the nat_s_uip JOINT-fit comparator is RETIRED (row 3.2) -- au_s_uip is\\n');\n"
"fprintf(fid, '      now PORTED, not estimated at all, so a native-fit comparator would compare a\\n');\n"
"fprintf(fid, '      port against a different equation''s free coefficient; ported value %+.6f == alpha_s_uip (C13b)\\n', pval('au_s_uip'));\n")
n_m_anchors += 1

# B10 -- the new report section, right after the row 2.4c section's sd-contributions line.
# AU_PV_I_UIP ALONE (the joint script's REPORT_JOINT prints AU_PV_I too, and its Part D / C14
# blocks; both dropped here, neither owed by this row alone).
REPORT_SOLO = (
"fprintf(fid, '\\n=== LADDER ROW 3.2 (AU_PV_I_UIP, SOLO, 2026-09-07): ===\\n');\n"
"fprintf(fid, '  au_pac.mod:2864 (PVMODE_iuip==0), beta_uip=0.92. row 3.1 (AU_PV_I) NOT built here.\\n');\n"
"fprintf(fid, '  AU_PV_I_UIP: 15 of 16 production regressors PORTED bit-equal (piQ dropped, DATA-absent).\\n');\n"
"fprintf(fid, '  AU_S_GAP''s UIP leg re-pointed: -au_s_uip*(100*AU_PV_I_UIP), au_s_uip RE-PORTED to alpha_s_uip = 0.0185.\\n');\n"
"fprintf(fid, '    AU_PV_I_UIP  %-20s %+.12f   bridge=contemporaneous, SS-exact (equal SS)\\n', '(AU_I_US-AU_IBAR_US)', r32_c0);\n"
"for k32 = 1:numel(r32_names)\n"
"    fprintf(fid, '    AU_PV_I_UIP  %-16s %+.12f   bridge=%s\\n', r32_names{k32}, r32_coef(k32), r32_bridge{k32});\n"
"end\n"
"r32_mass_full = sum(abs(r32_coef)) + abs(r32_c0) + 0.000028793997;\n"
"fprintf(fid, '  AU_PV_I_UIP mass: WRITTEN %.5f%%%% of Sigma|coef| (piQ dropped %.5f%%%%)\\n', ...\n"
"        100*(sum(abs(r32_coef))+abs(r32_c0))/r32_mass_full, 100*0.000028793997/r32_mass_full);\n"
"fprintf(fid, '  sd(AU_PV_I_UIP) = %.6f (PERCENT/q)\\n', r32_sd);\n"
"fprintf(fid, '  C1 regressor ranges printed; C2 whole-series law PASS; C3 sd bound PASS; C4 finite over\\n');\n"
"fprintf(fid, '  the user-cost OLS range PASS; C6 hand evaluation PASS (3 dates); C7 bridges visible PASS;\\n');\n"
"fprintf(fid, '  C13b au_s_uip == alpha_s_uip PASS.\\n');\n"
"% C16: dyn_ols name resolution both ways (substring risk) for the four s_gap-family parameters.\n"
"r33_names = {'au_s_uip','au_s_pi','au_s_rho','au_s_tot'};\n"
"for k33 = 1:numel(r33_names)\n"
"    nmA = r33_names{k33};\n"
"    hitsA = sum(contains(M_.param_names, nmA));\n"
"    hitsB = sum(cellfun(@(p) contains(nmA, p) && ~strcmp(p, nmA), M_.param_names));\n"
"    fprintf(fid, '  C16: %-10s resolves forward to %d name(s) (itself); %d OTHER name(s) are its substring\\n', nmA, hitsA, hitsB);\n"
"end\n"
)
fm = sub(fm,
"fprintf(fid, '  sd(AU_CG_K) = %.6f (PERCENT/q). sd contributions: au_rkb_cgk*sd(AU_CG_K) = %.6f vs au_rkb_rpk*sd(AU_RP_K)/100 = %.6f\\n', ...\n"
"        h24c_sd, pval('au_rkb_cgk')*h24c_sd, pval('au_rkb_rpk')*h24b_sd_rpk/100);\n",
"fprintf(fid, '  sd(AU_CG_K) = %.6f (PERCENT/q). sd contributions: au_rkb_cgk*sd(AU_CG_K) = %.6f vs au_rkb_rpk*sd(AU_RP_K)/100 = %.6f\\n', ...\n"
"        h24c_sd, pval('au_rkb_cgk')*h24c_sd, pval('au_rkb_rpk')*h24b_sd_rpk/100);\n" + REPORT_SOLO)
n_m_anchors += 1

# B12 -- cherrypick: AU_PV_I_UIP ALONE joins AU_RP_K / AU_CG_K (RULE 15). Joint's B12 adds AU_PV_I
# too; dropped here.
fm = sub(fm,
"     'AU_RP_K', 'AU_CG_K'}, false);                  % LADDER ROWS 2.4b / 2.4c (RULE 15)\n",
"     'AU_RP_K', 'AU_CG_K', 'AU_PV_I_UIP'}, false);        % LADDER ROWS 2.4b / 2.4c / 3.2 (RULE 15)\n")
n_m_anchors += 1

# =====================================================================================================
print(f'[financial.mod] {n_mod_anchors} anchors; [financial.m] {n_m_anchors} anchors. '
      f'SOLO build (row 3.1 / Part D / the joint script''s other-file edits are OUT OF SCOPE, see docstring).')
if APPLY:
    open(FMOD, 'w', encoding='utf-8').write(fmod)
    open(FM,   'w', encoding='utf-8').write(fm)
    print('WRITTEN', FMOD, FM)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')
