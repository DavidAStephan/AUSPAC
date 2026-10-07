#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_3_1.py -- LADDER ROW 3.1 (AU_PV_I): production's belief-companion VAR-PV literal for
the policy-rate gap, au_pac.mod:2821-2825 (PVMODE_i == 0), kappa_10 = 0.97, 14 of its 15
regressors ported bit-equal (piQ dropped, DATA-absent). AU_I10Y_GAP is RE-POINTED to the new
state (AU_I10Y_GAP = AU_PV_I + res_AU_I10Y), keeping its name/residual so all eight readers
inherit the new law with zero textual change. au_i10y_i0/au_i10y_i1 (the AR(2)-derived EH
approximation) are RETIRED. Every anchor asserted EXACTLY ONCE; DRY RUN by default, --apply to
write. Prereg: PREREG_3_1_AU_PV_I.md. Spec: STAGE_SPEC_3_1.md.

The companion Phi is NOT in dynare/aux/model_object.json (build_pv_var.m needs the COMPILED
esat_consumption model in memory via get_companion_matrix -- a one-off script, not a static
export). So C5 (financial.m) is a TEXT-PARSE substitution: it asserts the 14 compiled
coefficients against a regexp of dynare/au_pac.mod's own pv_i literal line, not a recompute
from a companion matrix. Named here and in the BUILD REPORT.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
FMOD = os.path.join(REPO, 'auspac', 'blocks', 'financial.mod')
FM   = os.path.join(REPO, 'auspac', 'blocks', 'financial.m')
MIRF = os.path.join(REPO, 'auspac', 'parity', 'monetary_irf.m')
RKBP = os.path.join(REPO, 'auspac', 'probes', 'rkb_channel_probe.m')
FRGP = os.path.join(REPO, 'auspac', 'probes', 'fragility_probe.m')
APPLY = '--apply' in sys.argv
FIX_A1 = '--fix-a1' in sys.argv

def sub(s, old, new):
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
    return s.replace(old, new)

# =====================================================================================================
# ---- --fix-a1: ADDENDUM A1 (2026-09-04). L31A ABORTED on this block's own C1 (L31A_pilot.log:4114-
# 4132, "AU_IBAR is not on the dbase -- AU_PV_I cannot be built", financial.m:111): AU_IBAR/AU_IBAR_US
# are STEP I anchors financial.m builds ITSELF (financial.m:421-422, the port_f.au_iss_dom/au_iss_us
# anch() lines) -- AFTER the row-3.1 history block, which the ORIGINAL apply (above) placed right after
# AU_CG_K (~:75). This is a SECOND, IDEMPOTENT step against the CURRENT (already-applied) file: it
# relocates the whole contiguous row-3.1 block (r31_names .. C7) plus C13 (which lived, non-contiguously,
# inside STEP H at financial.m:616-617 -- pval() reads the LIVE global M_ so it is order-independent,
# financial.m:pval.m) to immediately after the AU_IBAR_US anchor line, strips 'AU_PV_I' out of the C4
# finiteness sweep that used to run BEFORE the block existed (financial.m:257 pre-fix) and re-adds the
# identical assert INSIDE the moved block (rangeRKB is already in scope there -- MATLAB scripts share one
# workspace, so a variable defined earlier in EXECUTION ORDER is visible regardless of where in the file
# the reading code sits). No .mod change: financial.mod's compiled AU_PV_I equation is untouched by this
# fix. See PREREG_3_1_AU_PV_I.md ADDENDUM A1. Run: `python3 apply_3_1.py --fix-a1 [--apply]`.
# =====================================================================================================
if FIX_A1:
    fm_a1 = open(FM, encoding='utf-8').read()
    if 'ADDENDUM A1 (2026-09-04; block relocated after AU_IBAR_US' in fm_a1:
        print('fix-a1: already applied to', FM, '-- no-op')
        sys.exit(0)
    _lines = fm_a1.splitlines(keepends=True)
    def _find(s, start=0):
        for _i in range(start, len(_lines)):
            if s in _lines[_i]:
                return _i
        raise AssertionError(f'fix-a1: anchor line not found: {s!r}')
    _i_start = _find("LADDER ROW 3.1 (2026-09-04, PREREG_3_1_AU_PV_I.md): AU_PV_I, production's belief-companion")
    _i_end   = _find('financial ROW 3.1 (C7): five bridges visible, none on the other nine')
    _i_c13   = _find('financial ROW 3.1 (C13): au_i_ss (M6 S7 STEP H)') - 1  # the assert(...) line above it
    BLOCK_A = ''.join(_lines[_i_start:_i_end + 1])
    C13     = ''.join(_lines[_i_c13:_i_c13 + 2])

    OLD_LOOP = "for h24b_nm = {'AU_RP_K', 'AU_TAU_CIT_GAP', 'AU_P_IB_L', 'AU_P_QNM_L', 'AU_I10Y_GAP', 'AU_RKB_GAP', 'AU_PIBAR', 'AU_CG_K', 'AU_PV_I'}\n"
    NEW_LOOP = "for h24b_nm = {'AU_RP_K', 'AU_TAU_CIT_GAP', 'AU_P_IB_L', 'AU_P_QNM_L', 'AU_I10Y_GAP', 'AU_RKB_GAP', 'AU_PIBAR', 'AU_CG_K'}\n"
    ANCHOR = "dbase.AU_IBAR_US  = anch(port_f.au_iss_us);    dbase.AU_IBAR_US.rename_('AU_IBAR_US');\n"
    C4_MOVED = (
    "% C4 (ADDENDUM A1, 2026-09-04): AU_PV_I finite over the user-cost OLS range -- moved OUT of the\n"
    "% h24b_nm sweep above (financial.m:257 pre-fix), which ran BEFORE this block existed on the dbase\n"
    "% (L31A ABORTED here, PREREG_3_1_AU_PV_I.md ADDENDUM A1), and IN HERE, immediately after AU_PV_I is built.\n"
    "r31_fin_rkb = dbase.AU_PV_I(rangeRKB).data;\n"
    "assert(all(isfinite(r31_fin_rkb)), 'financial ROW 3.1 (C4): AU_PV_I is not finite over the user-cost OLS range');\n"
    )
    MOVE_COMMENT = (
    "% ⛔ ADDENDUM A1 (2026-09-04; block relocated after AU_IBAR_US -- L31A ABORTED on this block's own C1,\n"
    "% L31A_pilot.log:4114-4132, 'AU_IBAR is not on the dbase -- AU_PV_I cannot be built'): AU_IBAR/AU_IBAR_US\n"
    "% are STEP I anchors this block builds ITSELF a few lines above (financial.m:421-422), so the row-3.1\n"
    "% history (which reads AU_IBAR as one of its 14 regressors) must run AFTER them, not after AU_CG_K where\n"
    "% the prereg's S0/S1 originally placed it. See PREREG_3_1_AU_PV_I.md ADDENDUM A1.\n"
    )
    fm_a1 = sub(fm_a1, BLOCK_A, '')
    fm_a1 = sub(fm_a1, C13, '')
    fm_a1 = sub(fm_a1, OLD_LOOP, NEW_LOOP)
    fm_a1 = sub(fm_a1, ANCHOR, ANCHOR + MOVE_COMMENT + BLOCK_A + C4_MOVED + C13)
    print('fix-a1: 4 anchors (relocate block, relocate C13, strip AU_PV_I from the C4 sweep, re-add it in the block)')
    if APPLY:
        open(FM, 'w', encoding='utf-8').write(fm_a1)
        print('WRITTEN', FM)
    else:
        print('DRY RUN -- nothing written. Re-run with --fix-a1 --apply.')
    sys.exit(0)

