# -*- coding: utf-8 -*-
# apply_2_4b.py -- LADDER ROW 2.4b (2026-09-03): T14, production's NON-CREDIT uc_k terms (au_pac.mod:2774)
# on the auspac's user-cost gap AU_RKB_GAP, with AU_RP_K minted (rp_k :2777) and the FINANCIAL BLOCK MOVED
# to PILOT 7c-ii on two hoisted histories (financial_anchors.m at 4b, fiscal_cit_history.m at 7c-i).
# Prereg PREREG_2_4B_UCK_TERMS_T14.md. Every anchor is asserted to occur exactly once BEFORE any file is
# written (the apply_2_4a.py pattern); `python3 apply_2_4b.py` is a DRY RUN, `--apply` writes.
import io, os, sys
os.chdir('/Users/davidstephan/Documents/AUSPAC/auspac')
APPLY = '--apply' in sys.argv
def load(p): return io.open(p, encoding='utf-8').read()
def save(p, s): io.open(p, 'w', encoding='utf-8').write(s)
edits = {}
def rep(p, old, new):
    s = edits.get(p) or load(p)
    assert s.count(old) == 1, (p, old[:80], s.count(old)); edits[p] = s.replace(old, new)

# ================================================================ financial.mod
FM = 'blocks/financial.mod'
rep(FM, "AU_S_LB_GAP\nAU_S_BBB_GAP\n// ======================================================================\n;\n\nvarexo\n",
"""AU_S_LB_GAP
AU_S_BBB_GAP
// ---- LADDER ROW 2.4b (2026-09-03, PREREG_2_4B_UCK_TERMS_T14.md): production's rp_k (au_pac.mod:2777),
// the relative price of business capital goods, p_IB_level - pQ_level_nm, PERCENT, SS 0. A RESIDUAL-FREE
// identity (Check H reads it); the argument of the user cost's chi_rpk leg below and, later, of cg_k (row 2.4c).
AU_RP_K
// ======================================================================
;

varexo
""")
rep(FM, "res_AU_S_LB\nres_AU_S_BBB\n;\n",
"""res_AU_S_LB
res_AU_S_BBB
// ---- LADDER ROW 2.4b: three FOREIGN reads (trap 35/41 -- a block compiles against its OWN .mod, so a
// series another block owns is declared varexo here even though its owner cherrypicks it): the two
// price LEVELS prices.mod builds ([A2a] AU_P_QNM_L, the ruled DFD-IPD substitute on the launch base;
// AU_P_IB_L, production's p_IB_level on the ECM-zero-at-launch base) and fiscal.mod's CIT-rate gap.
// ⛔ THIS IS WHY THE BLOCK RUNS AT PILOT 7c-ii, AFTER PRICES: dyn_ols parses the .mod (trap 17).
AU_P_IB_L
AU_P_QNM_L
AU_TAU_CIT_GAP
;
""")
rep(FM, "au_rkb_fisher\nau_pi_ss\n// ---- M6 STAGE 5: production's foreign block + the alpha_s_pi leg. Placeholders only --\n",
"""au_rkb_fisher
au_pi_ss
// ---- LADDER ROW 2.4b: the two non-credit user-cost coefficients, DERIVED in financial.m (see the
// AU_RKB_GAP comment block): au_rkb_rpk = (1 - au_rkb_ar_L1)*chi_rpk*uc_k_ss, au_rkb_cit = (1 - au_rkb_ar_L1)*alpha_CIT.
au_rkb_rpk
au_rkb_cit
// ---- M6 STAGE 5: production's foreign block + the alpha_s_pi leg. Placeholders only --
""")
rep(FM, "au_rkb_fisher = 0.7722;   // placeholder; SET by financial.m as 1 - au_rkb_ar_L1 (P67D)\nau_pi_ss      = 0.625;\n",
"""au_rkb_fisher = 0.7722;   // placeholder; SET by financial.m as 1 - au_rkb_ar_L1 (P67D)
au_pi_ss      = 0.625;
// LADDER ROW 2.4b placeholders; SET by financial.m inside the OLS fixed point from chi_rpk, uc_k_ss, alpha_CIT (READ).
au_rkb_rpk    = 1.90;     // = (1 - au_rkb_ar_L1)*chi_rpk*uc_k_ss
au_rkb_cit    = 2.71;     // = (1 - au_rkb_ar_L1)*alpha_CIT
""")
rep(FM, "  [name='AU_RKB_GAP']\n  AU_RKB_GAP = au_rkb_i10y*AU_I10Y_GAP + au_rkb_ar_L1*AU_RKB_GAP(-1)\n  - au_rkb_fisher*(AU_PIBAR - au_pi_ss)\n  + res_AU_RKB_GAP;\n",
"""  // ⭑⭑⭑ LADDER ROW 2.4b (2026-09-03, PREREG_2_4B_UCK_TERMS_T14.md) -- T14, PRODUCTION'S NON-CREDIT USER-COST TERMS.
  // Production's uc_k (au_pac.mod:2774) is a STATIC identity in %/q:
  //     uc_k = (wacc - pibar_au) + 100*delta_k - (1-delta_k)*cg_k + chi_rpk*(uc_k_ss/100)*rp_k + alpha_CIT*tau_CIT_gap
  // and uc_k_gap = uc_k - uc_k_ss (:2783) is what rKB_hat reads. AU_RKB_GAP is the auspac's uc_k_gap (the demeaned
  // real 10-y standing in for wacc - pibar, the CLOSED credit-chain ruling R-B3), so each term enters as the
  // DEVIATION of production's term from its own steady state: rp_k - 0 and tau_CIT_gap - 0 (both SS 0 in
  // production); 100*delta_k is a CONSTANT and drops in gap form; cg_k is NOT carried (row 2.4c, constructible
  // now that AU_RP_K exists). ⭑ THE P67D DOCTRINE, WHICH THIS EQUATION ALREADY CARRIES FOR THE FISHER TERM:
  // uc_k has no own-lag and AU_RKB_GAP does, so a static production coefficient c enters as (1 - au_rkb_ar_L1)*c
  // and its LONG-RUN gain is c exactly (impact deliberately (1 - ar) of production's, disclosed in financial.m).
  // ⛔ THE UNIT BRIDGE, VISIBLE: rp_k is PERCENT (two PERCENT levels), production multiplies it by (uc_k_ss/100);
  // dyn_ols refuses a product of two parameters in a fixed term (parse_ols_style_equation.m:267, "expecting
  // (param expr)*(var expr)"), so the /100 stays in the equation and uc_k_ss is folded into the DERIVED
  // coefficient: au_rkb_rpk = (1 - ar)*chi_rpk*uc_k_ss, asserted in financial.m (C1). AU_TAU_CIT_GAP is FRACTION
  // both sides (coverage_map_pin:394), alpha_CIT is %/q per unit: NO bridge, au_rkb_cit = (1 - ar)*alpha_CIT.
  // ⭐ The OLS on au_rkb_i10y / au_rkb_ar_L1 is CONDITIONAL on the three imposed terms and run to a fixed point
  // on ar in financial.m (each carries (1 - ar)); the pre-stage estimate is reproduced there as a control.
  [name='AU_RKB_GAP']
  AU_RKB_GAP = au_rkb_i10y*AU_I10Y_GAP + au_rkb_ar_L1*AU_RKB_GAP(-1)
  - au_rkb_fisher*(AU_PIBAR - au_pi_ss)
  + au_rkb_rpk*(AU_RP_K/100)
  + au_rkb_cit*AU_TAU_CIT_GAP
  + res_AU_RKB_GAP;

  // au_pac.mod:2777  rp_k = p_IB_level - pQ_level_nm. PORT; residual-free; both levels PERCENT on the family's
  // launch base (prices [A2a]/[A2b], CONTROL A-C2: 0 at the launch date, which is production's SS rp_k = 0).
  [name='AU_RP_K']
  AU_RP_K = AU_P_IB_L - AU_P_QNM_L;
""")

