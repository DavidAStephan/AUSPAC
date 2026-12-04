% AUSPAC employment block estimation (register §1.-73 Step 4). Runs with CWD =
% auspac/blocks/. Cherrypicks to ../simulation/estimation/employment/ and re-saves
% dbase_updated. RNG seeded: pac.estimate.nls 'annealing' is stochastic.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_L_tmp = log(dbase.AU_L_MKT);   % the O-target block is written in logs. ROW IG5 (register 1.-553): the host is MARKET employment (ABS shares, build_dbase)
% P60: the deep-lag states of employment growth, with observed HISTORY (see employment.mod)
dln_n = [NaN; diff(log(dbase.AU_L_MKT.data))];   % ROW IG5: the market host's own growth lags
dbase.AU_DLN_L1 = dseries([NaN; dln_n(1:end-1)], dbase.dates(1), 'AU_DLN_L1');   % diff(log(AU_N(-1)))
dbase.AU_DLN_L2 = dseries([NaN; NaN; dln_n(1:end-2)], dbase.dates(1), 'AU_DLN_L2'); % AU_DLN_L1(-1)
% ⭐ M6 STAGE 7 STEP I: production's dln_n_3 (au_pac.mod:2749) = AU_DLN_L2(-1), one rung deeper.
dbase.AU_DLN_L3 = dseries([NaN; NaN; NaN; dln_n(1:end-3)], dbase.dates(1), 'AU_DLN_L3');
% ⭐ CONTROL I-C1 -- THE CHAIN MUST ACTUALLY BE A CHAIN, and it must fail if the shift is wrong.
% Each rung is the previous one lagged once, so on the overlap AU_DLN_L3(t) == AU_DLN_L2(t-1)
% EXACTLY. An off-by-one here is invisible in every gate (the series still moves, still has the
% right variance) and would be exactly the silent kind -- this is the only place it can be caught.
si_n2 = dbase.AU_DLN_L2.data; si_n3 = dbase.AU_DLN_L3.data;
si_k  = isfinite(si_n3(2:end)) & isfinite(si_n2(1:end-1));
assert(sum(si_k) > 8, 'employment STEP I: no usable overlap to test the AU_DLN_L3 lag chain.');
si_d  = max(abs(si_n3([false; si_k]) - si_n2([si_k; false])));
assert(si_d < 1e-14, ...
    'employment STEP I C1: AU_DLN_L3 is not AU_DLN_L2 lagged once (max |diff| %.3e).', si_d);
fprintf('STEP I employment: AU_DLN_L3 = AU_DLN_L2(-1) on history to %.1e\n', si_d);

ok       = find(isfinite(dbase.AU_L_MKT.data) & isfinite(dbase.AU_YER.data) & isfinite(dbase.AU_Q_NM.data) ...   % ROW SP.C1 v3: the growth leg's regressor is now dAU_Y_GAP (AU_Q_NM stays in the sample filter only)
              & isfinite(dbase.AU_Y_GAP.data) & isfinite(dbase.AU_LSTAR_MKT_L.data) ...
              & isfinite(dbase.AU_YHAT_NM.data) ...
              & isfinite(dbase.AU_YHAT_NM_DEM.data));   % AU_YHAT_NM M5 STEP E, AU_YHAT_NM_DEM M6 S1
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+employment', pwd())), rmdir('+employment', 's'); end
if isfolder(sprintf('%s/employment', pwd())), rmdir('employment', 's'); end

dynare('employment', 'nopreprocessoroutput', 'notime')

% ---- P60 (R3): production values READ from model_object.json (never typed) ------------
PJ    = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
assert(pprod('b4_n') == 0, 'P60: production b4_n is nonzero — a fourth lag must be ported.');
assert(pprod('a_n_i') == 0 && pprod('a_n_pi') == 0 && pprod('a_n_u') == 0, 'P60: a dead target loading came alive.');
% ⛔ THE DEAD-LEG ASSERT ABOVE READS THE COMPILED MODEL, AND FOR THIS BLOCK THAT IS THE RIGHT
% OBJECT -- but only because the SATELLITE agrees. Verified here rather than assumed, because
% the dwelling block is the counter-example: there a_ih_i/a_ih_pi are 0 live and NONZERO in the
% satellite, and Check N adjudicates the divergence deliberate (satellite_fidelity_pin.txt:57-58).
assert(psat('aux_employment_nm.mod','a_n_i') == 0 && psat('aux_employment_nm.mod','a_n_pi') == 0 ...
    && psat('aux_employment_nm.mod','a_n_u') == 0, ...
    ['var_n: a dead target loading is alive IN THE SATELLITE. The compiled model says 0 but the ' ...
     'COMPANION is what the mint sees -- port the leg (the dwelling a_ih_i case).']);

port_n_pre = struct( ...
    'au_l_pac_L2',  pprod('b2_n'), ...
    'au_l_pac_L3',  pprod('b3_n'), ...
    'au_l_ygap_sr', pprod('b5_n') / pprod('w_qn_nm'));
for fn = fieldnames(port_n_pre)', set_param_value(fn{1}, port_n_pre.(fn{1})); end

% ---- THE BLOCK'S OWN TARGET LAW (production's var_n + var_dln_pop_bar). PORTED, not estimated.
% ⚠ au_l_hat_y is a_n_y ITSELF, NOT a_n_y/w_qn_nm. The retired a_n_y_w carried that divisor
% because AUSPAC's AU_Y_GAP stood in for production's LIVE yhat_nm_dem (a VA-weighted
% CONTRIBUTION). The MINT sees the BELIEF form var_n, which writes a_n_y*yhat_nm directly, and
% the shared core substitutes b_yhat_nm -> AU_Y_GAP one-for-one. Applying both is a double
% bridge worth 1/w_qn_nm = 1.715x. A CHANGE OF CONVENTION, not a correction -- both numbers are
% written to the block report below. (PORT_SPEC_n_nm.md §2 Term 2.)
port_n_tgt = struct( ...
    'au_l_hat_rho',  pprod('rho_n_aux'), ...
    'au_l_hat_y',    pprod('a_n_y'), ...
    'au_l_hat_pop',  pprod('a_n_pop'), ...
    'au_l_dpop_rho', pprod('rho_pop'));
for fn = fieldnames(port_n_tgt)', set_param_value(fn{1}, port_n_tgt.(fn{1})); end
assert(abs(pval('au_l_hat_rho') + pval('au_l_hat_y') - 1) < 1e-12, ...
    'var_n: rho_n_aux + a_n_y must be exactly 1 (unit long-run weight) -- production changed shape');