fmod = open(FMOD, encoding='utf-8').read()
fm   = open(FM,   encoding='utf-8').read()
mirf = open(MIRF, encoding='utf-8').read()
rkbp = open(RKBP, encoding='utf-8').read()
frgp = open(FRGP, encoding='utf-8').read()

# =================================================================================================
# ---- auspac/blocks/financial.mod ---------------------------------------------------------------
# =================================================================================================

# edit 1 -- the AU_I10Y_GAP var declaration gains AU_PV_I beside it
fmod = sub(fmod,
"var\nAU_I10Y_GAP\n",
"var\nAU_I10Y_GAP\n"
"// ---- LADDER ROW 3.1: production's pv_i (au_pac.mod:2821-2825), the belief-companion VAR-PV of the\n"
"// policy-rate gap over the auspac's LIVE core states, PERCENT/q, SS 0 (deviation form); RESIDUAL-FREE.\n"
"AU_PV_I\n")

# edit 1b -- SEVEN of AU_PV_I's 14 regressors are belief-core states this block never read before
# (it does NOT @#include belief_core_decl.inc -- it declares its own foreign reads by hand, the
# AU_P_IB_L/AU_P_QNM_L/AU_TAU_CIT_GAP idiom two lines up). trap 35/41: a block compiles against
# its OWN .mod, so a state another block owns (or one that stays exogenous-from-dbase in the joint
# model, like the FROZEN AU_G_GAP, frozen_states_pin.txt:15) must be declared varexo here too.
fmod = sub(fmod,
"AU_TAU_CIT_GAP\n;\n",
"AU_TAU_CIT_GAP\n"
"// ---- LADDER ROW 3.1: seven more of AU_PV_I's regressors this block never read before -- AU_G_GAP is\n"
"// the FROZEN varexo b_g_gap slot (frozen_states_pin.txt:15, contributes 0 to any IRF); the other six\n"
"// are LIVE belief-core states owned by consumption.mod's @#include, declared here as foreign reads\n"
"// only (this block does not include belief_core_decl.inc).\n"
"AU_G_GAP\n"
"AU_YHAT_NM\n"
"AU_QM_GAP\n"
"AU_YHAT_NMK_GAP\n"
"AU_YHAT_DW_GAP\n"
"AU_U_GAP\n"
"AU_PI_M\n"
"AU_DPCOM\n"
";\n")

# edit 2 -- the au_i10y_i0/au_i10y_i1 parameter declarations RETIRED
fmod = sub(fmod,
"parameters\nau_i10y_i0\nau_i10y_i1\nau_s_rho\n",
"parameters\nau_s_rho\n")

# edit 3 -- the au_i10y_i0/au_i10y_i1 placeholder VALUES RETIRED
fmod = sub(fmod,
"au_i10y_i0 = 0.10;\nau_i10y_i1 = 0.05;\n",
"")