# ================================================================ financial.m
FF = 'blocks/financial.m'
rep(FF, "% dd-auspac financial / FX block estimation (register §1.-74 Phase A). Runs with\n% CWD = auspac/blocks/, AFTER the policy block (it reads its estimates). Cherrypicks\n% to ../simulation/estimation/financial/ and re-saves dbase_updated.\n",
"""% dd-auspac financial / FX block estimation (register §1.-74 Phase A). Runs with
% CWD = auspac/blocks/, AFTER the policy block (it reads its estimates). Cherrypicks
% to ../simulation/estimation/financial/ and re-saves dbase_updated.
% ⭑ LADDER ROW 2.4b (2026-09-03): AND AFTER PRICES -- PILOT step 7c-ii, because AU_RKB_GAP now reads prices'
% AU_P_IB_L / AU_P_QNM_L and fiscal's AU_TAU_CIT_GAP (hoisted to 7c-i). The two histories earlier blocks need
% from here (AU_PIBAR_US for mining, AU_S_BAR for prices) are hoisted to financial_anchors.m at 4b and asserted
% identical below (C2a/C2b). [superseded 2026-09-03] this block ran at PILOT 4b.
""")
rep(FF, "% ⭑⭑⭑ M4 STEP C (B4). The FX lag state's history, set HERE because this block now owns its\n% LIVE law and runs BEFORE every block that includes the shared belief core (run_pilot.m:131\n% against 140+). belief_core_dbase.m's `need('AU_S_GAP_LAG')` then correctly SKIPS its own\n% construction, so there is exactly ONE definition of the series rather than two that can drift.\n",
"""% ⭑⭑⭑ M4 STEP C (B4). The FX lag state's history, set HERE because this block now owns its
% LIVE law and runs BEFORE every block that includes the shared belief core (run_pilot.m:131
% against 140+). belief_core_dbase.m's `need('AU_S_GAP_LAG')` then correctly SKIPS its own
% construction, so there is exactly ONE definition of the series rather than two that can drift.
% [superseded 2026-09-03, ladder row 2.4b] the block now runs at 7c-ii, AFTER the belief core's first
% consumer (consumption, step 3), so belief_core_dbase.m:29 builds AU_S_GAP_LAG first from the SAME
% lag of the SAME step-1 series; the line below re-sets it to the identical value (a pure lag, no
% parameter, so the two definitions cannot drift) and is kept so this block stays self-sufficient.
""")
rep(FF, "dbase.AU_S_GAP_LAG = dbase.AU_S_GAP.lag(1);\n",
"""dbase.AU_S_GAP_LAG = dbase.AU_S_GAP.lag(1);

% ⭑⭑⭑ LADDER ROW 2.4b (2026-09-03, PREREG_2_4B_UCK_TERMS_T14.md): THIS BLOCK RUNS AT PILOT 7c-ii, AFTER prices
% (7c) and the CIT-history hoist (7c-i), because AU_RKB_GAP reads AU_P_IB_L / AU_P_QNM_L (production's rp_k,
% au_pac.mod:2777) and AU_TAU_CIT_GAP (:3371) from row 2.4b, and dyn_ols parses the .mod (trap 17). The two
% histories mining and prices need from THIS block (AU_PIBAR_US, AU_S_BAR) are hoisted to financial_anchors.m
% (4b) and CAPTURED here before the block's own rebuild overwrites them, so C2a/C2b can assert the two agree.
for h24b_nm = {'AU_P_IB_L', 'AU_P_QNM_L', 'AU_TAU_CIT_GAP', 'AU_PIBAR_US', 'AU_S_BAR'}
    assert(any(strcmp(dbase.name, h24b_nm{1})), ['financial ROW 2.4b: %s is not on the dbase -- this block must run at ' ...
        'PILOT 7c-ii, after prices (7c), fiscal_cit_history.m (7c-i) and financial_anchors.m (4b)'], h24b_nm{1});
end
h24b_pius_hoist = dbase.AU_PIBAR_US.data;   % captured BEFORE the rebuild below (C2a)
h24b_sbar_hoist = dbase.AU_S_BAR.data;      % captured BEFORE the rebuild below (C2b)
% AU_RP_K = AU_P_IB_L - AU_P_QNM_L (au_pac.mod:2777, PORT): a RESIDUAL-FREE identity, so its history IS the law
% evaluated on the two levels -- NaN where either is (never a carried or flat-filled value, §8.4); Check H reads it.
h24b_rpk = dbase.AU_P_IB_L.data - dbase.AU_P_QNM_L.data;
dbase.AU_RP_K = dseries(h24b_rpk, dbase.dates(1), 'AU_RP_K');
""")
rep(FF, "rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));\n",
"""rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
% ROW 2.4b C3/C4 (on DATA, before the model runs -- the §1.-194 idiom): the new regressors are finite over the
% UNCHANGED OLS range (`ok` does not read them, so the range cannot move; asserted anyway); AU_RP_K is 0 at its
% launch quarter (both levels launch-zero, prices CONTROL A-C2 -- production's SS rp_k = 0); unit classes read
% off the series: AU_RP_K is a PERCENT relative price (sd of order 1-20), AU_TAU_CIT_GAP a FRACTION tax-rate gap.
h24b_i0 = find(isfinite(h24b_rpk), 1, 'first');
assert(~isempty(h24b_i0) && abs(h24b_rpk(h24b_i0)) < 1e-12, ...
    'ROW 2.4b (C3): AU_RP_K is not 0 at its launch quarter -- the two levels are on different bases (§8.2)');
for h24b_nm = {'AU_RP_K', 'AU_TAU_CIT_GAP', 'AU_P_IB_L', 'AU_P_QNM_L'}
    h24b_x = dbase.(h24b_nm{1})(rangeOLS).data;
    assert(all(isfinite(h24b_x)), 'ROW 2.4b (C4): %s is not finite over the whole OLS range', h24b_nm{1});
end
assert(rangeOLS(1) == dates('1995Q1'), 'ROW 2.4b (C4): the OLS range no longer starts at 1995Q1');
h24b_sd_rpk = std(h24b_rpk(isfinite(h24b_rpk)));
h24b_cit    = dbase.AU_TAU_CIT_GAP.data;  h24b_sd_cit = std(h24b_cit(isfinite(h24b_cit)));
assert(h24b_sd_rpk > 0.1 && h24b_sd_rpk < 25, 'ROW 2.4b (C3): AU_RP_K sd %.4f is not PERCENT-scaled for a relative price', h24b_sd_rpk);
assert(h24b_sd_cit > 1e-6 && h24b_sd_cit < 0.05, 'ROW 2.4b (C3): AU_TAU_CIT_GAP sd %.5f is not FRACTION-scaled', h24b_sd_cit);
fprintf('financial ROW 2.4b: OLS range %s..%s; AU_RP_K launch %s = %.2e, sd %.4f (PERCENT); AU_TAU_CIT_GAP sd %.5f (FRACTION)\\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(dbase.dates(h24b_i0)), h24b_rpk(h24b_i0), h24b_sd_rpk, h24b_sd_cit);
""")
rep(FF, "dbase.AU_USTP_GAP = anch(0);                    dbase.AU_USTP_GAP.rename_('AU_USTP_GAP');\n",
"""dbase.AU_USTP_GAP = anch(0);                    dbase.AU_USTP_GAP.rename_('AU_USTP_GAP');
% ⭐ LADDER ROW 2.4b CONTROL C2a: AU_PIBAR_US was ALREADY built at PILOT 4b by financial_anchors.m (the hoist that
% lets mining run before this block). The rebuild above is kept verbatim and must reproduce it to 1e-12 with the
% same NaN pattern -- a constant changed in one place and not the other is caught here. Can be seen to fail.
h24b_c = dbase.AU_PIBAR_US.data;
assert(isequal(isfinite(h24b_c), isfinite(h24b_pius_hoist)) && ...
       max(abs(h24b_c(isfinite(h24b_c)) - h24b_pius_hoist(isfinite(h24b_c)))) < 1e-12, ...
    'financial ROW 2.4b (C2a): AU_PIBAR_US rebuilt here differs from the 4b hoist -- financial_anchors.m and this file disagree');
""")
rep(FF, "dbase.AU_S_BAR = dseries(-port_sb.au_theta_rer_com * 100 * (sb_pcb - sb_norm), ...\n                         dbase.dates(1), 'AU_S_BAR');\n",
"""dbase.AU_S_BAR = dseries(-port_sb.au_theta_rer_com * 100 * (sb_pcb - sb_norm), ...
                         dbase.dates(1), 'AU_S_BAR');
% ⭐ LADDER ROW 2.4b CONTROL C2b: AU_S_BAR was ALREADY built at PILOT 4b by financial_anchors.m (prices reads it at
% 7c, before this block). The construction above is kept verbatim and must reproduce it to 1e-12 with the same
% NaN pattern (same formula, same series, same norm rule). Can be seen to fail: change theta_rer_com's source.
h24b_c = dbase.AU_S_BAR.data;
assert(isequal(isfinite(h24b_c), isfinite(h24b_sbar_hoist)) && ...
       max(abs(h24b_c(isfinite(h24b_c)) - h24b_sbar_hoist(isfinite(h24b_c)))) < 1e-12, ...
    'financial ROW 2.4b (C2b): AU_S_BAR rebuilt here differs from the 4b hoist -- financial_anchors.m and this file disagree');
""")
rep(FF, "dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeOLS);\n",
"""% ⭑⭑⭑ LADDER ROW 2.4b (2026-09-03, PREREG_2_4B_UCK_TERMS_T14.md) -- T14: production's NON-CREDIT user-cost terms
% (au_pac.mod:2774) enter the auspac's user-cost gap as LONG-RUN gains under the P67D doctrine:
%     chi_rpk*(uc_k_ss/100)*rp_k  ->  au_rkb_rpk*(AU_RP_K/100),   au_rkb_rpk = (1 - ar)*chi_rpk*uc_k_ss
%     alpha_CIT*tau_CIT_gap       ->  au_rkb_cit*AU_TAU_CIT_GAP,  au_rkb_cit = (1 - ar)*alpha_CIT
% (100*delta_k is a constant and drops in gap form; cg_k is NOT carried -- row 2.4c). The /100 on AU_RP_K is
% production's own (uc_k_ss/100) bridge, VISIBLE in the equation; dyn_ols refuses a product of two parameters in
% a fixed term (parse_ols_style_equation.m:267), so uc_k_ss is folded into the DERIVED coefficient and asserted (C1).
% ⭐ THE OLS IS CONDITIONAL ON THE IMPOSED TERMS (the au_s_uip precedent above: dyn_ols moves fixed regressors to
% the left-hand side) AND RUN TO A FIXED POINT ON ar: the three scaled coefficients carry (1 - au_rkb_ar_L1) and
% ar is estimated in the same equation, so each pass sets them from the previous ar and stops when ar no longer
% moves (|d ar| < 1e-12). This also puts the FISHER coefficient inside the fixed point, where P67D set it once
% AFTER a single pass against the .mod placeholder (0.7722 vs the shipped 0.7672); pass 0 below REPRODUCES that
% pre-stage estimate exactly (new terms at 0, Fisher at the placeholder) as the control that the sample and the
% parser are unchanged, and the one-pass value is printed beside the converged one (prereg P5).
r24b_chi  = pprod('chi_rpk');      % au_pac.mod:1572, = 1
r24b_ucss = pprod('uc_k_ss');      % au_pac.mod:1778, the Jorgenson SS user cost, %/q
r24b_acit = pprod('alpha_CIT');    % au_pac.mod:4087, = uc_k_ss/(1 - tau_CIT_ss)
assert(r24b_chi > 0 && r24b_ucss > 0 && r24b_acit > 0, 'ROW 2.4b: a production user-cost constant is not positive');
% C5 -- Check D's substring hazard, swept in BOTH directions on the two new names (dyn_ols resolves a parameter
% by strfind over M_.param_names, parse_ols_style_equation.m:322).
for r24b_nm = {'au_rkb_rpk', 'au_rkb_cit'}
    r24b_hits = sum(~cellfun('isempty', strfind(M_.param_names, r24b_nm{1})));
    assert(r24b_hits == 1, 'ROW 2.4b (C5): %s is a substring of %d parameter names', r24b_nm{1}, r24b_hits);
    for r24b_p = M_.param_names'
        assert(strcmp(r24b_p{1}, r24b_nm{1}) || isempty(strfind(r24b_nm{1}, r24b_p{1})), ...
            'ROW 2.4b (C5): existing parameter %s is a substring of the new name %s', r24b_p{1}, r24b_nm{1});
    end
end
% pass 0 -- the PRE-STAGE estimate reproduced (new terms at 0, Fisher at the .mod placeholder as before this row).
set_param_value('au_rkb_rpk', 0);  set_param_value('au_rkb_cit', 0);
dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeOLS);
r24b_i10y_pre = pval('au_rkb_i10y');  r24b_ar_pre = pval('au_rkb_ar_L1');
fprintf('ROW 2.4b pass 0 (pre-stage reproduction, new terms at 0): au_rkb_i10y %+.10f, au_rkb_ar_L1 %+.10f\\n', r24b_i10y_pre, r24b_ar_pre);
% the fixed point, seeded from the pre-stage ar
r24b_ar = r24b_ar_pre;  r24b_it = 0;  r24b_ar_onepass = NaN;
for r24b_k = 1:50
    set_param_value('au_rkb_fisher', 1 - r24b_ar);
    set_param_value('au_rkb_rpk',    (1 - r24b_ar) * r24b_chi * r24b_ucss);
    set_param_value('au_rkb_cit',    (1 - r24b_ar) * r24b_acit);
    dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeOLS);
    r24b_it = r24b_k;
    if r24b_k == 1, r24b_ar_onepass = pval('au_rkb_ar_L1'); end
    if abs(pval('au_rkb_ar_L1') - r24b_ar) < 1e-12, break; end
    r24b_ar = pval('au_rkb_ar_L1');
end
assert(abs(pval('au_rkb_ar_L1') - r24b_ar) < 1e-12, 'ROW 2.4b (C4): the conditional OLS did not converge in 50 passes');
fprintf('ROW 2.4b fixed point: %d pass(es); au_rkb_ar_L1 one-pass %+.10f -> converged %+.10f; au_rkb_i10y %+.10f\\n', ...
        r24b_it, r24b_ar_onepass, pval('au_rkb_ar_L1'), pval('au_rkb_i10y'));
""")
rep(FF, "set_param_value('au_rkb_fisher', 1 - pval('au_rkb_ar_L1'));\nassert(abs(pval('au_rkb_fisher')/(1 - pval('au_rkb_ar_L1')) - 1) < 1e-12, ...\n       'P67D: the Fisher long-run gain is not 1');\n",
"""% [superseded 2026-09-03, ladder row 2.4b] the Fisher coefficient was set HERE once after a single OLS pass; it is
% now set INSIDE the fixed point above together with the two row-2.4b coefficients. The FINAL values are re-set
% from the CONVERGED ar (they agree with the loop's last set to 1e-12) and every long-run gain is asserted (C1).
set_param_value('au_rkb_fisher', 1 - pval('au_rkb_ar_L1'));
set_param_value('au_rkb_rpk',    (1 - pval('au_rkb_ar_L1')) * r24b_chi * r24b_ucss);
set_param_value('au_rkb_cit',    (1 - pval('au_rkb_ar_L1')) * r24b_acit);
assert(abs(pval('au_rkb_fisher')/(1 - pval('au_rkb_ar_L1')) - 1) < 1e-12, ...
       'P67D: the Fisher long-run gain is not 1');
assert(abs(pval('au_rkb_rpk')/(1 - pval('au_rkb_ar_L1')) - r24b_chi*r24b_ucss) < 1e-12, ...
       'ROW 2.4b (C1): the rp_k long-run gain is not chi_rpk*uc_k_ss');
assert(abs(pval('au_rkb_cit')/(1 - pval('au_rkb_ar_L1')) - r24b_acit) < 1e-12, ...
       'ROW 2.4b (C1): the CIT long-run gain is not alpha_CIT');
""")
rep(FF, "fprintf(fid, '\\nestimated (dyn_ols):\\n');\n",
"""fprintf(fid, '\\n=== LADDER ROW 2.4b (T14, 2026-09-03): PRODUCTION''S NON-CREDIT USER-COST TERMS, LONG-RUN GAINS (derived) ====\\n');
fprintf(fid, '  %-16s = %+.10f   <- DERIVED: = (1 - au_rkb_ar_L1) x chi_rpk x uc_k_ss, so the LONG-RUN gain on\\n', 'au_rkb_rpk', pval('au_rkb_rpk'));
fprintf(fid, '                     (AU_RP_K/100) is chi_rpk x uc_k_ss = %.10f exactly (au_pac.mod:2774, a STATIC identity;\\n', r24b_chi*r24b_ucss);
fprintf(fid, '                     the P67D doctrine, impact (1 - ar) of production''s, DISCLOSED). LR check = %.10f\\n', pval('au_rkb_rpk')/(1-pval('au_rkb_ar_L1')));
fprintf(fid, '  %-16s = %+.10f   <- DERIVED: = (1 - au_rkb_ar_L1) x alpha_CIT, LONG-RUN gain alpha_CIT = %.10f\\n', 'au_rkb_cit', pval('au_rkb_cit'), r24b_acit);
fprintf(fid, '                     (au_pac.mod:4087, = uc_k_ss/(1 - tau_CIT_ss)); no bridge, AU_TAU_CIT_GAP is FRACTION both sides. LR check = %.10f\\n', pval('au_rkb_cit')/(1-pval('au_rkb_ar_L1')));
fprintf(fid, '  production constants via model_object.json: chi_rpk %.6f, uc_k_ss %.6f, alpha_CIT %.6f; the /100 on AU_RP_K is production''s own (uc_k_ss/100).\\n', r24b_chi, r24b_ucss, r24b_acit);
fprintf(fid, '  OLS fixed point on ar: %d pass(es). Pass 0 (pre-stage reproduction, new terms at 0, Fisher at the .mod placeholder):\\n', r24b_it);
fprintf(fid, '    au_rkb_i10y %+.10f, au_rkb_ar_L1 %+.10f; one-pass ar %+.10f; converged ar %+.10f (the Fisher confound = one-pass minus converged).\\n', r24b_i10y_pre, r24b_ar_pre, r24b_ar_onepass, pval('au_rkb_ar_L1'));
fprintf(fid, '  AU_RP_K = AU_P_IB_L - AU_P_QNM_L (au_pac.mod:2777, PORT, residual-free): launch %s value %.2e; sd %.4f (PERCENT); AU_TAU_CIT_GAP sd %.5f (FRACTION).\\n', char(dbase.dates(h24b_i0)), h24b_rpk(h24b_i0), h24b_sd_rpk, h24b_sd_cit);
fprintf(fid, '  hoists (C2): AU_PIBAR_US / AU_S_BAR from financial_anchors.m (PILOT 4b) reproduced here to 1e-12; AU_TAU_CIT_GAP from fiscal_cit_history.m (7c-i), asserted in fiscal.m. This block runs at 7c-ii, AFTER prices.\\n');
fprintf(fid, '  NOT carried: cg_k (row 2.4c, constructible from AU_RP_K); the credit chain wacc/i_LB_firms/i_BBB (CLOSED ruling R-B3).\\n');
fprintf(fid, '\\nestimated (dyn_ols):\\n');
""")
rep(FF, "     'AU_S_LB_GAP', 'AU_S_BBB_GAP'}, false);   % M6 S7I\n",
"""     'AU_S_LB_GAP', 'AU_S_BBB_GAP', ...           % M6 S7I
     'AU_RP_K'}, false);                             % LADDER ROW 2.4b (RULE 15: the name is in the .mod AND here)
""")

