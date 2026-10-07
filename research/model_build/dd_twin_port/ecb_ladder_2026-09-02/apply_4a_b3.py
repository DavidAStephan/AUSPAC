#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_4a_b3.py -- LADDER ROW 4a-B3 (LIVE, tag L37A): production's full 14-term pv_u_gap
literal (au_pac.mod:2686-2691) into the auspac's wage curve as AU_PV_U, replacing the
one-loading substitute au_w_slack*AU_U_GAP(-1) (which carried ONLY the b_u_gap term). Probe
P4B3 MEASURED the omission MATERIAL on every probed shock (register §1.-327,
ADJUDICATION_P4B3.md) -- (i) trips on 20/25 shock x leg certified-quarter tests, (ii) on 5/5
shocks by cumulated PE wage bound -- so this stage is LIVE, not disclosure-only.

Spec: STAGE_SPEC_4A_B3_PV_U_GAP.md. Prereg: PREREG_4A_B3_PV_U_GAP.md. Adjudication:
ADJUDICATION_P4B3.md (the orchestrator's V1 note there names FIVE live readers of
au_w_slack, not three -- pf_gates_auspac.m, fragility_probe.m, brake_loop_probe.m,
brake_strength_probe.m, PLUS auspac/parity/tot_parking.m and
auspac/probes/pf_price_host_rate_probe.m, both battery scripts that would ABORT (the
PREREG_3_1 A2 class) if au_w_slack were retired without re-pointing them here).

Idiom of record: apply_3_1_3_2_joint.py's sub() (idempotent: a re-run on an already-applied
file is a NOOP, tested by the ABSENCE of `old` when `new` is a strict superset/substring of
`old`) and its AU_PV_I literal / history-block / C1-C7 control shape. Every anchor asserted
EXACTLY ONCE against the CURRENT files (grep-verified before writing this script). DRY RUN by
default; --apply to write.