# edits 4-6 -- the stale EH-approximation comment + AU_I10Y_GAP law RESTATED, AU_PV_I inserted
# immediately before it (same object boundary, zero textual change for AU_I10Y_GAP's 8 readers).
CG_COMMENT_311 = (
"  // ⭑⭑⭑ LADDER ROW 3.1 (2026-09-04, PREREG_3_1_AU_PV_I.md): [superseded 2026-09-04, row 3.1] the two\n"
"  // lines just above this restated (\"Expectations hypothesis: the 10-year rate gap is the average\n"
"  // expected policy-rate gap over 40 quarters, plus a premium that is the residual.\") described the\n"
"  // AR(2)-DERIVED EH approximation (the two now-RETIRED EH-weight parameters, financial.m's weights\n"
"  // off the policy block's own-lag persistence). AU_PV_I REPLACES that approximation with production's own belief-companion VAR-PV\n"
"  // LITERAL (au_pac.mod:2821-2825, PVMODE_i==0), kappa_10 = 0.97, PORT (bit-equal coefficients on\n"
"  // production's own Phi -- ROUTE T's class, consumption.mod:593-599, is the precedent that a recompute\n"
"  // over the auspac's own core reproduces this literal to 4.9e-13 rather than needing one; a recompute\n"
"  // here is a probe, not this stage). SS-EXACT DEVIATION FORM: AU_PV_I -> 0 at SS because every gap\n"
"  // state -> 0, AU_IBAR -> au_iss_dom (so (AU_IBAR(-1)-au_iss_dom) -> 0), AU_PI_M -> au_pi_ss (so its\n"
"  // leg -> 0), and AU_DPCOM -> 0.\n"
"  //\n"
"  // FIVE BRIDGES, VISIBLE ON THE VARIABLE (Check B's BRIDGE_CONST idiom, the AU_PV_YH precedent,\n"
"  // consumption.mod:611-615): AU_S_GAP, AU_S_GAP_LAG /100 (auspac PERCENT, production FRACTION\n"
"  // b_s_gap/b_s_gap_lag); AU_U_GAP /100 (auspac pp, production FRACTION b_u_gap); AU_YHAT_US /100 (auspac\n"
"  // PERCENT copy, production FRACTION b_yhat_us, build_dbase.m:361); AU_DPCOM *100 (auspac FRACTION,\n"
"  // production PERCENT dln_pcom, build_dbase.m:939). NO BRIDGE on the other nine, ASSERTED AS AN\n"
"  // ABSENCE (not implied by silence): AU_G_GAP, AU_YHAT_NM, AU_QM_GAP, AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP,\n"
"  // AU_I_GAP, AU_PI_GAP, AU_IBAR (deviation only, no scale), AU_PI_M (deviation only, no scale).\n"
"  //\n"
"  // piQ REFUSED: production's -0.000021340868*(piQ(-1)-pi_ss_au) leg (0.00028 % of Sigma|coef|, <=\n"
"  // 8.5e-6 pp ann on the leg) is a DATA blocker -- belief_core_decl.inc names it: the auspac's AU_PQ is\n"
"  // au_cpi, not a non-mining VA deflator. Dropped, not zeroed-and-hidden.\n"
"  //\n"
"  // THE LIVE-VS-BELIEF SUBSTITUTION IS INHERITED, NOT INTRODUCED -- exactly what AU_PV_YH already does\n"
"  // (consumption.mod:639-644): production's pv_i reads the insulated b_* shadows; the auspac carries none\n"
"  // (Design II, Check C NC4), so AU_PV_I reads the auspac's LIVE states of the same name.\n"
"  //\n"
"  // NEW DISCLOSURE, the s_gap RESONANCE: production's insulation partly kills the i_gap -> pv -> s_gap\n"
"  // loop (build_pv_var.m:86); the auspac closes it at lag 1, gain au_s_uip*0.002967893292/100 = 2.97e-5\n"
"  // per quarter of policy gap -- stated with the number, tested by the PILOT/BGP walls, not tuned.\n"
"  //\n"
"  // STILL NOT WIRED: AU_TP_GAP / AU_CP_GAP into AU_I10Y_GAP (filed; would double-count res_AU_I10Y,\n"
"  // which inverts to exactly tp + cp_gap). The R-B3(a) forward branch stays OFF (build_joint_mce.m,\n"
"  // FIN_DEFAULT = false).\n"
"  [name='AU_PV_I']\n"
"  AU_PV_I = +0.184840183326*AU_G_GAP(-1)\n"
"          + 0.002967893292*(AU_S_GAP(-1)/100)\n"
"          - 0.024559316990*(AU_S_GAP_LAG(-1)/100)\n"
"          + 1.314594692433*AU_YHAT_NM(-1)\n"
"          + 0.035919672713*AU_QM_GAP(-1)\n"
"          + 0.040829900866*AU_YHAT_NMK_GAP(-1)\n"
"          + 0.106713367904*AU_YHAT_DW_GAP(-1)\n"
"          + 0.206162049959*AU_I_GAP(-1)\n"
"          + 0.019305785109*AU_PI_GAP(-1)\n"
"          - 4.589843851045*(AU_U_GAP(-1)/100)\n"
"          + 0.125890785884*(AU_YHAT_US(-1)/100)\n"
"          + 1.000000000000*(AU_IBAR(-1) - au_iss_dom)\n"
"          + 0.000461181849*(AU_PI_M(-1) - au_pi_ss)\n"
"          + 0.000143220683*(100*AU_DPCOM(-1));\n"
"\n"
"  [name='AU_I10Y_GAP']\n"
"  AU_I10Y_GAP = AU_PV_I + res_AU_I10Y;\n"
)
fmod = sub(fmod,
"  // THE TERM STRUCTURE. Expectations hypothesis: the 10-year rate gap is the average\n"
"  // expected policy-rate gap over 40 quarters, plus a premium that is the residual.\n"
"  [name='AU_I10Y_GAP']\n"
"  AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y;\n",
CG_COMMENT_311)