# ================================================================ fiscal.m
FI = 'blocks/fiscal.m'
rep(FI, "e7names = {'AU_I_F_GAP',iF; 'AU_I_G_GAP',iG; 'AU_I_H_GAP',iH; 'AU_I_N_GAP',iN; ...\n",
"""% ⭐ LADDER ROW 2.4b (2026-09-03) CONTROL C2c: AU_TAU_CIT_GAP was ALREADY built at PILOT 7c-i by
% fiscal_cit_history.m (the hoist that lets the financial block, now at 7c-ii, estimate AU_RKB_GAP conditional on
% production's alpha_CIT*tau_CIT_gap leg). The recursion above is kept verbatim and must reproduce it to 1e-12
% with the same NaN pattern -- the same window rule, seed and constants -- or the two files have drifted. Can be
% seen to fail: change rho_tau_CIT's source in one place. The write below then overwrites it identically.
assert(any(strcmp(dbase.name, 'AU_TAU_CIT_GAP')), 'fiscal ROW 2.4b (C2c): AU_TAU_CIT_GAP is not on the dbase -- fiscal_cit_history.m did not run at 7c-i');
c24b_h = dbase.AU_TAU_CIT_GAP.data;
assert(isequal(isfinite(c24b_h), isfinite(tCIT)) && max(abs(c24b_h(isfinite(c24b_h)) - tCIT(isfinite(c24b_h)))) < 1e-12, ...
    'fiscal ROW 2.4b (C2c): AU_TAU_CIT_GAP rebuilt here differs from the 7c-i hoist (max |diff| %.3e) -- fiscal_cit_history.m and this file disagree', ...
    max(abs(c24b_h(isfinite(c24b_h)) - tCIT(isfinite(c24b_h)))));
fprintf('fiscal ROW 2.4b (C2c): AU_TAU_CIT_GAP hoist reproduced to %.2e\\n', max(abs(c24b_h(isfinite(c24b_h)) - tCIT(isfinite(c24b_h)))));
e7names = {'AU_I_F_GAP',iF; 'AU_I_G_GAP',iG; 'AU_I_H_GAP',iH; 'AU_I_N_GAP',iN; ...
""")