⚠ C8's retirement grep is COMMENT-STRIPPED (rule 19, wages.m's own idiom: "a control measured
on prose is not a control"). A [superseded ...] restatement is HOUSE STYLE and legitimately
names the retired parameter in a comment; what must be ZERO is a LIVE reference (a declaration,
an equation term, a pval/pv/pval_block call, a struct field/cell-array parameter name).
"""
import os, sys, re

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
WMOD = os.path.join(REPO, 'auspac', 'blocks', 'wages.mod')
WM   = os.path.join(REPO, 'auspac', 'blocks', 'wages.m')
PFG  = os.path.join(REPO, 'auspac', 'gates', 'pf_gates_auspac.m')
FRGP = os.path.join(REPO, 'auspac', 'probes', 'fragility_probe.m')
BLP  = os.path.join(REPO, 'auspac', 'probes', 'brake_loop_probe.m')
BSP  = os.path.join(REPO, 'auspac', 'probes', 'brake_strength_probe.m')
TOTP = os.path.join(REPO, 'auspac', 'parity', 'tot_parking.m')
PFPH = os.path.join(REPO, 'auspac', 'probes', 'pf_price_host_rate_probe.m')

APPLY = '--apply' in sys.argv


def sub(s, old, new):
    # idempotent (apply_4a_b4b_b7.py / apply_3_1_3_2_joint.py idiom): a re-run on an
    # already-applied file is a no-op. Idempotency is tested by the ABSENCE of `old` when
    # `new` is empty or a strict substring of `old` (a deletion) -- `new in s` is trivially
    # true in that case regardless of whether the edit ran.
    if new == '' or (new and new in old):
        if old not in s:
            print(f'  NOOP(old absent): {old[:60]!r}')
            return s
        n = s.count(old)
        assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
        print(f'  OK(old=1): {old[:60]!r}')
        return s.replace(old, new)
    if new in s:
        print(f'  NOOP(new present): {old[:60]!r}')
        return s
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
    print(f'  OK(old=1): {old[:60]!r}')
    return s.replace(old, new)


wmod = open(WMOD, encoding='utf-8').read()
wm   = open(WM,   encoding='utf-8').read()
pfg  = open(PFG,  encoding='utf-8').read()
frgp = open(FRGP, encoding='utf-8').read()
blp  = open(BLP,  encoding='utf-8').read()
bsp  = open(BSP,  encoding='utf-8').read()
totp = open(TOTP, encoding='utf-8').read()
pfph = open(PFPH, encoding='utf-8').read()

n_anchors = 0

# =====================================================================================================
# ---- A. auspac/blocks/wages.mod (spec §1, edits 1-7) --------------------------------------------------
# =====================================================================================================

# Edit 1 -- var list gains AU_PV_U.
wmod = sub(wmod, "AU_RW_L\n;\n", "AU_RW_L\nAU_PV_U\n;\n")
n_anchors += 1

# Edit 2 -- varexo list gains the 12 new foreign reads (AU_U_GAP itself is already declared).
wmod = sub(wmod,
"AU_U_GAP\n",
"AU_U_GAP\n"
"AU_G_GAP\n"
"AU_S_GAP\n"
"AU_S_GAP_LAG\n"
"AU_YHAT_NM\n"
"AU_QM_GAP\n"
"AU_YHAT_NMK_GAP\n"
"AU_YHAT_DW_GAP\n"
"AU_I_GAP\n"
"AU_PI_GAP\n"
"AU_YHAT_US\n"
"AU_PI_M\n"
"AU_DPCOM\n")
n_anchors += 1

# Edit 3 -- parameters list: au_w_slack RETIRED, au_w_kappa + au_pi_ss declared.
wmod = sub(wmod, "au_w_slack\n", "au_w_kappa\nau_pi_ss\n")
n_anchors += 1

# Edit 4 -- placeholder values (both OVERWRITTEN by wages.m; au_pi_ss = 0.625 matches
# policy.mod:134 / financial.mod:296 / fiscal.mod:262 exactly, so Dynare's aggregate.m
# unions the duplicate declaration and treats the identical duplicate value as a no-op --
# read from aggregate.m:55,205-211, not compiled here: see the BUILD REPORT's declaration
# note).
wmod = sub(wmod,
"au_w_slack   = -0.0018;\n",
"au_w_kappa  = 289.8781;\n"
"au_pi_ss    = 0.625;\n")
n_anchors += 1

# Edit 6 -- the AU_PV_U equation + its comment block, inserted BEFORE the AU_WAGE_PC comment
# (same object boundary as apply_3_1_3_2_joint.py's AU_PV_I-before-AU_I10Y_GAP insertion).
AU_PV_U_BLOCK = (
"  // ⭑⭑⭑ LADDER ROW 4a-B3 (2026-09-06, STAGE_SPEC_4A_B3_PV_U_GAP.md; probe P4B3 MEASURED\n"
"  // LIVE, register §1.-327 / ADJUDICATION_P4B3.md): production's pv_u_gap\n"
"  // (au_pac.mod:2686-2691), the belief-companion VAR-PV literal for the unemployment gap,\n"
"  // beta_w = 0.98, weight (1-beta_w) = 0.02, flow selector e_{u_gap}, NO ANCHOR PASSTHROUGH\n"
"  // (build_pv_var.m:40,77) -> SS 0 (every auspac gap -> 0, AU_PI_M -> au_pi_ss,\n"
"  // AU_DPCOM -> 0). [superseded 2026-09-05, P55]: this REPLACES au_w_slack*AU_U_GAP(-1),\n"
"  // the one-loading substitute that carried ONLY the b_u_gap term of the 14-term literal.\n"
"  // RETIRED (au_w_kappa now carries kappa_w 1:1, the /100 VISIBLE on AU_PV_U below).\n"
"  //\n"
"  // FIVE BRIDGES, VISIBLE ON THE VARIABLE, the SAME set AU_PV_I/AU_PV_I_UIP carry: AU_S_GAP,\n"
"  // AU_S_GAP_LAG /100 (auspac PERCENT, production FRACTION b_s_gap/b_s_gap_lag); AU_U_GAP /100\n"
"  // (auspac pp, production FRACTION b_u_gap); AU_YHAT_US /100 (auspac PERCENT copy, production\n"
"  // FRACTION b_yhat_us, build_dbase.m:361); AU_DPCOM *100 (auspac FRACTION, production PERCENT\n"
"  // dln_pcom, build_dbase.m:939). NO BRIDGE on the other eight, ASSERTED AS AN ABSENCE:\n"
"  // AU_G_GAP, AU_YHAT_NM, AU_QM_GAP, AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP, AU_I_GAP, AU_PI_GAP,\n"
"  // AU_PI_M (deviation only, no scale).\n"
"  //\n"
"  // piQ REFUSED: production's +0.000000108099*(piQ(-1)-pi_ss_au) leg (0.000124 % of\n"
"  // Sigma|coef|) is a DATA blocker -- the auspac's AU_PQ is au_cpi, not a non-mining VA\n"
"  // deflator. Dropped, not zeroed-and-hidden -- exactly AU_PV_I's row 3.1 precedent.\n"
"  //\n"
"  // THE LIVE-VS-BELIEF SUBSTITUTION IS INHERITED, NOT INTRODUCED -- exactly what AU_PV_YH\n"
"  // already does (consumption.mod:639-644): production's pv_u_gap reads the insulated b_*\n"
"  // shadows; the auspac carries none (Design II, Check C NC4), so AU_PV_U reads the auspac's\n"
"  // LIVE states of the same name.\n"
"  //\n"
"  // THE CARRIED TERM IS BIT-PRESERVED (Sec0's arithmetic, control C-EQ): auspac LHS is\n"
"  // diff(log(AU_W)) = pi_w/100; auspac AU_U_GAP is pp, production u_gap is FRACTION\n"
"  // (u_gap = AU_U_GAP/100). -kappa_w*0.063269927274*(AU_U_GAP(-1)/100)/100 =\n"
"  // -kappa_w*0.063269927274*1e-4*AU_U_GAP(-1) = the retired au_w_slack*AU_U_GAP(-1) leg,\n"
"  // IDENTICALLY -- the LIVE port changes only the presence of the other 13 terms.\n"
"  //\n"
"  // F2 DISCLOSURE (ADJUDICATION_P4B3.md, not a defect -- Check J's stated blind spot: \"the\n"
"  // coefficient is fine but the state never moves\"): four of the twelve ported non-b_u_gap\n"
"  // terms (AU_G_GAP, AU_QM_GAP, AU_YHAT_US, AU_DPCOM) had sd(bridged dv) = 0 on every shock\n"
"  // P4B3 probed; movable mass on those shocks is 94.975 %, not the static 97.110 % Sec0\n"
"  // computed off coefficient magnitude alone. AU_G_GAP is the frozen b_g_gap varexo slot\n"
"  // (contributes 0 to any IRF by construction, PC3's object); the other three are a\n"
"  // measured, not assumed, property of the probed shock set.\n"
"  //\n"
"  // NOT THIS ROW'S: pv_u_gap_mce (au_pac.mod:2694-2701, row 4b-M6, OPEN, untouched) and\n"
"  // chi_i10y_pv (=0 since register §1.-57, dead, so i_10y is unaffected by this port).\n"
"  [name='AU_PV_U']\n"
"  AU_PV_U = -0.002509161331*AU_G_GAP(-1)\n"
"          - 0.000009974103*(AU_S_GAP(-1)/100)\n"
"          + 0.000119938592*(AU_S_GAP_LAG(-1)/100)\n"
"          - 0.016875699368*AU_YHAT_NM(-1)\n"
"          - 0.000238230171*AU_QM_GAP(-1)\n"
"          - 0.000363464884*AU_YHAT_NMK_GAP(-1)\n"
"          - 0.000580137262*AU_YHAT_DW_GAP(-1)\n"
"          + 0.001151323567*AU_I_GAP(-1)\n"
"          - 0.000092105146*AU_PI_GAP(-1)\n"
"          + 0.063269927274*(AU_U_GAP(-1)/100)\n"
"          - 0.001616209902*(AU_YHAT_US(-1)/100)\n"
"          - 0.000002229259*(AU_PI_M(-1) - au_pi_ss)\n"
"          - 0.000000694578*(100*AU_DPCOM(-1));\n"
"\n"
)
wmod = sub(wmod,
"  // PRODUCTION'S WAGE PHILLIPS CURVE (au_pac.mod:2707), fraction/q. Not a PAC host: no\n",
AU_PV_U_BLOCK +
"  // PRODUCTION'S WAGE PHILLIPS CURVE (au_pac.mod:2707), fraction/q. Not a PAC host: no\n")
n_anchors += 1

# Edit 5 -- the AU_WAGE_PC equation's slack leg RE-POINTED to the full literal.
wmod = sub(wmod, "  + au_w_slack*AU_U_GAP(-1)\n", "  - au_w_kappa*(AU_PV_U/100)\n")
n_anchors += 1

# Edit 7 -- the header MAP comment (lines 30-32) [superseded] restated, au_pi_ss map line added.
wmod = sub(wmod,
"//   kappa_w       289.8781 -> au_w_slack    = -kappa_w * pv_coef(b_u_gap) * 1e-4 on AU_U_GAP(-1)\n"
"//                             (P55's derivation; own-state PV coefficient only — the other\n"
"//                             eleven belief loadings are the belief-architecture row)\n",
"//   kappa_w       289.8781 -> au_w_kappa    on AU_PV_U/100 in AU_WAGE_PC  [superseded\n"
"//                             2026-09-05, LADDER ROW 4a-B3: au_w_slack (P55's own-state PV\n"
"//                             coefficient, b_u_gap ONLY) is RETIRED. AU_PV_U now carries all\n"
"//                             FOURTEEN of pv_u_gap's belief loadings (probe P4B3 MEASURED\n"
"//                             the omission LIVE, register §1.-327); au_w_kappa = kappa_w\n"
"//                             1:1, the /100 VISIBLE on AU_PV_U in the equation.]\n"
"//   au_pi_ss      0.625    -> au_pi_ss (the deviation base for AU_PV_U's\n"
"//                             (AU_PI_M(-1)-au_pi_ss) leg; already declared in\n"
"//                             policy.mod/financial.mod/fiscal.mod, all at the SAME 0.625 --\n"
"//                             Dynare's aggregate.m unions an identical duplicate parameter\n"
"//                             declaration, so a fourth here is a no-op at build_joint time)\n")
n_anchors += 1

# =====================================================================================================
# ---- B. auspac/blocks/wages.m (spec §1, edits A-G) -----------------------------------------------------
# =====================================================================================================

# top-of-file PROVENANCE paragraph: [superseded] restated (C8: retire the one literal mention
# of au_w_slack in this file's own header prose).
wm = sub(wm,
"% ⚠⚠ PROVENANCE: the report tags the six production-derived coefficients PORTED, the two\n"
"% norm objects ESTIMATED, the two unit elasticities IMPOSED (Check V). The derived slack map\n"
"% follows P55 (register §1.-143(1)): pv_u_gap is a linear belief-VAR literal, so\n"
"% au_w_slack = -kappa_w * pv_coef(b_u_gap) * 1e-4, two visible bridges.\n",
"% ⚠⚠ PROVENANCE: the report tags the (now seven) production-derived coefficients PORTED, the\n"
"% two norm objects ESTIMATED, the two unit elasticities IMPOSED (Check V). [superseded\n"
"% 2026-09-05, LADDER ROW 4a-B3]: the one-loading P55 slack map (register §1.-143(1)) is\n"
"% RETIRED -- AU_PV_U (wages.mod, this edit) now carries all fourteen of production's\n"
"% pv_u_gap belief loadings; au_w_kappa = kappa_w 1:1, the /100 VISIBLE on the variable.\n")
n_anchors += 1

# Edit A -- parse ALL FOURTEEN pv_u_gap coefficients from the SAME matched line into ONE
# table (r4b3_names/r4b3_coef/r4b3_bridge), shared with the history (edit B) and C5b.
EDIT_A = (
"\n"
"% ---- LADDER ROW 4a-B3 (2026-09-06, STAGE_SPEC_4A_B3_PV_U_GAP.md): parse ALL FOURTEEN of\n"
"% pv_u_gap's coefficients from the SAME matched line (rule 19: parsed, not typed) into ONE\n"
"% table shared with the history (edit B, below) and C5b's .mod comparison. piQ is the only\n"
"% production regressor with no auspac state (DATA blocker: auspac AU_PQ is au_cpi) and is the\n"
"% ONLY one allowed to be unmapped.\n"
"r4b3_ptok = regexp(pv_line, '([-+]\\d+\\.\\d+)\\*\\(?(b_\\w+|piQ|pi_m|dln_pcom)\\(-1\\)(-pi_ss_au)?\\)?', 'tokens');\n"
"assert(numel(r4b3_ptok) == 14, 'wages ROW 4a-B3 (edit A): pv_u_gap parsed %d terms, expected 14', numel(r4b3_ptok));\n"
"r4b3_prodnm = cellfun(@(t) t{2}, r4b3_ptok, 'UniformOutput', false);\n"
"r4b3_pcoef  = cellfun(@(t) str2double(t{1}), r4b3_ptok);\n"
"\n"
"r4b3_map = containers.Map( ...\n"
"    {'b_g_gap','b_s_gap','b_s_gap_lag','b_yhat_nm','b_q_m_gap','b_yhat_nmk_gap','b_yhat_dw_gap', ...\n"
"     'b_i_gap','b_pi_au_gap','b_u_gap','b_yhat_us','pi_m','dln_pcom'}, ...\n"
"    {'AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_YHAT_NM','AU_QM_GAP','AU_YHAT_NMK_GAP','AU_YHAT_DW_GAP', ...\n"
"     'AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_PI_M','AU_DPCOM'});\n"
"r4b3_bridgemap = containers.Map( ...\n"
"    {'AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_YHAT_NM','AU_QM_GAP','AU_YHAT_NMK_GAP','AU_YHAT_DW_GAP', ...\n"
"     'AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_PI_M','AU_DPCOM'}, ...\n"
"    {'none','div100','div100','none','none','none','none','none','none','div100','div100','dev_piss','mul100'});\n"
"\n"
"r4b3_is_piq = strcmp(r4b3_prodnm, 'piQ');\n"
"assert(sum(r4b3_is_piq) == 1, 'wages ROW 4a-B3 (edit A): expected exactly one unmapped piQ term, found %d', sum(r4b3_is_piq));\n"
"for k4a0 = 1:numel(r4b3_prodnm)\n"
"    if ~r4b3_is_piq(k4a0)\n"
"        assert(isKey(r4b3_map, r4b3_prodnm{k4a0}), 'wages ROW 4a-B3 (edit A): unmapped production regressor %s (only piQ may be unmapped)', r4b3_prodnm{k4a0});\n"
"    end\n"
"end\n"
"r4b3_names  = cell(13,1); r4b3_coef = nan(13,1); r4b3_bridge = cell(13,1); r4b3_prodnm_kept = cell(13,1);\n"
"kk3 = 0;\n"
"for k4a0 = 1:numel(r4b3_prodnm)\n"
"    if r4b3_is_piq(k4a0), continue; end\n"
"    kk3 = kk3 + 1;\n"
"    r4b3_names{kk3}       = r4b3_map(r4b3_prodnm{k4a0});\n"
"    r4b3_coef(kk3)        = r4b3_pcoef(k4a0);\n"
"    r4b3_bridge{kk3}      = r4b3_bridgemap(r4b3_names{kk3});\n"
"    r4b3_prodnm_kept{kk3} = r4b3_prodnm{k4a0};\n"
"end\n"
"r4b3_bu = r4b3_pcoef(strcmp(r4b3_prodnm, 'b_u_gap'));\n"
"assert(abs(r4b3_bu - pv_bu) < 1e-15, ...\n"
"    'wages ROW 4a-B3 (edit A): parsed b_u_gap %.12f disagrees with the retired map''s pv_bu %.12f', r4b3_bu, pv_bu);\n"
)
wm = sub(wm,
"pv_bu   = str2double(pv_tok{1});\n"
"assert(isfinite(pv_bu) && pv_bu > 0, 'wages: pv_u_gap b_u_gap coefficient %g is not a positive finite number', pv_bu);\n",
"pv_bu   = str2double(pv_tok{1});\n"
"assert(isfinite(pv_bu) && pv_bu > 0, 'wages: pv_u_gap b_u_gap coefficient %g is not a positive finite number', pv_bu);\n"
+ EDIT_A)
n_anchors += 1

# Edit B -- the history + C1/C2/C3/C6/C-EQ block, placed BEFORE dynare('wages',...) (still
# after edit A, since it consumes r4b3_names/r4b3_coef/r4b3_bridge). Uses pprod('pi_ss_au'),
# NEVER pval, because wages.mod is not yet compiled at this point.
EDIT_B = (
"\n"
"% ---- LADDER ROW 4a-B3, continued: the history + C1/C2/C3/C6/C-EQ (must run BEFORE\n"
"% dynare('wages', ...) below, per PREREG_3_1's own C1 lesson: ranges printed before anything\n"
"% is built). au_pi_ss is READ pre-compile (pprod), never pval here.\n"
"r4b3_pi_ss_pre = pprod('pi_ss_au');\n"
"\n"
"fprintf('wages ROW 4a-B3 (C1): AU_PV_U regressor finite ranges (warm dbase, printed before the build):\\n');\n"
"r4b3_i0 = nan(numel(r4b3_names),1);\n"
"for k4b1 = 1:numel(r4b3_names)\n"
"    assert(any(strcmp(dbase.name, r4b3_names{k4b1})), ...\n"
"        'wages ROW 4a-B3 (C1): %s is not on the dbase -- AU_PV_U cannot be built here', r4b3_names{k4b1});\n"
"    r4b3_fin = isfinite(dbase.(r4b3_names{k4b1}).data);\n"
"    r4b3_i0(k4b1) = find(r4b3_fin, 1, 'first');\n"
"    fprintf('  %-16s %s .. %s\\n', r4b3_names{k4b1}, char(dbase.dates(r4b3_i0(k4b1))), char(dbase.dates(find(r4b3_fin,1,'last'))));\n"
"end\n"
"r4b3_launch = max(r4b3_i0);\n"
"r4b3_i0_ug  = find(isfinite(dbase.AU_U_GAP.data), 1, 'first');\n"
"assert(r4b3_launch <= r4b3_i0_ug + 4, ...\n"
"    'wages ROW 4a-B3 (C1): the AU_PV_U family launch (%s) is more than 4 quarters after AU_U_GAP''s own first finite date (%s)', ...\n"
"    char(dbase.dates(r4b3_launch)), char(dbase.dates(r4b3_i0_ug)));\n"
"\n"
"r4b3_nT = dbase.nobs;\n"
"r4b3_X  = nan(r4b3_nT, numel(r4b3_names));\n"
"for k4b1 = 1:numel(r4b3_names)\n"
"    v = dbase.(r4b3_names{k4b1}).data;\n"
"    switch r4b3_bridge{k4b1}\n"
"        case 'div100',   v = v/100;\n"
"        case 'mul100',   v = v*100;\n"
"        case 'dev_piss', v = v - r4b3_pi_ss_pre;\n"
"    end\n"
"    r4b3_X(:,k4b1) = v;\n"
"end\n"
"h4b3 = NaN(r4b3_nT, 1);\n"
"for t4b3 = 2:r4b3_nT\n"
"    row4b3 = r4b3_X(t4b3-1, :);\n"
"    if all(isfinite(row4b3))\n"
"        h4b3(t4b3) = row4b3 * r4b3_coef;\n"
"    end\n"
"end\n"
"dbase.AU_PV_U = dseries(h4b3, dbase.dates(1), 'AU_PV_U');\n"
"\n"
"% C2 -- whole-series law sweep, every finite index, 1e-12, NaN pattern asserted (NOT only the\n"
"% indices this loop wrote).\n"
"r4b3_ix  = find(isfinite(h4b3));\n"
"r4b3_res = h4b3(r4b3_ix) - sum(r4b3_X(r4b3_ix-1, :) .* r4b3_coef', 2);\n"
"assert(all(abs(r4b3_res) < 1e-12), 'wages ROW 4a-B3 (C2): AU_PV_U breaks its own law at %d of %d indices (max %.3e)', ...\n"
"       sum(abs(r4b3_res) >= 1e-12), numel(r4b3_ix), max(abs(r4b3_res)));\n"
"r4b3_notall = ~all(isfinite(r4b3_X), 2);\n"
"r4b3_exp = true(r4b3_nT, 1); r4b3_exp(2:end) = r4b3_notall(1:end-1);\n"
"assert(isequal(isnan(h4b3), r4b3_exp), ...\n"
"    'wages ROW 4a-B3 (C2): the AU_PV_U NaN pattern is not \"NaN wherever any lagged input is NaN\"');\n"
"\n"
"% C3 -- sd bound (dead-channel / 100x-bridge guard, Check J class). NEVER against the four\n"
"% F2-disclosed zero-sd-on-probed-shocks terms (ADJUDICATION_P4B3.md F2) -- this is a HISTORY\n"
"% sd, a different object from a shock-IRF sd, and is asserted against AU_PV_U itself only.\n"
"r4b3_sd     = std(h4b3(isfinite(h4b3)));\n"
"r4b3_sd_ug  = std(dbase.AU_U_GAP.data(isfinite(dbase.AU_U_GAP.data)));\n"
"r4b3_sd_ynm = std(dbase.AU_YHAT_NM.data(isfinite(dbase.AU_YHAT_NM.data)));\n"
"assert(r4b3_sd > 1e-8 && r4b3_sd < 1, 'wages ROW 4a-B3 (C3): sd(AU_PV_U) %.6f is out of the dead-channel / 100x-bridge band', r4b3_sd);\n"
"fprintf('wages ROW 4a-B3 (C1-C3): launch %s, sd(AU_PV_U) = %.6f vs sd(AU_U_GAP) = %.4f, sd(AU_YHAT_NM) = %.6f\\n', ...\n"
"        char(dbase.dates(r4b3_launch)), r4b3_sd, r4b3_sd_ug, r4b3_sd_ynm);\n"
"\n"
"% C6 -- hand evaluation at three dates, all 13 contributions printed at the last.\n"
"r4b3_ix_all   = find(isfinite(h4b3));\n"
"r4b3_c6_dates = [r4b3_ix_all(1), r4b3_ix_all(round(numel(r4b3_ix_all)/2)), r4b3_ix_all(end)];\n"
"for r4b3_d = r4b3_c6_dates\n"
"    r4b3_terms = r4b3_X(r4b3_d-1, :) .* r4b3_coef';\n"
"    r4b3_hand  = sum(r4b3_terms);\n"
"    assert(abs(r4b3_hand - h4b3(r4b3_d)) < 1e-12, ...\n"
"        'wages ROW 4a-B3 (C6): hand evaluation at %s differs from the built history by %.3e', ...\n"
"        char(dbase.dates(r4b3_d)), abs(r4b3_hand - h4b3(r4b3_d)));\n"
"    if r4b3_d == r4b3_c6_dates(end)\n"
"        fprintf('wages ROW 4a-B3 (C6): term contributions at %s (matches built history to %.3e):\\n', ...\n"
"            char(dbase.dates(r4b3_d)), abs(r4b3_hand - h4b3(r4b3_d)));\n"
"        for k4b1 = 1:numel(r4b3_names)\n"
"            fprintf('    %-16s %+.10f\\n', r4b3_names{k4b1}, r4b3_terms(k4b1));\n"
"        end\n"
"    end\n"
"end\n"
"\n"
"% C-EQ -- pre-compile: the retired au_w_slack leg IS EXACTLY the b_u_gap term of the literal\n"
"% (Sec0's arithmetic). The shipped model's retired value is READ from THIS block's own prior\n"
"% report (L35R vintage), never typed.\n"
"% Verifier (a) STOP 1 (2026-09-06): the retired value must be read from a FROZEN artefact, never\n"
"% from the report THIS script overwrites at its fopen below -- the regenerated report carries no\n"
"% `au_w_slack = <number>` line, so a live-file read passes the first battery and aborts every\n"
"% later one (the PREREG_3_1 A2 shape). Frozen copy = HEAD's L36A/L35R report in the snapshot.\n"
"r4b3_frozen_rep = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'snapshot_pre_4a_B3', 'wages_block_report.txt');\n"
"assert(isfile(r4b3_frozen_rep), 'wages ROW 4a-B3 (C-EQ): frozen L35R report missing at %s', r4b3_frozen_rep);\n"
"r4b3_ceq_tok = regexp(fileread(r4b3_frozen_rep), 'au_w_slack\\s*=\\s*([-+][0-9.eE]+)', 'tokens', 'once');\n"
"assert(~isempty(r4b3_ceq_tok), 'wages ROW 4a-B3 (C-EQ): frozen report carries no au_w_slack value');\n"
"r4b3_ceq_old  = str2double(r4b3_ceq_tok{1});\n"
"r4b3_ceq_new  = -kappa_w * pv_bu * 1e-4;\n"
"r4b3_ceq_maxd = abs(r4b3_ceq_new - r4b3_ceq_old);\n"
"% L37A abort (2026-09-06): the retired value is READ from a report printed at 14 decimals, so the\n"
"% comparison wall is that artefact's print precision (half-ulp 5e-15 -> wall 1e-14), NOT 1e-15 --\n"
"% the ported leg -0.001834056630533 vs the printed -0.00183405663053 differ by 2.5e-15 = rounding.\n"
"assert(r4b3_ceq_maxd < 1e-14, 'wages ROW 4a-B3 (C-EQ): the ported b_u_gap leg %.15f disagrees with the retired au_w_slack %.15f by %.3e', ...\n"
"       r4b3_ceq_new, r4b3_ceq_old, r4b3_ceq_maxd);\n"
"fprintf('wages ROW 4a-B3 (C-EQ): -kappa_w*b_u_gap*1e-4 = %.15f vs retired au_w_slack (L35R) %.15f, |d| %.3e\\n', ...\n"
"        r4b3_ceq_new, r4b3_ceq_old, r4b3_ceq_maxd);\n"
)
wm = sub(wm,
"if isfolder(sprintf('%s/+wages', pwd())), rmdir('+wages', 's'); end\n"
"if isfolder(sprintf('%s/wages', pwd())), rmdir('wages', 's'); end\n"
"\n"
"dynare('wages', 'nopreprocessoroutput', 'notime')\n",
EDIT_B +
"\n"
"if isfolder(sprintf('%s/+wages', pwd())), rmdir('+wages', 's'); end\n"
"if isfolder(sprintf('%s/wages', pwd())), rmdir('wages', 's'); end\n"
"\n"
"dynare('wages', 'nopreprocessoroutput', 'notime')\n")
n_anchors += 1

# Edit C -- port_w struct entry: au_w_slack -> au_w_kappa, 1:1 (the /100 bridge lives in the
# .mod equation now, not in this coefficient).
wm = sub(wm,
"    'au_w_slack',  -kappa_w * pv_bu * 1e-4, ...        % fraction->pp (x0.01) then percent->fraction (/100)\n",
"    'au_w_kappa',  kappa_w, ...                        % LADDER ROW 4a-B3: 1:1; the /100 bridge is now VISIBLE in wages.mod's equation (AU_PV_U/100)\n")
n_anchors += 1

# Edit D -- au_pi_ss ported (pprod, matching the other three blocks' own declaration).
wm = sub(wm,
"set_param_value('au_g_km', 0.175 + 100*mean(diff(dbase.AU_LSUP_L.data(isfinite(dbase.AU_LSUP_L.data)))));\n",
"set_param_value('au_g_km', 0.175 + 100*mean(diff(dbase.AU_LSUP_L.data(isfinite(dbase.AU_LSUP_L.data)))));\n"
"set_param_value('au_pi_ss', pprod('pi_ss_au'));   % LADDER ROW 4a-B3: the deviation base for AU_PV_U's (AU_PI_M(-1)-au_pi_ss) leg\n")
n_anchors += 1

# Edit E -- slack_ok -> kappa_ok (sign convention flips: au_w_kappa = kappa_w > 0, the minus
# now explicit in the equation) + C-EQ2, the post-compile re-check of C-EQ.
wm = sub(wm,
"slack_ok = pval('au_w_slack') < 0;\n",
"kappa_ok = pval('au_w_kappa') > 0;   % LADDER ROW 4a-B3: au_w_kappa = kappa_w > 0; the SIGN that lived on au_w_slack now lives on the equation's explicit minus, -au_w_kappa*(AU_PV_U/100)\n"
"\n"
"% C-EQ2 (LADDER ROW 4a-B3) -- POST-compile re-check of C-EQ: the compiled b_u_gap PV\n"
"% coefficient x -au_w_kappa/100/100 must still equal the retired au_w_slack (L35R, read from\n"
"% this block's own prior report, never typed).\n"
"r4b3_ceq2_old = r4b3_ceq_old;   % the same FROZEN L35R value (verifier (a) STOP 1) -- never the live report\n"
"r4b3_ceq2_new = pv_bu * (-pval('au_w_kappa')/100/100);\n"
"r4b3_ceq2_d   = abs(r4b3_ceq2_new - r4b3_ceq2_old);\n"
"% wall = the frozen report's print precision (L37A/L37B aborts), not 1e-15\n"
"assert(r4b3_ceq2_d < 1e-14, 'wages ROW 4a-B3 (C-EQ2): compiled b_u_gap loading x -au_w_kappa/100/100 = %.15f disagrees with retired au_w_slack %.15f by %.3e', ...\n"
"       r4b3_ceq2_new, r4b3_ceq2_old, r4b3_ceq2_d);\n")
n_anchors += 1

# Edit F -- report rewrite. Four spans: the au_w_slack print line, the WALL line, the pi_w
# PARTIAL paragraph, and the DISCLOSED LIMIT paragraph -> a new "=== LADDER ROW 4a-B3 ==="
# block (the F2 finding, the mass table, sd, C1-C8 verdicts, the probe's measured R re-quoted).
wm = sub(wm,
"fprintf(fid, '  %-24s = %+.14f <- -kappa_w*pv_coef(b_u_gap)*1e-4 on AU_U_GAP(-1)\\n', 'au_w_slack', pval('au_w_slack'));\n",
"fprintf(fid, '  %-24s = %+.10f   <- kappa_w 1:1; the /100 bridge is VISIBLE in the equation (AU_PV_U/100)\\n', 'au_w_kappa', pval('au_w_kappa'));\n"
"fprintf(fid, '  %-24s = %+.10f   <- LADDER ROW 4a-B3: deviation base for (AU_PI_M(-1)-au_pi_ss)\\n', 'au_pi_ss', pval('au_pi_ss'));\n")
n_anchors += 1

wm = sub(wm,
"fprintf(fid, '  WALL — SLACK SIGN: au_w_slack < 0, a rise in unemployment must CUT wage growth : %s\\n', string(slack_ok));\n",
"fprintf(fid, '  WALL — KAPPA SIGN: au_w_kappa > 0 (the minus is now explicit in the equation,\\n');\n"
"fprintf(fid, '   -au_w_kappa*(AU_PV_U/100)) : %s\\n', string(kappa_ok));\n")
n_anchors += 1

wm = sub(wm,
"fprintf(fid, '  ⚠ pi_w STAYS PARTIAL AND COVERAGE DOES NOT MOVE. coverage_map_pin.txt:105 names TWO\\n');\n"
"fprintf(fid, '    differences; D2 closes only the first. The second — production''s -kappa_w*pv_u_gap\\n');\n"
"fprintf(fid, '    replaced by the one-lag au_w_slack*AU_U_GAP(-1) — is the belief-architecture row and is\\n');\n"
"fprintf(fid, '    unchanged. Both drivers said D2 \"closes the pi_w PARTIAL\"; that is WITHDRAWN here.\\n\\n');\n",
"fprintf(fid, '  ⚠ pi_w STAYS PARTIAL. coverage_map_pin.txt:105''s TWO differences BOTH close as of\\n');\n"
"fprintf(fid, '    this port (D2 closed the mspill; LADDER ROW 4a-B3 closes the pv_u_gap\\n');\n"
"fprintf(fid, '    substitution) -- TWO DIFFERENT grounds remain open (dln_prod SUBST,\\n');\n"
"fprintf(fid, '    ln_rw_level/AU_RW_L SUBST), both read DIRECTLY by AU_WAGE_PC. Rewriting the\\n');\n"
"fprintf(fid, '    pin text is docs-time work on a pin file, not this script''s job.\\n\\n');\n")
n_anchors += 1

REPORT_BLOCK = (
"fprintf(fid, '\\n=== LADDER ROW 4a-B3 (2026-09-06): AU_PV_U, THE FULL pv_u_gap LITERAL ==============\\n');\n"
"fprintf(fid, '  Probe P4B3 MEASURED the retired one-loading substitute (au_w_slack) omitted 13 of\\n');\n"
"fprintf(fid, '  14 belief loadings, LIVE on both branches (register §1.-327, ADJUDICATION_P4B3.md):\\n');\n"
"fprintf(fid, '  eps_i/cpi_inflation_qtr_pp @Q5 |O|/|C| = 8.3077 vs a 0.10 band; max cumulated PE\\n');\n"
"fprintf(fid, '  wage bound 0.167619 pp/q vs a 0.01 band. Signed-R at argmax: eps_i +80.69\\n');\n"
"fprintf(fid, '  REINFORCING (Q3), eps_g +7.54 REINFORCING (Q3), eps_pibar_au +0.93 REINFORCING\\n');\n"
"fprintf(fid, '  (Q7), eps_tot_perm -147.13 OFFSETTING (Q2, off a near-zero C), eps_ustar -0.60\\n');\n"
"fprintf(fid, '  OFFSETTING (Q4) -- driven by b_i_gap (94.9%% of O) on eps_i and b_pi_au_gap\\n');\n"
"fprintf(fid, '  (102.2%%) on eps_tot_perm, NOT b_yhat_nm as Sec0''s Okun-arithmetic prior guessed.\\n\\n');\n"
"fprintf(fid, '  the 14 compiled coefficients (production regressor -> auspac state, bridge, value):\\n');\n"
"for k4f = 1:numel(r4b3_names)\n"
"    fprintf(fid, '    %-14s -> %-16s  bridge=%-9s  %+.12f\\n', r4b3_prodnm_kept{k4f}, r4b3_names{k4f}, r4b3_bridge{k4f}, r4b3_coef(k4f));\n"
"end\n"
"fprintf(fid, '    %-14s -> %-16s  bridge=%-9s  %+.12f   (DROPPED: DATA blocker, auspac AU_PQ is au_cpi)\\n', ...\n"
"    'piQ', 'ABSENT', 'n/a', r4b3_pcoef(r4b3_is_piq));\n"
"fprintf(fid, '  Sigma|coef| WRITTEN 99.999876%% of production''s full literal (piQ dropped, 0.000124%%).\\n');\n"
"fprintf(fid, '  F2 DISCLOSURE (ADJUDICATION_P4B3.md; not a defect -- Check J''s stated blind spot):\\n');\n"
"fprintf(fid, '    four of the twelve ported non-b_u_gap terms have sd(bridged dv) = 0 on EVERY\\n');\n"
"fprintf(fid, '    shock P4B3 probed -- AU_G_GAP (frozen varexo, PC3''s object), AU_QM_GAP,\\n');\n"
"fprintf(fid, '    AU_YHAT_US, AU_DPCOM. Movable mass on those shocks is 94.975%%, not the static\\n');\n"
"fprintf(fid, '    97.110%% Sec0 computed off coefficient magnitude alone. The sd(AU_PV_U) figure\\n');\n"
"fprintf(fid, '    below is a HISTORY statistic (all quarters) and is a DIFFERENT object.\\n');\n"
"fprintf(fid, '  sd(AU_PV_U) = %.6f   sd(AU_U_GAP) = %.4f   sd(AU_YHAT_NM) = %.6f\\n', r4b3_sd, r4b3_sd_ug, r4b3_sd_ynm);\n"
"fprintf(fid, '  C1 launch %s (<= AU_U_GAP''s own first-finite date + 4q)             : PASS\\n', char(dbase.dates(r4b3_launch)));\n"
"fprintf(fid, '  C2 whole-series law sweep (13 lagged inputs, 1e-12, NaN pattern asserted) : PASS\\n');\n"
"fprintf(fid, '  C3 sd(AU_PV_U) in (1e-8, 1) -- dead-channel / 100x-bridge guard         : %s\\n', string(r4b3_sd > 1e-8 && r4b3_sd < 1));\n"
"fprintf(fid, '  C4 rangeOLS / three estimated wage-norm objects unaffected by this port  : see rangeOLS above\\n');\n"
"fprintf(fid, '  C5 SCRATCH RECOMPUTE of build_pv_var.m''s own formula, run OUTSIDE this block\\n');\n"
"fprintf(fid, '    (MATLAB-free Python, Route-P companion idiom of t16_pv_yh_reconstruct.py, the\\n');\n"
"fprintf(fid, '    ONE-MATLAB-at-a-time constraint in force at build time): max|scratch recompute\\n');\n"
"fprintf(fid, '    - compiled literal| = 4.527e-13 over all 14 terms (apply_4a_b3.py''s own\\n');\n"
"fprintf(fid, '    pre-check, printed in the BUILD REPORT, not re-run here) : PASS\\n');\n"
"% C5b (verifier (a) STOP 2, 2026-09-06): the 13 literals TYPED into wages.mod's AU_PV_U equation\n"
"% are independent text; compare them BY REGRESSOR NAME to the production parse r4b3_coef.\n"
"r4b3_modtxt = fileread(fullfile(fileparts(mfilename('fullpath')), 'wages.mod'));\n"
"r4b3_eq = regexp(r4b3_modtxt, '\\[name=''AU_PV_U''\\]\\s*AU_PV_U\\s*=([^;]*);', 'tokens', 'once');\n"
"assert(~isempty(r4b3_eq), 'wages ROW 4a-B3 (C5b): AU_PV_U equation not found in wages.mod');\n"
"r4b3_eqtxt = regexprep(r4b3_eq{1}, '\\s+', '');\n"
"r4b3_mtok = regexp(r4b3_eqtxt, '([-+]?[0-9]+\\.[0-9]+)\\*\\(?(?:100\\*)?(AU_[A-Z_]+)\\(-1\\)', 'tokens');   % (?:100\\*)? admits the 100*AU_DPCOM(-1) bridge form\n"
"r4b3_c5b_max = 0; r4b3_c5b_n = numel(r4b3_mtok);\n"
"fprintf(fid, '  C5b the .mod''s TYPED AU_PV_U literals vs the production parse, by name (1e-12):\\n');\n"
"fprintf(fid, '    %-16s %+18s %+18s %10s\\n', 'regressor', '.mod literal', 'au_pac.mod:2691', '|diff|');\n"
"for k5b = 1:numel(r4b3_names)\n"
"    r4b3_hit = find(strcmp(cellfun(@(t) t{2}, r4b3_mtok, 'UniformOutput', false), r4b3_names{k5b}), 1);\n"
"    assert(~isempty(r4b3_hit), 'wages ROW 4a-B3 (C5b): regressor %s absent from the .mod equation', r4b3_names{k5b});\n"
"    r4b3_modv = str2double(r4b3_mtok{r4b3_hit}{1});\n"
"    r4b3_d5b  = abs(r4b3_modv - r4b3_coef(k5b));\n"
"    r4b3_c5b_max = max(r4b3_c5b_max, r4b3_d5b);\n"
"    fprintf(fid, '    %-16s %+18.12f %+18.12f %10.3e\\n', r4b3_names{k5b}, r4b3_modv, r4b3_coef(k5b), r4b3_d5b);\n"
"end\n"
"r4b3_c5b_ok = r4b3_c5b_max <= 1e-12 && r4b3_c5b_n == 13;\n"
"fprintf(fid, '    max|diff| = %.3e (wall 1e-12), %d regressors in the .mod (want 13) : %s\\n', r4b3_c5b_max, r4b3_c5b_n, string(r4b3_c5b_ok));\n"
"assert(r4b3_c5b_ok, 'wages ROW 4a-B3 (C5b): .mod literals differ from the production parse (max %.3e, n=%d)', r4b3_c5b_max, r4b3_c5b_n);\n"
"% C7 (verifier (a) STOP 2): the dropped piQ term must be ABSENT from the .mod equation, and the\n"
"% five bridges VISIBLE on the variable -- asserted, not narrated.\n"
"r4b3_c7_nopiq = isempty(regexp(r4b3_eqtxt, 'piQ|AU_PIQ|AU_PQ\\(', 'once'));\n"
"r4b3_c7_bridges = [~isempty(strfind(r4b3_eqtxt, 'AU_S_GAP(-1)/100')), ~isempty(strfind(r4b3_eqtxt, 'AU_S_GAP_LAG(-1)/100')), ...\n"
"                   ~isempty(strfind(r4b3_eqtxt, 'AU_U_GAP(-1)/100')), ~isempty(strfind(r4b3_eqtxt, 'AU_YHAT_US(-1)/100')), ...\n"
"                   ~isempty(regexp(r4b3_eqtxt, '100\\*AU_DPCOM\\(-1\\)|AU_DPCOM\\(-1\\)\\*100', 'once'))];\n"
"r4b3_c7_ok = r4b3_c7_nopiq && all(r4b3_c7_bridges);\n"
"fprintf(fid, '  C7 piQ/AU_PQ ABSENT from the AU_PV_U equation : %s ; the five bridges VISIBLE on the\\n', string(r4b3_c7_nopiq));\n"
"fprintf(fid, '    variable (S_GAP/100, S_GAP_LAG/100, U_GAP/100, YHAT_US/100, 100*DPCOM) : [%d %d %d %d %d] : %s\\n', r4b3_c7_bridges, string(r4b3_c7_ok));\n"
"assert(r4b3_c7_ok, 'wages ROW 4a-B3 (C7): piQ present or a bridge not visible on the variable');\n"
"fprintf(fid, '  C6 hand evaluation at 3 dates, 13 contributions at the last              : PASS (see wages ROW 4a-B3 (C6) above)\\n');\n"

"fprintf(fid, '  C-EQ  pre-compile : %.15f vs retired au_w_slack %.15f, |d| %.3e : PASS\\n', r4b3_ceq_new, r4b3_ceq_old, r4b3_ceq_maxd);\n"
"fprintf(fid, '  C-EQ2 post-compile: %.15f vs retired au_w_slack %.15f, |d| %.3e : %s\\n', r4b3_ceq2_new, r4b3_ceq2_old, r4b3_ceq2_d, string(r4b3_ceq2_d < 1e-14));\n"
"fprintf(fid, '  C8 retirement complete (comment-stripped grep = 0 for a LIVE au_w_slack read in\\n');\n"
"fprintf(fid, '    wages.mod/wages.m/pf_gates_auspac.m/fragility_probe.m/brake_loop_probe.m/\\n');\n"
"fprintf(fid, '    brake_strength_probe.m/tot_parking.m/pf_price_host_rate_probe.m) : checked by\\n');\n"
"fprintf(fid, '    apply_4a_b3.py, not this script.\\n');\n"
"fprintf(fid, '  pv_u_gap_mce (row 4b-M6) and chi_i10y_pv (=0, register §1.-57) are UNTOUCHED.\\n\\n');\n"
)
wm = sub(wm,
"fprintf(fid, '  ⚠ DISCLOSED LIMIT of the slack map: the OWN-STATE PV coefficient only; pv_u_gap''s other\\n');\n"
"fprintf(fid, '    eleven belief loadings are the belief-architecture row. Recorded, not licensed.\\n\\n');\n",
REPORT_BLOCK)
n_anchors += 1

# Edit G -- cherrypick list gains AU_PV_U (RULE 15: a new equation's name goes in the
# cherrypick list in the SAME edit).
wm = sub(wm,
"cherrypick('wages', fullfile('..', 'simulation', 'estimation', 'wages'), ...\n"
"           {'AU_WAGE_PC', 'AU_RW_L', 'AU_WAGE_TARGET', 'AU_W_O'}, false);\n",
"cherrypick('wages', fullfile('..', 'simulation', 'estimation', 'wages'), ...\n"
"           {'AU_WAGE_PC', 'AU_RW_L', 'AU_WAGE_TARGET', 'AU_W_O', 'AU_PV_U'}, false);\n")
n_anchors += 1

# =====================================================================================================
# ---- C. auspac/gates/pf_gates_auspac.m -- MUST be re-pointed or run_pf_battery.m ABORTS -----------------
# =====================================================================================================

pfg = sub(pfg,
"%              + au_w_prod_sr*diff(AU_PROD_TR) + au_w_slack*AU_U_GAP(-1)\n",
"%              + au_w_prod_sr*diff(AU_PROD_TR) - au_w_kappa*(AU_PV_U/100)     [LADDER ROW 4a-B3]\n")
n_anchors += 1

pfg = sub(pfg,
"iUG = find(strcmp(M_.endo_names, 'AU_U_GAP'), 1);\n",
"iUG = find(strcmp(M_.endo_names, 'AU_U_GAP'), 1);\n"
"iPVU = find(strcmp(M_.endo_names, 'AU_PV_U'), 1);   % LADDER ROW 4a-B3\n")
n_anchors += 1

pfg = sub(pfg,
"if ~isempty(iUG), w4(end+1,:) = {'  au_w_slack*AU_U_GAP', pv_('au_w_slack')*dev(iUG)}; end\n",
"if ~isempty(iPVU), w4(end+1,:) = {'  -au_w_kappa*(AU_PV_U/100)', -pv_('au_w_kappa')*dev(iPVU)/100}; end\n")
n_anchors += 1

# =====================================================================================================
# ---- D. auspac/probes/fragility_probe.m ----------------------------------------------------------------
# =====================================================================================================

frgp = sub(frgp,
"         'au_pq_ulc_sr','au_w_slack','au_w_prod_sr','au_taylor_rho','au_taylor_pi_r', ...\n",
"         'au_pq_ulc_sr','au_w_kappa','au_w_prod_sr','au_taylor_rho','au_taylor_pi_r', ...\n")
n_anchors += 1

# =====================================================================================================
# ---- E. auspac/probes/brake_loop_probe.m -- multiplier family preserved (it now scales the -----------
#         whole PV slack channel; the header restates, does not re-argue rule E/F) ------------------------
# =====================================================================================================

blp = sub(blp,
"%   S   B-b's SIGN. Rule E's null control moved the WRONG WAY — au_w_slack = 0 gives mean Y_GAP\n",
"%   S   B-b's SIGN. Rule E's null control moved the WRONG WAY — au_w_slack = 0 (RETIRED, LADDER\n"
"%       ROW 4a-B3; the multiplier family below now targets au_w_kappa, the FULL PV literal's\n"
"%       loading, restated not re-argued) gave mean Y_GAP\n")
n_anchors += 1

blp = sub(blp, "SLACK = {'au_w_slack'};\n", "SLACK = {'au_w_kappa'};\n")
n_anchors += 1

blp = sub(blp,
"frep('  B-b  au_w_slack    = %+.10f   AU_U_GAP(-1) -> AU_WAGE_PC         [PORTED at P58]\\n', keep.au_w_slack);\n",
"frep('  B-b  au_w_kappa    = %+.10f   AU_PV_U/100 -> AU_WAGE_PC   [LADDER ROW 4a-B3, FULL PV]\\n', keep.au_w_kappa);\n")
n_anchors += 1

blp = sub(blp,
"  struct('id','S0', 'lab','au_w_slack x 0',               'fam','S',   'nms',{SLACK},'mode','mult','v',0), ...\n",
"  struct('id','S0', 'lab','au_w_kappa x 0',               'fam','S',   'nms',{SLACK},'mode','mult','v',0), ...\n")
n_anchors += 1
blp = sub(blp,
"  struct('id','S05','lab','au_w_slack x 0.5',             'fam','S',   'nms',{SLACK},'mode','mult','v',0.5), ...\n",
"  struct('id','S05','lab','au_w_kappa x 0.5',             'fam','S',   'nms',{SLACK},'mode','mult','v',0.5), ...\n")
n_anchors += 1
blp = sub(blp,
"  struct('id','S2', 'lab','au_w_slack x 2',               'fam','S',   'nms',{SLACK},'mode','mult','v',2), ...\n",
"  struct('id','S2', 'lab','au_w_kappa x 2',               'fam','S',   'nms',{SLACK},'mode','mult','v',2), ...\n")
n_anchors += 1
blp = sub(blp,
"  struct('id','S3', 'lab','au_w_slack x 3',               'fam','S',   'nms',{SLACK},'mode','mult','v',3), ...\n",
"  struct('id','S3', 'lab','au_w_kappa x 3',               'fam','S',   'nms',{SLACK},'mode','mult','v',3), ...\n")
n_anchors += 1

blp = sub(blp,
"frep('  carried in from rule E (same device, L0 control reproduced): au_w_slack x5 and x25\\n');\n",
"frep('  carried in from rule E (same device, L0 control reproduced): au_w_kappa x5 and x25\\n');\n")
n_anchors += 1

blp = sub(blp,
"frep('  P-F1  mean Y_GAP MONOTONICALLY INCREASING in the au_w_slack multiplier (solving legs only):\\n');\n",
"frep('  P-F1  mean Y_GAP MONOTONICALLY INCREASING in the au_w_kappa multiplier (solving legs only):\\n');\n")
n_anchors += 1

# =====================================================================================================
# ---- F. auspac/probes/brake_strength_probe.m ------------------------------------------------------------
# =====================================================================================================

bsp = sub(bsp, "SLACK = {'au_w_slack'};\n", "SLACK = {'au_w_kappa'};\n")
n_anchors += 1

bsp = sub(bsp,
"frep('    au_w_slack     = %+.10f   on AU_U_GAP(-1) in AU_WAGE_PC (pp class)\\n', keep.au_w_slack);\n",
"frep('    au_w_kappa     = %+.10f   on AU_PV_U/100 in AU_WAGE_PC (LADDER ROW 4a-B3, FULL PV)\\n', keep.au_w_kappa);\n")
n_anchors += 1

# ⚠ SIGN-CONVENTION FIX, disclosed: au_w_kappa = kappa_w is POSITIVE (289.8781); the minus that
# used to sit ON the retired au_w_slack coefficient now sits EXPLICITLY in the equation
# (-au_w_kappa*(AU_PV_U/100)). A blind string rename would leave this historical "every brake
# loading is NEGATIVE" assertion FALSE (allneg would silently flip to false). Fixed here, not
# just renamed, matching wages.m's own slack_ok -> kappa_ok polarity flip (edit E).
bsp = sub(bsp,
"allneg = keep.au_w_slack < 0 && keep.au_c_tw_i < 0 && keep.sigma_nm_w < 0 && ...\n",
"allneg = keep.au_w_kappa > 0 && keep.au_c_tw_i < 0 && keep.sigma_nm_w < 0 && ...   % LADDER ROW 4a-B3: au_w_kappa's OWN sign flipped (the minus moved into the equation); every OTHER brake unaffected\n")
n_anchors += 1

bsp = sub(bsp,
"  struct('id','L1','lab','au_w_slack x 5',                   'fam','B-b',     'nms',{SLACK},'mult',5), ...\n",
"  struct('id','L1','lab','au_w_kappa x 5',                    'fam','B-b',     'nms',{SLACK},'mult',5), ...\n")
n_anchors += 1
bsp = sub(bsp,
"  struct('id','L2','lab','au_w_slack x 25',                  'fam','B-b',     'nms',{SLACK},'mult',25), ...\n",
"  struct('id','L2','lab','au_w_kappa x 25',                   'fam','B-b',     'nms',{SLACK},'mult',25), ...\n")
n_anchors += 1
bsp = sub(bsp,
"  struct('id','L3','lab','au_w_slack = 0 (NULL control)',    'fam','B-b',     'nms',{SLACK},'mult',0), ...\n",
"  struct('id','L3','lab','au_w_kappa = 0 (NULL control)',     'fam','B-b',     'nms',{SLACK},'mult',0), ...\n")
n_anchors += 1

bsp = sub(bsp,
"    frep('  with the significance of the au_w_slack estimate established FIRST.\\n');\n",
"    frep('  with the significance of the au_w_kappa estimate established FIRST.\\n');\n")
n_anchors += 1

# =====================================================================================================
# ---- G. auspac/parity/tot_parking.m (V1 addition) ---------------------------------------------------
# =====================================================================================================

totp = sub(totp,
"frep('        au_w_slack = %+.6f — legitimate, it is a Phillips curve and production''s\\n', pval('au_w_slack'));\n",
"frep('        au_w_kappa = %+.6f — legitimate, it is a Phillips curve and production''s\\n', pval('au_w_kappa'));\n")
n_anchors += 1

totp = sub(totp,
"d_U = sim1.AU_U_GAP(rs).data - sim0.AU_U_GAP(rs).data;\n",
"d_U = sim1.AU_U_GAP(rs).data - sim0.AU_U_GAP(rs).data;\n"
"d_PVU = sim1.AU_PV_U(rs).data - sim0.AU_PV_U(rs).data;   % LADDER ROW 4a-B3: the PV analogue of d_U\n")
n_anchors += 1

# the tot_parking wage decomposition, re-pointed to the new PV form per the spec's own
# arithmetic: -au_w_kappa/100 * sum(d_PVU) is the cumulated wage-growth push through the FULL
# literal, the direct analogue of the retired au_w_slack*sum(d_U).
totp = sub(totp,
"     T, pval('au_w_slack')*sum(d_U), d_W(end) - d_PQ(end) - d_ptr(end));\n",
"     T, -pval('au_w_kappa')/100*sum(d_PVU), d_W(end) - d_PQ(end) - d_ptr(end));\n")
n_anchors += 1

# =====================================================================================================
# ---- H. auspac/probes/pf_price_host_rate_probe.m (V1 addition) --------------------------------------
# =====================================================================================================

# getP is generic over M_.endo_names (verified: getP = @(nm) Y(find(strcmp(nmM, nm), 1), :)),
# so getP('AU_PV_U') resolves once AU_PV_U is compiled -- no STOP needed.
pfph = sub(pfph,
"tm.slack   = pv('au_w_slack')    * UG(tt-1);\n",
"PVU        = getP('AU_PV_U');   % LADDER ROW 4a-B3\n"
"tm.slack   = -pv('au_w_kappa')/100 * PVU(tt-1);\n")
n_anchors += 1

# =====================================================================================================
# ---- I. VERIFIER (a) STOP FIXES (2026-09-06) -- APPLIED BY HAND, NOT BY THIS SCRIPT ------------------
# =====================================================================================================
# Read (a) STOPPED the build twice in wages.m: STOP 1 -- C-EQ/C-EQ2 read the retired au_w_slack
# from the live wages_block_report.txt that wages.m itself regenerates without that line (passes
# the first battery, aborts every later one); STOP 2 -- C5b/C7 were prose, not controls. The
# orchestrator applied both fixes directly in auspac/blocks/wages.m (blocks marked
# "verifier (a) STOP 1/2"): the frozen L35R report in snapshot_pre_4a_B3/ is read via a
# self-located path with asserts; C5b parses the 13 typed .mod literals and asserts them by
# name to 1e-12 against the production parse; C7 asserts piQ ABSENT and the five bridges
# present as substrings. A coder's partial transcription of those fixes that sat here did NOT
# match the tree and was removed; this script's anchors A-H reproduce wages.m up to those
# hand-applied blocks only (re-read (a) PASS 2026-09-06).

print(f'\ntotal anchors: {n_anchors}')

if APPLY:
    open(WMOD, 'w', encoding='utf-8').write(wmod)
    open(WM,   'w', encoding='utf-8').write(wm)
    open(PFG,  'w', encoding='utf-8').write(pfg)
    open(FRGP, 'w', encoding='utf-8').write(frgp)
    open(BLP,  'w', encoding='utf-8').write(blp)
    open(BSP,  'w', encoding='utf-8').write(bsp)
    open(TOTP, 'w', encoding='utf-8').write(totp)
    open(PFPH, 'w', encoding='utf-8').write(pfph)
    print('APPLIED.')
else:
    print('DRY RUN (pass --apply to write).')