# =================================================================================================
# ---- auspac/blocks/financial.m -------------------------------------------------------------
# =================================================================================================

# edit A -- au_i10y_i0/au_i10y_i1 RETIRED; the Hq/A/w/span40 derivation stays as a REPORT-ONLY
# comparator (never assigned to a model parameter): r31_w0/r31_w1.
fm = sub(fm,
"M_.params(strcmp(M_.param_names, 'au_i10y_i0')) = w(1);\n"
"M_.params(strcmp(M_.param_names, 'au_i10y_i1')) = w(2);\n",
"% ⭑⭑⭑ LADDER ROW 3.1 (2026-09-04, PREREG_3_1_AU_PV_I.md): au_i10y_i0/au_i10y_i1 RETIRED --\n"
"% AU_I10Y_GAP now reads AU_PV_I, production's belief-companion VAR-PV literal (au_pac.mod:2821-2825),\n"
"% not this AR(2)-derived EH approximation. The Hq/A/w/span40 derivation above is KEPT as a\n"
"% REPORT-ONLY COMPARATOR (never assigned to a model parameter): r31_w0/r31_w1 are printed beside\n"
"% AU_PV_I's own AU_I_GAP(-1) loading (+0.206162049959, PORTED) so the retired approximation's\n"
"% weight on the SAME regressor stays visible.\n"
"r31_w0 = w(1);   % RETIRED comparator: the old au_i10y_i0 (weight on i_gap_t)\n"
"r31_w1 = w(2);   % RETIRED comparator: the old au_i10y_i1 (weight on i_gap_{t-1})\n")