assert(pval('au_l_hat_pop') == 1, 'var_n: a_n_pop is no longer exactly 1 -- re-derive the bridge');
% ⭑⭑⭑ ROW SP.DY1a (R335, register §1.-1004; PREREG_SP_DY1a.md): THE COMPANION's HAT FORCING IS AN ESTIMATED OKUN MAP ON ITS MEMBER AU_U_GAP.
% The live hat law is forced by AU_Y_GAP(-1) (N1.13), which the belief VAR cannot read; the reference's var_n forcing AU_YHAT_NM explains 5 % of
% AU_Y_GAP on history. The projection of AU_Y_GAP on AU_U_GAP/100 (pp -> fraction, the visible bridge), 1995Q1 to the dbase end, ex 2020Q1-2021Q4
% (the block's pandemic exclusion, R153). ESTIMATED, not calibrated; the speeds stay held (HOLD_N). Set BEFORE the hat history and the mint.
dy1_d = dbase.dates; dy1_y = dbase.AU_Y_GAP.data; dy1_u = dbase.AU_U_GAP.data/100;
dy1_k = isfinite(dy1_y) & isfinite(dy1_u) & dy1_d >= dates('1995Q1') & ~(dy1_d >= dates('2020Q1') & dy1_d <= dates('2021Q4')); dy1_k = dy1_k(:);
dy1_n = nnz(dy1_k); dy1_X = [ones(dy1_n, 1), dy1_u(dy1_k)]; dy1_b = dy1_X \ dy1_y(dy1_k); dy1_e = dy1_y(dy1_k) - dy1_X*dy1_b;
dy1_se = sqrt(diag(((dy1_e'*dy1_e)/(dy1_n - 2)) * inv(dy1_X'*dy1_X))); dy1_t = dy1_b(2)/dy1_se(2);   %#ok<MINV>
dy1_r2 = 1 - (dy1_e'*dy1_e)/sum((dy1_y(dy1_k) - mean(dy1_y(dy1_k))).^2); dy1_dd = dy1_d(find(dy1_k)); dy1_s0 = char(dy1_dd(1)); dy1_s1 = char(dy1_dd(end));
assert(dy1_b(2) < 0 && dy1_t < -3, 'employment ROW SP.DY1a: the Okun map is not a significant negative projection (b %+.4f, t %.2f) -- re-read before minting', dy1_b(2), dy1_t);
set_param_value('au_l_hat_okun', dy1_b(2)); assert(abs(pval('au_l_hat_okun') - dy1_b(2)) < 1e-15, 'employment ROW SP.DY1a: au_l_hat_okun not set');
% REVIEW ROW 2.5 (first review E6, register 1.-1172): the companion's forcing is the Okun projection DIVIDED BY the non-mining market share
% w_qn_nm. Since review row 3.1 the live hat target is the market output gap, AU_YHAT_NM_DEM/au_w_qn_nm; the projection above maps unemployment
% to the AGGREGATE gap, so the companion's target moved 0.583 times as far as the target the error correction closes on. The estimate stays
% printed; the scale is an identity of the live target law, not a fitted value. AUSPAC_LOKS = a number sets the scale by hand (1 = before the row).
loks_env = getenv('AUSPAC_LOKS'); if isempty(loks_env), loks = 1/pprod('w_qn_nm'); else, loks = str2double(loks_env); end
assert(isfinite(loks) && loks > 0, 'employment REVIEW ROW 2.5: AUSPAC_LOKS must be a positive number');
set_param_value('au_l_hat_okun', loks * dy1_b(2));
fprintf('employment REVIEW ROW 2.5: companion forcing scaled by %.4f (1/w_qn_nm unless AUSPAC_LOKS is set): au_l_hat_okun %+.6f\n', loks, pval('au_l_hat_okun'));
fprintf('employment ROW SP.DY1a: companion hat forcing au_l_hat_okun %+.6f (t %.2f, R2 %.3f, N %d, %s..%s ex 2020Q1-2021Q4)\n', dy1_b(2), dy1_t, dy1_r2, dy1_n, dy1_s0, dy1_s1);

% ---- THE SHARED BELIEF CORE. Its coefficients are LITERALS generated from the compiled
% production model into belief_core_vals.inc, so they cannot drift; this asserts a sample of
% them anyway, because a generated file that stops being regenerated is exactly the staleness
% hazard AUSPAC's guards exist for.
bcsrc = belief_core_source(pprod);   % ROW BV2 (programme OB, register 1.-1238): the value make_belief_core.py EMITTED (belief_core_est.json's estimate where adopted, else the reference's)
bc_ok = abs(pval('bc_a1_i') - bcsrc('a1_i')) < 1e-12 ...
     && abs(pval('bc_beta_u_belief') - bcsrc('beta_u_belief')) < 1e-12 ...
     && abs(pval('bc_lambda_q') - bcsrc('lambda_q')) < 1e-12 ...
     && abs(pval('bc_kappa_pi_belief') - bcsrc('kappa_pi_belief')) < 1e-12 ...
     && abs(pval('bc_okun_map') - bcsrc('okun_coeff')*(bcsrc('w_okun_m')+bcsrc('w_okun_nm')+bcsrc('w_okun_nmk'))*100) < 1e-12;
assert(bc_ok, 'belief core: a generated coefficient does not match the compiled production model -- regenerate with make_belief_core.py');
dbase = belief_core_dbase(dbase, pprod);

% ---- AU_DPOP_BAR: production's dln_pop_bar (au_pac.mod:3333 == aux_employment_nm.mod:197).
% ⚠ DEMEANED, because production's rho_pop is the AR(1) of DEMEANED dln(WAP/ERP) (au_pac.mod:4073)
% and the state has SS = 0 (au_pac.mod:3843). ⭑ A NON-DEMEANED SERIES IS WHAT THE §1.-99 ATTEMPT
% REGRESSED, AND IT RETURNED rho = 0.9863 -- the number that killed the block. That kill is
% structurally void here: rho_pop is a PORTED LITERAL and the mint reads the companion matrix,
% not this series, so the history's own persistence can no longer BECOME the law.
% ⚠ DISCLOSED, inherited not new: production's object is TREND growth; diff(AU_POP_L) is ACTUAL
% growth. AUSPAC already carries this substitution in the dwelling host (dwelling.mod:213) and
% in build_dbase.m:403-405. Restated in the block report, never silently reused.
dp = [NaN; diff(dbase.AU_POP_L.data)];        % AU_POP_L is ALREADY a log level (build_dbase.m:415)
dp = dp - mean(dp(isfinite(dp)));             % SS = 0, as production's is
dbase.AU_DPOP_BAR = dseries(dp, dbase.dates(1), 'AU_DPOP_BAR');
% KILL-3, pre-registered: a near-constant history is a wired-but-weightless channel -- exactly
% the defect Check B found in mining's belief layer. This is a KILL, not a warning.
assert(std(dbase.AU_DPOP_BAR.data(isfinite(dbase.AU_DPOP_BAR.data))) > 1e-5, ...
   'AU_DPOP_BAR is near-degenerate -- it would mint a weightless channel (Check J class)');

% ---- AU_L_HAT: a CONSTRUCTED companion state, so PAC's NLS needs a history. Run its own
% PORTED law on observed forcing (the AU_IH_HAT idiom). A zero series would mint exactly zero.
% ⚠ Seed 0, not the first forcing value: AU_L_HAT is a zero-mean gap driven by two zero-mean
% forcings, so seeding at a forcing level injects a spurious initial condition.
rho_nh = pprod('rho_n_aux'); a_nhy = pprod('a_n_y'); a_nhp = pprod('a_n_pop');
% [superseded 2026-10-25, ROW SP.DY1a: the forcing is the estimated Okun map on AU_U_GAP, below] ⭑⭑⭑ M5 STEP E: THE FORCING IS AU_YHAT_NM, matching the equation, which now reads
% production's own yhat_nm. ⛔ §6 trap 2 -- the equation and the history must agree, and it
% broke WALL 1 at both of the last two steps. A history left on AU_Y_GAP would be a series
% the equation cannot generate.
fy = pval('au_l_hat_okun')*dbase.AU_U_GAP.data/100;  fp = dbase.AU_DPOP_BAR.data;   % ROW SP.DY1a: the companion's forcing (the equation and its history agree)
nh = nan(size(fy));
i0 = find(isfinite(fy) & isfinite(fp), 1);
nh(1:i0) = 0;
for t = i0+1:numel(fy)
    if isfinite(fy(t-1)) && isfinite(fp(t-1))
        nh(t) = rho_nh*nh(t-1) + a_nhy*fy(t-1) + a_nhp*fp(t-1);
    else
        nh(t) = nh(t-1);
    end
end
dbase.AU_L_HAT = dseries(nh, dbase.dates(1), 'AU_L_HAT');
assert(std(dbase.AU_L_HAT.data(isfinite(dbase.AU_L_HAT.data))) > 0, 'AU_L_HAT has no variation');

% ⭐⭐⭐ THE FREE ESTIMATE IS STILL RUN — AS A COMPARATOR — AND THE ELASTICITY IS THEN IMPOSED
% AT 1. Register: PREREG_PF_EMP_SCALE.md (2026-08-31).
%
% ⛔ WHY THE FREE ESTIMATE COULD NOT STAY IN THE MODEL. dyn_ols returns
% au_hrs_scale = 0.996898039967119. Every other O-target in AUSPAC tracks its own trend
% one-for-one (au_binv_scale 1, au_dwl_scale 1, au_hh_ypot 1, au_pq_ulc 1); this was the ONLY
% one left free. AU_NSTAR_L drifts at 4.485e-03/q, so at 0.9969 the target drifts at
% 4.472e-03 -- a shortfall of 1.3e-05 EVERY QUARTER, FOREVER. Over the 133-quarter backward
% sample that is invisible; over a 400-quarter deterministic forward solve it is an UNBOUNDED
% GAP, and the forward solve is what this AUSPAC is for.
% ⭐ THE CHAIN, MEASURED END TO END in pf_gates_auspac's W3d2/W3d3/W3d4:
%   scale 0.9969 -> AU_N_LEVEL = log(AU_N) - AU_NSTAR_L diverges LINEARLY
%   -> AU_U_GAP deviation grows 6.356x (W3d4) -> au_w_slack*AU_U_GAP drags wage growth
%   -> d(dlog AU_W) grows 2.979x (W3d3) -> the price target's drift falls (W3d2, 1.453x)
%   -> PE_MCE_AU_PQ cannot revert -> WALL W3e FAILS.
% ⭑ AND IT HID BECAUSE A **CONSTANT** DRIFT ERROR IS INVISIBLE TO A DRIFT-**SPREAD** TEST:
% AU_N scores 0.00 on pf_phase2's four-window spread. Its drift is perfectly constant -- at the
% wrong value. Four other hypotheses died on that distinction before this one was found.
%
% ⭑ THIS IS A CORRECTION **TOWARD** PRODUCTION, NOT A DEVIATION. This file's own report already
% said so: "Production imposes that unit elasticity BY CONSTRUCTION (its trend employment is an
% identity, not a regression), and AUSPAC's data does not reject it." CLAUDE.md's coefficient
% policy is explicit -- "impose theory targets, estimate speeds and short-run dynamics" -- and a
% long-run unit elasticity of employment to TREND EMPLOYMENT is a theory target.
% ⭑ THE EVIDENCE IS PRESERVED, NOT DESTROYED, which was the original author's whole reason for
% leaving it free: the free estimate is still computed and REPORTED below. 0.9969 against a
% theory value of 1 is a CONFIRMATION, and it is imposed BECAUSE the data does not reject it.
dbase = dyn_ols(dbase, {'AU_HRS_TARGET', 'AU_L_O'}, {'AU_HRS_TARGET'}, {}, ...
                {{'au_hrs_tar_const', 'au_hrs_scale'}}, rangeOLS);
emp_scale_free = pval('au_hrs_scale');            % kept for the report; NOT used by the model
emp_const_free = pval('au_hrs_tar_const');

% ⭑ IMPOSE THE COINTEGRATING VECTOR, THEN RE-ESTIMATE THE INTERCEPT AGAINST IT. Leaving the
% jointly-fitted constant would shift the target's LEVEL as well as its drift, which is not what
% is being tested: with the slope pinned at 1 the intercept is the sample mean of the residual
% object. Same rangeOLS window as the free fit, so the two are comparable.
set_param_value('au_hrs_scale', 1);
emp_lhs = dbase.AU_L_O(rangeOLS).data;
emp_rhs = dbase.AU_LSTAR_MKT_L(rangeOLS-1).data;   % ROW IG5
emp_ok  = isfinite(emp_lhs) & isfinite(emp_rhs);
assert(sum(emp_ok) > 20, 'employment: too few usable observations to re-fit au_hrs_tar_const');
set_param_value('au_hrs_tar_const', mean(emp_lhs(emp_ok) - emp_rhs(emp_ok)));

% CONTROL E1 — the imposition reached the model and the drift shortfall is GONE.
assert(pval('au_hrs_scale') == 1, 'employment E1: au_hrs_scale is not 1 after imposition');
% CONTROL E2 — the free estimate must be CLOSE to 1, or imposing it is not a confirmation but
% an override, and the disclosure below would be false. 0.9969 is 0.31 % away; 5 % is generous
% and would still fire on a genuinely different number.
assert(abs(emp_scale_free - 1) < 0.05, ...
    ['employment E2: the FREE estimate of au_hrs_scale is %.6f, more than 5 %% from the theory ' ...
     'value of 1. Imposing 1 would then be OVERRIDING the data rather than confirming it, and ' ...
     'the report''s claim that "the data does not reject it" would be false. Re-adjudicate.'], ...
    emp_scale_free);

% Single-equation companion: OLS, not SUR. SUR's efficiency gain is defined only
% across equations with different residuals and there is one equation here.
dyn_ols(dbase, {}, {'AU_L_O'}, {}, {{'au_l_o_drift', 'au_l_o_ar_L1'}}, rangeOLS);

% PAC host by NLS on the simple kind-dd target.
dbase = equation.evaluate(dbase, {'AU_L_TARGET'});
dbase.res_AU_L_MKT = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_L_MKT');   % ROW IG5
pac.initialize('pac_l');
pac.update.expectation('pac_l');
pac.estimate.nls('AU_HRS_PAC', eparams_n, dbase, rangePAC, 'annealing');

% ---- the NATIVE fit, captured BEFORE the port overwrites it (comparator only) ----------
nat_ec_n = pval('au_ecm_pac_l'); nat_L1_n = pval('au_l_pac_L1'); nat_dy_n = pval('au_l_dy');
global oo_; nat_T_n = oo_.pac.pac_l.student; nat_N_n = oo_.pac.pac_l.parnames;   % ROW DB2.2: the native fit's t (vs zero), for the anchor tests in the report

% ---- ROW L1 (register 1.-588): R89 (R-CUT lifted for the dd-form model). The EC speed stays production's b0_n -- its native estimate is
% not significant at 5 % -- and the host's lag and GDP-growth legs are RE-ESTIMATED CONDITIONAL on it (the unconstrained pair was
% fitted jointly with a 0.055 EC speed and is not coherent with b0_n). Each is adopted iff |t| >= 1.96, else its imposed value.
global oo_
% ⭐ ROW SP.C1 v2 (R212; the SET RULE, R214/R215, register §1.-806): the hours host's speeds come from ONE fit. The native joint NLS on
% market total hours (EC, L1, dy) is ADOPTED AS A SET iff EVERY member has |t| >= 1.96 (R89) and the EC speed is positive; otherwise the
% heads host's whole set is CARRIED (EC b0_n PORTED, L1/dy HELD at R195's values), disclosed. A mixture of fits is never adopted (v1's
% native EC with the held L1 oscillated, §1.-806). The conditional NLS below runs at the decided EC as a comparator only.
ec_anchor = pprod('b0_n'); HOLD_L1 = 0.7979630648079559; HOLD_DY = 0.2313605526606332;
nat_t = @(nm) nat_T_n(strcmp(nat_N_n, nm)); t_ec = nat_t('au_ecm_pac_l'); t_l1 = nat_t('au_l_pac_L1'); t_dy = nat_t('au_l_dy');
set_ok = nat_ec_n > 0 && abs(t_ec) >= 1.96 && abs(t_l1) >= 1.96 && abs(t_dy) >= 1.96;
if set_ok
    ec_live = nat_ec_n; L1_live = nat_L1_n; dy_live = nat_dy_n; stag = sprintf('ROW SP.C1 v2 SET RULE (R214/R215): the native joint NLS on market total hours, every member |t| >= 1.96 (EC %.2f, L1 %.2f, dy %.2f)', t_ec, t_l1, t_dy);
    ec_tag = ['ESTIMATED (' stag ')']; L1_tag = ec_tag; dy_tag = ec_tag;