# ================================================================ mining.m
MI = 'blocks/mining.m'
rep(MI, "% AU_PCOM_BAR and AU_PIBAR_US. ⭐ AU_PIBAR_US is safe to read here because run_pilot.m runs\n% `financial` BEFORE `mining` (:131 vs :140), so its history is already in dbase_updated.\n",
"""% AU_PCOM_BAR and AU_PIBAR_US. ⭐ AU_PIBAR_US is safe to read here because run_pilot.m runs
% `financial_anchors` (PILOT 4b, ladder row 2.4b's hoist) BEFORE `mining`, so its history is already in
% dbase_updated. [superseded 2026-09-03, row 2.4b] it was `financial` itself at 4b (:131 vs :140); the
% financial block now runs at 7c-ii, AFTER prices, and financial.m asserts the hoisted series equals its own.
""")
rep(MI, "    ['mining B1: AU_PIBAR_US has no finite history. run_pilot.m must run `financial` BEFORE ' ...\n     '`mining`; if that order changed, AU_PCM_F_L cannot be built here.']);\n",
"""    ['mining B1: AU_PIBAR_US has no finite history. run_pilot.m must run `financial_anchors` (the row 2.4b ' ...
     'hoist at 4b) BEFORE `mining`; if that order changed, AU_PCM_F_L cannot be built here.']);
""")