# edit B -- the AU_PV_I history + C1/C2/C3/C5/C6/C7, right after AU_CG_K's own history line.
HISTORY_311 = (
"% ⭑⭑⭑ LADDER ROW 3.1 (2026-09-04, PREREG_3_1_AU_PV_I.md): AU_PV_I, production's belief-companion\n"
"% VAR-PV literal for the policy-rate gap (au_pac.mod:2821-2825, PVMODE_i==0), generated by ITS OWN\n"
"% LAW on the auspac's LIVE core states -- residual-free, NaN wherever ANY of the 14 lagged inputs is\n"
"% NaN (§8.4), never filled. r31_coef/r31_bridge is the ONE table shared with C2/C5/C6 below and with\n"
"% the .mod equation (financial.mod, LADDER ROW 3.1) -- coefficients transcribed once, asserted, never\n"
"% retyped.\n"
"r31_names  = {'AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_YHAT_NM','AU_QM_GAP','AU_YHAT_NMK_GAP', ...\n"
"              'AU_YHAT_DW_GAP','AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_IBAR','AU_PI_M','AU_DPCOM'};\n"
"r31_coef   = [ +0.184840183326; +0.002967893292; -0.024559316990; +1.314594692433; +0.035919672713; ...\n"
"               +0.040829900866; +0.106713367904; +0.206162049959; +0.019305785109; -4.589843851045; ...\n"
"               +0.125890785884; +1.000000000000; +0.000461181849; +0.000143220683];\n"
"r31_bridge = {'none','div100','div100','none','none','none','none','none','none','div100','div100', ...\n"
"              'dev_iss','dev_piss','mul100'};\n"
"\n"
"% ⛔ C5, THE LITERAL IS PRODUCTION'S. The companion Phi is NOT in dynare/aux/model_object.json\n"
"% (build_pv_var.m needs get_companion_matrix('esat_consumption','var') on the COMPILED model in\n"
"% memory -- a one-off script, not a static export). SUBSTITUTION, disclosed: assert the 14\n"
"% coefficients against a regexp of dynare/au_pac.mod's OWN pv_i literal line rather than a\n"
"% recompute from Phi.\n"
"r31_modtxt = fileread(fullfile('..', '..', 'dynare', 'au_pac.mod'));\n"
"r31_tok = regexp(r31_modtxt, 'pv_i\\s*=\\s*([^;]+);\\s*// belief-companion VAR-PV literal', 'tokens', 'once');\n"
"assert(~isempty(r31_tok), 'financial ROW 3.1 (C5): could not find the pv_i literal in dynare/au_pac.mod');\n"
"r31_nums = regexp(r31_tok{1}, '([+-]\\d+\\.\\d+)\\*', 'tokens');\n"
"r31_nums = cellfun(@(c) str2double(c{1}), r31_nums);\n"
"% order in the .mod: g_gap, s_gap, s_gap_lag, yhat_nm, q_m_gap, yhat_nmk_gap, yhat_dw_gap, i_gap,\n"
"% pi_au_gap, u_gap, yhat_us, ibar, [piQ -- DROPPED, DATA absent], pi_m, dln_pcom -- 15 parsed, #13 excluded.\n"
"assert(numel(r31_nums) == 15, 'financial ROW 3.1 (C5): parsed %d coefficients from au_pac.mod, expected 15', numel(r31_nums));\n"
"r31_prodcoef = r31_nums([1:12, 14, 15]);\n"
"r31_c5worst = max(abs(r31_coef(:) - r31_prodcoef(:)));\n"
"assert(r31_c5worst < 1e-12, 'financial ROW 3.1 (C5): the 14 coefficients differ from au_pac.mod''s pv_i literal, worst |diff| %.3e', r31_c5worst);\n"
"fprintf('financial ROW 3.1 (C5): 14 coefficients match dynare/au_pac.mod:2825''s pv_i literal to %.3e (TEXT-PARSE substitution -- Phi is not in model_object.json)\\n', r31_c5worst);\n"
"\n"
"% C1: first/last finite date of EVERY regressor, printed BEFORE anything is built (the L25A/L25B lesson).\n"
"fprintf('financial ROW 3.1 (C1): regressor finite ranges (warm dbase, printed before the build):\\n');\n"
"r31_i0 = nan(numel(r31_names),1);\n"
"for k31 = 1:numel(r31_names)\n"
"    assert(any(strcmp(dbase.name, r31_names{k31})), ...\n"
"        'financial ROW 3.1 (C1): %s is not on the dbase -- AU_PV_I cannot be built here', r31_names{k31});\n"
"    r31_fin = isfinite(dbase.(r31_names{k31}).data);\n"
"    r31_i0(k31) = find(r31_fin, 1, 'first');\n"
"    fprintf('  %-16s %s .. %s\\n', r31_names{k31}, char(dbase.dates(r31_i0(k31))), char(dbase.dates(find(r31_fin,1,'last'))));\n"
"end\n"
"r31_launch  = max(r31_i0);\n"
"r31_i0_i10y = find(isfinite(dbase.AU_I10Y_GAP.data), 1, 'first');\n"
"fprintf('  %-16s %s (comparator)\\n', 'AU_I10Y_GAP', char(dbase.dates(r31_i0_i10y)));\n"
"assert(r31_launch <= r31_i0_i10y + 4, ...\n"
"    'financial ROW 3.1 (C1): the AU_PV_I family launch (%s) is more than 4 quarters after AU_I10Y_GAP''s own first finite date (%s) -- re-scope, do not silently shorten', ...\n"
"    char(dbase.dates(r31_launch)), char(dbase.dates(r31_i0_i10y)));\n"
"\n"
"r31_iss_dom = h24c_tp0('i_ss');       % au_pac.mod:3555; SAME source as au_iss_dom (port_f, below)\n"
"r31_pi_ss   = h24c_tp0('pi_ss_au');   % au_pac.mod pin; SAME source as au_pi_ss (financial.m, C7)\n"
"r31_nT = dbase.nobs;\n"
"r31_X  = nan(r31_nT, numel(r31_names));\n"
"for k31 = 1:numel(r31_names)\n"
"    v = dbase.(r31_names{k31}).data;\n"
"    switch r31_bridge{k31}\n"
"        case 'div100',  v = v/100;\n"
"        case 'mul100',  v = v*100;\n"
"        case 'dev_iss', v = v - r31_iss_dom;\n"
"        case 'dev_piss',v = v - r31_pi_ss;\n"
"    end\n"
"    r31_X(:,k31) = v;\n"
"end\n"
"h31 = NaN(r31_nT, 1);\n"
"for t31 = 2:r31_nT\n"
"    row31 = r31_X(t31-1, :);\n"
"    if all(isfinite(row31))\n"
"        h31(t31) = row31 * r31_coef;\n"
"    end\n"
"end\n"
"dbase.AU_PV_I = dseries(h31, dbase.dates(1), 'AU_PV_I');\n"
"\n"
"% C2, the WHOLE-series law sweep (not just the loop's own range): the history satisfies the\n"
"% literal at EVERY finite index, independent of the generator above.\n"
"r31_ix  = find(isfinite(h31));\n"
"r31_res = h31(r31_ix) - sum(r31_X(r31_ix-1, :) .* r31_coef', 2);\n"
"assert(all(abs(r31_res) < 1e-12), 'financial ROW 3.1 (C2): AU_PV_I breaks its own law at %d of %d indices (max %.3e)', ...\n"
"       sum(abs(r31_res) >= 1e-12), numel(r31_ix), max(abs(r31_res)));\n"
"r31_notall = ~all(isfinite(r31_X), 2);\n"
"r31_exp = true(r31_nT, 1);  r31_exp(2:end) = r31_notall(1:end-1);\n"
"assert(isequal(isnan(h31), r31_exp), ...\n"
"    'financial ROW 3.1 (C2): the AU_PV_I NaN pattern is not \"NaN wherever any lagged input is NaN\"');\n"
"\n"
"% C3: unit class -- PERCENT/q, sd bounded, printed beside AU_I10Y_GAP and AU_I_GAP.\n"
"r31_sd      = std(h31(isfinite(h31)));\n"
"r31_sd_i10y = std(dbase.AU_I10Y_GAP.data(isfinite(dbase.AU_I10Y_GAP.data)));\n"
"r31_sd_igap = std(dbase.AU_I_GAP.data(isfinite(dbase.AU_I_GAP.data)));\n"
"assert(r31_sd > 0.02 && r31_sd < 3, 'financial ROW 3.1 (C3): sd(AU_PV_I) %.4f is not PERCENT/q scaled', r31_sd);\n"
"fprintf('financial ROW 3.1 (C1-C3): launch %s, sd(AU_PV_I) = %.4f vs sd(AU_I10Y_GAP) = %.4f, sd(AU_I_GAP) = %.4f (PERCENT/q, C3 PASS)\\n', ...\n"
"        char(dbase.dates(r31_launch)), r31_sd, r31_sd_i10y, r31_sd_igap);\n"
"\n"
"% C6: HAND evaluation at three dates (first finite / mid / last), independent of the construction\n"
"% loop above, with all 14 term contributions printed at the LAST date.\n"
"r31_ix_all   = find(isfinite(h31));\n"
"r31_c6_dates = [r31_ix_all(1), r31_ix_all(round(numel(r31_ix_all)/2)), r31_ix_all(end)];\n"
"for r31_d = r31_c6_dates\n"
"    r31_terms = r31_X(r31_d-1, :) .* r31_coef';\n"
"    r31_hand  = sum(r31_terms);\n"
"    assert(abs(r31_hand - h31(r31_d)) < 1e-12, ...\n"
"        'financial ROW 3.1 (C6): hand evaluation at %s differs from the built history by %.3e', ...\n"
"        char(dbase.dates(r31_d)), abs(r31_hand - h31(r31_d)));\n"
"    if r31_d == r31_c6_dates(end)\n"
"        fprintf('financial ROW 3.1 (C6): term contributions at %s (hand-evaluated, matches built history to %.3e):\\n', ...\n"
"            char(dbase.dates(r31_d)), abs(r31_hand - h31(r31_d)));\n"
"        for k31 = 1:numel(r31_names)\n"
"            fprintf('    %-16s %+.10f\\n', r31_names{k31}, r31_terms(k31));\n"
"        end\n"
"    end\n"
"end\n"
"\n"
"% C7: the five bridges VISIBLE, and none on the other nine, in THIS BLOCK'S OWN compiled source\n"
"% (financial.mod's AU_PV_I equation) -- substring checks against the exact forms the .mod carries.\n"
"r31_own   = fileread('financial.mod');\n"
"r31_start = strfind(r31_own, 'AU_PV_I = +0.184840183326');\n"
"assert(~isempty(r31_start), 'financial ROW 3.1 (C7): could not find the compiled AU_PV_I equation');\n"
"r31_semi  = strfind(r31_own(r31_start(1):end), ';');\n"
"r31_eqtxt = r31_own(r31_start(1) : r31_start(1) + r31_semi(1) - 1);\n"
"r31_bridge_present = {'(AU_S_GAP(-1)/100)', '(AU_S_GAP_LAG(-1)/100)', '(AU_U_GAP(-1)/100)', ...\n"
"                       '(AU_YHAT_US(-1)/100)', '(100*AU_DPCOM(-1))'};\n"
"for k31 = 1:numel(r31_bridge_present)\n"
"    assert(contains(r31_eqtxt, r31_bridge_present{k31}), ...\n"
"        'financial ROW 3.1 (C7): missing visible bridge %s', r31_bridge_present{k31});\n"
"end\n"
"r31_no_bridge = {'AU_G_GAP(-1)', 'AU_YHAT_NM(-1)', 'AU_QM_GAP(-1)', 'AU_YHAT_NMK_GAP(-1)', ...\n"
"                 'AU_YHAT_DW_GAP(-1)', 'AU_I_GAP(-1)', 'AU_PI_GAP(-1)', ...\n"
"                 '(AU_IBAR(-1) - au_iss_dom)', '(AU_PI_M(-1) - au_pi_ss)'};\n"
"for k31 = 1:numel(r31_no_bridge)\n"
"    nmb = r31_no_bridge{k31};\n"
"    assert(~contains(r31_eqtxt, [nmb '/100']) && ~contains(r31_eqtxt, ['100*' nmb]), ...\n"
"        'financial ROW 3.1 (C7): unexpected bridge next to %s', nmb);\n"
"end\n"
"fprintf('financial ROW 3.1 (C7): five bridges visible, none on the other nine (substring-verified against the compiled AU_PV_I equation)\\n');\n"
)
fm = sub(fm,
"dbase.AU_CG_K = dseries(h24c_cg, dbase.dates(1), 'AU_CG_K');\n",
"dbase.AU_CG_K = dseries(h24c_cg, dbase.dates(1), 'AU_CG_K');\n" + HISTORY_311)