else
    ec_live = ec_anchor; L1_live = HOLD_L1; dy_live = HOLD_DY; stag = sprintf('ROW SP.C1 v2 SET RULE: the native joint set fails (t EC %.2f, L1 %.2f, dy %.2f) -- the heads host''s set CARRIED', t_ec, t_l1, t_dy);
    ec_tag = ['PORTED (b0_n; ' stag ')']; L1_tag = ['HELD at the heads host''s record value (R195; ' stag ')']; dy_tag = L1_tag;
end
% ⭐ R379 (register §1.-1076, the principal 2026-10-29): the hours host's momentum leg (au_l_pac_L1, the AR(1) on last quarter's hours
% growth) is CALIBRATED at 0.40; the EC speed and the growth leg stay the set the SP.C1 v2 rule chose above (carried: 0.5034 / 0.231). Carried
% at 0.798 the host had a complex root pair of modulus 0.889 (period 8.4 q), the unemployment wobble (review_fixes_workflow_2026-10-27/evidence/
% hours_wobble/); 0.40 sits inside the hours data's own estimates (0.29-0.33 native, 0.36-0.63 conditional). Tested and not landed first:
% R377 (momentum 0) and R378 (the native sets; the ex-2020-21 set killed at D5). Disclosed (disclosure 35).
L1_carried = L1_live; L1_live = 0.40;
% REVIEW ROW 3.4 (register 1.-1169): the hours host's EC speed is CALIBRATED at 0.30 (AUSPAC_LK, default '0.30'; 'ported' restores the set the
% SP.C1 v2 rule chose; the h-vector and the growth-neutrality correction are re-minted at it below). The port 0.5034 is rejected by the native
% fit (0.167, s.e. 0.112, t vs the port -3.0); 0.30 is inside the native 95 % interval (upper end 0.387). With the market-gap hours target
% (row 3.1) the port gave an MCE unemployment response of 0.9 pp per 1 % of GDP after an appreciation. L1 (R379) and dy are untouched.
lk_env = getenv('AUSPAC_LK'); if isempty(lk_env), lk_env = '0.30'; end
lk_num = str2double(lk_env);
if ~strcmp(lk_env, 'ported')
    assert(isfinite(lk_num) && lk_num > 0 && lk_num < 1, 'employment REVIEW ROW 3.4: AUSPAC_LK must be ''ported'' or a speed in (0,1)');
    ec_tag = sprintf('CALIBRATED %.4f (REVIEW ROW 3.4, register 1.-1169; ported %.4f; native %.4f t %.2f, s.e. %.4f)', lk_num, ec_live, nat_ec_n, t_ec, abs(nat_ec_n/t_ec));
    fprintf('employment REVIEW ROW 3.4: hours host EC speed %.4f -> %.4f (native %+.4f, t %.2f)\n', ec_live, lk_num, nat_ec_n, t_ec);
    ec_live = lk_num;