# ================================================================ prices.m (comment only)
PR = 'blocks/prices.m'
rep(PR, "% ⛔⛔ THE RUN ORDER IS WHY THIS IS HERE AND NOT IN financial.m. AU_E_L needs AU_S_GAP/AU_S_BAR\n% (financial, PILOT step 4b), AU_PCM_F_L (mining, step 5) and AU_PQ_NM_CYC (built above, step 7c).\n% financial.m is the natural home and CANNOT WORK -- at step 4b the last two are not in dbase, and\n% dyn_ols PARSES the .mod (trap 17 / run-rule 13). prices is the FIRST block where all four exist.\n",
"""% ⛔⛔ THE RUN ORDER IS WHY THIS IS HERE AND NOT IN financial.m. AU_E_L needs AU_S_GAP/AU_S_BAR
% (financial, PILOT step 4b), AU_PCM_F_L (mining, step 5) and AU_PQ_NM_CYC (built above, step 7c).
% financial.m is the natural home and CANNOT WORK -- at step 4b the last two are not in dbase, and
% dyn_ols PARSES the .mod (trap 17 / run-rule 13). prices is the FIRST block where all four exist.
% [superseded 2026-09-03, ladder row 2.4b] the financial block now runs at PILOT 7c-ii, AFTER this one, and
% AU_S_BAR reaches this block from the 4b hoist financial_anchors.m; the ordering ground above is therefore
% historical -- the pair STAYS here as the record of where it was built and measured (PHASE B, §1.-262), not
% because financial.m could not now host it.
""")