# edit C -- C4: rangeOLS byte-equal to L29B's printed range (1995Q1..2026Q1)
fm = sub(fm,
"rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));\n",
"rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));\n"
"assert(isequal(char(rangeOLS(1)), '1995Q1') && isequal(char(rangeOLS(end)), '2026Q1'), ...\n"
"    'financial ROW 3.1 (C4): rangeOLS %s..%s is not byte-equal to L29B''s printed range 1995Q1..2026Q1', ...\n"
"    char(rangeOLS(1)), char(rangeOLS(end)));\n")

# edit D -- AU_PV_I joins the C4 finiteness sweep over rangeRKB
fm = sub(fm,
"for h24b_nm = {'AU_RP_K', 'AU_TAU_CIT_GAP', 'AU_P_IB_L', 'AU_P_QNM_L', 'AU_I10Y_GAP', 'AU_RKB_GAP', 'AU_PIBAR', 'AU_CG_K'}\n",
"for h24b_nm = {'AU_RP_K', 'AU_TAU_CIT_GAP', 'AU_P_IB_L', 'AU_P_QNM_L', 'AU_I10Y_GAP', 'AU_RKB_GAP', 'AU_PIBAR', 'AU_CG_K', 'AU_PV_I'}\n")

# C13 -- au_i_ss and au_iss_dom, the SAME production i_ss under two different milestones' names.
fm = sub(fm,
"assert(h7worst < 1e-12, 'financial STEP H: port failed, worst |diff| %.3e on %s', h7worst, h7worstname);\n",
"assert(h7worst < 1e-12, 'financial STEP H: port failed, worst |diff| %.3e on %s', h7worst, h7worstname);\n"
"assert(pval('au_i_ss') == pval('au_iss_dom'), ...\n"
"    'financial ROW 3.1 (C13): au_i_ss (M6 S7 STEP H) and au_iss_dom (M6 STAGE 5) are not the SAME production i_ss');\n")

