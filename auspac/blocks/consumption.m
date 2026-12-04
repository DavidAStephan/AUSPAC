% AUSPAC consumption block — FIDELITY-PORTED driver (register §1.-136, rule P48).
% Successor to the estimable-pilot driver: the companion laws and host speeds are
% now PORTED from production (READ from auspac/ported/model_object.json, never typed);
% the trend drift/AR and the target constant stay natively estimated (dd-form
% objects with no production counterpart). Native speed estimates are ARCHIVED in
% the block report before overwrite. Runs with CWD = auspac/blocks/.
% RNG seeded: sur/dyn_ols are deterministic but the seed is kept so the pilot's
% reproducibility contract is unchanged.

rng(20260820, 'twister');

% ⭑⭑⭑ M3 STAGE C (2026-08-27, register §1.-178; DECISION_RULE_M3C.md): this block's companion is
% now the SHARED BELIEF CORE. It was the LAST of the six still carrying its own duplicate laws
% for the five core states, which is why STAGE B's four-sector un-collapse never reached it and
% `c` stayed the only LIVE block below 90 % (FINDINGS_M3_STAGE_B.md §7.1).
%
% ---- ARCHIVE the native estimates BEFORE anything overwrites them -------------
% Read from the tracked AUSPAC model object (the compiled record of the native
% vintage); export_auspac_model_object.m regenerates it only after the joint build.
%
% ⚠⚠⚠ THIS ARCHIVE SELF-ERASES, and P55 fixes the CONSEQUENCE rather than pretending
% otherwise (driver §5's queued one-liner; the class was found at P54). The seal cycle
% RE-EXPORTS aux/auspac_model_object.json at the END of every cycle, so from the next run
% on, `native` holds the PORTED value, not the native one. It is inert TODAY only because
% this block's two archived values happen to equal their ported ones — check the report:
% ARCHIVED au_ecm_pac_consumption +0.2006 is byte-identical to PORTED +0.2006. The moment
% they diverge it becomes a false number in a tracked artefact.
% THE HAZARD IS CLOSED TWO WAYS BELOW, and neither invents a number:
%   (1) the section header now contains the word "comparator", which check_provenance.py's
%       HEADER_RULES classifies to NOTHING — Check V compares every TAGGED value line
%       against the live value, so a classified archive line carrying a superseded number
%       would be a hard FAIL, not a note;
%   (2) the values print WITHOUT "=", so they cannot be read as a value line at all.
% ⛔ WHAT IS *NOT* FIXED, and is recorded rather than hidden: this block has no
% pac.estimate.nls call any more (the host speeds are fully ported), so there is no native
% estimate to RE-DERIVE FROM DATA the way blocks/policy.m, blocks/prices.m and
% blocks/wages.m now do. Re-deriving it means restoring an NLS run purely to produce a
% comparator, which is a behaviour change and not this rule's scope. Sized: two numbers,
% both currently coincident with their ported values.
TJ = jsondecode(fileread(fullfile('..', 'aux', 'auspac_model_object.json')));
tnat = @(nm) TJ.param(find(strcmp({TJ.param.name}, nm), 1)).value;
native = struct('au_ecm_pac_consumption', tnat('au_ecm_pac_consumption'), ...
                'au_hh_cor_pac_L1',       tnat('au_hh_cor_pac_L1'));

dbase = dseries(fullfile('..', 'data', 'dbase.mat'));
% The O-target block is written in LOGS (composite-target API constraint).
dbase.AU_HH_COR_tmp = log(dbase.AU_HH_COR);

% ---- PORT: production values READ from model_object.json (never typed) --------
PJ = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
pj0 = pprod;
pprod = auspac_income_rho_lookup(pprod);   % ROW CT (R404, register §1.-1119)

port = struct();
% ⭑⭑⭑ M3 STAGE C: the TEN companion-law coefficients that used to live in `port` are GONE from
% it. The five laws they parameterised are now the SHARED BELIEF CORE's, at the core's own bc_*
% literals -- which auspac/aux/nc_m3c_control.py verified equal to these ten, |diff| 0.00e+00,
% BEFORE the migration. They survive as the LOCAL struct `bel` because the pv chain below still
% needs the SEVEN-STATE reduced form, and that chain must NOT move (see its own comment).
bel = struct();
bel.lambda_q         = pprod('lambda_q');
bel.sigma_q          = pprod('sigma_q');
bel.a1_i             = pprod('a1_i');
bel.a2_i             = pprod('a2_i');
bel.alpha_i_belief   = pprod('alpha_i_belief');
bel.beta_u_belief    = pprod('beta_u_belief');
bel.lambda_pi_belief = pprod('lambda_pi_belief');
bel.kappa_pi_belief  = pprod('kappa_pi_belief');
bel.rho_u_gap        = pprod('rho_u_gap');
% Okun map: okun_coeff*(w_okun_m+w_okun_nm+w_okun_nmk), *100 = the visible
% fraction->percent bridge (AU_U_GAP percent, AU_Y_GAP fraction).
bel.au_okun_map      = pprod('okun_coeff') * (pprod('w_okun_m') + pprod('w_okun_nm') + pprod('w_okun_nmk')) * 100;
% companion (belief-VAR) laws still owned by THIS block
port.rho_tau_PAYG     = pprod('rho_tau_PAYG');
port.alpha_tau        = pprod('alpha_tau');
port.rho_yh_aux       = pprod('rho_yh_aux');
port.a_yh_y           = pprod('a_yh_y');
port.a_yh_u           = pprod('a_yh_u');
% ⚠ M3 STAGE C C6: `w_qn_c_sum` IS NO LONGER A AUSPAC PARAMETER. AU_YH_RATIO now carries
% production's FOUR-SECTOR split at the core's bc_w_qn_* weights (consumption.mod), so the
% collapsed sum has exactly one reader left -- the SEVEN-STATE pv chain below -- and it stays a
% LOCAL. ⭑ Keeping the pv chain on the collapsed number is DELIBERATE and is what makes this
% step single-variable on the belief side: that chain sets the LIVE weights au_c_tw_*_live, and
% moving it would change the joint model's live target as a side effect.
% ⛔ RECORDED, NOT FIXED: the pv chain therefore still collapses the combo AND still drops
% agriculture (0.9787 against the satellite's 1.0000). Its whole effect is on the four
% au_c_tw_*_live weights; it is a separate change with its own measurement.
bel.w_qn_c_sum        = pprod('w_qn_m') + pprod('w_qn_nm') + pprod('w_qn_nmk') + pprod('w_qn_dw');
% host speeds + short-run leg (§1.-136: PORTED; b2_c asserted closed below)
% ⭐ ROW SP.D4 (R223, register §1.-823): the EC speed is CALIBRATED at 0.12, no longer ported (b0_c 0.2006). AU data, PAC-consistent
% (SP.D2/D3b/D3d, §1.-818..-822): 0.04-0.14 across every spec with the COVID dummies, 0.2006 rejected in all but one; 0.12 sits inside
% most intervals and is FR-BDF's. An R214 exception (the lag and short-run legs stay ported), disclosed. The mint below runs AT this value.
calib_ec_consumption = 0.12;
port.au_hh_cor_pac_L1       = pprod('b1_c');
port.b3_c                   = pprod('b3_c');
% ⭐ R380 (register §1.-1079, the principal 2026-10-30): b3_c CALIBRATED at 0.08. The output-gap leg is not identified on AU data ex-2020-21 (IV 0.165,
% t 1.28; OLS 0.216; review_fixes_workflow_2026-10-27/tools/cons_htm_tier0.m): 0.08 and the ported value above are both inside its interval. The IV point
% itself failed D2' (evidence/rvn/: MCE permanent terms-of-trade consumption 5.1x its band; spending-shock consumption 2x FR-BDF). Disclosed.
b3c_port = port.b3_c; port.b3_c = 0.08;
fprintf('consumption R380: b3_c %.4f -> %.4f (calibrated; IV estimate 0.165 ex-2020-21)\n', b3c_port, port.b3_c);
% P52: the income OBJECT — production's own-production share of G (au_pac.mod:1640),
% the w_nm_g in ln_QN_g's law (:2435); the level base is exp(AU_YSTAR_L) - w_nm_g*AU_G.
% ROW SP.D1 (R217, §1.-816): w_nm_g is NO LONGER ported -- government spending is out of permanent income.
port.phi_fo_w_qn_m          = pprod('phi_fo') * pprod('w_qn_m');   % P63: the mining slice of the income base
% P53: the host's wage-bill leg (au_pac.mod:2134) — production's labour-income
% transmission into consumption (its target legs are composition terms, its belief
% companion holds wt_H_real_gap as a pure sink: FINDINGS_P52.md §2).
port.alpha_c_wb             = pprod('alpha_c_wb');

% ---- M6 STAGE 7 STEP G: production's LIVE c_hat income-composition tilts (au_pac.mod:2140) ----
% READ, never typed. g7map is production name -> AUSPAC name; three are VERBATIM and one is
% RENAMED, and the rename is a Check D necessity, not a style choice:
% ⛔⛔ `a_c_w` is a SUBSTRING of this block's own `alpha_c_wb`, and Dynare's OLS parser resolves
% parameter nodes with strfind (parse_ols_style_equation.m:322). THIS FILE CALLS dyn_ols, so
% shipping the production name would have handed a 2-vector to a scalar test -- the M6 STAGE 5
% crash, in the one block that still estimates. Verified collision-free against all 632
% compiled AUSPAC parameters BEFORE the edit.
g7map = {'beta_cl','beta_cl'; 'beta_ct','beta_ct'; 'beta_cp','beta_cp'; 'a_c_w','au_c_w'};
for k = 1:size(g7map,1)
    port.(g7map{k,2}) = pprod(g7map{k,1});
end
port.au_c_w = 0.1;   % ROW NW: the Tier 0 estimate on ABS household wealth, the model's own form (t 0.74, not identified; calibrated at the estimate)
port.beta_cp = port.beta_cp + pprod('a_c_w') - port.au_c_w;   % keeps the G7 reference sum; beta_cp is not in the live target (SP.E)

% ---- M6 STAGE 7 STEP G2: production's LIVE HOST cash-flow legs (au_pac.mod:2134) ----
% READ, never typed -- the phi_fo_w_qn_m idiom nine lines up.
% ⛔⛔⛔ AND THE FOLD IS FORCED BY DYNARE'S PAC GRAMMAR. Production's own expressions
% (alpha_DSR*(DSR_gap - DSR_gap(-1))/100 and alpha_c_wb*(w_sav_T/w_sav_L)*diff(...)) were written
% verbatim FIRST and the preprocessor rejected the block: "Unsupported expression in PAC
% equation" (run S7I1, 2026-08-29). The PAC additive-part parser takes each non-EC term ONLY as
% <one parameter>*<one variable> -- no parameter products, no /100, no parenthesised (A - B).
% That is the standing rule "write a difference as TWO ADDITIVE REGRESSORS SHARING ONE PARAMETER",
% and it is a PAC-host grammar constraint, not a dyn_ols one as previously recorded.
% ⭑ THE BRIDGES DO NOT DISAPPEAR, THEY MOVE HERE, and the block report prints production's inputs
% beside every folded value so the /100 stays visible to a reader.
%   au_c_dsr  = alpha_DSR/100   : DSR_gap is PERCENT on both sides, so the /100 is production's own
%   au_c_dep  = alpha_dep/100   : same
%   au_c_trwb = alpha_c_wb*w_sav_T/w_sav_L : the THIRD element of production's alpha_c_wb bracket.
%               tr_H_real_gap is FRACTION on both sides, so this one takes NO /100 -- the two unit
%               classes sit in adjacent legs and the asymmetry is production's, read not inferred.
port.au_c_dsr  = pprod('alpha_DSR') / 100;
port.au_c_dep  = pprod('alpha_dep') / 100;
port.au_c_trwb = pprod('alpha_c_wb') * pprod('w_sav_T') / pprod('w_sav_L');

% ---- P52: the income base on DATA (the identity, evaluated on the dbase) ---------
% AU_HH_YPOT = private domestic potential income, $bn. Both inputs are in dbase.mat at
% this chain position (AU_YSTAR_L is built at the data stage, blocks/supply re-asserts
% the CES on it). Needed by dyn_ols below AND by the baseline inversion's history.
% ROW N1.10: the mining slice relative to economy-wide effective labour. Both constants READ: kappa_qk_m from production, the launch value from the dbase.
port.au_ypot_qk = pprod('kappa_qk_m');
elsqmt_raw = dbase.AU_ELS_L.data - dbase.AU_QM_TREND.data;
port.au_elsqmt_launch = elsqmt_raw(find(isfinite(elsqmt_raw), 1, 'last'));
assert(isfinite(port.au_elsqmt_launch), 'ROW N1.10: no finite launch value for AU_ELS_L - AU_QM_TREND');
qrel = dbase.AU_QNM_CYC.data - port.au_ypot_qk*(elsqmt_raw - port.au_elsqmt_launch);
dbase.AU_HH_YPOT = dseries(exp(dbase.AU_YSTAR_L.data).*(1 - port.phi_fo_w_qn_m*(exp(qrel) - 1)), dbase.dates(1), 'AU_HH_YPOT');   % ROW NL4-E2d: law = history; ROW SP.D1: no G term
assert(all(dbase.AU_HH_YPOT.data(isfinite(dbase.AU_HH_YPOT.data)) > 0), ...
    'P52: the private potential-income base must be positive everywhere it is defined.');
% ROW NL4-E2d CONTROL C-D: the exact mining-slice factor against its retired linear law,
% WHOLE series (isfinite mask -- a superset of rangeOLS, defined below at :300).
n42d_lin = exp(dbase.AU_YSTAR_L.data).*(1 - port.phi_fo_w_qn_m*qrel);   % ROW SP.D1: no G term   % retired linear law: controls only, never saved
n42d_ok = isfinite(dbase.AU_HH_YPOT.data) & isfinite(n42d_lin);
assert(all(isfinite(dbase.AU_HH_YPOT.data(isfinite(qrel)))), 'consumption ROW NL4-E2d C-D: AU_HH_YPOT is not finite wherever the mining-relative factor q is defined');
assert(all(dbase.AU_HH_YPOT.data(n42d_ok) - n42d_lin(n42d_ok) <= 1e-12), 'consumption ROW NL4-E2d C-D: exact HH_YPOT exceeds its retired linear law -- e^q-1>=q is violated (a sign error)');
n42d_relwedge = abs(dbase.AU_HH_YPOT.data(n42d_ok) - n42d_lin(n42d_ok)) ./ abs(dbase.AU_HH_YPOT.data(n42d_ok));
n42d_relmax = max(n42d_relwedge);
auspac_bar(n42d_relmax > 4.104304e-03, 'consumption ROW NL4-E2d C-D arm L: max relative wedge %.4e does not exceed the T0 bar 4.104304e-03 -- the history equals the retired linear law', n42d_relmax);
fprintf('consumption ROW NL4-E2d CONTROL C-D: max relative wedge %.4e (bar 4.1043e-03), max level wedge %.4e\n', n42d_relmax, max(abs(dbase.AU_HH_YPOT.data(n42d_ok) - n42d_lin(n42d_ok))));

% ---- ⭐⭐ M6 STAGE 7 STEP L2: production's dln_c (au_pac.mod:2353), named rather than inline.
% ⛔ ABOVE THE dyn_ols CALL (run-rule 11) and BELOW the dbase load that supplies AU_HH_COR
% (run-rule 29, written after STEP L1 read a history above its own write and died on the cold
% pilot). AU_HH_COR is a DATA series from build_dbase.m, so this read is cold-safe.
l2_c   = log(dbase.AU_HH_COR.data);
l2_dc0 = [NaN; l2_c(2:end) - l2_c(1:end-1)];
% ⭐⭐⭐ M6 STAGE 8 ITEM B — THE RENT LEG, ported from production's dln_c (au_pac.mod:2353).
% UNBRIDGED: supply.mod:783 already carries the identical bracket into AU_K_DW_USE, whose
% AU_K_DW_G is unambiguously FRACTION. NO /100 (four independent lines, PREREG §2 of D3).
% ⛔ NaN-GUARDED TO 0, AND THAT IS A DESIGN DECISION, NOT A CONVENIENCE. AU_YHAT_DW_GAP is NaN
% before build_dbase.m's M5 recursion seeds at i0; adding an unguarded NaN leg would make
% AU_DLN_C NaN over that whole head and SHORTEN ITS PANEL. Control L2-C7 below asserts it did
% not. The guard is build_dbase.m's own `fin = @(x) fillmissing(x,'constant',0)` convention,
% already applied to every other leg of the same recursion.
l2_dw   = dbase.AU_YHAT_DW_GAP.data;
% ⛔ pprod, NOT pval: STEP L2 sits ABOVE this block's own dynare compile, so the live global M_
% is still the PREVIOUS model and pval would read a parameter set that does not yet contain
% these two. pprod reads auspac/ported/model_object.json -- and it is the SAME source
% data/build_dbase.m uses for its inline copy of this leg, so the two cannot diverge by
% construction. Control B-C4 below asserts the compiled AUSPAC literals match, after the compile.
l2_rent = pprod('chi_csup')*pprod('s_crent')*[NaN; l2_dw(2:end) - l2_dw(1:end-1)];
l2_rent = fillmissing(l2_rent, 'constant', 0);
l2_dc   = l2_dc0 + l2_rent;
dbase.AU_DLN_C = dseries(l2_dc, dbase.dates(1), 'AU_DLN_C');
% ⭐ CONTROL L2-C5 -- a LIVE object with data on both sides, so the `> 0` form is the right one
% (trap 29's boundary). A `== 0` control here would pass on a broken port.
l2_dcf = l2_dc(isfinite(l2_dc));
assert(~isempty(l2_dcf) && std(l2_dcf) > 1e-8, ...
    'consumption STEP L2 (C5): AU_DLN_C has no variation (std %.3e); the consumption-growth object is dead', std(l2_dcf));
% ⭐⭐⭐ CONTROL L2-C6 -- INVERTED AT ITEM B, AND THE INVERSION IS THE POINT. Until this step C6
% asserted the rent leg's ABSENCE was justified while chi_csup and s_crent stayed NON-ZERO. The
% leg is now PRESENT, so the same two values must be asserted in the same direction for the
% opposite reason: if production ever zeroes either, the term this block now carries becomes a
% leg production does NOT have, and that is a defect in the other direction.
% ⛔ A control whose justification has flipped must be REWRITTEN, not deleted -- deleting it
% would silently retire the only test of the coefficients the ported leg depends on.
assert(pprod('chi_csup') ~= 0 && pprod('s_crent') ~= 0, ...
    ['consumption STEP L2 (C6): production chi_csup or s_crent is now ZERO — the rent leg this ' ...
     'block PORTS into AU_DLN_C is a leg production no longer has, and must be removed.']);
% ⭐⭐ CONTROL L2-C7 (ITEM B, negative) -- THE PANEL MUST NOT SHORTEN. D3's control C7, written
% for a hypothesis that turned out to be WRONG, is still the right control: a rent leg that
% carries AU_YHAT_DW_GAP's NaN head into AU_DLN_C would shorten its panel, and that is a real
% defect that would otherwise surface only as a gate wall 20 minutes later.
assert(sum(isfinite(l2_dc)) == sum(isfinite(l2_dc0)), ...
    ['consumption STEP L2 (C7): the rent leg SHORTENED AU_DLN_C''s panel, %d finite obs against ' ...
     '%d before. The NaN guard is not doing its job.'], sum(isfinite(l2_dc)), sum(isfinite(l2_dc0)));
fprintf(['STEP L2 consumption: AU_DLN_C named; std %.6f over %d obs. ITEM B: production''s rent ' ...
         'leg chi_csup*s_crent = %.6f is now PORTED (sd %.6e, %.2f %% of consumption-growth sd)\n'], ...
        std(l2_dcf), numel(l2_dcf), pprod('chi_csup')*pprod('s_crent'), ...
        std(l2_rent(isfinite(l2_rent))), 100*std(l2_rent(isfinite(l2_rent)))/std(l2_dcf));

% ---- assertions: the port's premises, checked against the compiled model ------
assert(pprod('a2_i') == 0, ...
    'P48: a2_i ~= 0 — AU_I_GAP_LAG must become a target component; the omission premise died.');
assert(pprod('a_c_u') == 0, ...
    'P48: a_c_u ~= 0 — the target u leg must gain a direct piece.');
assert(pprod('b2_c') == 0, ...
    'P48: b2_c ~= 0 — the CLOSED NEGATIVE ruling has been superseded; stop and re-read the register.');
assert(pprod('rho_c_aux') == 0, ...
    'P48: rho_c_aux ~= 0 — the static-legs target shape is no longer equivalent to c_hat; stop.');
assert(abs(pprod('beta_pac') - 0.98) < 1e-12, ...
    'P48: production beta_pac moved off 0.98 — re-derive AUSPAC discount before minting.');
assert(pprod('b_HtM') == 0 && pprod('b_HtM_tr') == 0 && pprod('b_HtM_pr') == 0, ...
    'P53: a production HtM host leg is nonzero — the host port is no longer complete with alpha_c_wb alone.');
% P53 K6: the netted wage-bill object must be mean-zero on AUSPAC's own data.
wb_trend = dbase.AU_NSTAR_L.data + dbase.AU_EFF_L.data + dbase.AU_LSUP_L.data - dbase.AU_NSUP_L.data;   % ROW IG7a (register 1.-568): NSTAR + PROD_LAB
wb_raw = diff(log(dbase.AU_HH_DIR.data)); wb_net = wb_raw - diff(wb_trend);
wb_ok  = isfinite(wb_net);
% the declared level object (its history is needed by the baseline inversion)
% P57 (R3): the level is RE-CENTRED to its launch-quarter value — a constant, no economics.
wb_lvl_raw = log(dbase.AU_HH_DIR.data) - wb_trend;
wb_launch  = wb_lvl_raw(find(isfinite(wb_lvl_raw), 1, 'last'));
assert(isfinite(wb_launch), 'P57: no finite launch value for the wage-bill level');
dbase.AU_WB_L = dseries(wb_lvl_raw - wb_launch, dbase.dates(1), 'AU_WB_L');
assert(abs(dbase.AU_WB_L.data(find(isfinite(dbase.AU_WB_L.data),1,'last'))) < 1e-12, 'P57: AU_WB_L is not zero at launch after re-centring');
fprintf('P57 AU_WB_L re-centred: launch value %+.6f -> level at launch %+.3e\n', wb_launch, dbase.AU_WB_L.data(find(isfinite(dbase.AU_WB_L.data),1,'last')));
fprintf('P53 wage-bill object on dbase: mean raw %+.5f, mean NET of trend %+.5f (K6 wall 1e-3)\n', mean(wb_raw(isfinite(wb_raw))), mean(wb_net(wb_ok)));
[fe1_k0, ~] = auspac_data_end();   % SP.FE1 (register §1.-997): a full-sample construction property; under AUSPAC_DATA_END a sub-sample mean is REPORTED, not walled
assert(isfinite(fe1_k0) || abs(mean(wb_net(wb_ok))) < 1e-3, 'P53 K6: the netted wage-bill object is not mean-zero on the dbase.');
assert(pprod('a_c_y') == 1 && pprod('chi_inc_norm') == 1, ...
    'P52: production a_c_y/chi_inc_norm moved off 1 — the unit-elastic level base is no longer its log-linearisation; re-derive.');
% b_i_gap slack leg: production writes -beta_u_belief*(100*b_u_gap), b_u_gap in
% FRACTION. AUSPAC AU_U_GAP is PERCENT, so the mapped leg -beta_u_belief*AU_U_GAP is
% algebraically identical: beta_u_belief*(100*u_frac) == beta_u_belief*u_pct.

% direct target legs (production c_hat) — equation space
% a_c_i/a_c_pi are DISPLAY SPACE in au_pac.mod (x100; /100 in the equation):
direct_i  = pprod('a_c_i')  / 100;
direct_pi = pprod('a_c_pi') / 100;
% the BELIEF c_hat income combo weight: a_c_y*((1-phi_fo)*w_qn_m + w_qn_nm +
% w_qn_nmk + w_qn_dw)  [aux_consumption.mod var_c — the h-relevant object; the
% LIVE :2140 leg reads de-drifted POTENTIAL levels AUSPAC does not carry, whose
% permanent-income content lives in the dd trend AU_HH_OCOR_L — disclosed]
direct_y   = pprod('a_c_y') * ((1 - pprod('phi_fo'))*pprod('w_qn_m') + pprod('w_qn_nm') + pprod('w_qn_nmk') + pprod('w_qn_dw'));
direct_tau = pprod('a_c_PAYG');
a_c_yh     = pprod('a_c_yh');

% ---- M3 STAGE C: the SHARED BELIEF CORE's own histories, built FIRST ------------
% Each is the state's OWN PORTED LAW run on observed forcing, with a variation assert inside (a
% zero series would mint a loading of exactly zero -- Check J's class). ⚠ THIS CALL MUST COME
% BEFORE AU_YH_RATIO's history below, which reads AU_YHAT_NMK_GAP and AU_YHAT_DW_GAP under C6.
% It takes `pprod` and not `pval`, so it does not need the block compiled; the bc_* asserts that
% DO need pval stay after dynare().
dbase = belief_core_dbase(dbase, pprod);

% ---- companion-state series the dbase does not carry ---------------------------
% ⭑⭑ M3 STAGE C C6b: THE HISTORY FOLLOWS THE **LIVE** LAW, which is production's au_pac.mod:2137
% `yh_ratio_hat = rho_yh_aux*yh_ratio_hat(-1) + yhat_au(-1)*a_yh_y + u_gap(-1)*a_yh_u`, with the
% AUSPAC's AGGREGATE AU_Y_GAP standing in for yhat_au at FULL weight. That is the AU_TAU_PAYG_GAP
% precedent exactly: this state has a belief law and a live law that DIFFER (production's own
% split), the joint model runs the live one, res_AU_YH_RATIO is set to zero below, and the
% history must therefore fit the LIVE law by construction or the baseline inversion inherits the
% wedge. ⭑ The MINT does not read this series -- it reads the companion matrix (§1.-99) -- so
% the belief law's four-sector form is unaffected by this choice.
% ⚠ WEIGHT 1.0, NOT the retired w_qn_c_sum = 0.9787: production's live leg is a_yh_y*yhat_au and
% `def_yhat_au` (aux_consumption.mod:180) sums the five VA weights to exactly 1. The old 0.9787
% DROPPED AGRICULTURE, and that 2.13 % under-load is paid here.
ygap = dbase.AU_Y_GAP.data; ugap = dbase.AU_U_GAP.data;
% The satellite's own w_qn_nm is 0.6043 (aux_consumption.mod:135) = compiled w_qn_nm + w_qn_ag
% EXACTLY -- the agriculture fold. It is asserted rather than trusted because the BELIEF law in
% consumption.mod writes (bc_w_qn_nm + bc_w_qn_ag) on the strength of it.
assert(abs((pprod('w_qn_nm') + pprod('w_qn_ag')) - 0.6043) < 1e-12, ...
    ['M3C C6: w_qn_nm + w_qn_ag = %.10f, not the satellite''s 0.6043 ' ...
     '(aux_consumption.mod:135). The agriculture fold has moved; re-read it deliberately.'], ...
    pprod('w_qn_nm') + pprod('w_qn_ag'));
assert(abs(pprod('w_qn_m') + pprod('w_qn_nm') + pprod('w_qn_ag') + pprod('w_qn_nmk') ...
         + pprod('w_qn_dw') - 1) < 1e-12, ...
    'M3C C6: the five VA weights do not sum to 1 — a_yh_y would be RE-SCALED, not redistributed');
yh   = nan(size(ygap)); okg = find(isfinite(ygap) & isfinite(ugap)); yh(okg(1)) = 0;
for t = okg(1)+1:okg(end)
    yh(t) = pj0('rho_yh_aux')*yh(t-1) + pj0('a_yh_y')*ygap(t-1) + pj0('a_yh_u')*(ugap(t-1)/100);   % ROW CT (R404): the record's history
end
dbase.AU_YH_RATIO     = dseries(yh, dbase.dates(1), 'AU_YH_RATIO');
dbase.res_AU_YH_RATIO = dseries(zeros(size(yh)), dbase.dates(1), 'res_AU_YH_RATIO');
% tau gap: unobserved directly — built recursively from production's LIVE law
% (au_pac.mod:3348, rho_tau_PAYG + alpha_tau*yhat_au(-1)) on AUSPAC's Y-gap
% data, zero innovations — the same construction as AU_YH_RATIO above. This
% gives the state an honest history (WALL 6's contribution metric is
% |w*h|*std(state); a zero series would sit in Check J's 'state never moves'
% blind spot) and res_c_taupayg = 0 fits the live law exactly by construction.
% ⭐ ROW SP.F (R229, register §1.-832): [superseded: the synthetic recursion above] the history is the OBSERVED household income-tax rate
% on compensation of employees (ABS 5206 SA, data/au_household_tax_rate_q.csv, built by data/build_household_tax_rate.py), as a deviation
% from its 1995Q1+ mean. SP.F stage A: the synthetic series correlated -0.11 with it and was ~10x too smooth.
sfT = readtable(fullfile('..', '..', 'data', 'au_household_tax_rate_q.csv'), 'TextType', 'string');
sfq = string(dbase.dates.strings); sfq = sfq(:); [sfok, sfloc] = ismember(sfq, sfT.quarter);
taur = nan(size(ygap)); taur(sfok) = sfT.tau_coe(sfloc(sfok));
sfin = isfinite(taur) & (1:numel(taur))' >= find(sfq == "1995Q1", 1);
taug = taur - mean(taur(sfin));
% the law, ESTIMATED each vintage on the observed gap (R89: adopted iff |t| >= 1.96; otherwise the ported anchor stands)
sft = find(sfin & [false; isfinite(taug(1:end-1))] & [false; isfinite(ygap(1:end-1))]);
sfX = [ones(numel(sft),1) taug(sft-1) ygap(sft-1)]; sfb = sfX \ taug(sft); sfe = taug(sft) - sfX*sfb;
sfse = sqrt(diag((sfe'*sfe/(numel(sft)-3))*inv(sfX'*sfX))); sft_rho = sfb(2)/sfse(2); sft_a = sfb(3)/sfse(3);
sf_est = struct();   % ROW SP.F: adopted estimates leave `port` (they are not production's) and are set + reported as ESTIMATED below
if abs(sft_rho) >= 1.96, sf_est.rho_tau_PAYG = sfb(2); port = rmfield(port, 'rho_tau_PAYG'); end
if abs(sft_a) >= 1.96, sf_est.alpha_tau = sfb(3); port = rmfield(port, 'alpha_tau'); end
fprintf('ROW SP.F tax law on the observed gap (T %d): rho %.4f (t %.2f) %s | alpha %.4f (t %.2f) %s\n', numel(sft), sfb(2), sft_rho, ...
        ternary_str(abs(sft_rho) >= 1.96, 'ADOPTED', 'anchor kept'), sfb(3), sft_a, ternary_str(abs(sft_a) >= 1.96, 'ADOPTED', 'anchor kept'));
taug(~isfinite(taug)) = 0;
dbase.AU_TAU_PAYG_GAP = dseries(taug, dbase.dates(1), 'AU_TAU_PAYG_GAP');
sf_rho = sfb(2); if ~isfield(sf_est, 'rho_tau_PAYG'), sf_rho = port.rho_tau_PAYG; end
sf_al = sfb(3); if ~isfield(sf_est, 'alpha_tau'), sf_al = port.alpha_tau; end
sfres = [0; taug(2:end) - sf_rho*taug(1:end-1) - sf_al*ygap(1:end-1)]; sfres(~isfinite(sfres)) = 0;   % the live law: alpha on Y_GAP(t-1)
dbase.res_c_taupayg   = dseries(sfres, dbase.dates(1), 'res_c_taupayg');
% rate-belief second state
igl = [nan; dbase.AU_I_GAP.data(1:end-1)];
dbase.AU_I_GAP_LAG    = dseries(igl, dbase.dates(1), 'AU_I_GAP_LAG');

% ROW FC2a (register 1.-609): the end is the panel's LAUNCH quarter (the last observed AU_YER), DERIVED -- it was typed 2026Q1, which a vintage
% update had to hand-edit (FC2's rehearsal aborted here). At the 2026Q1 vintage it is 2026Q1, so nothing moves.
fc2a_launch = dbase.dates(find(isfinite(dbase.AU_YER.data), 1, 'last'));
rangeOLS    = dates('1995Q1'):fc2a_launch;
rangeExtVar = dates('1995Q1'):fc2a_launch;

if isfolder(sprintf('%s/+consumption', pwd())), rmdir('+consumption', 's'); end
if isfolder(sprintf('%s/consumption', pwd())), rmdir('consumption', 's'); end

dynare('consumption', 'nopreprocessoroutput', 'notime')
% P57 (R3): the re-centring constant, set once the block is compiled (a parameter must exist before set_param_value).
set_param_value('au_wb_l_launch', wb_launch);
for fn = fieldnames(port)', set_param_value(fn{1}, port.(fn{1})); end
for fn = fieldnames(sf_est)', set_param_value(fn{1}, sf_est.(fn{1})); end   % ROW SP.F: the tax law's adopted estimates

% ---- ⭑⭑⭑ M3 STAGE C: THE SHARED BELIEF CORE ------------------------------------------------
% Its coefficients are LITERALS generated from the compiled production model into
% belief_core_vals.inc, so they cannot drift; this asserts a sample of them anyway, because a
% generated file that stops being regenerated is exactly the staleness hazard AUSPAC's guards
% exist for. Same assert block as blocks/dwelling.m and blocks/prices.m.
bcsrc = belief_core_source(pprod);   % ROW BV2 (programme OB, register 1.-1238): the value make_belief_core.py EMITTED (belief_core_est.json's estimate where adopted, else the reference's)
bc_ok = abs(pval('bc_a1_i') - bcsrc('a1_i')) < 1e-12 ...
     && abs(pval('bc_beta_u_belief') - bcsrc('beta_u_belief')) < 1e-12 ...
     && abs(pval('bc_lambda_q') - bcsrc('lambda_q')) < 1e-12 ...
     && abs(pval('bc_kappa_pi_belief') - bcsrc('kappa_pi_belief')) < 1e-12 ...
     && abs(pval('bc_okun_map') - bcsrc('okun_coeff')*(bcsrc('w_okun_m')+bcsrc('w_okun_nm')+bcsrc('w_okun_nmk'))*100) < 1e-12 ...
     && abs(pval('bc_w_qn_m')   - bcsrc('w_qn_m'))   < 1e-12 ...
     && abs(pval('bc_w_qn_nm')  - bcsrc('w_qn_nm'))  < 1e-12 ...
     && abs(pval('bc_w_qn_ag')  - bcsrc('w_qn_ag'))  < 1e-12 ...
     && abs(pval('bc_w_qn_nmk') - bcsrc('w_qn_nmk')) < 1e-12 ...
     && abs(pval('bc_w_qn_dw')  - bcsrc('w_qn_dw'))  < 1e-12;
assert(bc_ok, 'belief core: a generated coefficient does not match the compiled production model — regenerate with make_belief_core.py');
% ⭑⭑⭑ [superseded 2026-09-01 by T16 / STAGE 8a] What stood here recorded a DEBT: the pv chain
% ran on a SEVEN-STATE reduced form built from `bel` rather than on the core, deliberately, so
% that the belief-side experiment stayed single-variable. ⭐ THAT PARAGRAPH NAMED ITS OWN ENDING
% CONDITION and STAGE 8a met it -- the chain is retired and AU_PV_YH carries production's own
% literal. `bel` survives only as the offline copy of ten core coefficients, still asserted EQUAL
% below because a generated file that stops being regenerated is the hazard AUSPAC's guards
% exist for -- the MATLAB half of what auspac/aux/nc_m3c_control.py's L2 leg checks.
% ROW BV2 (programme OB, register 1.-1238): `bel` is re-bound to the values make_belief_core.py emitted (bcsrc, above), so belmap compares
% the compiled core with what was generated -- belief_core_est.json's estimate where one was adopted, else the reference's.
for bvk = {'lambda_q','sigma_q','a1_i','a2_i','alpha_i_belief','beta_u_belief','lambda_pi_belief','kappa_pi_belief','rho_u_gap'}, bel.(bvk{1}) = bcsrc(bvk{1}); end
bel.au_okun_map = bcsrc('okun_coeff') * (bcsrc('w_okun_m') + bcsrc('w_okun_nm') + bcsrc('w_okun_nmk')) * 100;
belmap = {'lambda_q','bc_lambda_q'; 'sigma_q','bc_sigma_q'; 'a1_i','bc_a1_i'; 'a2_i','bc_a2_i'; ...
          'alpha_i_belief','bc_alpha_i_belief'; 'beta_u_belief','bc_beta_u_belief'; ...
          'lambda_pi_belief','bc_lambda_pi_belief'; 'kappa_pi_belief','bc_kappa_pi_belief'; ...
          'rho_u_gap','bc_rho_u_gap'; 'au_okun_map','bc_okun_map'};
for k = 1:size(belmap,1)
    assert(abs(bel.(belmap{k,1}) - pval(belmap{k,2})) < 1e-12, ...
        ['M3C: the pv chain''s `bel.%s` (%.16g) has drifted from the shared core''s `%s` (%.16g). ' ...
         'They are the SAME production coefficient by two routes and must never differ.'], ...
        belmap{k,1}, bel.(belmap{k,1}), belmap{k,2}, pval(belmap{k,2}));
end
% (the core's dbase histories are built ABOVE, before AU_YH_RATIO's, which reads two of them.)

% Target: constant estimated, income elasticity imposed at 1 (in the .mod).
dbase = dyn_ols(dbase, {'AU_HH_OCOR_TARGET', 'AU_HH_OCOR_L'}, {'AU_HH_OCOR_TARGET'}, {}, {{'au_consumption_tar_const'}}, rangeOLS);
% ROW NL4-E2d CONTROL C-D (Delta-const): the OLD au_consumption_tar_const, read as a LITERAL
% from simulation/estimation/consumption/parameter-values.inc AT APPLY TIME by apply_NL4E2d.py
% (a second estimation to recover it live is not available to that script -- see its report).
n42d_const_old = -0.532168635487207;
n42d_const_new = pval('au_consumption_tar_const');
n42d_dconst = n42d_const_new - n42d_const_old;
% CONSTRUCTION FIX (register 1.-654, disclosed): the first two pilots compared a DIFFERENCE of constants against an outside
% computation and missed by 2.5e-5 on sample handling. The control now tests the property DIRECTLY: au_hh_ypot is imposed (=1)
% and only the constant is estimated, so the OLS constant is EXACTLY mean(y_t - log YPOT_exact(t-1)) over dyn_ols's finite sample.
assert(ismember('AU_HH_COR_tmp', dbase.name), 'consumption ROW NL4-E2d C-D: the OLS dependent AU_HH_COR_tmp is not in dbase');
n42d_iS = find(dbase.dates == rangeOLS(1)); n42d_iE = find(dbase.dates == rangeOLS(end));
n42d_t = ((n42d_iS+1):n42d_iE)';   % dyn_ols drops the first quarter of rangeOLS (measured: this sample reproduces the record's constant to 1e-9)
n42d_y = dbase.AU_HH_COR_tmp.data(n42d_t); n42d_x = pval('au_hh_ypot')*log(dbase.AU_HH_YPOT.data(n42d_t-1));
n42d_ok2 = isfinite(n42d_y) & isfinite(n42d_x);
n42d_chat = mean(n42d_y(n42d_ok2) - n42d_x(n42d_ok2));
n42d_expect = mean(log(n42d_lin(n42d_t(n42d_ok2)-1)) - log(dbase.AU_HH_YPOT.data(n42d_t(n42d_ok2)-1)));   % the Delta-const disclosure
assert(abs(n42d_const_new - n42d_chat) < 1e-10, 'consumption ROW NL4-E2d C-D: the estimated constant %.12f is not the OLS on the EXACT history (%.12f)', n42d_const_new, n42d_chat);
fprintf('consumption ROW NL4-E2d CONTROL C-D (Delta-const): new %.10f - old %.10f = %.8f; expected on the same sample %.8f (T0 printout 0.00312088, a different window)\n', n42d_const_new, n42d_const_old, n42d_dconst, n42d_expect);

% Trend drift/persistence: the ONLY companion equation still estimated — the
% I(1) trend is a dd-form object with no production counterpart. The gap-state
% SUR of the pilot is GONE: those laws are PORTED (§1.-136).
sur(dbase, {'au_hh_ocor_drift', 'au_hh_ocor_ar_L1'}, ...
    {'AU_HH_OCOR_L'}, 'AU_HH_OCOR_L', true, rangeExtVar);

% ---- ⭐⭐⭐ T16 / STAGE 8a: THE SEVEN-STATE pv CHAIN IS RETIRED ------------------------------
% What stood here was a HAND-MADE 7-state reduced form over x = [YH Y U I ILAG PI TAU] (a
% P48-era object that was NOT the belief core), collapsing production's pv_yh into three
% parameters. consumption.mod's AU_PV_YH now carries production's own 15-leg literal instead.
% ⛔ THE CHAIN WAS NOT MERELY COARSE, IT WAS MEASURABLY WRONG. Compared against production in
% its OWN convention and with Check B's own unit bridges (research/model_build/dd_twin_port/t16_2026-09-01/):
%     b_yhat_nm +46.4 %, b_i_gap +41.1 %, b_pi_au_gap +41.1 %, b_u_gap -37.3 %,
%     and ELEVEN states invisible to it = 13.8 % of the PV weight mass.
% It also used wpv = (1-b)e'(I-bF)^-1 with NO trailing F -- the t-dated PV where production's
% literal is (t-1)-dated. On the own-AR leg the two differ by EXACTLY 1/rho_yh_aux = 1.2759984688
% (ten digits), which is what identifies that as a CONVENTION gap and not an arithmetic error.
% ⭑ The last reader of `bel.w_qn_c_sum` = 0.9787 -- the collapsed weight that DROPS AGRICULTURE,
% disclosed at :78 and at consumption.mod's C6 note -- goes with it. Nothing reads it now.

% ---- ⭐ CONTROL C-T16a — THE IDENTITY THE WHOLE PORT RESTS ON, ASSERTED AGAINST PRODUCTION.
% Production's live c_hat income block is
%     yh_ratio_hat(-1)*a_c_yh + a_c_yh*a_c_pv*(pv_yh(-1) - yh_ratio_hat(-1))
% which collapses to EXACTLY pv_yh(-1) -- at unit weight -- IF AND ONLY IF a_c_yh = a_c_pv = 1.
% AU_PV_YH enters AU_HH_TARGET_tmp at weight 1.0 on that ground alone, so if either parameter
% ever moves in production AUSPAC's target silently stops being production's. This aborts.
assert(abs(pprod('a_c_yh') - 1) < 1e-12 && abs(pprod('a_c_pv') - 1) < 1e-12, ...
    ['C-T16a: production a_c_yh = %.16g, a_c_pv = %.16g -- STAGE 8a wires AU_PV_YH at unit ' ...
     'weight because their product collapses c_hat''s income block to pv_yh(-1) EXACTLY. ' ...
     'With either off 1 AUSPAC''s live target is no longer production''s and the literal ' ...
     'must be re-derived.'], pprod('a_c_yh'), pprod('a_c_pv'));

% ---- ⭐⭐ CONTROL C-T16b — RE-DERIVE PRODUCTION'S LITERAL FROM ITS BELIEF VAR, EVERY BUILD.
% The thirteen coefficients in consumption.mod are hand-typed literals. A hand-typed literal that
% silently drifts from the compiled model is this repository's DOMINANT failure mode, so the
% derivation is re-run here rather than trusted: build the belief companion's reduced form F from
% the COMPILED production parameters and form w' = (1-beta) e_yh' (I - beta F)^-1 F. Every written
% coefficient must reproduce to 1e-11.
% ⚠⚠ THE pi_m ROW IS REQUIRED AND THE FIRST DRAFT OF THIS CONTROL OMITTED IT — the control
% FIRED on its author, in the block check, before any battery was spent. The reasoning that
% failed was: "pi_m is a REFUSED leg, so its row cannot matter." That confuses a state's role as
% a REGRESSOR of pv_yh with its role as a LAW in the companion. b_s_gap and b_s_gap_lag are both
% WRITTEN legs and their ONLY route into pv_yh is var_pi_m's ERPT term
% b_pm_s_belief*(s_gap(-1) - s_gap_lag(-1)); with the row absent both derive EXACTLY 0 and the
% assert reported |d| = 2.46e-04 on b_s_gap_lag. Its two inputs live ONLY in aux_consumption.mod
% and are already carried as the bc_* satellite reads asserted above.
% ⭑ THE piQ ROW IS LEFT AT ZERO, AND THAT IS MEASURED RATHER THAN ASSUMED: piQ is fed by nothing
% but itself, so its own AR moves only its own (refused) weight. Dropping the row changes all
% THIRTEEN written legs by 0.000e+00 exactly, and moves the piQ weight -2.0016e-07 -> -3.8530e-08.
% rho_piQ has no AUSPAC carrier because the core does not emit piQ (belief_core_decl.inc, DATA).
pv_S = {'b_yhat_nm','b_g_gap','b_s_gap','b_s_gap_lag','b_q_m_gap','b_yhat_nmk_gap', ...
        'b_yhat_dw_gap','b_i_gap','b_i_gap_lag','b_pi_au_gap','b_u_gap','b_yhat_us', ...
        'piQ_dev','pi_m_dev','dln_pcom','pibar_dev','yh_ratio_hat'};
pvix = containers.Map(pv_S, num2cell(1:numel(pv_S)));
np = numel(pv_S); pvA0 = eye(np); pvA1 = zeros(np);
pv_w_nm = pprod('w_qn_nm') + pprod('w_qn_ag');   % production's var_yh uses the SATELLITE w_qn_nm
% ⭑ THAT CHOICE IS NOT FREE AND IT IS NOT ASSUMED: the same computation with the compiled
% w_qn_nm = 0.5830 instead misses the literal by 1.27e-03 (2.66 %), so this control DISCRIMINATES
% the convention rather than inheriting it.
pvA1(pvix('b_yhat_nm'),  [pvix('b_yhat_nm') pvix('b_i_gap') pvix('b_pi_au_gap') pvix('b_yhat_us') pvix('b_g_gap')]) = ...
    [pprod('lambda_q'), -pprod('sigma_q'), pprod('sigma_q'), pprod('delta'), pprod('phi_g_belief')];
pvA1(pvix('b_g_gap'),     pvix('b_g_gap'))     = pprod('rho_g_belief');
pvA1(pvix('b_s_gap'),     pvix('b_s_gap'))     = pprod('rho_s_belief');
pvA1(pvix('b_s_gap_lag'), pvix('b_s_gap'))     = 1;
pvA1(pvix('b_q_m_gap'),  [pvix('b_q_m_gap') pvix('dln_pcom') pvix('b_yhat_us')]) = ...
    [pprod('rho_qm_belief'), pprod('psi_qm'), pprod('psi_qm_wd_belief')];
pvA1(pvix('b_yhat_nmk_gap'), [pvix('b_yhat_nmk_gap') pvix('b_yhat_us') pvix('b_yhat_nm')]) = ...
    [pprod('rho_nmk'), pprod('beta_nmk_xed'), pprod('beta_nmk_c')];
pvA1(pvix('b_yhat_dw_gap'), pvix('b_yhat_dw_gap')) = pprod('rho_dw');
pvA1(pvix('b_i_gap'), [pvix('b_i_gap') pvix('b_i_gap_lag') pvix('b_pi_au_gap')]) = ...
    [pprod('a1_i'), pprod('a2_i'), pprod('alpha_i_belief')];
pvA0(pvix('b_i_gap'), pvix('b_u_gap')) = pprod('beta_u_belief')*100;   % production's own *100
pvA1(pvix('b_i_gap_lag'), pvix('b_i_gap')) = 1;
pvA1(pvix('b_pi_au_gap'), [pvix('b_pi_au_gap') pvix('b_q_m_gap') pvix('b_yhat_nm') ...
                           pvix('b_yhat_nmk_gap') pvix('b_yhat_dw_gap') pvix('piQ_dev') ...
                           pvix('pi_m_dev') pvix('pibar_dev') pvix('dln_pcom')]) = ...
    [pprod('lambda_pi_belief'), pprod('kappa_pi_belief')*pprod('w_qn_m'), ...
     pprod('kappa_pi_belief')*pv_w_nm, pprod('kappa_pi_belief')*pprod('w_qn_nmk'), ...
     pprod('kappa_pi_belief')*pprod('w_qn_dw'), pprod('alpha_pc_belief'), ...
     pprod('beta_pc_m_belief'), -(pprod('alpha_pc_belief')+pprod('beta_pc_m_belief')), ...
     pprod('gamma_oil_belief')];
pvA1(pvix('b_u_gap'), pvix('b_u_gap')) = pprod('rho_u_gap');
pvA0(pvix('b_u_gap'), [pvix('b_q_m_gap') pvix('b_yhat_nm') pvix('b_yhat_nmk_gap')]) = ...
    -pprod('okun_coeff')*[pprod('w_okun_m'), pprod('w_okun_nm'), pprod('w_okun_nmk')];
pvA1(pvix('b_yhat_us'), pvix('b_yhat_us')) = pprod('lambda_q_us_belief');
pvA1(pvix('dln_pcom'),  pvix('dln_pcom'))  = pprod('rho_pcom');
pvA1(pvix('pibar_dev'), pvix('pibar_dev')) = pprod('lambda_pibar');
% pi_m_dev's LAW -- var_pi_m, aux_consumption.mod:216. REQUIRED: it is the only path from
% b_s_gap / b_s_gap_lag into pv_yh (see the note above). Read from the block's own bc_* satellite
% parameters, which the bc_ok assert above already ties to production.
pvA1(pvix('pi_m_dev'), [pvix('pi_m_dev') pvix('b_s_gap') pvix('b_s_gap_lag')]) = ...
    [pval('bc_rho_pm'), pval('bc_b_pm_s_belief'), -pval('bc_b_pm_s_belief')];
% piQ_dev's row stays ZERO -- measured, not assumed: see the note above (0.000e+00 on all 13).
pvE  = zeros(1,np); pvE(pvix('yh_ratio_hat')) = 1;
pvA1(pvix('yh_ratio_hat'), [pvix('yh_ratio_hat') pvix('b_q_m_gap') pvix('b_yhat_nm') ...
                            pvix('b_yhat_nmk_gap') pvix('b_yhat_dw_gap') pvix('b_u_gap')]) = ...
    [pprod('rho_yh_aux'), pprod('a_yh_y')*pprod('w_qn_m'), pprod('a_yh_y')*pv_w_nm, ...
     pprod('a_yh_y')*pprod('w_qn_nmk'), pprod('a_yh_y')*pprod('w_qn_dw'), pprod('a_yh_u')];
pvF  = pvA0 \ pvA1;
pvW  = (1 - pprod('beta_c')) * (pvE / (eye(np) - pprod('beta_c')*pvF)) * pvF;
pv_written = { 'yh_ratio_hat',  +0.569638212343 ; 'b_yhat_nm',      +0.000000000000 ; ...
               'b_u_gap',       -0.000000000000 ; 'b_yhat_dw_gap',  +0.000000000000 ; ...
               'b_q_m_gap',     +0.000000000000 ; 'b_yhat_us',      +0.000000000000 ; ...
               'b_yhat_nmk_gap',+0.000000000000 ; 'b_g_gap',        +0.000000000000 ; ...
               'b_i_gap',       -0.000000000000 ; 'b_pi_au_gap',    +0.000000000000 ; ...
               'b_s_gap_lag',   -0.000000000000 ; 'b_s_gap',        +0.000000000000 ; ...
               'dln_pcom',      +0.000000000000 };
for k = 1:size(pv_written,1)
    d = pvW(pvix(pv_written{k,1})) - pv_written{k,2};
    assert(abs(d) < 1e-11, ...
        ['C-T16b: consumption.mod''s AU_PV_YH leg on %s is %.12f but production''s belief VAR ' ...
         'derives %.12f (|d| = %.3e). The hand-typed literal has drifted from the compiled ' ...
         'model -- re-derive it, do not adjust the tolerance.'], ...
        pv_written{k,1}, pv_written{k,2}, pvW(pvix(pv_written{k,1})), d);
end
fprintf('C-T16b: all 13 written AU_PV_YH coefficients re-derived from the compiled belief VAR, max |d| = %.2e\n', ...
    max(abs(cellfun(@(nm,v) pvW(pvix(nm)) - v, pv_written(:,1), pv_written(:,2)))));

% ---- ⭐⭐⭐ T16 / STAGE 8a: AU_PV_YH's HISTORY. A new endogenous variable needs a dbase series,
% and this one was found the hard way: the T16A battery aborted in calibrateresiduals with
% "dseries::extract: Variable AU_PV_YH is not a member of o!" on BOTH the PF and the equivalence
% legs. Every ported state carries a history built in its own block; this is that build.
% ⭑ IT REUSES pv_written AND THE .mod's OWN BRIDGES, deliberately. Re-typing the thirteen
% coefficients here would create a SECOND copy that could drift from consumption.mod silently --
% the exact hazard C-T16b exists to stop one file up. The bridge column is the same visible
% /100 and *100 the equation carries, and CONTROL C-T16e below re-reads them OUT OF THE .mod
% rather than trusting this table.
pv_hist = { 'yh_ratio_hat',  'AU_YH_RATIO',     1      ; ...
            'b_yhat_nm',     'AU_BS_YHAT_NM',      1      ; ...   % ROW B2: the eleven b_* slots read AU_BS_*
            'b_u_gap',       'AU_BS_U_GAP',        1/100  ; ...   % auspac PERCENT / prod FRACTION
            'b_yhat_dw_gap', 'AU_BS_YHAT_DW_GAP',  1      ; ...
            'b_q_m_gap',     'AU_BS_QM_GAP',       1      ; ...
            'b_yhat_us',     'AU_BS_YHAT_US',      1/100  ; ...   % auspac PERCENT / prod FRACTION
            'b_yhat_nmk_gap','AU_BS_YHAT_NMK_GAP', 1      ; ...
            'b_g_gap',       'AU_BS_G_GAP',        1      ; ...
            'b_i_gap',       'AU_BS_I_GAP',        1      ; ...
            'b_pi_au_gap',   'AU_BS_PI_GAP',       1      ; ...
            'b_s_gap_lag',   'AU_BS_S_GAP_LAG',    1/100  ; ...   % auspac PERCENT / prod FRACTION
            'b_s_gap',       'AU_BS_S_GAP',        1/100  ; ...   % auspac PERCENT / prod FRACTION
            'dln_pcom',      'AU_DPCOM',        100    };      % auspac FRACTION / prod PERCENT
assert(size(pv_hist,1) == size(pv_written,1), ...
    'C-T16e: the AU_PV_YH history map has %d legs and the validated literal has %d.', ...
    size(pv_hist,1), size(pv_written,1));
% ---- ⭐⭐⭐ ROW B2 (register §1.-392): the AU_BS_* HISTORIES, set HERE because AU_PV_YH's history (next
% lines) now reads them. ZERO -- the certificate's own construction: production's certified IRFs are
% state-space recursions from zero (make_shock_csvs.m:94-96, every b_* at its SS 0), and AUSPAC's scored
% objects are IRF DIFFERENCES, so a belief history enters only through the baseline's nonlinearity; ROW B2's
% dry-run probe measured that sensitivity (ROW_B2.md). calibrateresiduals then solves each res_bs_* so the
% states stay on their zero history, and the forward baseline zeroes every res_*.
% ⭐⭐⭐ ROW SP.N2 (R351/R352, register §1.-1042/-1043; PREREG_SP_NK.md; SCOPE_SP_N2_BELIEF_STATES.md candidate B; doctrine R272 -- HISTORY = ACTUAL DATA): THE BELIEF STATES' HISTORY IS THE DATA HISTORY OF THE GAP EACH IS A BELIEF
% ABOUT. [superseded 2026-10-27, row SP.N2] the ZERO paragraph above (R31/R34: a certificate-style start, the scored legs being IRF DIFFERENCES; it never considered the LAUNCH, where AU_BS_*(launch) enters the Q1 PV literals and
% decays by the companion). Insulation is a property of the FORWARD law (what the companion reads), and the history does not touch it: no equation, coefficient, bridge or read of the companion changes (P2: the generated
% belief_state_*.inc and the joint's AU_BS_*/AU_PV_* lines are byte-identical). The 9 counterparts are the live gaps below (the b2_history_probe.m:27-28 map); the two lag states are exact lags; AU_BS_G_GAP STAYS ZERO -- its
% counterpart AU_G_GAP is the frozen state (M5/CLOSED, auspac/aux/frozen_states_pin.txt), which this row does not reopen. The NaN pattern is kept (never filled). calibrateresiduals then solves res_bs_* = state minus law
% (the companion's innovations on data) and the forward baseline zeroes every res_*. AUSPAC_N2_BS=0 keeps the ZERO fill (control C0: AU_PV_YH/I/I_UIP equal the record, Tier 0 2.8e-17).
n2_on = ~strcmp(getenv('AUSPAC_N2_BS'), '0');
n2_map = {'AU_BS_YHAT_NM',       'AU_YHAT_NM',       'fraction'; ...
          'AU_BS_S_GAP',         'AU_S_GAP',         'percent'; ...
          'AU_BS_QM_GAP',        'AU_QM_GAP',        'fraction'; ...
          'AU_BS_YHAT_NMK_GAP',  'AU_YHAT_NMK_GAP',  'fraction'; ...
          'AU_BS_YHAT_DW_GAP',   'AU_YHAT_DW_GAP',   'fraction'; ...
          'AU_BS_I_GAP',         'AU_I_GAP',         'percent'; ...
          'AU_BS_PI_GAP',        'AU_PI_GAP',        'percent'; ...
          'AU_BS_U_GAP',         'AU_U_GAP',         'percent'; ...
          'AU_BS_YHAT_US',       'AU_YHAT_US',       'percent'};   % belief state, live counterpart, declared unit class (belief_state_decl.inc's class column)
bs_names = belief_state_arrival('', 'belief_state_decl.inc');   % names only, from the DECLARATION file
n2_h = struct();
for k = 1:numel(bs_names)
    assert(~ismember(bs_names{k}, dbase.name), 'ROW B2: %s already has a dbase series', bs_names{k});
    n2_h.(bs_names{k}) = zeros(dbase.nobs, 1);
end
if n2_on
    n2_decl = fileread('belief_state_decl.inc');
    assert(all(ismember(n2_map(:,1), bs_names)), 'ROW SP.N2: a mapped belief state is not one of the 12 declared AU_BS_* names');
    for k = 1:size(n2_map, 1)
        n2_b = n2_map{k,1}; n2_c = n2_map{k,2}; n2_u = n2_map{k,3};
        assert(ismember(n2_c, dbase.name), 'ROW SP.N2: the live counterpart %s of %s is not on the dbase', n2_c, n2_b);
        n2_t = regexp(n2_decl, ['(?m)^' n2_b '\s*//\s*\S+\s+(\w+)'], 'tokens', 'once');
        assert(~isempty(n2_t) && strcmp(n2_t{1}, n2_u), 'ROW SP.N2: %s is declared class %s in belief_state_decl.inc, the map says %s', n2_b, strjoin(n2_t, ''), n2_u);
        n2_x = dbase.(n2_c).data; n2_s = std(n2_x(isfinite(n2_x)));
        % the unit-class guard (a 100x bridge error is the seam that bites): a FRACTION gap is log points (sd of order 0.001-0.05), a PERCENT gap is of order 0.1-20
        if strcmp(n2_u, 'fraction'), assert(n2_s > 1e-4 && n2_s < 0.1, 'ROW SP.N2: %s (fraction) has sd %.6f -- a unit-class error?', n2_c, n2_s);
        else,                        assert(n2_s > 0.05 && n2_s < 100, 'ROW SP.N2: %s (percent) has sd %.6f -- a unit-class error?', n2_c, n2_s); end
        n2_h.(n2_b) = n2_x;
    end
    n2_h.AU_BS_S_GAP_LAG = [NaN; n2_h.AU_BS_S_GAP(1:end-1)];
    n2_h.AU_BS_I_GAP_LAG = [NaN; n2_h.AU_BS_I_GAP(1:end-1)];
end
for k = 1:numel(bs_names)
    dbase.(bs_names{k}) = dseries(n2_h.(bs_names{k}), dbase.dates(1), bs_names{k});
end
if n2_on
    % ⭐ CONTROL SP.N2-P1 (offline mirror: tools/sp_n2_tier0.py variant B; re-run on the FINAL dbase in financial.m): the nine states are EXACTLY their counterparts (isequaln), the lags exact, G zero.
    for k = 1:size(n2_map, 1)
        assert(isequaln(dbase.(n2_map{k,1}).data, dbase.(n2_map{k,2}).data), 'ROW SP.N2 (P1): %s is not identical to %s', n2_map{k,1}, n2_map{k,2});
    end
    assert(isequaln(dbase.AU_BS_S_GAP_LAG.data, [NaN; dbase.AU_BS_S_GAP.data(1:end-1)]) && isequaln(dbase.AU_BS_I_GAP_LAG.data, [NaN; dbase.AU_BS_I_GAP.data(1:end-1)]), 'ROW SP.N2 (P1): a lag state is not the exact lag');
    assert(~any(dbase.AU_BS_G_GAP.data), 'ROW SP.N2 (P1): AU_BS_G_GAP is not zero (M5/CLOSED freeze)');
    n2_la = find(isfinite(dbase.AU_BS_U_GAP.data), 1, 'last');
    fprintf('ROW SP.N2: %d AU_BS_* histories = their live counterparts'' dbase histories, 2 exact lags, AU_BS_G_GAP zero (M5/CLOSED) (%s..%s); launch %s: YHAT_NM %+.5f S_GAP %+.3f I_GAP %+.4f PI_GAP %+.4f U_GAP %+.4f YHAT_US %+.4f QM %+.5f NMK %+.5f DW %+.5f -- before AU_PV_YH''s history reads them\n', ...
            numel(bs_names), char(dbase.dates(1)), char(dbase.dates(end)), char(dbase.dates(n2_la)), dbase.AU_BS_YHAT_NM.data(n2_la), dbase.AU_BS_S_GAP.data(n2_la), dbase.AU_BS_I_GAP.data(n2_la), dbase.AU_BS_PI_GAP.data(n2_la), ...
            dbase.AU_BS_U_GAP.data(n2_la), dbase.AU_BS_YHAT_US.data(n2_la), dbase.AU_BS_QM_GAP.data(n2_la), dbase.AU_BS_YHAT_NMK_GAP.data(n2_la), dbase.AU_BS_YHAT_DW_GAP.data(n2_la));
else
    fprintf('ROW B2: %d AU_BS_* histories set to ZERO on dbase (%s..%s), before AU_PV_YH''s history reads them (AUSPAC_N2_BS=0)\n', ...
            numel(bs_names), char(dbase.dates(1)), char(dbase.dates(end)));
end
pv_data = zeros(size(dbase.AU_YH_RATIO.data));
for k = 1:size(pv_hist,1)
    kk = strcmp(pv_written(:,1), pv_hist{k,1});
    assert(any(kk), 'C-T16e: history leg %s is not one of the validated coefficients.', pv_hist{k,1});
    xk = dbase.(pv_hist{k,2}).data;
    pv_data = pv_data + pv_written{kk,2} * pv_hist{k,3} * [NaN; xk(1:end-1)];
end
dbase.AU_PV_YH = dseries(pv_data, dbase.dates(1), 'AU_PV_YH');
% ⭐ CONTROL SP.N2-P1c (R352): the belief histories change VALUES, never the history's SUPPORT -- the AU_PV_YH NaN pattern (first-finite date, no filling) equals the pattern the zero belief states give.
n2_pv0 = zeros(size(dbase.AU_YH_RATIO.data));
for k = 1:size(pv_hist,1)
    kk = strcmp(pv_written(:,1), pv_hist{k,1}); xk = dbase.(pv_hist{k,2}).data;
    if strncmp(pv_hist{k,2}, 'AU_BS_', 6), xk = zeros(size(xk)); end
    n2_pv0 = n2_pv0 + pv_written{kk,2} * pv_hist{k,3} * [NaN; xk(1:end-1)];
end
assert(isequal(isfinite(n2_pv0), isfinite(pv_data)), 'ROW SP.N2 (P1c): the AU_PV_YH NaN pattern differs from the zero-belief pattern -- a belief counterpart is NaN where the record was finite');
fprintf('consumption ROW SP.N2 (P1c): AU_PV_YH finite from %s, %d finite quarters, same support as the zero-belief history\n', char(dbase.dates(find(isfinite(pv_data), 1))), nnz(isfinite(pv_data)));

% ---- ⭐⭐ CONTROL C-T16e: THE HISTORY AND THE EQUATION MUST BE THE SAME OBJECT.
% Parse consumption.mod's AU_PV_YH equation and check, leg by leg, that the coefficient and the
% bridge used to build the history are the ones the model will actually run. Two copies of a
% thirteen-term literal is precisely how a history silently stops describing its own equation --
% and a wrong history does not abort, it just makes calibrateresiduals hand the solver a
% residual that absorbs the difference. This is the control that can see that.
% ⚠ trap 56: patterns built by CONCATENATION, never sprintf.
pv_mod  = fileread('consumption.mod');
pv_eqn  = regexp(pv_mod, ['\[name=''AU_PV_YH''\]\s*AU_PV_YH\s*=(.*?);'], 'tokens', 'once');
assert(~isempty(pv_eqn), 'C-T16e: could not locate the AU_PV_YH equation in consumption.mod.');
pv_eqn = regexprep(pv_eqn{1}, '\s+', '');
for k = 1:size(pv_hist,1)
    kk   = strcmp(pv_written(:,1), pv_hist{k,1});
    cf   = pv_written{kk,2};
    vnm  = pv_hist{k,2};
    br   = pv_hist{k,3};
    if br == 1,        frag = [vnm '(-1)'];
    elseif br == 1/100, frag = ['(' vnm '(-1)/100)'];
    else,               frag = ['(100*' vnm '(-1))'];
    end
    num  = sprintf('%.12f', abs(cf));
    want = [num '*' frag];
    assert(contains(pv_eqn, want), ...
        ['C-T16e: consumption.mod''s AU_PV_YH equation does not contain the term `%s` that this ' ...
         'history build assumes. The dbase series and the equation have DIVERGED -- fix whichever ' ...
         'is wrong, do not relax the test.'], want);
end
fprintf('C-T16e: AU_PV_YH history built from the SAME 13 coefficients and bridges the .mod runs\n');

% combined target-leg weights: the DIRECT production c_hat legs alone. The pv share is GONE from
% every one of them -- AU_PV_YH carries it as a state now.
set_param_value('au_c_tw_i_live',   direct_i);
set_param_value('au_c_tw_pi_live',  direct_pi);

% ---- ⭑⭑⭑ BELIEF target weights: production's COMPANION var_c, PORTED, no pv chain.
% The companion has NO pv collapse -- that is the LIVE form's construction -- so the belief
% weights are the DIRECT legs alone. a_c_i/a_c_pi are DISPLAY SPACE in au_pac.mod (x100), and
% direct_i/direct_pi already carry the /100, which is why they equal the companion's own
% -0.011455847255369929 / +0.011455847255369929 (aux_consumption.mod:96-97) exactly.
set_param_value('au_c_tw_i',   direct_i);
set_param_value('au_c_tw_pi',  direct_pi);
set_param_value('au_c_tw_yh',  a_c_yh);            % 1.0, NOT a_c_yh*wpv(iYH) = 0.0862
% ⭐ ROW SP.F (R229): the belief weight is the AFTER-TAX scale (labour income taxed; SP.F stage A: host -1.12, long run -0.72, never rejecting
% -0.70), not production's a_c_PAYG; the live target reads its PV through au_c_pvtax.
% ⭐ v2 (R230, §1.-834): the BELIEF weight equals the live PV loading, so the expectation forecasts the SAME present-value term the target
% carries (FR-BDF: an expectation of the PV). v1 put -0.70 on the belief target and a tax rise RAISED consumption (§1.-833).
% ⭐⭐ ROW TX1 (2026-11-14; research/model_build/programmes/close_out_2026-11-13/specs/ROW_TX1.md): THE SEPARATE PRESENT-VALUE TAX TERM RETIRES. Since row CT (R404)
% the target's income leg is disposable income, so the gap reached the target four times (payable leg of AU_YH_DIS_REP through AU_YH_RATIO and AU_PV_YH,
% the after-tax labour leg, the transfers leg, and this direct PV term): a long-run loading of -1.44 against about -0.70. The after-tax scale sf_k = -0.70
% now sits ONCE, in the payable leg of AU_YH_DIS_REP: au_dis_tax = sf_k - (w_l/sum w)*au_alpha_wth_payg (fiscal.m derives and asserts it, and asserts
% that this line's sf_k is the value it used). au_c_pvtax and au_c_tw_tau stay DECLARED at 0 (R229, R230, R373 reopened): the live target keeps
% `+au_c_pvtax*AU_TAU_PAYG_GAP` at weight 0, and the belief target and its fifth component (pe_c_tau) are gone from consumption.mod.
% [superseded 2026-11-14, row TX1] the lines below set au_c_pvtax = au_c_tw_tau = sf_k*sf_w (R229 stage A: host -1.12, long run -0.72, never rejecting -0.70).
sf_k = -0.70;   % ROW TX1: still the AFTER-TAX scale; now carried by au_dis_tax in fiscal.m (the payable leg of AU_YH_DIS_REP)
% [superseded 2026-11-14, row TX1] % ⭐ R373 (register §1.-1066): the live target reads the gap at t, so the PV weight is the present value FROM tau_t, (1-beta)/(1-beta*rho) -- one rho fewer
% [superseded 2026-11-14, row TX1] % than R229's PV from tau_(t-1), (1-beta)*rho/(1-beta*rho). The belief weight stays equal to it (R230).
% [superseded 2026-11-14, row TX1] sf_w = (1 - pprod('beta_c')) / (1 - pprod('beta_c')*pval('rho_tau_PAYG'));   % the PV of the gap's belief AR, from the current quarter
% [superseded 2026-11-14, row TX1] set_param_value('au_c_pvtax', sf_k * sf_w);  set_param_value('au_c_tw_tau', sf_k * sf_w);   (asserts: R373 PV weight, < 0, belief == live)
set_param_value('au_c_pvtax', 0);
set_param_value('au_c_tw_tau', 0);
assert(pval('au_c_pvtax') == 0, 'ROW TX1: au_c_pvtax must be 0 -- the separate present-value tax term is retired (the after-tax scale lives in au_dis_tax, fiscal.m).');
assert(pval('au_c_tw_tau') == 0, 'ROW TX1: au_c_tw_tau must be 0 -- belief component 5 is retired.');
fprintf('ROW TX1: after-tax scale %.2f now carried by au_dis_tax (fiscal.m); au_c_pvtax = au_c_tw_tau = %g (retired)\n', sf_k, pval('au_c_pvtax'));
% Self-asserting: the belief legs must equal production's COMPANION values, not its live ones.
assert(abs(pval('au_c_tw_yh') - 1.0) < 1e-12, ...
    'M2/c: the belief yh weight must be the companion a_c_yh = 1.0, not the live/PV 0.0862');
assert(abs(pval('au_c_tw_i')  - pprod('a_c_i')/100)  < 1e-15 && ...
       abs(pval('au_c_tw_pi') - pprod('a_c_pi')/100) < 1e-15, ...
    'M2/c: belief rate/inflation weights must be production display-space a_c_i,a_c_pi over 100');
% ⚠ a_c_y = 0 and a_c_u = 0 in the COMPANION, so those legs are GONE from the belief target.
% direct_y is retained ONLY to size the disclosure in the report below; it is not wired.
assert(pprod('a_c_u') == 0, 'M2/c: a_c_u came alive in the compiled model -- port it.');
% ⛔ au_c_tw_y_live IS RETIRED WITH THE CHAIN (T16 / STAGE 8a). It was a_c_yh*wpv(iY), the pv
% share the 7-state form put on b_yhat_nm; AU_PV_YH now loads that state at production's own
% +0.000000000000 and the collapsed weight has no meaning. The M5 STEP E judgement call about
% WHICH series it should multiply is resolved rather than re-argued -- production's literal names
% its own states.
% ---- ⭐ CONTROL C-T16d: the two surviving *_live weights now hold the DIRECT legs alone, so they
% must EQUAL their belief twins. Production's live c_hat and its companion var_c load a_c_i and
% a_c_pi identically (aux_consumption.mod:96-97), so any inequality means one of the two sides
% stopped being production's.
assert(abs(pval('au_c_tw_i_live')  - pval('au_c_tw_i'))  < 1e-15 && ...
       abs(pval('au_c_tw_pi_live') - pval('au_c_tw_pi')) < 1e-15, ...
    ['C-T16d: after STAGE 8a the live and belief rate/inflation target weights must coincide ' ...
     '(both are the DIRECT c_hat legs a_c_i/100, a_c_pi/100); got live %.16g/%.16g vs belief ' ...
     '%.16g/%.16g.'], pval('au_c_tw_i_live'), pval('au_c_tw_pi_live'), ...
     pval('au_c_tw_i'), pval('au_c_tw_pi'));
% ⛔ au_c_tw_y / au_c_tw_u are RETIRED with the belief legs they carried (companion
% a_c_y = a_c_u = 0). A declared-but-unread parameter is what Check N S3 exists to catch.

% ---- ⭑⭑⭑ M6 STAGE 7 STEP G: the four income-composition tilts, LIVE TARGET ONLY -------------
% ⛔⛔ The BELIEF target does NOT gain them and must not. Production's own Zimic split:
% yh_inc_agg is HOST-ONLY, aux_consumption.mod:108-118 carries wt_H_real_gap as a pure SINK, the
% frozen literal h_pac_c_var_wt_H_real_gap_lag_1 is EXACTLY 0, and archive/aux/
% zero_loaded_verdicts.txt records the seam as EXPECTED. Re-minting the companion with these
% states would DIVERGE from production and Check B would only say so after the fact.
% ⭐⭐⭐ DOCUMENTED NEGATIVE-CONTROL SWITCH (M6 STAGE 7, 2026-08-29). Setting the environment
% variable AUSPAC_S7G_OFF zeroes STEP G's four income-composition tilts and leaves EVERYTHING
% else -- including the STEP G3/G4 100x repairs in fiscal -- exactly as it is. It exists because
% the 100x repair did NOT restore the TIER-1 walls that STEP G broke, and the only way to
% attribute the break is to switch the four legs off WITHOUT reverting the rest.
% ⛔ The C1/C3 controls are skipped when it is set, and the block report says so, so a probe run
% can never be mistaken for a landed one.
% AUSPAC_S7G_OFF = "1" or "all" zeroes all four; otherwise a comma-separated list of AUSPAC
% parameter names to zero, so one leg can be attributed at a time.
g7_env = getenv('AUSPAC_S7G_OFF');
g7_off = ~isempty(g7_env);
g7_zero = {};
if g7_off
    if any(strcmpi(g7_env, {'1','all','true'}))
        g7_zero = g7map(:,2)';
    else
        g7_zero = strtrim(strsplit(g7_env, ','));
    end
    assert(all(ismember(g7_zero, g7map(:,2)')), ...
        'AUSPAC_S7G_OFF names a parameter that is not one of the four STEP G tilts.');
end
% ⛔⛔⛔ MEASURED REFUSAL (M6 STAGE 7 STEP G, 2026-08-29): beta_ct IS WIRED AT ZERO.
% ⭐ THE ATTRIBUTION IS PER-LEG AND IT WAS MEASURED, NOT REASONED. Four pilot probes, each with
% ONE tilt live and the other three zeroed (AUSPAC_S7G_OFF above), against PARITY 1:
%     beta_cl ONLY  -> TIER 1 STRUCTURAL PASS, consumption peak  -1.089 % @Q15
%     beta_cp ONLY  -> TIER 1 STRUCTURAL PASS, consumption peak  -0.666 % @Q14
%     au_c_w  ONLY  -> TIER 1 STRUCTURAL PASS, consumption peak  -0.678 % @Q14
%     beta_ct ONLY  -> ⛔ TIER 1 MISS, consumption peak -27.64 % @Q60 AND STILL GROWING, and
%                        tot_parking's NO-SHOCK BASELINE STOPS SOLVING AT ANY PROBE HORIZON.
% THREE OF THE FOUR LAND CLEANLY. THE FOURTH IS EXPLOSIVE AND TAKES THE STEP DOWN WITH IT.
%
% [superseded 2026-09-04, §1.-312 R3-P]: the MECHANISM paragraph immediately below (through the
% line ending "...reach household income") was REFUTED at §1.-253 -- the 2026-08-29 explosion is
% the per-leg probe's OWN DESIGN (zeroing three tilts left the aggregate AU_YH_INC_AGG loading at
% -0.2735 vs production's -1), not the fiscal-rule loop this paragraph describes. The VERDICT
% (beta_ct stays refused at zero) is unaffected and stands on §1.-246's full-battery numbers
% (+10 TIER 1 sign misses, TOTALGAP 99->102, INSIDE 12->9); it is now carried forward as a
% MEASURED OMISSION under PROVISIONAL RULING R3-P (register §1.-312; Check X S4:beta_ct EXPECTED)
% rather than an unmeasured renormalisation. Kept below as the historical record of the ORIGINAL
% (refuted) reasoning -- see auspac_structure_pin.txt:150 for the current adjudication.
% MECHANISM: beta_ct is the only tilt whose state closes a loop back through the FISCAL RULE.
% AU_TR_H_REAL_GAP (fiscal.mod [H10]) reads
%     (1 - rho_tr)*alpha_tr_tauG*(AU_TAU_G_GAP - AU_TAU_G_RES)/au_tau_G_ss
% and au_tau_G_ss = 0.065, a 15.4x AMPLIFIER on the debt-stabilising tax gap; AU_TAU_G_GAP is
% driven by AU_B_G, which reads consumption and GDP. So beta_ct closes
%     consumption -> b_H/b_G -> tau_G -> transfers -> consumption.
% Production carries the same loop and is stable in it; AUSPAC is not, and the difference is
% AUSPAC's SUBSTITUTES on the other side of c_hat -- the collapsed 7-state pv chain in place of
% production's pv_yh, and the estimated dd-trend AU_HH_OCOR_L in place of the de-drifted
% potential ln_QN_cyc. ⭐ STEP E's own note predicted this row would be the one that bites:
% "its tau_G leg is what makes fiscal consolidation reach household income".
%
% ⛔ NOT TUNED. Retuning beta_ct to whatever the walls tolerate is tuning to a scoreboard, ruled
% against at P67D, and G5 forbids re-estimation. The leg is written OUT at zero -- trap 11's
% "write the zero OUT when both objects exist" -- so the equation keeps production's SHAPE and
% the refusal is visible in the .mod rather than hidden by an absent term.
% ⚖ RAISED FOR THE PRINCIPAL AS G24. It is the first row in this programme refused because the
% AUSPAC'S SURROUNDING STRUCTURE cannot carry production's own coefficient, as opposed to a missing
% state or a closed ruling.
g7_refused = {'beta_ct'};
% ⭐⭐⭐ S1.2 / G24 RETRY SWITCH (2026-09-01; register §1.-245, prereg
% research/model_build/dd_twin_port/g10_2026-09-01/PREREG_S1_2_BETA_CT_RETRY.md). AUSPAC_S7G_RETRY_BETA_CT=1 LIFTS the
% refusal for ONE probe run, wiring beta_ct at production's own value. It mirrors AUSPAC_S7G_OFF
% and it is ADDITIVE: unset -- every ordinary run, every battery, every commit -- beta_ct stays
% refused at 0 and every control below keeps its current meaning.
% ⛔ WHY A SWITCH RATHER THAN AN EDIT. The refusal IS the landed configuration. A probe switch has
% NOTHING TO REVERT, so there is no window in which a bad configuration exists on disk -- the
% §A.3 stopping rule made unnecessary rather than merely obeyed.
% ⚠ WHAT IS BEING RETRIED AND WHY IT MAY STILL FAIL: auspac_structure_pin.txt names TWO substitutes
% on the other side of c_hat. STAGE 8a retired ONE (the 7-state pv collapse -> the AU_PV_YH
% literal). The OTHER -- the estimated dd-trend AU_HH_OCOR_L standing in for de-drifted potential
% ln_QN_cyc -- is UNTOUCHED. The precondition is HALF met, and a measured, attributed refusal is a
% perfectly good result (§1.-201's precedent).
g7_retry_ct = ismember(lower(strtrim(getenv('AUSPAC_S7G_RETRY_BETA_CT'))), {'1','yes','true','on'});
% ⭐⭐⭐ THE THIRD SWITCH — THE HISTORICAL PER-LEG CONFIGURATION, AUTHORISED BY NAME (2026-09-01,
% register §1.-253/§1.-255). AUSPAC_S7G_G24_PERLEG=1 reproduces the 2026-08-29 probe EXACTLY:
% beta_ct LIVE at production's value with the OTHER THREE TILTS ZEROED.
%
% ⛔⛔ WHY IT EXISTS AS ITS OWN SWITCH RATHER THAN AS A COMBINATION. The obvious way to run this
% is `AUSPAC_S7G_RETRY_BETA_CT=1 AUSPAC_S7G_OFF="beta_cl,beta_cp,au_c_w"`, and the assert below
% FORBIDS it. §1.-253 tried exactly that, and DID NOT WEAKEN THE ASSERT to get the number --
% relaxing a safety assert to obtain a result already predicted is the move §G forbids. The
% assert's stated reason ("uninterpretable") is nonetheless TOO STRONG for this ONE combination:
% beta_ct live with the other three zeroed is perfectly interpretable, and its interpretation is
% that the aggregate AU_YH_INC_AGG loading is -beta_ct = -0.273476 against production's -1.
% ⇒ THE CURE IS A NAMED PURPOSE, NOT A DEFEATED GUARD. The assert stays exactly as it is; this
% switch declares the configuration it authorises, so a reader sees an INTENDED probe rather than
% two flags that happened to combine.
%
% ⚠ WHAT IT IS FOR. §1.-253 settled the G24 confound's CAUSE by arithmetic -- beta_cl + beta_ct +
% beta_cp + a_c_w = 1.000000000000000 EXACTLY, so the per-leg loading is -0.273476 today, bit-
% identical to 2026-08-29, and those are PRODUCTION's values that STAGE 8a cannot have touched.
% What that does NOT establish is whether the CONSEQUENCE still follows: STAGE 8a could have
% changed AUSPAC's SENSITIVITY to the same broken loading. THIS SWITCH IS HOW THAT IS TESTED.
% ⛔ PROBE ONLY. Unset -- every ordinary run, every battery, every commit -- nothing changes.
g7_g24_perleg = ismember(lower(strtrim(getenv('AUSPAC_S7G_G24_PERLEG'))), {'1','yes','true','on'});
if g7_g24_perleg
    assert(~g7_retry_ct && ~g7_off, ...
        ['AUSPAC_S7G_G24_PERLEG is self-contained and must not be combined with ' ...
         'AUSPAC_S7G_RETRY_BETA_CT or AUSPAC_S7G_OFF -- it sets both sides itself.']);
    g7_refused = {};                                   % beta_ct LIVE at production's value
    g7_zero    = {'beta_cl','beta_cp','au_c_w'};       % the other three ZEROED
    fprintf(['\n⚠⚠⚠ G24 PER-LEG PROBE ACTIVE (AUSPAC_S7G_G24_PERLEG): beta_ct is LIVE at ' ...
             'production''s value\n    and the other three tilts are ZEROED. This is the ' ...
             '2026-08-29 configuration, reproduced.\n    ⛔ THE ADDING-UP RESTRICTION IS ' ...
             'DELIBERATELY BROKEN: the four tilts sum to beta_ct = %.6f,\n    so the aggregate ' ...
             'AU_YH_INC_AGG loading is %.6f against production''s -1.000000.\n    PROBE, not a ' ...
             'landed configuration. Register §1.-253/§1.-255.\n\n'], ...
             pprod('beta_ct'), -pprod('beta_ct'));
end
if g7_retry_ct
    assert(~g7_off, ['AUSPAC_S7G_RETRY_BETA_CT and AUSPAC_S7G_OFF are mutually exclusive: one ' ...
                     'lifts the refusal and the other zeroes tilts, and combining them makes the ' ...
                     'resulting configuration uninterpretable.']);
    g7_refused = {};
    fprintf(['\n⚠⚠⚠ G24 RETRY ACTIVE (AUSPAC_S7G_RETRY_BETA_CT): beta_ct is wired at ' ...
             'PRODUCTION''S value, not refused.\n    PROBE, not a landed configuration. Prereg: ' ...
             'research/model_build/dd_twin_port/g10_2026-09-01/PREREG_S1_2_BETA_CT_RETRY.md\n\n']);
end
for k = 1:size(g7map,1)
    if ismember(g7map{k,2}, g7_zero) || ismember(g7map{k,2}, g7_refused)
        set_param_value(g7map{k,2}, 0);
    else
        set_param_value(g7map{k,2}, port.(g7map{k,2}));
    end
end
if g7_off
    fprintf('⚠⚠ STEP G NEGATIVE CONTROL ACTIVE (AUSPAC_S7G_OFF=%s): ZEROED %s. PROBE, not a landed configuration.\n', ...
            g7_env, strjoin(g7_zero, ' '));
end
% ⭐ CONTROL C1 -- THE ADDING-UP RESTRICTION. beta_cl + beta_ct + beta_cp + a_c_w = 1 EXACTLY in
% the compiled production model (measured: 1 - sum = 0.0, bit-exact), so the four legs are a pure
% COMPOSITION TILT and the aggregate loading on yh_inc_agg is EXACTLY -1. This control fails on a
% RESTRICTION OF PRODUCTION'S CALIBRATION, not on a threshold -- the structural kind trap 26
% demands after STEP F's C3 tripped on rounding. ⛔ The STEP G driver said the sum was 0.9800.
g7_sum = pval('beta_cl') + pval('beta_ct') + pval('beta_cp') + pval('au_c_w');
g7_sw = [pprod('w_sav_L'), pprod('w_sav_T'), pprod('w_sav_P')];
g7_sw = g7_sw / sum(g7_sw);
% ⭐ COMPUTED FROM PRODUCTION, NOT FROM THE LIVE PARAMETERS, so the probe switch cannot leave it
% undefined. The FIRST version of this control put g7_sw/g7_net INSIDE the `if ~g7_off` guard and
% the negative-control run died on an undefined variable AFTER the block had already rewritten
% its artefacts -- and the stale pilot_gate/monetary_irf reports then read as a clean PASS.
% Rule 2 caught it on the mtime. A control that cannot survive its own probe is not a control.
g7_net = [pprod('beta_cl') - g7_sw(1), pprod('beta_ct') - g7_sw(2), ...
          pprod('beta_cp') - g7_sw(3), pprod('a_c_w')];
% ⭐ C1 IS NOW TWO ASSERTIONS, AND THE SPLIT IS THE REFUSAL MADE MECHANICAL.
% C1a is a fact about PRODUCTION and is unconditional: the four propensities sum to 1 EXACTLY.
g7_prodsum = pprod('beta_cl') + pprod('beta_ct') + pprod('beta_cp') + pprod('a_c_w');
fprintf('STEP G C1a production adding-up: sum = %.16f  (1 - sum = %+.3e)\n', g7_prodsum, 1 - g7_prodsum);
assert(abs(g7_prodsum - 1) < 1e-12, ...
    ['STEP G C1a: production''s four c_hat income-composition propensities sum to %.16f, not 1. ' ...
     'They are an ADDING-UP RESTRICTION (the P1/F3 recomposition is a TILT, not a level change). ' ...
     'A sum off 1 means a coefficient was misread or production has moved.'], g7_prodsum);
if ~g7_off
% C1b is a fact about the AUSPAC and it ENCODES THE REFUSAL: the wired subset must sum to exactly
% 1 - beta_ct, so the aggregate loading on AU_YH_INC_AGG is -0.726524 rather than production's -1.
% ⇒ AUSPAC's c_hat is NOT a pure composition tilt any more: a COMMON move in all four income
% gaps now shifts the target by -0.2735 x the common move, where production's shifts it by 0.
% That is the DISCLOSED cost of the refusal and it is asserted rather than described.
if g7_g24_perleg
% ⭐⭐⭐ CONTROL C1d -- THE PER-LEG PROBE'S OWN ADDING-UP CONTROL (2026-09-01, §1.-255).
% ⛔ THE PROBE IS NOT EXEMPTED FROM C1b; IT GETS ITS OWN CONTROL, WHICH IS A DIFFERENT AND
% STRICTER THING. C1b encodes the LANDED refusal (sum = 1 - beta_ct) and C1c encodes the RETRY
% (sum = 1). Neither describes this configuration, whose whole point is that the adding-up
% restriction is BROKEN ON PURPOSE -- so it asserts exactly that, rather than being waived.
% ⚠ THIS CONTROL FIRED ON ITS OWN FIRST RUN, and that is why it is here: the first version of
% AUSPAC_S7G_G24_PERLEG set the parameters and left C1b in force, which correctly ABORTED the
% pilot with "beta_ct is the REFUSED leg and must be wired at exactly zero." The guard was right;
% the switch was incomplete. Recorded rather than quietly fixed.
% ⚠ TARGETS RE-DERIVED FROM THE COMPILED PRODUCTION MODEL (pprod), never typed.
fprintf(['STEP G C1d G24 PER-LEG: beta_cl %.16f + beta_ct %.16f (LIVE) + beta_cp %.16f + au_c_w %.16f\n' ...
         '                       = %.16f   (target beta_ct = %.16f ; aggregate AU_YH_INC_AGG loading %.16f)\n'], ...
        pval('beta_cl'), pval('beta_ct'), pval('beta_cp'), pval('au_c_w'), g7_sum, pprod('beta_ct'), -g7_sum);
assert(abs(pval('beta_ct') - pprod('beta_ct')) < 1e-12, ...
    'STEP G C1d: the per-leg probe must wire beta_ct at PRODUCTION''s value %.16f, not %.16f.', ...
    pprod('beta_ct'), pval('beta_ct'));
assert(pval('beta_cl') == 0 && pval('beta_cp') == 0 && pval('au_c_w') == 0, ...
    'STEP G C1d: the per-leg probe must zero the OTHER THREE tilts exactly.');
assert(abs(g7_sum - pprod('beta_ct')) < 1e-12, ...
    ['STEP G C1d: under the per-leg probe the four tilts must sum to beta_ct = %.16f (they sum ' ...
     'to %.16f). The BROKEN adding-up restriction IS the configuration under test: the aggregate ' ...
     'AU_YH_INC_AGG loading is %.16f against production''s -1.'], ...
    pprod('beta_ct'), g7_sum, -g7_sum);
elseif g7_retry_ct
% ⭐ CONTROL C1c -- THE RETRY'S ADDING-UP CONTROL. It REPLACES C1b for the duration of the probe,
% and only C1b, because C1b is the one control that ENCODES the refusal C1c is lifting; C3 and
% everything below stay in force. Under the retry AUSPAC's four tilts must satisfy PRODUCTION'S
% OWN restriction exactly -- they sum to 1, so the aggregate loading on AU_YH_INC_AGG is exactly
% -1 rather than -0.726524.
% ⚠ BOTH TARGETS ARE RE-DERIVED FROM THE COMPILED PRODUCTION MODEL (pprod), never typed, so they
% cannot go stale if production moves (§A.4: a control that re-derives beats one asserting a typed
% value). Demonstrated to FAIL on a 1e-9 perturbation of the wired beta_ct.
fprintf(['STEP G C1c G24 RETRY: beta_cl %.16f + beta_ct %.16f (RETRIED) + beta_cp %.16f + au_c_w %.16f\n' ...
         '                      = %.16f   (production target 1.0 ; aggregate AU_YH_INC_AGG loading %.16f)\n'], ...
        pval('beta_cl'), pval('beta_ct'), pval('beta_cp'), pval('au_c_w'), g7_sum, -g7_sum);
assert(abs(pval('beta_ct') - pprod('beta_ct')) < 1e-12, ...
    'STEP G C1c: the retry must wire beta_ct at PRODUCTION''s value %.16f, not %.16f.', ...
    pprod('beta_ct'), pval('beta_ct'));
assert(abs(g7_sum - 1) < 1e-12, ...
    ['STEP G C1c: under the G24 retry AUSPAC''s four c_hat tilts must satisfy production''s ' ...
     'adding-up restriction EXACTLY (sum = 1); they sum to %.16f (1 - sum = %+.3e). The retry is ' ...
     'only meaningful if the composition tilt is restored in full.'], g7_sum, 1 - g7_sum);
else
fprintf(['STEP G C1b auspac wired: beta_cl %.16f + beta_ct %.16f (REFUSED) + beta_cp %.16f + au_c_w %.16f\n' ...
         '                       = %.16f   (target 1 - beta_ct = %.16f)\n'], ...
        pval('beta_cl'), pval('beta_ct'), pval('beta_cp'), pval('au_c_w'), g7_sum, 1 - pprod('beta_ct'));
assert(pval('beta_ct') == 0, 'STEP G: beta_ct is the REFUSED leg and must be wired at exactly zero.');
assert(abs(g7_sum - (1 - pprod('beta_ct'))) < 1e-12, ...
    ['STEP G C1b: AUSPAC''s wired tilts sum to %.16f, not 1 - beta_ct = %.16f. The refusal of ' ...
     'beta_ct is the ONLY licensed departure from the adding-up restriction.'], ...
    g7_sum, 1 - pprod('beta_ct'));
end
% ⭐ CONTROL C3 -- THE TILT. Net loadings against the NORMALISED w_sav income shares. Fails
% structurally if any share or propensity is misread; the sign pattern is the economics (the
% labour MPC sits BELOW the labour income share, so a wage-led income mix tilts the target DOWN).
fprintf(['STEP G C3 net tilts: wt %+.9f  (tr - tr_fisc) %+.9f  prop %+.9f  wealth %+.9f\n'], g7_net);
% ⚠⚠ C3's TWO ASSERTS ENCODE THE **LANDED** CONFIGURATION -- the pre-registered net tilts, and
% the fact that the three non-refused tilts are wired NON-ZERO. Under AUSPAC_S7G_G24_PERLEG both
% are FALSE BY CONSTRUCTION (the probe zeroes those three on purpose), so they are SKIPPED for the
% probe and C1d above carries the probe's own, stricter obligations instead.
% ⛔ THE SKIP IS ANNOUNCED, NEVER SILENT (§1.-56, and §1.-252's whole lesson): a control that
% quietly stops applying is indistinguishable from one that passes. ⭐ AND THE SKIP IS NARROW --
% every OTHER control in this file stays in force under the probe, exactly as it does under
% AUSPAC_S7G_OFF. ⚠ BOTH of these fired on the probe's first two runs and BOTH were RIGHT TO:
% the switch was incomplete, not the guards. Recorded rather than quietly fixed.
if g7_g24_perleg
    fprintf(['STEP G C3: the two LANDED-configuration asserts are SKIPPED under ' ...
             'AUSPAC_S7G_G24_PERLEG\n           (pre-registered net tilts; non-zero wired ' ...
             'tilts) -- both are false BY CONSTRUCTION under\n           a probe that zeroes ' ...
             'three tilts. C1d above is the probe''s own control. PROBE ONLY.\n']);
else
assert(max(abs(g7_net - [-0.244553, +0.143188, -0.017967, +0.119332])) < 1e-6, ...
    'STEP G C3: the net composition tilts are not the pre-registered values.');
assert(all([pval('beta_cl') pval('beta_cp') pval('au_c_w')] ~= 0), ...
    'STEP G: a WIRED income-composition tilt is EXACTLY zero -- the port did not land. (beta_ct is the refused leg and is zero BY DESIGN; see the g7_refused note.)');
end
end   % ~g7_off

% ---- ⭐⭐⭐ M6 STAGE 7 STEP G2: THE THREE LIVE HOST CASH-FLOW LEGS (au_pac.mod:2134) ----------
% ⭐⭐⭐ PER-LEG SWITCH FROM THE START, and it exists BECAUSE OF STEP G. STEP G wired four
% verbatim production coefficients at once; three passed every wall and beta_ct alone drove
% consumption to -27.64 % @Q60. Four per-leg probes attributed it in ten minutes; the two full
% batteries that preceded them attributed nothing. ⛔ THE LESSON IS NOT "beta_ct IS BAD" -- it is
% that a FAITHFUL PORT OF PRODUCTION'S OWN COEFFICIENT CAN BE EXPLOSIVE IN THE AUSPAC, because what
% differs is AUSPAC's SUBSTITUTES on the other side of the equation, and only a per-leg probe
% says which leg. G2 wires THREE legs, so it has exactly that shape and gets the same instrument
% BEFORE it is needed rather than after.
% AUSPAC_S7G2_OFF = "1"/"all" zeroes all three; otherwise a comma-separated list of AUSPAC
% parameter names, so one leg can be attributed at a time. It leaves EVERYTHING else -- STEP G's
% tilts included -- exactly as it is.
% ⛔ D1/D3 are computed OUTSIDE this switch (rule 19: a control that cannot survive its own probe
% is not a control); only the LANDED-configuration assertion is skipped, and the report says so.
g8off_env = getenv('AUSPAC_S7G2_OFF');
g8_off    = ~isempty(g8off_env);
g8_zero   = {};
g8names   = {'au_c_dsr', 'au_c_dep', 'au_c_trwb'};
% ⭐ ROW CF0 (programme A3, audit 3 finding 12; ruling R448; research/model_build/programmes/close_out_2026-11-13/evidence/a3/cl_consumption_t0.txt): the
% debt-service and deposit-income legs are IMPOSED 0. Production's loadings were impact values it marked insignificant; in this host's own frame on
% AUSPAC's history both are unidentified and wrong-signed (debt service +0.004 per pp, t +1.0; deposits -0.002, t -0.2; ex-2020-21), as in the two
% earlier reads, and no reference model carries either leg AS A SEPARATE TERM IN THE CONSUMPTION EQUATION [corrected 2026-11-30: ECB-MC (DE_HH_B_IRN), ECB-BASE and
% FR-BDF do carry rate-dependent household net interest inside the income consumption targets; AUSPACs income has no such leg (row GI)]. The legs stay written in the host: remove a name from g8_imp0 to switch it back on.
% ⭐ ROW TW0 (ruling R457, the principal 2026-11-19; research/model_build/programmes/close_out_2026-11-13/evidence/a3/hh/stage2/HH_SR_T0.txt): the
% transfers leg is IMPOSED 0 as well. Its loading was the reference's wage-bill loading times an income ratio, never estimated; in this host's own
% frame, ex-2020-21, the estimate is -0.022 (OLS t -2.9, Newey-West t -4.3) and the imposed +0.0309 is rejected (t -6.9): significant with the
% opposite sign, so by row CF0's rule it is zero and disclosed.
g8_imp0   = {'au_c_dsr', 'au_c_dep', 'au_c_trwb'};
if g8_off
    if any(strcmpi(g8off_env, {'1','all','true'}))
        g8_zero = g8names;
    else
        g8_zero = strtrim(strsplit(g8off_env, ','));
    end
    assert(all(ismember(g8_zero, g8names)), ...
        'AUSPAC_S7G2_OFF names a parameter that is not one of the three STEP G2 host legs.');
end
% ⭐ CONTROL D1 -- SIGN AND SIZE, AND THE SIGNS ARE THE ECONOMICS. Mortgage debt-service is a
% drag on consumption and deposit interest income is an offset, so alpha_DSR < 0 < alpha_dep is a
% STRUCTURAL claim about production's calibration, not a threshold (trap 26). Read from the
% compiled production object, computed OUTSIDE the switch.
% ⭑ Asserted on PRODUCTION's own values, before the /100 fold, so the test is about the
% economics and not about an arithmetic step this file performs.
assert(pprod('alpha_DSR') < 0 && pprod('alpha_dep') > 0, ...
    'STEP G2 D1: the cash-flow signs are not (alpha_DSR < 0 < alpha_dep) -- read %+.6g / %+.6g.', ...
    pprod('alpha_DSR'), pprod('alpha_dep'));
assert(abs(pprod('alpha_DSR')) > 1e-6 && abs(pprod('alpha_dep')) > 1e-6, ...
    'STEP G2 D1: a cash-flow coefficient is numerically dead -- this would be a Check J case, not a port.');
% ⭑ AND THE FOLD MUST PRESERVE THE SIGN AND THE FACTOR. A /100 that silently became a /1 or a
% sign flip in the fold is exactly the 100x class this programme has hit eight times.
assert(abs(port.au_c_dsr - pprod('alpha_DSR')/100) < 1e-18 && ...
       abs(port.au_c_dep - pprod('alpha_dep')/100) < 1e-18, ...
    'STEP G2 D1: a folded cash-flow coefficient is not production''s value over 100.');
% ⭐ CONTROL D3 -- THE TRANSFERS WEIGHT, AND IT PINS THE FOLD TO fiscal.mod's TWO PARAMETERS.
% The fold could otherwise drift from au_w_sav_t / au_w_sav_l, which live in a different block
% file; asserting BOTH inputs against production catches that divergence HERE.
assert(abs(pprod('w_sav_T') - 0.154) < 1e-15 && abs(pprod('w_sav_L') - 0.896) < 1e-15, ...
    'STEP G2 D3: production w_sav_T/w_sav_L moved off (0.154, 0.896) -- fiscal.mod holds those literals too.');
assert(abs(port.au_c_trwb - 0.18*0.154/0.896) < 1e-15, ...
    'STEP G2 D3: the folded transfers weight is not alpha_c_wb*w_sav_T/w_sav_L.');
assert(abs(port.alpha_c_wb - 0.18) < 1e-15, ...
    'STEP G2 D3: alpha_c_wb is no longer 0.18 -- the new bracket element must not re-scale the wage-bill leg.');
% ⛔ AND alpha_c_wb ITSELF MUST STILL BE SET SEPARATELY. The folded au_c_trwb carries the same
% 0.18; if a future edit re-pointed the wage-bill leg at the fold, the transfers weight would
% silently multiply it. These are two legs sharing one production coefficient, not one leg.
assert(~isequal(port.au_c_trwb, port.alpha_c_wb), ...
    'STEP G2 D3: au_c_trwb equals alpha_c_wb -- the w_sav_T/w_sav_L factor was lost in the fold.');
% ⭐⭐⭐ CONTROL D4 -- THE TWO-ENCODING CONTROL (rule 18). STEP G4 lost a whole battery because six
% factors left fiscal.mod and stayed in fiscal.m: the .mod and this script are TWO ENCODINGS OF
% ONE EQUATION SET. This block does not replicate the host numerically, so the equivalent duty is
% that the three legs cannot leave the .mod without this file failing.
g8_src = fileread('consumption.mod');
g8_need = {'au_c_dsr *AU_DSR_GAP           - au_c_dsr *AU_DSR_GAP(-1)', ...
           'au_c_dep *AU_DEP_INC_GAP       - au_c_dep *AU_DEP_INC_GAP(-1)', ...
           'au_c_trwb*AU_TR_H_REAL_GAP(-1) - au_c_trwb*AU_TR_H_REAL_GAP(-2)'};
for k = 1:numel(g8_need)
    assert(count(g8_src, g8_need{k}) == 1, ...
        ['STEP G2 D4: consumption.mod does not carry EXACTLY ONE copy of the host leg `%s`. ' ...
         'The .mod and this file are two encodings of one equation set.'], g8_need{k});
end
% ⛔ AND THE DIFFERENCES MUST STAY EXPLICIT, MEASURED ON THE HOST EQUATION'S CODE ALONE.
% §1.-73's pac_host_probe records that a SECOND diff() in a PAC host crashes the preprocessor;
% this host already carries two, so the three new legs had to be written out longhand. ⛔ The
% count MUST exclude comment lines -- consumption.mod says "diff(" twenty times, eighteen of
% them while explaining why the legs are not written that way, and a naive whole-file count
% fires on its own documentation.
g8_host = extractBetween(g8_src, "[name='AU_CONSUMPTION_PAC']", '+ res_AU_HH_COR;');
assert(numel(g8_host) == 1, 'STEP G2 D4: the host equation is not uniquely delimited in consumption.mod.');
g8_hl   = splitlines(g8_host{1});
g8_code = strjoin(g8_hl(~startsWith(strtrim(g8_hl), '//')), newline);
% ⚠ MEASURED, NOT ASSUMED: the count is THREE, not two -- the LHS `diff(log(AU_HH_COR))` is
% itself a diff() and the standing note that "the host already carries two" forgot it. Three
% compile today, so the hazard is not a hard ceiling of two; the three new legs are written
% longhand because PRODUCTION writes them longhand and because adding diff() calls to this host
% is the recorded crash class, not because two is a proven wall.
assert(count(g8_code, 'diff(') == 3, ...
    ['STEP G2 D4: the host carries %d diff() calls, not 3 (the LHS, the lagged host, and ' ...
     'the wage-bill leg). The G2 legs must stay longhand.'], count(g8_code, 'diff('));
fprintf('STEP G2 D4: all three host legs present in consumption.mod; host diff() count = 3\n');

for k = 1:numel(g8names)
    if ismember(g8names{k}, g8_zero) || ismember(g8names{k}, g8_imp0)   % ROW CF0: the two imposed zeros
        set_param_value(g8names{k}, 0);
    else
        set_param_value(g8names{k}, port.(g8names{k}));
    end
end
if g8_off
    fprintf('⚠⚠ STEP G2 NEGATIVE CONTROL ACTIVE (AUSPAC_S7G2_OFF=%s): ZEROED %s. PROBE, not a landed configuration.\n', ...
            g8off_env, strjoin(g8_zero, ' '));
else
    assert(all(cellfun(@(n) pval(n) ~= 0, setdiff(g8names, g8_imp0))), ...
        'STEP G2: a wired host cash-flow leg is EXACTLY zero -- the port did not land.');
    assert(all(cellfun(@(n) pval(n) == 0, g8_imp0)), 'ROW CF0: an imposed-zero cash-flow leg is not zero.');
    fprintf('ROW CF0: au_c_dsr and au_c_dep IMPOSED 0 (production %+.6g, %+.6g overridden; unidentified and wrong-signed on AUSPAC history)\n', port.au_c_dsr, port.au_c_dep);
    fprintf('ROW TW0: au_c_trwb IMPOSED 0 (the ported %+.6g overridden; the host-frame estimate is significant with the opposite sign)\n', port.au_c_trwb);
    fprintf('STEP G2 host cash-flow legs LIVE: au_c_dsr %+.8g  au_c_dep %+.8g  au_c_trwb %+.8g\n', ...
            pval('au_c_dsr'), pval('au_c_dep'), pval('au_c_trwb'));
end

% ---- host speeds PORTED (natives archived above) — then mint -------------------
set_param_value('au_ecm_pac_consumption', calib_ec_consumption);   % ROW SP.D4: calibrated (R223)
set_param_value('au_hh_cor_pac_L1',       port.au_hh_cor_pac_L1);

dbase = equation.evaluate(dbase, {'AU_HH_TARGET'});
dbase.res_AU_HH_COR = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_HH_COR');
pac.initialize('pac_consumption');
pac.update.expectation('pac_consumption');

% pac.print CRASHES on a composite target in this Dynare vintage (see the pilot's
% note) — the .inc artefacts are on disk before the crash. Unchanged.
try
    pac.print('pac_consumption', 'AU_CONSUMPTION_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;
    fprintf('NOTE pac.print failed on the composite target: %s\n', ME_print.message);
end

% ---- block report --------------------------------------------------------------
fid = fopen('consumption_block_report.txt', 'w');
fprintf(fid, 'AUSPAC consumption block — FIDELITY-PORTED (register §1.-136, rule P48; income object P52)\n');
fprintf(fid, 'companion: esat_consumption (var_model, 14 members — the SHARED BELIEF CORE''s ELEVEN\n');
fprintf(fid, '           readable states plus this block''s own AU_HH_OCOR_L / AU_YH_RATIO /\n');
fprintf(fid, '           AU_TAU_PAYG_GAP; M3 STAGE C, was 8 hand-rolled members)\n\n');
fprintf(fid, 'estimated (the disclosed exception: dd-form objects with no production counterpart):\n');
for nm = {'au_consumption_tar_const','au_hh_ocor_drift','au_hh_ocor_ar_L1'}
    fprintf(fid, '  %-28s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nARCHIVED NATIVE — comparator only, and ⚠⚠⚠ IT SELF-ERASES (rule P55; the class\n');
fprintf(fid, 'was found at P54). These are read from aux/auspac_model_object.json, which the seal\n');
fprintf(fid, 'cycle RE-EXPORTS at the end of every cycle — so from the next run on this "archive"\n');
fprintf(fid, 'is the PORTED value. It is inert today ONLY because the two coincide. Printed\n');
fprintf(fid, 'without "=" and under a header that classifies to nothing, so no provenance claim\n');
fprintf(fid, 'is ever read off a superseded number. ⛔ It is NOT re-derived from data the way\n');
fprintf(fid, 'policy/prices/wages now are: this block has no pac.estimate.nls call left, and\n');
fprintf(fid, 'restoring one purely to produce a comparator is a behaviour change, recorded and\n');
fprintf(fid, 'not taken here.\n');
fprintf(fid, '  au_ecm_pac_consumption   archived %+.10f\n', native.au_ecm_pac_consumption);
fprintf(fid, '  au_hh_cor_pac_L1         archived %+.10f\n', native.au_hh_cor_pac_L1);
anchor_not_estimable(fid, 'au_ecm_pac_consumption', pval('au_ecm_pac_consumption'), 'this block has no pac.estimate.nls call (the host speeds are fully ported, rule P55); restoring an NLS run would be a behaviour change, not a report');   % ROW DB2.2
anchor_not_estimable(fid, 'au_hh_cor_pac_L1', pval('au_hh_cor_pac_L1'), 'same: no native estimator in this block');   % ROW DB2.2
fprintf(fid, '\nCALIBRATED (ROW SP.D4, R223 -- inside the AU PAC-consistent range 0.04-0.14; an R214 exception):\n');
fprintf(fid, '  %-28s = %+.16f\n', 'au_ecm_pac_consumption', pval('au_ecm_pac_consumption'));
fprintf(fid, '\nESTIMATED (ROW SP.F: the PAYG gap''s law on the observed ABS 5206 tax/COE gap, adopted iff |t| >= 1.96; T %d):\n', numel(sft));
for fn = fieldnames(sf_est)', fprintf(fid, '  %-28s = %+.16f\n', fn{1}, pval(fn{1})); end
fprintf(fid, '   rho t %.2f, alpha t %.2f (not adopted -> the ported anchor, listed under PORTED)\n', sft_rho, sft_a);
fprintf(fid, '\nPORTED (READ from auspac/ported/model_object.json — companion laws, host speeds):\n');
for fn = fieldnames(port)'
    fprintf(fid, '  %-28s = %+.16f\n', fn{1}, pval(fn{1}));
end
% ⭑ M3 STAGE C. This section's header carries the word "PERCEIVED", which check_provenance.py's
% HEADER_RULES classifies to NOTHING (a PERCEIVED companion law is not a claim about a live AUSPAC
% parameter). That is deliberate and load-bearing here: the ten names below are NO LONGER AUSPAC
% parameters of this block -- they were retired with its duplicate laws -- so a PORTED tag on
% them would be a provenance claim about something this block does not own.
fprintf(fid, '\nM3 STAGE C — the ten PERCEIVED companion-law coefficients this block used to own,\n');
fprintf(fid, 'now supplied by the SHARED BELIEF CORE (belief_core_vals.inc, generated from the compiled\n');
fprintf(fid, 'production model). Printed as core-literal beside the pv chain''s local copy; consumption.m\n');
fprintf(fid, 'ASSERTS every pair equal to 1e-12, and auspac/aux/nc_m3c_control.py checked the same\n');
fprintf(fid, 'ten offline, |diff| 0.00e+00, BEFORE the migration:\n');
% ⚠ THE VALUE LINES BELOW CARRY AN "=" ON PURPOSE, and it is not cosmetic. auspac/pval_block.m
% is how parity/monetary_irf.m and probes/phase_probe.m read a PERCEIVED companion coefficient --
% those laws are never cherrypicked, so they are absent from the joint model's M_ and the block
% report is their only source of record. Its regex needs `<name> = <value>`. Printing these ten
% WITHOUT an "=" is what aborted the first M3 STAGE C pilot run at monetary_irf.m:491.
% The "perceived" in each tail is what keeps Check V from reading them as a live-parameter claim.
for k = 1:size(belmap,1)
    fprintf(fid, '  %-22s = %+.16f   (perceived core literal; pv-chain copy %+.16f)\n', ...
            belmap{k,2}, pval(belmap{k,2}), bel.(belmap{k,1}));
end
% ⭑⭑⭑ M4 STEP B PAID THIS OFF, AND THE OLD TEXT IS CORRECTED RATHER THAN DELETED. It read:
% "AU_S_GAP / AU_S_GAP_LAG / AU_PIBAR are the three core states LEFT OUT of eqtags: their only
% production route is var_pi_m (aux_consumption.mod:216 -> :192), which the core does NOT emit
% (M4). They mint EXACTLY 0.000000 ... their weight stays MISSING against the milestone M4."
% ⛔ EVERY CLAUSE OF THAT IS NOW FALSE, and a block report that still said it would be a stale
% claim in a generated artefact -- this project's dominant failure mode, in the one place a
% reader trusts most. The exclusion named its own ending condition and M4 STEP B ended it.
fprintf(fid, '  ⭑ AU_S_GAP / AU_S_GAP_LAG / AU_PIBAR / AU_PI_M are IN eqtags as of M4 STEP B.\n');
% ⚠ THE SCOPE IS WRITTEN INTO THE SENTENCE, NOT LEFT TO THE READER. Check T resolves drivers in
% the COMPILED JOINT MODEL, where AU_PIBAR and AU_S_GAP both have live laws and move; the claim
% below is about belief_core_eqns.inc's OWN equations. consumption.mod:228-232 already records
% that this scope must be stated -- the §1.-173 belief-vs-live class -- and the first draft of
% this line did not state it and was flagged. Fixed at the site rather than pinned away.
fprintf(fid, '   Until then NO EQUATION IN belief_core_eqns.inc READ THEM (a statement about the\n');
fprintf(fid, '   BELIEF CORE only -- in the JOINT model all three have live laws and move): their\n');
fprintf(fid, '   only production route is var_pi_m (aux_consumption.mod:216 -> :192), which the core\n');
fprintf(fid, '   did not emit -- so they minted EXACTLY 0.000000 and were left out, not shipped weightless.\n');
fprintf(fid, '   belief_core_eqns.inc now emits var_pi_m (two coefficients READ from the satellite,\n');
fprintf(fid, '   ruled DECISION_RULE_M4B.md §0), so all four mint non-zero and c MISSING falls to 0.\n');
fprintf(fid, '   ⛔ The /100 on (AU_S_GAP - AU_S_GAP_LAG) is LOAD-BEARING: b_pm_s_belief is\n');
fprintf(fid, '   calibrated on production''s FRACTION s_gap and AU_S_GAP is PERCENT.\n');
fprintf(fid, '  ⭑ AMENDMENT C6: AU_YH_RATIO (production''s var_yh, aux_consumption.mod:227-228) now\n');
fprintf(fid, '   carries the FOUR-SECTOR VA combination, not the collapse onto AU_Y_GAP. The retired\n');
fprintf(fid, '   w_qn_c_sum = %.10f DROPPED AGRICULTURE; the satellite''s own w_qn_nm = 0.6043 is the\n', bel.w_qn_c_sum);
fprintf(fid, '   compiled w_qn_nm + w_qn_ag = %.10f + %.10f EXACTLY, and the five weights sum to %.16f.\n', ...
        pprod('w_qn_nm'), pprod('w_qn_ag'), pprod('w_qn_m')+pprod('w_qn_nm')+pprod('w_qn_ag')+pprod('w_qn_nmk')+pprod('w_qn_dw'));
fprintf(fid, '   ⭐ PAID BY T16 / STAGE 8a (2026-09-01): the SEVEN-STATE pv chain that used the collapsed\n');
fprintf(fid, '   w_qn_c_sum is RETIRED. AU_PV_YH carries production''s own 15-leg pv_yh literal, so no\n');
fprintf(fid, '   auspac weight is derived from the agriculture-dropping sum any more. Measured cost of\n');
fprintf(fid, '   the chain before it went: b_yhat_nm +46.4%%, b_i_gap/b_pi_au_gap +41.1%%, b_u_gap\n');
fprintf(fid, '   -37.3%%, and eleven states invisible = 13.8%% of the PV weight mass.\n');
fprintf(fid, '\nimposed (coefficient policy: targets imposed, disclosed):\n');
for nm = {'au_hh_ypot','au_beta_discount_consumption'}
    fprintf(fid, '  %-28s = %+.16f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\ntarget-leg weights (T16 / STAGE 8a: the DIRECT c_hat legs alone — the pv share is\n');
fprintf(fid, 'no longer a WEIGHT, it is the state AU_PV_YH at unit weight):\n');
for nm = {'au_c_tw_i','au_c_tw_pi','au_c_tw_yh','au_c_tw_tau','au_c_tw_i_live','au_c_tw_pi_live'}
    fprintf(fid, '  %-28s = %+.16f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '  ⭑ live == belief on i and pi after STAGE 8a (CONTROL C-T16d): production''s live\n');
fprintf(fid, '    c_hat and its companion var_c load a_c_i / a_c_pi identically.\n');
fprintf(fid, '  ⛔ au_c_tw_yh_live / au_c_tw_u_live / au_c_tw_y_live RETIRED with the 7-state chain.\n');
fprintf(fid, '\ndropped companion legs (disclosed; production h_pac_c shares in brackets):\n');
fprintf(fid, '  b_yhat_nm: delta*b_yhat_us [0.6%%], phi_g_belief*b_g_gap [0.4%%]\n');
fprintf(fid, '  b_pi_au_gap: alpha_pc/beta_pc_m/gamma_oil legs [<0.01%% each]\n');
fprintf(fid, '  c_hat wealth/HtM legs (a_c_w, beta_cl/ct/cp): states absent — stage 5\n');
fprintf(fid, '  P52 income base: the phi_fo*w_qn_m mining slice (0.0826 of the base) needs a mining-\n');
fprintf(fid, '   capacity state — owed to port #2 (mining); w_gi*n_gi govt investment (0.00077) — no\n');
fprintf(fid, '   public GFCF in AUSPAC. The base is exp(AU_YSTAR_L) net of the mining slice, read LAGGED; ROW SP.D1 (R217):\n');
fprintf(fid, '   government spending is NOT netted (P52 subtracted w_nm_g*AU_G; removed).\n');
fprintf(fid, '  P53 host wage-bill leg alpha_c_wb*diff(AU_WB_L(-1)), AU_WB_L = log(AU_HH_DIR) - (NSTAR + PROD_LAB), COE at consumption prices (ROW IG7a): the\n');
fprintf(fid, '   (w_sav_T/w_sav_L)*diff(tr_H_real_gap) transfers term is dropped (no transfers in AUSPAC);\n');
fprintf(fid, '   dbase mean of the object: raw %+.5f, net of trend %+.5f (K6 wall 1e-3).\n', mean(wb_raw(isfinite(wb_raw))), mean(wb_net(wb_ok)));
fprintf(fid, '\nderived (P57, REORDER_RULE_R3 — the wage-bill level''s launch value, a re-centring CONSTANT\n');
fprintf(fid, 'with no economics: AU_WB_L = log(AU_HH_DIR) - (NSTAR + PROD_LAB) - au_wb_l_launch, so the level is\n');
fprintf(fid, 'zero at launch and the PF cold path''s zero-initialised lag auxiliary is consistent — P53''s K1):\n');
fprintf(fid, '  %-28s = %+.16f\n', 'au_wb_l_launch', pval('au_wb_l_launch'));
fprintf(fid, '  (tau_PAYG: the LIVE alpha_tau stabiliser law IS ported — the Zimic rename\n');
fprintf(fid, '   idiom carries it to the joint while the companion mints off the belief AR)\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_consumption_') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-56s = %+.16f\n', nm, M_.params(i));
    end
end
fprintf(fid, '\nunrolled PAC expectation (the SHAPE is the thing to read — it must load\n');
fprintf(fid, 'GROWTH states, not log levels):\n%s\n', ...
        fileread(fullfile('consumption','model','pac-expectations','pac_consumption-expression.inc')));
fprintf(fid, 'growth-neutrality term:\n%s\n', ...
        fileread(fullfile('consumption','model','pac-expectations','pac_consumption-growth-neutrality-correction.inc')));
fprintf(fid, '\npac.print on the composite target succeeded: %s\n', string(pacprint_ok));

% ---- ⭑⭑⭑ M6 STAGE 7 STEP G section. Rule 16: INSERTED ABOVE the block's final token, because
% run_step.sh reads every report with tail -1 and an appended section makes the token invisible.
fprintf(fid, '\n=== M6 STAGE 7 STEP G — the c_hat income-composition tilts (au_pac.mod:2140) ===\n');
fprintf(fid, 'ROW SP.E (R226/R227): beta_cl/beta_ct/beta_cp NOT IN THE LIVE TARGET since 2026-10-14 (reference values only); au_c_w (wealth) LIVE.\n');
fprintf(fid, 'PORTED (READ from model_object.json, never typed):\n');
for k = 1:size(g7map,1)
    fprintf(fid, '  %-10s = %+.16g   <- production %s%s\n', g7map{k,2}, pval(g7map{k,2}), ...
            g7map{k,1}, repmat('   [RENAMED: Check D, a_c_w is a SUBSTRING of alpha_c_wb]', ...
                               1, double(~strcmp(g7map{k,1}, g7map{k,2}))));
end
if g7_off
    fprintf(fid, '\n⚠⚠ NEGATIVE CONTROL ACTIVE (AUSPAC_S7G_OFF): all four tilts ZEROED. PROBE RUN.\n');
end
fprintf(fid, '\n⭐ C1 ADDING-UP: the four propensities sum to %.16f (1 - sum = %+.3e).\n', g7_sum, 1 - g7_sum);
fprintf(fid, '   That is a RESTRICTION, not a coincidence: production''s P1/F3 recomposition is a\n');
fprintf(fid, '   pure COMPOSITION TILT, so the aggregate loading on yh_inc_agg is EXACTLY -1 and\n');
fprintf(fid, '   a common move in all four income gaps contributes ZERO to the target.\n');
fprintf(fid, '   ⛔ THE DRIVER SAID -0.9800. It is -1.0. Corrected in the record.\n');
fprintf(fid, '\n⭐ C3 NET TILTS against the normalised w_sav shares [%.6f %.6f %.6f]:\n', g7_sw);
fprintf(fid, '   wt_H %+.9f | (tr_H - tr_H_fisc) %+.9f | prop_H %+.9f | wealth %+.9f\n', g7_net);
fprintf(fid, '   The labour MPC sits BELOW the labour income share, so a wage-led income mix\n');
fprintf(fid, '   tilts the consumption target DOWN. That sign pattern is production''s, not a choice.\n');
fprintf(fid, '\n⛔⛔ LIVE TARGET ONLY. The belief companion does NOT gain these states and must not:\n');
fprintf(fid, '   yh_inc_agg is HOST-ONLY, aux_consumption.mod:108-118 holds wt_H_real_gap as a pure\n');
fprintf(fid, '   SINK, h_pac_c_var_wt_H_real_gap_lag_1 = 0 EXACTLY, and zero_loaded_verdicts.txt\n');
fprintf(fid, '   records the seam as EXPECTED. Production''s own Zimic split, not a simplification.\n');
fprintf(fid, '\n⛔ HOST LEGS NOT WIRED, AND THE REASON IS THAT THEY ARE DEAD: production''s ln_c_level\n');
fprintf(fid, '   carries the same states again at b_HtM = b_HtM_tr = b_HtM_pr = alpha_c_w = 0,\n');
fprintf(fid, '   all four EXACTLY zero in the compiled model. Measured: %g %g %g %g.\n', ...
        pprod('b_HtM'), pprod('b_HtM_tr'), pprod('b_HtM_pr'), pprod('alpha_c_w'));
fprintf(fid, '\n⚠ NO dbase HISTORY IS BUILT FOR THE SIX NEW varexo, DELIBERATELY. consumption.m loads\n');
fprintf(fid, '   dbase.mat (the COLD bridge, 104 series) where every other block loads\n');
fprintf(fid, '   dbase_updated.mat, so this block can never see fiscal''s output. The states enter\n');
fprintf(fid, '   ONLY AU_HH_TARGET_LIVE, which is neither dyn_ols-estimated nor equation.evaluate''d.\n');
fprintf(fid, '   ⇒ G22 (a second consumption pass) is NOT needed if this block completes. That is\n');
fprintf(fid, '   the step''s P1, and the cold-start battery is its acceptance test.\n');
fprintf(fid, '\n⚠ G23 RAISED, NOT FIXED: this equation''s PRE-EXISTING gap legs are CONTEMPORANEOUS\n');
fprintf(fid, '   where production''s c_hat lags EVERY regressor (live :2140 and companion\n');
fprintf(fid, '   aux_consumption.mod:231 both). The anchor leg AU_HH_OCOR_L does carry production''s\n');
fprintf(fid, '   timing, so inside one equation the anchor matches c_hat(t) and the gap legs match\n');
fprintf(fid, '   c_hat(t+1). STEP G''s four new legs are written at (-1), production-verbatim.\n');

fprintf(fid, '\n---- M6 STAGE 7 STEP G2: THE HOST CASH-FLOW LEGS (au_pac.mod:2134) ----\n');
fprintf(fid, 'Until this step AUSPAC had NO consumption cash-flow channel, while the register''s own\n');
fprintf(fid, 'b2_c->0 adjudication justified that zero by saying "the cash-flow channel remains explicit\n');
fprintf(fid, 'in alpha_DSR/alpha_dep". It did not. AU_DSR_GAP and AU_DEP_INC_GAP were LIVE states with\n');
fprintf(fid, 'real production coefficients read by NOTHING -- Check J''s class one level up, on a LIVE\n');
fprintf(fid, 'HOST LEG, where neither Check J nor AUSPAC''s Check F looks.\n');
% ⛔ THE PROVENANCE STRING IS THE PRODUCTION EXPRESSION, NOT THE AUSPAC NAME. A first version of
% this loop printed "<- production au_c_dsr", and PRODUCTION HAS NO SUCH PARAMETER -- a report
% line asserting a provenance that does not exist is precisely what Check V exists to catch.
g8prov = {'alpha_DSR/100', 'alpha_dep/100', 'alpha_c_wb*w_sav_T/w_sav_L'};
for k = 1:numel(g8names)
    if ismember(g8names{k}, g8_imp0) && ~ismember(g8names{k}, g8_zero)   % ROW CF0
        g8why = 'ROW CF0): production %s = %+.6g overridden; unidentified and wrong-signed in this host''s frame on AUSPAC history';
        if strcmp(g8names{k}, 'au_c_trwb'), g8why = 'ROW TW0): production %s = %+.6g overridden; the host-frame estimate ex-2020-21 is -0.022 (t -2.9), the imposed value rejected (t -6.9)'; end
        fprintf(fid, ['  %-12s = %+.16g   <- IMPOSED 0 (' g8why '\n'], g8names{k}, pval(g8names{k}), g8prov{k}, port.(g8names{k}));
        continue
    end
    fprintf(fid, '  %-12s = %+.16g   <- production %s%s\n', g8names{k}, pval(g8names{k}), ...
            g8prov{k}, repmat('   [ZEROED: AUSPAC_S7G2_OFF probe]', 1, double(ismember(g8names{k}, g8_zero))));
end
fprintf(fid, '  production inputs, so the folds stay legible: alpha_DSR %+.6g / alpha_dep %+.6g /\n', ...
        pprod('alpha_DSR'), pprod('alpha_dep'));
fprintf(fid, '  alpha_c_wb %.6g x w_sav_T/w_sav_L = %.6f/%.6f. All READ, never typed.\n', ...
        pprod('alpha_c_wb'), pprod('w_sav_T'), pprod('w_sav_L'));
fprintf(fid, '⛔ THE FOLD IS FORCED BY DYNARE''S PAC GRAMMAR, NOT CHOSEN. Production''s own\n');
fprintf(fid, '  expressions were written verbatim first and the preprocessor rejected the block with\n');
fprintf(fid, '  "Unsupported expression in PAC equation" (run S7I1). The PAC additive-part parser\n');
fprintf(fid, '  accepts each non-EC term ONLY as <one parameter>*<one variable>: no parameter\n');
fprintf(fid, '  products, no /100, no parenthesised (A - B). Hence two additive regressors per leg.\n');
fprintf(fid, '⭑ THE DISCLOSURE ABOVE THE HOST IS CORRECTED, NOT JUST EXTENDED. :2134 puts ONE\n');
fprintf(fid, '  alpha_c_wb on a THREE-element bracket; diff(AU_WB_L(-1)) substitutes for the first two\n');
fprintf(fid, '  and the third is now restored, so "the transfers term is dropped" is retired as FALSE.\n');
fprintf(fid, '⭑ NO NEW UNIT BRIDGE. The /100 on both rate gaps carries over verbatim (au_d2y_ss,\n');
fprintf(fid, '  au_dep2y_ss, au_rho_dsr, au_rho_dep_inc, au_kappa_dsr_d2y are all BIT-EQUAL to\n');
fprintf(fid, '  production''s); tr_H_real_gap is FRACTION on both sides and gets none.\n');
if g8_off
    fprintf(fid, '\n⚠⚠ STEP G2 NEGATIVE CONTROL ACTIVE (AUSPAC_S7G2_OFF=%s): PROBE RUN, NOT A LANDED\n', g8off_env);
    fprintf(fid, '   CONFIGURATION. The landed-configuration assertion is skipped; D1/D3/D4 still ran.\n');
end

% ⭐ CONTROL L2-C4 (ITEM B, structural) -- POST-COMPILE, because it reads the compiled AUSPAC
% literals. consumption.mod hard-codes au_chi_csup/au_s_crent (supply.mod:285/288's values) while
% the HISTORY above and data/build_dbase.m's inline copy both read pprod(). Three encodings of one
% coefficient pair; this pins them together, so a change to production's values that reached the
% .mod but not the histories (or the reverse) aborts the block instead of surfacing as a wall.
assert(abs(pval('au_chi_csup') - pprod('chi_csup')) < 1e-12 && ...
       abs(pval('au_s_crent')  - pprod('s_crent'))  < 1e-12, ...
    ['consumption (B-C4): au_chi_csup/au_s_crent (%.12g/%.12g) disagree with production ' ...
     '(%.12g/%.12g) — build_dbase.m''s inline rent leg has silently diverged from this one.'], ...
    pval('au_chi_csup'), pval('au_s_crent'), pprod('chi_csup'), pprod('s_crent'));

fprintf(fid, '\n⭐ M6 STAGE 8 ITEM B — THE RENT LEG OF production''s dln_c, PORTED (READ from\n');
fprintf(fid, '  auspac/ported/model_object.json). Both already existed in the joint model via\n');
fprintf(fid, '  supply.mod:231/233, so the joint parameter count does NOT move; they are declared\n');
fprintf(fid, '  here because a block compiles against its OWN .mod (trap 35).\n');
fprintf(fid, '  %-16s = %+.16g   <- production chi_csup\n', 'au_chi_csup', pval('au_chi_csup'));
fprintf(fid, '  %-16s = %+.16g   <- production s_crent\n', 'au_s_crent',  pval('au_s_crent'));
fprintf(fid, '⭑ UNBRIDGED, and that is checkable rather than asserted: supply.mod:783 already\n');
fprintf(fid, '  carries the identical bracket into AU_K_DW_USE, whose AU_K_DW_G is FRACTION.\n');
fprintf(fid, '⛔ THE COST WAS NEVER IN THIS BLOCK. AU_DLN_C is read by SIX residual-free identities\n');
fprintf(fid, '  with histories in three other files, and FIVE more read those. CHECK H\n');
fprintf(fid, '  (aux/check_identity_histories.py) verifies all eleven in two seconds.\n');

fprintf(fid, '\nCONSUMPTION BLOCK: PORTED + MINTED\n');
fclose(fid);

% Cherry-pick for the aggregate simulation model. The target equation must come
% across explicitly (§1.-74); AU_YH_RATIO and AU_TAU_PAYG_GAP are cherrypicked
% because their companion laws are their ONLY laws — every other companion state
% keeps its live law from its own block in the joint model.
cherrypick('consumption', fullfile('..', 'simulation', 'estimation', 'consumption'), ...
    {'AU_CONSUMPTION_PAC', 'AU_HH_OCOR_TARGET', 'AU_HH_YPOT', 'AU_WB_L', 'AU_HH_TARGET_LIVE', 'AU_YH_RATIO_LIVE', 'AU_TAU_PAYG_LIVE', 'AU_DLN_C', 'AU_PV_YH', ...
     'AU_BS_YHAT_NM', 'AU_BS_G_GAP', 'AU_BS_S_GAP', 'AU_BS_S_GAP_LAG', 'AU_BS_QM_GAP', 'AU_BS_YHAT_NMK_GAP', ...
     'AU_BS_YHAT_DW_GAP', 'AU_BS_I_GAP', 'AU_BS_I_GAP_LAG', 'AU_BS_PI_GAP', 'AU_BS_U_GAP', 'AU_BS_YHAT_US'}, false);
% ⭐⭐⭐ ROW B1 (register §1.-390): the twelve AU_BS_* insulated belief laws (belief_state_eqns.inc). They are
% the joint model's belief states -- production's b_* block -- under their OWN names, so unlike the core's
% laws they MUST be cherrypicked. ⛔ A name dropped here reaches consumption_joint.mod as a VAREXO with every
% gate green; C-B1 ARRIVAL below is the guard, and it reads its expected set from the declaration file.
% ⭐⭐⭐ T16 / STAGE 8a: 'AU_PV_YH'. Production's pv_yh is LIVE-ONLY -- var_c has no PV term -- so
% the state has ONE law and it must be carried across explicitly, exactly as AU_YH_RATIO's
% companion law is. ⛔ If this name is dropped from the list the state reaches
% consumption_joint.mod as a VAREXO and the whole income channel is multiplied by an exogenous
% zero, with every gate still green -- that is Check F's F3 cherrypick leak, walked into once
% already at M6 STAGE 7 STEP L1. F3 is the guard; C-T16c below is this block's own copy.
% ⭑⭑ M3 STAGE C C6b: `AU_YH_RATIO` -> `AU_YH_RATIO_LIVE`. This state now has TWO laws, because
% PRODUCTION has two: the COMPANION's four-sector var_yh (aux_consumption.mod:227-228), which the
% mint must see, and the LIVE au_pac.mod:2137, which loads the aggregate yhat_au and is what the
% joint model must run. Cherrypicking the belief form -- which C6 did before this split -- put
% AU_YHAT_NMK_GAP and AU_YHAT_DW_GAP into a LIVE equation, and both are EXOGENOUS in the joint
% model, so 27.8 % of the live income channel was multiplied by states that do not move.
% Same Zimic idiom as AU_TAU_PAYG_LIVE and AU_HH_TARGET_LIVE, two lines up.

% ---- ⭐⭐ CONTROL C-T16c (T16 / STAGE 8a): TWO CLAIMS ABOUT AU_PV_YH, BOTH CODE-ONLY (rule 19).
% (1) the BELIEF target must NOT read it -- production's companion var_c has NO pv term, and
%     confusing the belief and live targets cost register §1.-173 two reversals;
% (2) it MUST reach the cherrypicked model.inc -- otherwise it lands in consumption_joint.mod as
%     a VAREXO and the income channel is multiplied by an exogenous zero with every gate green.
%     That is Check F's F3 leak, walked into once already at M6 STAGE 7 STEP L1.
% ⚠ trap 56: the pattern is built by CONCATENATION, never through sprintf, which eats backslashes.
t16_mod  = fileread('consumption.mod');
t16_bt   = regexp(t16_mod, ['\[name=''AU_HH_TARGET''\](.*?);'], 'tokens', 'once');
assert(~isempty(t16_bt), 'C-T16c: could not locate the BELIEF target equation AU_HH_TARGET.');
t16_pat  = ['(?<![A-Za-z0-9_])' 'AU_PV_YH' '(?![A-Za-z0-9_])'];
assert(isempty(regexp(t16_bt{1}, t16_pat, 'once')), ...
    ['C-T16c(1): AU_PV_YH occurs in the BELIEF target AU_HH_TARGET. Production''s companion ' ...
     'var_c carries a_c_yh*yh_ratio_hat(-1) and NO pv term -- the PV belongs to the LIVE ' ...
     'target only (au_pac.mod:2140 vs aux_consumption.mod var_c).']);
fprintf('C-T16c(1): AU_PV_YH absent from the BELIEF target — the Zimic split holds\n');

% ---- ⭐ CONTROL C2 (M6 STAGE 7 STEP G): THE WIRING MUST HAVE LANDED, AND IT MUST FAIL IF INERT.
% Pre-edit negative control, verified 2026-08-29 11:23: all five cherrypicked consumption/*.inc
% returned 0 occurrences of all six names, so a pass here is evidence the wiring landed rather
% than evidence it was always there.
g7_inc = fileread(fullfile('..', 'simulation', 'estimation', 'consumption', 'model.inc'));
% ⭐ ROW SP.E (R226, register §1.-827): C2 INVERTED -- the composition legs left the live target, so their four parameters must be ABSENT
% from the cherrypicked consumption/model.inc (a pass here is evidence the removal landed).
g7_gone = {'beta_cl','beta_ct','beta_cp'};   % R227: au_c_w (wealth) STAYS -- asserted present below
for k = 1:numel(g7_gone)
    assert(isempty(regexp(g7_inc, ['(?<![A-Za-z0-9_])' g7_gone{k} '(?![A-Za-z0-9_])'], 'once')), ...
        'ROW SP.E C2: %s is still in the cherrypicked consumption/model.inc -- the composition legs did not leave.', g7_gone{k});
end
assert(~isempty(regexp(g7_inc, '(?<![A-Za-z0-9_])au_c_w(?![A-Za-z0-9_])', 'once')), 'ROW SP.E C2: the wealth term au_c_w must stay in the live target (R227).');
fprintf('ROW SP.E C2: beta_cl/beta_ct/beta_cp absent and the wealth term au_c_w present in the cherrypicked consumption/model.inc\n');
assert(~isempty(regexp(g7_inc, t16_pat, 'once')), ...
    ['C-T16c(2): AU_PV_YH is ABSENT from the cherrypicked consumption/model.inc. It reaches ' ...
     'consumption_joint.mod as a VAREXO and the whole live income channel is multiplied by an ' ...
     'exogenous zero -- Check F''s F3 cherrypick leak. Add it to the cherrypick() name list.']);
fprintf('C-T16c(2): AU_PV_YH present in cherrypicked consumption/model.inc\n');

% ---- ⭐⭐⭐ CONTROL D2 (M6 STAGE 7 STEP G2): THE SINK CONTROL, AND IT IS NARROWED ON PURPOSE.
% The G2 prereg claimed all THREE states were read by nothing. Re-measured pre-edit in
% auspac/model/consumption_joint.mod on 2026-08-29:
%     AU_DSR_GAP      3 occurrences (decl, name= tag, own law :2105)  -> 0 readers  SINK
%     AU_DEP_INC_GAP  3 occurrences (decl, name= tag, own law :2066)  -> 0 readers  SINK
%     AU_TR_H_REAL_GAP 6 occurrences -> 4 READERS  -> ⛔ NOT A SINK
% ⛔⛔ AU_TR_H_REAL_GAP STOPPED BEING A SINK AT STEP G, which added the beta_ct reader at :1634.
% That is trap 31 verbatim -- a sink is a property of a GRAPH and a port CHANGES the graph -- and
% the prereg walked into it four hours after the trap was written, for this very state. So D2
% covers the TWO rate-gap states only; a three-state form would have passed on STEP G's work.
g8_inc = fileread(fullfile('..', 'simulation', 'estimation', 'consumption', 'model.inc'));
for nm = {'AU_DSR_GAP','AU_DEP_INC_GAP'}
    assert(contains(g8_inc, nm{1}), ...
        ['STEP G2 D2: %s is absent from the cherrypicked consumption/model.inc -- the host ' ...
         'cash-flow legs did not reach the joint model, and the state is still a sink.'], nm{1});
end
fprintf('STEP G2 D2 sink control: AU_DSR_GAP and AU_DEP_INC_GAP now reach the joint model\n');

% ---- ⭐⭐⭐ ROW B1 (register §1.-390): C-B1 ARRIVAL, and the AU_BS_* HISTORIES.
% The arrival control asserts each declared AU_BS_* equation reached the cherrypicked model.inc (tag + LHS +
% endogenous.inc), never just the name -- see belief_state_arrival.m for why the name alone cannot fail.
bs_names = belief_state_arrival(fullfile('..', 'simulation', 'estimation', 'consumption'), ...
                                'belief_state_decl.inc');
% [superseded 2026-09-11, ROW B2] the AU_BS_* zero histories were set HERE at B1, when nothing read them; ROW B2
% moved them ABOVE AU_PV_YH's history, which now reads them. The arrival assert above stays here (post-cherrypick).

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('consumption block: ported, minted, cherrypicked, dbase_updated saved\n');
type('consumption_block_report.txt');

function out = ternary_str(c, a, b)
% ROW SP.F helper.
if c, out = a; else, out = b; end
end