end
xn = employment_xcovid_nls(dbase, rangePAC, eparams_n);
L1_tag = sprintf('CALIBRATED 0.40 (R379, register 1.-1076; carried %.4f; native %.4f t %.2f; ex-2020-21 native %.4f t %.2f)', L1_carried, nat_L1_n, t_l1, xn.cL1, xn.tL1);
fprintf('employment R379: host momentum au_l_pac_L1 %.4f -> 0.40 (EC %.4f, dy %.4f kept) | full-sample native EC %+.4f (t %.2f), L1 %+.4f (t %.2f), dy %+.4f (t %.2f) | ex-2020-21 native EC %+.4f (t %.2f), L1 %+.4f (t %.2f), dy %+.4f (t %.2f)\n', ...
    L1_carried, ec_live, dy_live, nat_ec_n, t_ec, nat_L1_n, t_l1, nat_dy_n, t_dy, xn.cEC, xn.tEC, xn.cL1, xn.tL1, xn.cdy, xn.tdy);
set_param_value('au_ecm_pac_l', ec_live);
eparams_c = rmfield(eparams_n, 'au_ecm_pac_l');
pac.update.expectation('pac_l');
pac.estimate.nls('AU_HRS_PAC', eparams_c, dbase, rangePAC, 'annealing');
cnd_nm = oo_.pac.pac_l.parnames; cnd_b = oo_.pac.pac_l.estimator; cnd_t = oo_.pac.pac_l.student;
cL1 = cnd_b(strcmp(cnd_nm, 'au_l_pac_L1')); tL1 = cnd_t(strcmp(cnd_nm, 'au_l_pac_L1'));
cdy = cnd_b(strcmp(cnd_nm, 'au_l_dy'));     tdy = cnd_t(strcmp(cnd_nm, 'au_l_dy'));
assert(isscalar(cL1) && isscalar(cdy) && isfinite(tL1) && isfinite(tdy), 'employment ROW L1: the conditional NLS did not return both legs');
% ---- ROW LB1 (MW5.1, R153, register 1.-708): the host's legs are taken from the ex-2020Q1-2021Q4 sample, EXACTLY (one free dummy per
% quarter, on a GENERATED estimation copy of this model -- employment_xcovid_nls.m; the dummies never reach the joint model). The
% full-sample fit above is kept as the comparator. The pandemic quarters carried the full-sample significance of the growth leg
% (research/model_build/programmes/model_weaknesses_workflow_2026-09-29/rows/ROW_MW23.md); theta_h's R138 used the same exclusion.
lb1_full = struct('cL1', cL1, 'tL1', tL1, 'cdy', cdy, 'tdy', tdy);
lb1_x = employment_xcovid_nls(dbase, rangePAC, eparams_c);
cL1 = lb1_x.cL1; tL1 = lb1_x.tL1; cdy = lb1_x.cdy; tdy = lb1_x.tdy;
fprintf('employment ROW LB1 (R153): ex-2020Q1-2021Q4 conditional NLS au_l_dy %+.6f (t %.2f), au_l_pac_L1 %+.6f (t %.2f) | full-sample comparator au_l_dy %+.6f (t %.2f), au_l_pac_L1 %+.6f (t %.2f)\n', cdy, tdy, cL1, tL1, lb1_full.cdy, lb1_full.tdy, lb1_full.cL1, lb1_full.tL1);
% ⚖ ROW DB1.4 / R195 (register §1.-753): HOLD_N holds the two estimated host coefficients at their record values (L169A, §1.-588) while the
%   belief hat is re-minted (`kind dl`), because the conditional NLS reads pe_l_hat as a regressor and would otherwise move an estimated
%   value through a specification row (verifier read (a), §1.-739). The native and conditional fits below are still computed and printed
%   as comparators; re-opening the estimation is its own row under R89.
fprintf('employment ROW SP.C1 v2: HOURS host EC %+.6f, L1 %+.6f, dy %+.6f [%s]; conditional NLS comparator L1 %+.6f (t %.2f), dy %+.6f (t %.2f); rangePAC %s..%s\n', ec_live, L1_live, dy_live, stag, cL1, tL1, cdy, tdy, char(rangePAC(1)), char(rangePAC(end)));
port_n_host = struct('au_ecm_pac_l', ec_live, 'au_l_pac_L1', L1_live, 'au_l_dy', dy_live);   % ROW SP.C1 v2
for fn = fieldnames(port_n_host)', set_param_value(fn{1}, port_n_host.(fn{1})); end
% ⚠⚠⚠ RE-MINT AT THE PORTED SPEEDS (§1.-143(5)): h and the GN correction are functions of the
% host's own EC and lag coefficients; nls left them at the native fit.
% ---- S9 R1 PROBE SWITCH (default OFF, asserted inert; PREREG_S9_R1_SPEED_ADJUDICATION.md) ----
% Declines the port overwrite above for this host when AUSPAC_R1_NATIVE names it, so the
% expectation re-mint below runs on the NATIVE fit and port_ok correctly goes FALSE (C-R1b).
r1_probe = r1_native('employment', {'au_ecm_pac_l', nat_ec_n; 'au_l_pac_L1', nat_L1_n; 'au_l_dy', nat_dy_n});
pac.update.expectation('pac_l');
port_ok = abs(pval('au_ecm_pac_l') - ec_live) < 1e-12 && abs(pval('au_l_pac_L1') - L1_live) < 1e-12 ...
       && abs(pval('au_l_dy') - dy_live) < 1e-12 && abs(pval('au_l_ygap_sr') - port_n_pre.au_l_ygap_sr) < 1e-12 ...
       && abs(pval('au_l_hat_rho') - pprod('rho_n_aux')) < 1e-12 ...
       && abs(pval('au_l_hat_y')   - pprod('a_n_y'))     < 1e-12 ...
       && abs(pval('au_l_hat_pop') - pprod('a_n_pop'))   < 1e-12 ...
       && abs(pval('au_l_dpop_rho')- pprod('rho_pop'))   < 1e-12;