# edit E -- the retired-comparator report lines (:836-837), restated
fm = sub(fm,
"fprintf(fid, '  %-24s = %+.10f   (weight on i_gap_t)\\n',     'au_i10y_i0', pval('au_i10y_i0'));\n"
"fprintf(fid, '  %-24s = %+.10f   (weight on i_gap_{t-1})\\n', 'au_i10y_i1', pval('au_i10y_i1'));\n",
"fprintf(fid, '  [superseded 2026-09-04, row 3.1]: %-24s = %+.10f   (weight on i_gap_t)\\n',     'au_i10y_i0', r31_w0);\n"
"fprintf(fid, '  [superseded 2026-09-04, row 3.1]: %-24s = %+.10f   (weight on i_gap_{t-1})\\n', 'au_i10y_i1', r31_w1);\n"
"fprintf(fid, '  RETIRED (row 3.1): AU_I10Y_GAP no longer reads these weights -- it reads AU_PV_I,\\n');\n"
"fprintf(fid, '  production''s belief-companion VAR-PV literal (au_pac.mod:2821-2825); the coefficient on\\n');\n"
"fprintf(fid, '  the SAME regressor (AU_I_GAP(-1)) is now +0.206162049959, PORTED not derived.\\n');\n")

# edit E (cont.) -- the :1099 comparator sentence, restated
fm = sub(fm,
"fprintf(fid, '\\ncomparators (WARNINGS, never walls — no gate flag is computed from these):\\n');\n"
"fprintf(fid, '  the same term structure FITTED rather than imposed: %+.6f on i_gap_t, %+.6f on\\n', ...\n"
"        ols_i10y(1), ols_i10y(2));\n"
"fprintf(fid, '  i_gap_{t-1}, against the imposed %+.6f / %+.6f. Divergence here is a statement\\n', ...\n"
"        pval('au_i10y_i0'), pval('au_i10y_i1'));\n"
"fprintf(fid, '  about the term premium''s correlation with the policy path, not a defect.\\n');\n",
"fprintf(fid, '\\ncomparators (WARNINGS, never walls — no gate flag is computed from these):\\n');\n"
"fprintf(fid, '  the same term structure FITTED rather than imposed: %+.6f on i_gap_t, %+.6f on\\n', ...\n"
"        ols_i10y(1), ols_i10y(2));\n"
"fprintf(fid, '  i_gap_{t-1}, against the RETIRED (row 3.1) EH-derived weights %+.6f / %+.6f\\n', ...\n"
"        r31_w0, r31_w1);\n"
"fprintf(fid, '  [superseded 2026-09-04, row 3.1: AU_I10Y_GAP no longer reads these -- it reads\\n');\n"
"fprintf(fid, '  AU_PV_I''s own PORTED coefficient +0.206162049959 on AU_I_GAP(-1)]. Divergence here is a\\n');\n"
"fprintf(fid, '  statement about the term premium''s correlation with the policy path, not a defect.\\n');\n")

# edit G -- the new report section, right after the row 2.4c section's sd-contributions line.
REPORT_311 = (
"fprintf(fid, '\\n=== LADDER ROW 3.1 (AU_PV_I, 2026-09-04): PRODUCTION''S BELIEF-COMPANION VAR-PV LITERAL ===\\n');\n"
"fprintf(fid, '  au_pac.mod:2821-2825, PVMODE_i==0, kappa_10 = 0.97. 14 of 15 regressors PORTED bit-equal\\n');\n"
"fprintf(fid, '  (piQ dropped, DATA-absent); AU_I10Y_GAP = AU_PV_I + res_AU_I10Y (residual-free identity).\\n');\n"
"fprintf(fid, '  compiled coefficients (r31_coef, ONE table shared with C2/C5/C6):\\n');\n"
"for k31 = 1:numel(r31_names)\n"
"    fprintf(fid, '    %-16s %+.12f   bridge=%s\\n', r31_names{k31}, r31_coef(k31), r31_bridge{k31});\n"
"end\n"
"r31_mass_full    = sum(abs(r31_coef)) + 0.000021340868;   % + piQ's dropped |coef| = production's Sigma|coef|\n"
"r31_mass_written = sum(abs(r31_coef));\n"
"r31_ibar_ix = strcmp(r31_names, 'AU_IBAR'); r31_ggap_ix = strcmp(r31_names, 'AU_G_GAP');\n"
"r31_mass_movable = r31_mass_written - abs(r31_coef(r31_ibar_ix)) - abs(r31_coef(r31_ggap_ix));\n"
"fprintf(fid, '  mass: WRITTEN %.5f%%%% ; MOVABLE %.5f%%%% (ibar %.4f%%%% exogenous anchor, AU_G_GAP %.4f%%%% frozen varexo, both excluded)\\n', ...\n"
"        100*r31_mass_written/r31_mass_full, 100*r31_mass_movable/r31_mass_full, ...\n"
"        100*abs(r31_coef(r31_ibar_ix))/r31_mass_full, 100*abs(r31_coef(r31_ggap_ix))/r31_mass_full);\n"
"fprintf(fid, '  sd(AU_PV_I) = %.6f vs sd(AU_I10Y_GAP) = %.6f, sd(AU_I_GAP) = %.6f (all PERCENT/q)\\n', ...\n"
"        r31_sd, r31_sd_i10y, r31_sd_igap);\n"
"fprintf(fid, '  C1 launch %s (<= AU_I10Y_GAP''s own first finite date %s + 4q); C2 whole-series law + NaN\\n', ...\n"
"        char(dbase.dates(r31_launch)), char(dbase.dates(r31_i0_i10y)));\n"
"fprintf(fid, '  pattern PASS; C3 sd bound PASS; C4 rangeOLS 1995Q1..2026Q1 PASS; C5 TEXT-PARSE match to\\n');\n"
"fprintf(fid, '  %.3e (Phi is NOT in model_object.json -- disclosed substitution); C6 hand evaluation PASS\\n', r31_c5worst);\n"
"fprintf(fid, '  at 3 dates; C7 bridges visible PASS; C13 au_i_ss == au_iss_dom PASS.\\n');\n"
"fprintf(fid, '  RETIRED: au_i10y_i0/au_i10y_i1 (the AR(2)-derived EH approximation) -- kept as report-only\\n');\n"
"fprintf(fid, '  comparators r31_w0/r31_w1, above.\\n');\n"
)
fm = sub(fm,
"fprintf(fid, '  sd(AU_CG_K) = %.6f (PERCENT/q). sd contributions: au_rkb_cgk*sd(AU_CG_K) = %.6f vs au_rkb_rpk*sd(AU_RP_K)/100 = %.6f\\n', ...\n"
"        h24c_sd, pval('au_rkb_cgk')*h24c_sd, pval('au_rkb_rpk')*h24b_sd_rpk/100);\n",
"fprintf(fid, '  sd(AU_CG_K) = %.6f (PERCENT/q). sd contributions: au_rkb_cgk*sd(AU_CG_K) = %.6f vs au_rkb_rpk*sd(AU_RP_K)/100 = %.6f\\n', ...\n"
"        h24c_sd, pval('au_rkb_cgk')*h24c_sd, pval('au_rkb_rpk')*h24b_sd_rpk/100);\n" + REPORT_311)