# ================================================================ dwelling.mod (comment only)
DW = 'blocks/dwelling.mod'
rep(DW, "// ⭑ AU_I_LH and AU_PI_GAP are read from the dbase: the financial block (pilot step 4b)\n// runs BEFORE this one (step 7a), and aggregate() resolves both against their live owners\n",
"""// ⭑ AU_I_LH and AU_PI_GAP are read from the dbase: the financial block (pilot step 7c-ii since
// ladder row 2.4b; [superseded] 4b) runs BEFORE this one (step 7d since row 2.3b; [superseded] 7a),
// and aggregate() resolves both against their live owners
""")

# ================================================================ run_pilot.m
RP = 'run_pilot.m'
rep(RP, "    fprintf('=== PILOT step 4b: financial / FX block (Phase A, term structure + FX) ===\\n');\n    cd(fullfile(root, 'blocks'));\n    financial;   % AFTER policy: the EH weights are derived from au_taylor_rho, which\n                 % P54 moved from the native estimate to production's lambda_i\n",
"""    % ⭐ LADDER ROW 2.4b (2026-09-03, PREREG_2_4B_UCK_TERMS_T14.md): THE ORDER CHANGED HERE. The financial
    % block's user-cost law now reads prices' AU_P_IB_L / AU_P_QNM_L (production's rp_k) and fiscal's
    % AU_TAU_CIT_GAP, so the block runs at 7c-ii, AFTER prices. Measured (prereg §0.1): of the 23 series
    % financial.m writes, blocks between 4b and 7c read exactly two (AU_PIBAR_US: mining; AU_S_BAR: prices),
    % both data-only -- hoisted to financial_anchors.m here, asserted identical in financial.m (C2a/C2b).
    % [superseded] 4b financial (AFTER policy: the EH weights are derived from au_taylor_rho, which P54
    % moved from the native estimate to production's lambda_i -- still true at 7c-ii).
    fprintf('=== PILOT step 4b: financial anchors (row 2.4b hoist: AU_PIBAR_US, AU_S_BAR; the block itself runs at 7c-ii) ===\\n');
    cd(fullfile(root, 'blocks'));
    financial_anchors;
""")
rep(RP, "    fprintf('=== PILOT step 7c: price block (Step 4, Design II, three components) ===\\n');\n    cd(fullfile(root, 'blocks'));\n    prices;\n\n    fprintf('=== PILOT step 7d: dwelling investment block (Step 4, Design II; AFTER prices since row 2.3b) ===\\n');\n",
"""    fprintf('=== PILOT step 7c: price block (Step 4, Design II, three components) ===\\n');
    cd(fullfile(root, 'blocks'));
    prices;

    fprintf('=== PILOT step 7c-i: CIT-gap history (row 2.4b hoist; fiscal.m rebuilds and asserts it at 7g) ===\\n');
    cd(fullfile(root, 'blocks'));
    fiscal_cit_history;

    fprintf('=== PILOT step 7c-ii: financial / FX block (Phase A, term structure + FX; AFTER prices since row 2.4b) ===\\n');
    cd(fullfile(root, 'blocks'));
    financial;   % AFTER policy (EH weights from au_taylor_rho) AND after prices / fiscal_cit_history (row 2.4b)

    fprintf('=== PILOT step 7d: dwelling investment block (Step 4, Design II; AFTER prices since row 2.3b) ===\\n');
""")

print('every anchor matched exactly once in', len(edits), 'files:', sorted(edits))
if APPLY:
    for p, s in edits.items(): save(p, s)
    print('APPLIED')
else:
    print('DRY RUN -- nothing written')