% Guarded even though this target is SIMPLE and pac.print is expected to succeed:
% a shipped-code failure must never take down a run after the mint and before the
% report token (§1.-66 / §1.-71).
try
    pac.print('pac_l', 'AU_HRS_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;
    fprintf('NOTE pac.print failed on the employment target: %s\n', ME_print.message);
end

fid = fopen('employment_block_report.txt', 'w');
fprintf(fid, 'AUSPAC employment — the PAC host is MARKET TOTAL HOURS (ROW SP.C1, R212); heads are the residual. Target kind=dd (production''s n_nm, carried)\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'declared kind = %s   (§1.-46: never left to inference, even where inference agrees)\n\n', ...
        M_.pac.pac_l.kind);
fprintf(fid, 'PER-BLOCK PRECONDITION (§1.-72), read off the compiled model — and this block is\n');
fprintf(fid, 'the case that gives the ruling a THIRD outcome:\n');
fprintf(fid, '  a_n_i = 0   a_n_pi = 0   a_n_u = 0                 -> DEAD, as in mining\n');
fprintf(fid, '  a_n_y = 0.257 (= 1 - rho_n_aux) on yhat_nm_dem     -> LIVE, on a stationary GAP\n');
fprintf(fid, '  a_n_rw = -0.0159 on ln_rw_level/100 => 1.6e-4      -> live, NOT declared (§1.-99)\n');
fprintf(fid, '  a_n_pop = 1 on dln_pop_bar                        -> LIVE and the LARGEST loading\n');
fprintf(fid, '  WHERE EACH LOADING ENDED UP (read the table for what is LEFT OVER, not only for\n');
fprintf(fid, '  what is wired — the §1.-97 lesson):\n');
fprintf(fid, '    a_n_y   -> AU_Y_GAP (§1.-75)   a_n_i / a_n_pi / a_n_u -> DEAD in production\n');
fprintf(fid, '    a_n_pop -> a MEASURED DEBT (§1.-99: ported, KILLED at K7, reverted)\n');
fprintf(fid, '    a_n_rw  -> NOT DECLARED; its inherited raw-coefficient reason is retired\n');
fprintf(fid, '  verdict: DESIGN II. ⚠⚠ THE VERDICT PRINTED HERE UNTIL §1.-99 WAS "SIMPLE target\n');
fprintf(fid, '  ... AUSPAC CANNOT CONSTRUCT [the gap] ... no supply block" [superseded] —\n');
fprintf(fid, '  correct at §1.-73, void from §1.-75, and the block had ALREADY been Design II for\n');
fprintf(fid, '  several sessions while this paragraph said otherwise.\n\n');
fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed; rule P60 under R3) ====\n');
fprintf(fid, '  %-24s = %+.10f   <- %s\n', 'au_ecm_pac_l', pval('au_ecm_pac_l'), ec_tag);   % ROW SP.C1
fprintf(fid, '  %-24s = %+.10f   <- %s\n', 'au_l_pac_L1', pval('au_l_pac_L1'), L1_tag);   % ROW L1 (register 1.-588)
fprintf(fid, '  %-24s = %+.10f   <- b2_n (second lag, separate regressor)\n', 'au_l_pac_L2', pval('au_l_pac_L2'));
fprintf(fid, '  %-24s = %+.10f   <- b3_n (third lag; b4_n = 0 asserted)\n', 'au_l_pac_L3', pval('au_l_pac_L3'));
fprintf(fid, '  %-24s = %+.10f   <- b5_n / w_qn_nm on AU_YHAT_NM_DEM (both fraction; aggregate->non-mining)\n', 'au_l_ygap_sr', pval('au_l_ygap_sr'));
fprintf(fid, '  %-24s = %+.10f   <- rho_n_aux (var_n own lag)\n', 'au_l_hat_rho', pval('au_l_hat_rho'));
fprintf(fid, '  %-24s = %+.10f   <- a_n_y  ⚠ CONVENTION CHANGE, not a correction: the retired a_n_y_w was\n', 'au_l_hat_y', pval('au_l_hat_y'));
fprintf(fid, '       a_n_y/w_qn_nm = %.4f/%.4f = %.4f, right while AU_Y_GAP stood in for the LIVE yhat_nm_dem (a\n', pprod('a_n_y'), pprod('w_qn_nm'), pprod('a_n_y')/pprod('w_qn_nm'));
fprintf(fid, '       VA-weighted CONTRIBUTION). The MINT sees the BELIEF form var_n, which writes a_n_y*yhat_nm\n');
fprintf(fid, '       directly, and the core substitutes b_yhat_nm -> AU_Y_GAP 1:1. Both = a double bridge of %.3fx.\n', 1/pprod('w_qn_nm'));
fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW SP.DY1a, R335): OLS of AU_Y_GAP on AU_U_GAP/100, t %.2f, R2 %.3f, N %d, %s..%s ex 2020Q1-2021Q4;\n', 'au_l_hat_okun', pval('au_l_hat_okun'), dy1_t, dy1_r2, dy1_n, dy1_s0, dy1_s1);
fprintf(fid, '       the companion''s hat forcing au_l_hat_y*au_l_hat_okun*AU_U_GAP(-1)/100 (was the reference var_n''s AU_YHAT_NM; register §1.-1004)\n');
fprintf(fid, '  %-24s = %+.10f   <- a_n_pop, EXACTLY 1, NO /100 (dln_pop_bar is FRACTION)\n', 'au_l_hat_pop', pval('au_l_hat_pop'));
fprintf(fid, '  %-24s = %+.10f   <- rho_pop (DEMEANED dln(WAP/ERP); the §1.-99 kill regressed a NON-demeaned\n', 'au_l_dpop_rho', pval('au_l_dpop_rho'));
fprintf(fid, '       series and got 0.9863 -- structurally void now that rho_pop is a ported literal)\n');
fprintf(fid, 'imposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   the ll component''s target weight, 1 BY CONSTRUCTION; a NAMED parameter so\n', 'au_l_hat_w', pval('au_l_hat_w'));
fprintf(fid, '       pilot_gate WALL 6 can read the channel.\n');
fprintf(fid, '  ⚠ AU_DPOP_BAR is diff(AU_POP_L) = ACTUAL population growth; production''s dln_pop_bar is a TREND.\n');
fprintf(fid, '       Inherited substitution (build_dbase.m:403-405, dwelling.mod:213), restated not silently reused.\n');
fprintf(fid, '       std(AU_DPOP_BAR) = %.3e (KILL-3 floor 1e-5)\n', std(dbase.AU_DPOP_BAR.data(isfinite(dbase.AU_DPOP_BAR.data))));
fprintf(fid, '  %-24s = %+.10f   <- %s\n', 'au_l_dy', pval('au_l_dy'), dy_tag);   % ROW L1 (register 1.-588) (the parity ground 'production has no GDP-growth leg' is retired)
fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; L1 and dy per ROW L1) : %s\n', string(port_ok));
if r1_probe
    fprintf(fid, ['%s S9 R1 PROBE ACTIVE — the port overwrite was DECLINED for this host, so the\n' ...
                  '  live speeds above are the block''s OWN NATIVE FIT. PROBE RUN, never a landed\n' ...
                  '  configuration; PORT LANDED reads false BY DESIGN (control C-R1b, S9 R1).\n'], char(9888));