# edit F -- cherrypick: AU_PV_I joins AU_RP_K / AU_CG_K (RULE 15)
fm = sub(fm,
"     'AU_RP_K', 'AU_CG_K'}, false);                  % LADDER ROWS 2.4b / 2.4c (RULE 15)\n",
"     'AU_RP_K', 'AU_CG_K', 'AU_PV_I'}, false);        % LADDER ROWS 2.4b / 2.4c / 3.1 (RULE 15)\n")

# =================================================================================================
# ---- other live files reading the retired names --------------------------------------------
# =================================================================================================

mirf = sub(mirf,
"frep('the chain AU_I_GAP -> AU_I10Y_GAP (au_i10y_i0 = %+.4f) -> AU_RKB_GAP (au_rkb_i10y =\\n', ...\n"
"     pval('au_i10y_i0'));\n",
"frep('the chain AU_I_GAP -> AU_PV_I (+0.206162 at lag 1) -> AU_I10Y_GAP -> AU_RKB_GAP (au_rkb_i10y =\\n');\n")

rkbp = sub(rkbp,
"w_i10y = pval('au_i10y_i0');  w_i10y1 = pval('au_i10y_i1');\n",
"% ⭑⭑⭑ LADDER ROW 3.1: the two EH-weight parameters this probe used to pval() are RETIRED --\n"
"% AU_PV_I's coefficient on AU_I_GAP(-1) is a LITERAL in the .mod (au_pac.mod:2825, PORT), not a\n"
"% parameter, so it is READ here as the same substitution monetary_irf.m makes, not pval()'d.\n"
"w_i10y = 0.206162049959;  % AU_PV_I's coefficient on AU_I_GAP(-1) (financial.mod, LADDER ROW 3.1)\n")

rkbp = sub(rkbp,
"frep('  AU_I_GAP      -> AU_I10Y_GAP   au_i10y_i0   = %+.10f  (au_i10y_i1 = %+.10f)\\n', w_i10y, w_i10y1);\n",
"frep('  AU_I_GAP -> AU_PV_I -> AU_I10Y_GAP   coefficient on AU_I_GAP(-1) = %+.10f  (au_pac.mod:2825,\\n', w_i10y);\n"
"frep('    PORT; the two EH-weight parameters RETIRED, row 3.1)\\n');\n")

rkbp = sub(rkbp,
"frep('  impact gain of the rate leg, arithmetic: au_i10y_i0 * au_rkb_i10y = %.6f %%/q of\\n', w_i10y*w_rkb);\n",
"frep('  impact gain of the rate leg, arithmetic: (AU_PV_I coeff on AU_I_GAP(-1)) * au_rkb_i10y = %.6f %%/q of\\n', w_i10y*w_rkb);\n")

frgp = sub(frgp,
"'au_taylor_u_r','au_phi_lfp','au_rho_lfp','au_rkb_i10y','au_i10y_i0','au_s_uip'};\n",
"'au_taylor_u_r','au_phi_lfp','au_rho_lfp','au_rkb_i10y','au_s_uip'};  % the EH-weight parameter RETIRED, row 3.1\n")

print('[financial.mod] 5 anchors; [financial.m] 10 anchors (A-G + C4/C13); '
      '[monetary_irf.m] 1; [rkb_channel_probe.m] 3; [fragility_probe.m] 1')
if APPLY:
    open(FMOD, 'w', encoding='utf-8').write(fmod)
    open(FM,   'w', encoding='utf-8').write(fm)
    open(MIRF, 'w', encoding='utf-8').write(mirf)
    open(RKBP, 'w', encoding='utf-8').write(rkbp)
    open(FRGP, 'w', encoding='utf-8').write(frgp)
    print('WRITTEN', FMOD, FM, MIRF, RKBP, FRGP)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')