end
fprintf(fid, 'NATIVE FIT — comparator only, re-derived from data this cycle (no "="):\n');
fprintf(fid, '  au_ecm_pac_l  native %+.10f   ported %+.10f   ratio %.2fx\n', nat_ec_n, pval('au_ecm_pac_l'), pval('au_ecm_pac_l')/nat_ec_n);
fprintf(fid, '  au_l_pac_L1   native %+.10f   live %+.10f\n', nat_L1_n, pval('au_l_pac_L1'));   % ROW L1 (register 1.-588): the live value is no longer the port
fprintf(fid, '  au_l_dy       native %+.10f   live %+.10f\n', nat_dy_n, pval('au_l_dy'));
anchor_test(fid, 'au_ecm_pac_l', nat_ec_n, nat_T_n(strcmp(nat_N_n, 'au_ecm_pac_l')), ec_anchor, length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
anchor_test(fid, 'au_l_pac_L1', nat_L1_n, nat_T_n(strcmp(nat_N_n, 'au_l_pac_L1')), HOLD_L1, length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
anchor_test(fid, 'au_l_dy', nat_dy_n, nat_T_n(strcmp(nat_N_n, 'au_l_dy')), HOLD_DY, length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
fprintf(fid, 'CONDITIONAL NLS (ROW L1) -- the EC speed held at %.4f (ROW SP.C1: the adopted value): au_l_pac_L1 %+.6f (t %.2f), au_l_dy %+.6f (t %.2f)\n', ec_live, cL1, tL1, cdy, tdy);
fprintf(fid, '  ROW LB1 (R153): the fit above is on the EX-2020Q1-2021Q4 sample (one free dummy per quarter: %s); the full-sample comparator is au_l_pac_L1 %+.6f (t %.2f), au_l_dy %+.6f (t %.2f)\n', sprintf('%+.4f ', lb1_x.dummies), lb1_full.cL1, lb1_full.tL1, lb1_full.cdy, lb1_full.tdy);
fprintf(fid, 'NOT PORTED, S-3, sized: rho_n_aux %+.4f (target AR; LR gap response 1/(1-rho) = %.2fx impact — the pQ\n', pprod('rho_n_aux'), 1/(1-pprod('rho_n_aux')));
fprintf(fid, '  S-3(a) class) -- ⭑ rho_n_aux and a_n_pop are NOW PORTED (M3 STAGE A); the §1.-99 KILL is VOID:\n');
fprintf(fid, '  it regressed a NON-demeaned population series and got rho 0.9863, and b0_n is imposed post-NLS.\n');
fprintf(fid, '  a_n_rw %+.4f on AU_RW_L(-1) is STILL NOT PORTED -- M4 (the real wage is entangled with employment).\n', pprod('a_n_rw'));
fprintf(fid, '  (a marginal kind-ll contribution; recorded, not risked).\n\n');
fprintf(fid, 'estimated:\n');
for nm = {'au_hrs_tar_const','au_l_o_drift','au_l_o_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\n⭐⭐⭐ au_hrs_scale IS NOW IMPOSED AT 1, AND THE FREE ESTIMATE IS KEPT AS A COMPARATOR.\n');
fprintf(fid, '  free (dyn_ols, rangeOLS)  au_hrs_scale = %+.12f   au_hrs_tar_const = %+.10f\n', emp_scale_free, emp_const_free);
fprintf(fid, '  IMPOSED                   au_hrs_scale = %+.12f   au_hrs_tar_const = %+.10f\n', pval('au_hrs_scale'), pval('au_hrs_tar_const'));
fprintf(fid, '  CONTROL E1 (the imposition reached the model)                     : PASS\n');
fprintf(fid, '  CONTROL E2 (the free estimate is within 5%% of 1, so this CONFIRMS): PASS\n');
fprintf(fid, '⛔ WHY. Every other O-target in AUSPAC tracks its trend one-for-one (au_binv_scale,\n');
fprintf(fid, 'au_dwl_scale, au_hh_ypot, au_pq_ulc all 1); this was the ONLY one left free. AU_NSTAR_L\n');
fprintf(fid, 'drifts at 4.485e-03/q, so at 0.9969 the target drifted at 4.472e-03 -- short by\n');
fprintf(fid, '1.3e-05 EVERY QUARTER, FOREVER. Invisible over 133 backward quarters; an UNBOUNDED GAP\n');
fprintf(fid, 'over a 400-quarter deterministic forward solve, which is what this auspac is for.\n');
fprintf(fid, '⭐ MEASURED CHAIN (pf_gates_auspac W3d2/W3d3/W3d4): AU_N_LEVEL diverges linearly ->\n');
fprintf(fid, 'AU_U_GAP deviation grows 6.356x -> d(dlog AU_W) grows 2.979x -> the price target''s\n');
fprintf(fid, 'drift falls 1.453x -> PE_MCE_AU_PQ cannot revert -> WALL W3e FAILS.\n');
fprintf(fid, '⭑ IT HID BECAUSE A CONSTANT DRIFT ERROR IS INVISIBLE TO A DRIFT-SPREAD TEST: AU_N\n');
fprintf(fid, 'scores 0.00 on pf_phase2''s four-window spread. Perfectly constant, at the wrong value.\n');
fprintf(fid, '⭑ A CORRECTION TOWARD PRODUCTION, NOT A DEVIATION -- this report already said\n');
fprintf(fid, 'production imposes the unit elasticity BY CONSTRUCTION. CLAUDE.md: "impose theory\n');
fprintf(fid, 'targets, estimate speeds and short-run dynamics". The evidence the free estimate gave\n');
fprintf(fid, 'is PRESERVED above rather than destroyed, which was the reason it was left free.\n');
fprintf(fid, '\n⚠⚠ THE SCALE DRIVER CHANGED AT §1.-77, AND THE FREE ESTIMATE IS THE RESULT.\n');
fprintf(fid, 'Until then the O-target was an accelerator on OBSERVED output and au_hrs_scale was\n');
fprintf(fid, 'the ONE auspac target elasticity that was estimated — 0.6661 — disclosed at §1.-73\n');
fprintf(fid, 'with its reason: "AUSPAC has no productivity trend to impose unit homogeneity\n');
fprintf(fid, 'against; imposing 1 would make employment grow at GDP''s rate". THAT REASON IS\n');
fprintf(fid, 'VOID: AUSPAC has a supply block, and production''s own decomposition is\n');
fprintf(fid, 'ln_N = ln_N_star + ln_n_level (au_pac.mod:2607) with ln_N_star = population x\n');
fprintf(fid, 'participation x (1 - u*), i.e. TREND EMPLOYMENT, the PAC block error-correcting\n');
fprintf(fid, 'only the GAP on top of it. The driver is now AU_NSTAR_L.\n');
fprintf(fid, '[SUPERSEDED 2026-08-31 -- the elasticity is now IMPOSED, see the block above]\n');
fprintf(fid, 'THE ELASTICITY WAS LEFT FREE RATHER THAN IMPOSED, and it comes out at\n');
fprintf(fid, '  au_hrs_scale = %+.10f  against the theory value of 1.\n', pval('au_hrs_scale'));
fprintf(fid, 'Production imposes that unit elasticity BY CONSTRUCTION (its trend employment is\n');
fprintf(fid, 'an identity, not a regression), and AUSPAC''s data does not reject it. That is a\n');
fprintf(fid, 'stronger statement than imposing it would have been, and imposing would have\n');
fprintf(fid, 'destroyed the evidence — 0.6661 on observed GDP and ~1.00 on trend employment is\n');
fprintf(fid, 'the same data saying the second object is the right one.\n');
fprintf(fid, '\n⚠ THE §1.-73 DEBT IS DISCHARGED (§1.-75). This block was SIMPLE because a_n_y = 0.257\n');
fprintf(fid, 'sat on an output gap AUSPAC could not construct — the third outcome,\n');
fprintf(fid, 'LIVE-BUT-UNAVAILABLE. The supply block constructs it, so the block is now DESIGN II\n');
fprintf(fid, 'and the loading is READ from production. ⚠ Until P60 this said "IMPOSED at\n');
fprintf(fid, 'production''s own value with NO unit bridge ... ports verbatim" [superseded]: production\n');
fprintf(fid, 'loads yhat_nm_dem/w_qn_nm, so the aggregate-gap weight is a_n_y/w_qn_nm (above).\n');
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f\n', 'au_beta_discount_l', pval('au_beta_discount_l'));
fprintf(fid, '\n(the old "comparators vs production" table is the NATIVE FIT section above since P60)\n');
fprintf(fid, '\n⚠⚠ NOT PORTED, and both reasons were RE-ADJUDICATED at §1.-99 rather than inherited.\n');
fprintf(fid, 'THE POPULATION LEG (a_n_pop = 1, the LARGEST coefficient in production''s target)\n');
fprintf(fid, 'stood unported because "the bridge carries no population trend" [superseded] —\n');
fprintf(fid, 'false since §1.-96 built AU_POP_L for the ih scarcity port. It WAS ported and the\n');
fprintf(fid, 'port was KILLED AT K7 and reverted: the perceived population-growth law estimates\n');
fprintf(fid, 'at rho = 0.9863, a near unit root in a kind-ll (stationary) slot, which halved this\n');
fprintf(fid, 'host''s EC speed (0.0717 -> 0.0305) and slowed the PESTAR fixed-point contraction\n');
fprintf(fid, '0.9097 -> 0.9501 until the terminal condition stopped solving to its correctness\n');
fprintf(fid, 'wall. It is now a MEASURED debt; the attempt is archived and four options are with\n');
fprintf(fid, 'the principal. ⚠ The kind-ll persistence ceiling is bracketed: 0.9775 works, 0.9863\n');
fprintf(fid, 'does not. THE REAL-WAGE LEG (a_n_rw): its "immaterial at 1.6e-4" is a\n');
fprintf(fid, 'RAW-COEFFICIENT argument of the class §1.-98 withdrew for a_pQ_u, and WALL 6 is a\n');
fprintf(fid, 'CONTRIBUTION test; its SECOND reason survives either way — AUSPAC''s real wage is\n');
fprintf(fid, 'ENTANGLED with employment itself (AU_W''s host reads diff(log(AU_YER/AU_N))).\n');
fprintf(fid, 'Employment enters NO identity: it is a labour-block host, so it reads the demand\n');
fprintf(fid, 'side and does not feed back into it until wages migrate.\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_l') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
incp = fullfile('employment','model','pac-expectations','pac_l-expression.inc');
if isfile(incp)
    fprintf(fid, '\nunrolled PAC expectation:\n%s\n', fileread(incp));
else
    fprintf(fid, '\nunrolled PAC expectation: .inc ABSENT (pac.print ok = %s)\n', string(pacprint_ok));
end
fprintf(fid, '\n=== M6 STAGE 7 STEP I: dln_n_3 (au_pac.mod:2749) ===\n');
fprintf(fid, '  AU_DLN_L3 = AU_DLN_L2(-1), production verbatim. No parameter, no residual.\n');
fprintf(fid, '⛔ INERT ON ARRIVAL -- AND INERT IN PRODUCTION TOO. dln_n_3 is read by ZERO\n');
fprintf(fid, '   production equations and is REPORTING-ONLY in the coverage inventory, so a auspac\n');
fprintf(fid, '   AU_DLN_L3 that nothing reads REPRODUCES that inertness rather than inventing it.\n');
fprintf(fid, '   The host still stops at AU_DLN_L2 -- production''s own au_l_pac_L2 structure.\n');
fprintf(fid, '⭑ CONTROL I-C1 asserts the chain IS a chain on history (AU_DLN_L3(t) == AU_DLN_L2(t-1)\n');
fprintf(fid, '   to 1e-14). An off-by-one lag is invisible to every gate -- right variance, right\n');
fprintf(fid, '   movement -- so this assertion is the only place it could ever be caught.\n');

fprintf(fid, '\nEMPLOYMENT BLOCK: PORTED\n');
fclose(fid);

% ⛔ AU_L_HAT and AU_DPOP_BAR MUST be cherrypicked: each block law is that state's ONLY law, so
% without them aggregate() silently resolves the state exogenous-from-dbase and the channel is
% DEAD while every wall stays green (the AU_YH_RATIO / AU_IH_HAT case, and Check S's class).
% ⚠ AU_L_TARGET stays the BELIEF form -- unlike dwelling there is NO _LIVE AUSPAC, because
% production's belief and live employment targets agree on every leg this port carries (§3.3).
cherrypick('employment', fullfile('..', 'simulation', 'estimation', 'employment'), ...
    {'AU_HRS_PAC', 'AU_HRS_TARGET', 'AU_L_TARGET', 'AU_DLN_L1', 'AU_DLN_L2', 'AU_DLN_L3', ...
     'AU_L_HAT', 'AU_DPOP_BAR'}, false);

% ⭑ E7: THE ONE PLACE A GREEN CHECK B WOULD NOT BE PROOF. If a law is omitted from the
% cherrypick list it "does not fail loudly" (§1.-99 FINDINGS §2) -- and here there is no
% identity wall to catch it. The mint reads PARAMETERS, so h stays 0.588 and Check B reads
% GREEN while the joint model's channel is dead. So assert the laws actually ARRIVED.
% ⚠ cherrypick writes a DIRECTORY of .inc fragments, not a single <block>.inc. The first
% version of this assert read '../simulation/estimation/employment.inc', which does not
% exist -- so it ABORTED THE BLOCK for its own reasons AFTER the port had landed and the
% report token was written, and it skipped dbase.save. That is §5.4's lesson exactly: a
% verification step that fails for its own reasons is as misleading as none.
cp_dir = fullfile('..', 'simulation', 'estimation', 'employment');
cp_txt = fileread(fullfile(cp_dir, 'model.inc'));
cp_end = fileread(fullfile(cp_dir, 'endogenous.inc'));
for nm = {'AU_L_HAT', 'AU_DPOP_BAR'}
    assert(contains(cp_txt, [nm{1} ' =']), ...
        ['cherrypick: %s has no LAW in the aggregated block. aggregate() will resolve it ' ...
         'exogenous-from-dbase and the channel will be DEAD while every wall stays green.'], nm{1});
    assert(contains(cp_end, nm{1}), ...
        'cherrypick: %s is not ENDOGENOUS in the aggregated block.', nm{1});
end
fprintf('cherrypick: AU_L_HAT and AU_DPOP_BAR arrived with their laws\n');

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('employment block: estimated, cherrypicked\n');
type('employment_block_report.txt');
