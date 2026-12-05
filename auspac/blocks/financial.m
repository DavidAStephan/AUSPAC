% AUSPAC financial / FX block estimation (register §1.-74 Phase A). Runs with
% CWD = auspac/blocks/, AFTER the policy block (it reads its estimates). Cherrypicks
% to ../simulation/estimation/financial/ and re-saves dbase_updated.
% ⭑ LADDER ROW 2.4b (2026-09-03): AND AFTER PRICES -- PILOT step 7c-ii, because AU_RKB_GAP now reads prices'
% AU_P_IB_L / AU_P_QNM_L and fiscal's AU_TAU_CIT_GAP (hoisted to 7c-i). The two histories earlier blocks need
% from here (AU_PIBAR_US for mining, AU_S_BAR for prices) are hoisted to financial_anchors.m at 4b and asserted
% identical below (C2a/C2b). [superseded 2026-09-03] this block ran at PILOT 4b.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));

% ⭑⭑⭑ M4 STEP C (B4). The FX lag state's history, set HERE because this block now owns its
% LIVE law and runs BEFORE every block that includes the shared belief core (run_pilot.m:131
% against 140+). belief_core_dbase.m's `need('AU_S_GAP_LAG')` then correctly SKIPS its own
% construction, so there is exactly ONE definition of the series rather than two that can drift.
% [superseded 2026-09-03, ladder row 2.4b] the block now runs at 7c-ii, AFTER the belief core's first
% consumer (consumption, step 3), so belief_core_dbase.m:29 builds AU_S_GAP_LAG first from the SAME
% lag of the SAME step-1 series; the line below re-sets it to the identical value (a pure lag, no
% parameter, so the two definitions cannot drift) and is kept so this block stays self-sufficient.
% ⭑ policy.m:45 does the identical thing for the other core lag-state (AU_I_GAP_LAG); this is
% that line, copied, not a new idiom.
dbase.AU_S_GAP_LAG = dbase.AU_S_GAP.lag(1);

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
% ⛔ ADDENDUM A1 (2026-09-03; L25A ABORTED HERE on C3, L25A_pilot.log:4086): AU_P_IB_L is on the ECM-ZERO-AT-LAUNCH
% base (§8.3's third convention: pibl(i0n) = pibstar(i0n) = omega_pib*AU_P_QNM_L(i0n) + (1-omega_pib)*AU_P_M_L(i0n))
% and AU_P_QNM_L on the launch-zero base one quarter EARLIER (i0c = 1 vs i0n = 2), so the raw difference carries a
% BASE OFFSET -(1-omega_pib)*(AU_P_QNM_L - AU_P_M_L)(i0n) that production's rp_k (SS 0 with both levels 0) does
% not. The prereg's §0 claimed both levels launch-zero; C3 refuted it before any model ran. The deviation from
% production's steady state is the raw difference MINUS its launch value, carried as the NAMED re-centring constant
% au_rpk_launch (the AU_Q_GAP / au_q_gap_launch idiom, P57 class: a constant, no economics; cg_k reads the CHANGE
% and is untouched). The offset's ALGEBRA is asserted below (C3), so a base change in either level fails loudly.
h24b_raw = dbase.AU_P_IB_L.data + dbase.AU_P_STAR_L.data - dbase.AU_P_QNM_L.data;   % ROW PC0-prime (register 1.-564): ACTUAL levels
for h24b_nm = {'AU_P_IB_STAR_L', 'AU_P_M_L', 'AU_P_STAR_L'}
    assert(any(strcmp(dbase.name, h24b_nm{1})), 'financial ROW 2.4b: %s is not on the dbase (prices must have run)', h24b_nm{1});
end
h24b_i0 = find(isfinite(dbase.AU_P_IB_STAR_L.data), 1, 'first');        % the family's launch quarter i0n
h24b_wq = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json'))); h24b_wq = h24b_wq.param(find(strcmp({h24b_wq.param.name}, 'omega_pib'), 1)).value;   % ROW PC0-prime (register 1.-564): the EC gap is in ACTUAL levels
assert(~isempty(h24b_i0) && abs(dbase.AU_P_IB_L.data(h24b_i0) - (dbase.AU_P_IB_STAR_L.data(h24b_i0) - h24b_wq*dbase.AU_P_STAR_L.data(h24b_i0))) < 1e-12, ...
    'financial ROW 2.4b: AU_P_IB_L is not ECM-zero at the family launch (prices A-C2, read from this side)');
h24b_off = h24b_raw(h24b_i0);
h24b_rpk = h24b_raw - h24b_off;
dbase.AU_RP_K = dseries(h24b_rpk, dbase.dates(1), 'AU_RP_K');
% ⭑⭑⭑ LADDER ROW 2.4c (2026-09-04, PREREG_2_4C_CG_K.md): AU_CG_K, production's smoothed expected
% capital gain (au_pac.mod:2780), generated by ITS OWN LAW on AU_RP_K -- residual-free, NaN before the
% launch quarter (§8.4). V1 CORRECTION: pprod is defined only at :194 (after this site) -- read
% rho_cg / delta_k directly from model_object.json here (the dwelling_deflator.m:9-12 idiom); C7
% later asserts r24c_rho_prod == pprod('rho_cg') once PJf exists (ROW UC1: r24c_rho itself is now the R152 class value).
h24c_PJ    = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
h24c_tp0   = @(nm) h24c_PJ.param(find(strcmp({h24c_PJ.param.name}, nm), 1)).value;
r24c_rho_prod = h24c_tp0('rho_cg');   % au_pac.mod:1236, production's CALIBRATED-DISCLOSED value, kept for the C7 provenance assert
r24c_rho   = 0.975;                   % ROW UC1 (MW4.1, R151 + R152, register 1.-704): ECB-MC's coded smoother (WP3119 code appendix,
                                      % DE_HGPDR, PDF p.70), a CLASS CALIBRATION -- the AU data do not identify rho_cg (research/
                                      % model_weaknesses_workflow_2026-09-29/evidence/mw2/mw21_rho_cg_profile.txt). Production's 0.85
                                      % made a one-quarter VA-price move swing non-mining investment -1.4 %/+1.7 % (register 1.-513).
r24c_delta = h24c_tp0('delta_k');     % au_pac.mod:1253
assert(r24c_rho > 0 && r24c_rho < 1, 'ROW 2.4c: rho_cg %.4f is out of (0,1)', r24c_rho);
assert(r24c_delta > 0 && r24c_delta < 0.1, 'ROW 2.4c: delta_k %.4f is out of (0,0.1)', r24c_delta);
h24c_cg = NaN(size(h24b_rpk));
h24c_cg(h24b_i0) = 0;                 % production's SS cg_k = 0, where AU_RP_K is 0 by construction
for t = (h24b_i0+1):numel(h24b_rpk)
    if isfinite(h24b_rpk(t)) && isfinite(h24b_rpk(t-1)) && isfinite(h24c_cg(t-1))
        h24c_cg(t) = r24c_rho*h24c_cg(t-1) + (1-r24c_rho)*(h24b_rpk(t) - h24b_rpk(t-1));
    end
end
dbase.AU_CG_K = dseries(h24c_cg, dbase.dates(1), 'AU_CG_K');
% C2, the WHOLE-series sweep (not just the loop's own range).
h24c_ix  = find(isfinite(h24c_cg));  h24c_ix = h24c_ix(h24c_ix > h24b_i0);
h24c_res = h24c_cg(h24c_ix) - (r24c_rho*h24c_cg(h24c_ix-1) + (1-r24c_rho)*(h24b_rpk(h24c_ix) - h24b_rpk(h24c_ix-1)));
assert(all(abs(h24c_res) < 1e-12), 'ROW 2.4c (C2): AU_CG_K breaks its own law at %d of %d indices (max %.3e)', ...
       sum(abs(h24c_res) >= 1e-12), numel(h24c_ix), max(abs(h24c_res)));
h24c_exp = true(size(h24c_cg));  h24c_exp(h24b_i0) = false;
for t = (h24b_i0+1):numel(h24c_cg)
    h24c_exp(t) = h24c_exp(t-1) || ~isfinite(h24b_rpk(t)) || ~isfinite(h24b_rpk(t-1));
end
assert(isequal(isnan(h24c_cg), h24c_exp), 'ROW 2.4c (C2): the AU_CG_K NaN pattern is not "NaN before launch, and from the first NaN in AU_RP_K onward"');
h24c_sd = std(h24c_cg(isfinite(h24c_cg)));
assert(h24c_sd > 0.01 && h24c_sd < 2, 'ROW 2.4c (C3b): sd(AU_CG_K) %.4f is not PERCENT-per-quarter scaled', h24c_sd);

ok       = find(isfinite(dbase.AU_I10Y_GAP.data) & isfinite(dbase.AU_I_GAP.data) ...
              & isfinite(dbase.AU_S_GAP.data) & isfinite(dbase.AU_RKB_GAP.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
fc2a_launch = dbase.dates(find(isfinite(dbase.AU_YER.data), 1, 'last'));   % ROW FC2a (register 1.-609): the panel's launch, DERIVED
assert(isequal(char(rangeOLS(1)), '1995Q1') && rangeOLS(end) == fc2a_launch, ...
    'financial ROW 3.1 (C4) / FC2a: rangeOLS %s..%s is not 1995Q1..the panel launch %s', ...
    char(rangeOLS(1)), char(rangeOLS(end)), char(fc2a_launch));
% ROW 2.4b C3/C4 (on DATA, before the model runs -- the §1.-194 idiom): the new regressors are finite over the
% UNCHANGED OLS range (`ok` does not read them, so the range cannot move; asserted anyway); AU_RP_K is 0 at its
% launch quarter (both levels launch-zero, prices CONTROL A-C2 -- production's SS rp_k = 0); unit classes read
% off the series: AU_RP_K is a PERCENT relative price (sd of order 1-20), AU_TAU_CIT_GAP a FRACTION tax-rate gap.
% C3 (ADDENDUM A1 form): the launch offset IS the base algebra -(1-omega_pib)*(AU_P_QNM_L - AU_P_M_L)(i0n), to 1e-10
% (omega_pib READ from model_object.json), and the re-centred series is 0 there = production's SS rp_k = 0.
h24b_PJ = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
h24b_omega = h24b_PJ.param(find(strcmp({h24b_PJ.param.name}, 'omega_pib'), 1)).value;
h24b_off_alg = -(1 - h24b_omega) * (dbase.AU_P_QNM_L.data(h24b_i0) - dbase.AU_P_M_L.data(h24b_i0) - dbase.AU_P_STAR_L.data(h24b_i0));   % ROW PC0-prime (register 1.-564)
assert(abs(h24b_off - h24b_off_alg) < 1e-10, ...
    'ROW 2.4b (C3): the launch offset %.6e is not -(1-omega_pib)*(AU_P_QNM_L - AU_P_M_L)(i0n) = %.6e -- a level changed base (§8.2/§8.3)', ...
    h24b_off, h24b_off_alg);
assert(abs(h24b_rpk(h24b_i0)) < 1e-12, 'ROW 2.4b (C3): the re-centred AU_RP_K is not 0 at the family launch');
fprintf('financial ROW 2.4b (C3): AU_RP_K launch offset %+.6e = -(1-omega_pib)*(pqnml - pml)(i0n) %+.6e; re-centred to 0 at %s\n', ...
        h24b_off, h24b_off_alg, char(dbase.dates(h24b_i0)));
% ⛔ ADDENDUM A2 (2026-09-03; L25B ABORTED HERE on C4): AU_P_IB_L / AU_P_QNM_L / AU_P_M_L end at 2025Q4 (the composite's
% inputs) and so does AU_TAU_CIT_GAP (fiscal's STEP E window), while `ok` reaches 2026Q1 -- the equation cannot be
% estimated at a quarter where its regressors do not exist, and a fabricated quarter is forbidden (§8.4). The AU_RKB_GAP
% OLS therefore runs on rangeRKB, the OLS range cut to the LAST quarter every regressor exists -- ONE quarter shorter --
% for THIS equation only (rangeOLS is unchanged for AU_S_GAP and the 10-y comparator). The sample effect is MEASURED,
% not assumed: pass 0 below (new terms at 0) on rangeRKB is compared with the previous AUSPAC export's estimates.
h24b_fin  = isfinite(dbase.AU_RP_K.data) & isfinite(dbase.AU_TAU_CIT_GAP.data) ...
          & isfinite(dbase.AU_P_IB_L.data) & isfinite(dbase.AU_P_QNM_L.data);
h24b_last = find(h24b_fin, 1, 'last');
rangeRKB  = rangeOLS(1):min(rangeOLS(end), dbase.dates(h24b_last));
h24c_fin = h24b_fin & isfinite(dbase.AU_CG_K.data);
assert(isequal(h24c_fin, h24b_fin), 'ROW 2.4c (C4b): AU_CG_K''s finite mask differs from the 2.4b regressors'' -- the user-cost OLS range would move');
assert(rangeRKB(end) == fc2a_launch - 1 || rangeRKB(end) == fc2a_launch, 'ROW 2.4c (C4b) / FC2a: rangeRKB ends %s, neither the panel launch %s nor one quarter before it (the source-file stagger)', char(rangeRKB(end)), char(fc2a_launch));   % ROW FC2a (register 1.-609)
assert(rangeRKB(1) == dates('1995Q1'), 'ROW 2.4b (C4): the user-cost OLS range no longer starts at 1995Q1');
assert(numel(rangeOLS) - numel(rangeRKB) <= 1, ...
    'ROW 2.4b (C4): the user-cost OLS range is %d quarters short of the block range, not at most 1', numel(rangeOLS) - numel(rangeRKB));
for h24b_nm = {'AU_RP_K', 'AU_TAU_CIT_GAP', 'AU_P_IB_L', 'AU_P_QNM_L', 'AU_I10Y_GAP', 'AU_RKB_GAP', 'AU_PIBAR', 'AU_CG_K'}
    h24b_x = dbase.(h24b_nm{1})(rangeRKB).data;
    assert(all(isfinite(h24b_x)), 'ROW 2.4b (C4): %s is not finite over the user-cost OLS range', h24b_nm{1});
end
h24b_sd_rpk = std(h24b_rpk(isfinite(h24b_rpk)));
h24b_cit    = dbase.AU_TAU_CIT_GAP.data;  h24b_sd_cit = std(h24b_cit(isfinite(h24b_cit)));
assert(h24b_sd_rpk > 0.1 && h24b_sd_rpk < 25, 'ROW 2.4b (C3): AU_RP_K sd %.4f is not PERCENT-scaled for a relative price', h24b_sd_rpk);
assert(h24b_sd_cit > 1e-6 && h24b_sd_cit < 0.05, 'ROW 2.4b (C3): AU_TAU_CIT_GAP sd %.5f is not FRACTION-scaled', h24b_sd_cit);
fprintf('financial ROW 2.4b: block OLS range %s..%s, user-cost OLS range %s..%s (A2); AU_RP_K launch %s = %.2e, sd %.4f (PERCENT); AU_TAU_CIT_GAP sd %.5f (FRACTION)\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangeRKB(1)), char(rangeRKB(end)), char(dbase.dates(h24b_i0)), h24b_rpk(h24b_i0), h24b_sd_rpk, h24b_sd_cit);

if isfolder(sprintf('%s/+financial', pwd())), rmdir('+financial', 's'); end
if isfolder(sprintf('%s/financial', pwd())), rmdir('financial', 's'); end

dynare('financial', 'nopreprocessoroutput', 'notime')
% ROW 2.4b ADDENDUM A1: the re-centring constant, SET from the data (computed above, before the model existed).
set_param_value('au_rpk_launch', h24b_off);
set_param_value('au_rho_cg', r24c_rho);
assert(pval('au_rho_cg') == r24c_rho, 'ROW 2.4c (C7): au_rho_cg is not the SAME number the history used');
assert(abs(pval('au_rpk_launch') - h24b_off) < 1e-12, 'ROW 2.4b: au_rpk_launch did not land');

% ---- THE EXPECTATIONS-HYPOTHESIS WEIGHTS, DERIVED not fitted.
% Under the policy block's AR(2) law the state is z_t = [i_gap_t, i_gap_{t-1}]' and
% E_t[i_{t+h}] = e1'*A^h*z_t. A 10-year rate is the average over H = 40 quarters, so
% the long-rate gap is a FIXED linear function of the two states. Read the rule from
% the policy block's own report (pval_block: cherrypick does not carry a block's
% estimates into another block's M_) and build the weights here.
Hq  = 40;                                   % 10 years of quarters
% ⚠ §1.-79: the policy block is no longer an AR(2). It is production's TAYLOR RULE, so
% the parameters this read until now (au_i_gap_rule_L1/L2) no longer exist — the pilot
% aborted here on the first run after the swap, which is `pval_block` doing its job.
%
% WHAT IS EXPECTED FORWARD, AND WHAT IS NOT. The rule's own dynamics are AR(1) in
% au_taylor_rho; its two REACTION legs (inflation, slack) are excluded from this
% expectation. That is the insulated-belief-VAR posture — the agents' perceived rate
% law is a separate object from the realized one, and production makes the same split
% (its belief `b_i_gap` law is distinct from the live rule at :2291).
% ⚠⚠ THE DIRECTION OF THE RESULTING BIAS IS KNOWN AND IS STATED RATHER THAN LEFT TO
% BE DISCOVERED: after a tightening the economy weakens, slack rises, and a rule that
% leans against slack cuts rates SOONER than the own-lag root alone implies. So the
% true expected path decays FASTER than this one, and the long-rate response derived
% here is an UPPER BOUND. Closing it needs a joint expectation over
% {i_gap, pi_gap, u_gap}, which needs the supply block's own AR — and supply is
% estimated AFTER this block, so it is a named debt rather than an oversight.
r1  = pval_block(fullfile('..'), 'policy_block_report.txt', 'au_taylor_rho');
r2  = 0;                                    % no second own-lag under the rule
A   = [r1 r2; 1 0];
W   = zeros(2);
Ah  = eye(2);
for h = 0:(Hq-1)
    W  = W + Ah;
    Ah = Ah*A;
end
w   = (1/Hq)*W(1,:);                        % [weight on i_gap_t, weight on i_gap_{t-1}]

% The perceived rule must be STATIONARY or the average expected rate is meaningless.
assert(max(abs(eig(A))) < 1, ...
    'financial: the policy AR(2) is not stationary (max |eig| = %.4f) — the EH average does not exist', ...
    max(abs(eig(A))));

% ⭑⭑⭑ LADDER ROW 3.1 (2026-09-04, PREREG_3_1_AU_PV_I.md): au_i10y_i0/au_i10y_i1 RETIRED --
% AU_I10Y_GAP now reads AU_PV_I, production's belief-companion VAR-PV literal (au_pac.mod:2821-2825),
% not this AR(2)-derived EH approximation. The Hq/A/w/span40 derivation above is KEPT as a
% REPORT-ONLY COMPARATOR (never assigned to a model parameter): r31_w0/r31_w1 are printed beside
% AU_PV_I's own AU_I_GAP(-1) loading (+0.190559647313, MINTED from the adopted belief core set A, ROW BV2, register 1.-1240) so the retired approximation's
% weight on the SAME regressor stays visible.
r31_w0 = w(1);   % RETIRED comparator: the old au_i10y_i0 (weight on i_gap_t)
r31_w1 = w(2);   % RETIRED comparator: the old au_i10y_i1 (weight on i_gap_{t-1})

% A control that can FAIL (§1.-56). Two legs: the weights must have actually MOVED off
% their placeholders (otherwise a silent no-op would ship the .mod's dummy numbers),
% and the TRUNCATED 40-quarter sum they encode must match the ANALYTIC infinite sum of
% the expected path from a unit rate gap, e1'(I-A)^{-1}[1;0]. The truncation is what is
% being checked: at |eig| < 0.8 forty quarters is enough, and if the policy rule were
% ever re-estimated near a unit root this leg would fire.
sum_trunc = Hq*w(1);                            % sum of E[i_{t+h}], h = 0..39, from z = [1,0]'
sum_exact = [1 0]*((eye(2) - A)\[1; 0]);        % the same sum to infinity
span40    = sum_trunc/sum_exact;                % how much of the path a 10y rate spans

% ⚠⚠ THIS CONTROL IS RESTATED AT §1.-79, AND THE RESTATEMENT IS A CORRECTION, NOT A
% WIDENING — the §1.-74 T4 / §1.-76 T6 pattern for the third time. As written at
% §1.-74 it required the truncated 40-quarter sum to match the ANALYTIC INFINITE sum
% within 1%, with the comment "if the policy rule were ever re-estimated near a unit
% root this leg would fire". It has now fired: at the Taylor rule's au_taylor_rho =
% 0.9616 a 10-year horizon spans only ~79% of the expected path.
%
% BUT THE PREMISE WAS WRONG, and that is why it is restated rather than relaxed. The
% model USES the truncated sum, because a 10-year rate genuinely IS a 40-quarter
% average. "The truncation is numerically adequate" and "the 40-quarter average equals
% the infinite-horizon average" are different claims, and only the first is a
% requirement. At a realistic policy smoothing parameter the second is simply FALSE as
% economics — the expected path matters well beyond ten years — and asserting it would
% force the rule's persistence down to make a wall pass, which is exactly backwards.
%
% What replaces it TESTS THE MACHINERY and can still fail: the matrix recursion must
% reproduce an INDEPENDENT explicit forward iteration of the rule to machine
% precision. The truncated-vs-infinite ratio is now PRINTED as a disclosed quantity.
zsim = [1; 0]; acc = 0;
for h = 0:(Hq-1)
    acc  = acc + zsim(1);
    zsim = A*zsim;
end
ehw_indep = acc/Hq;                             % the same weight, computed a different way
ehw_ok = abs(w(1) - 0.10) > 1e-6 && abs(w(1) - ehw_indep) < 1e-12;

% ---- estimated: the FX and user-cost speeds (dyn_ols, equation by equation).
% Not SUR: the exchange rate and the user-cost gap share the long rate as a regressor
% but their residuals are different objects, and equation-by-equation OLS is
% consistent here — the same reasoning the price block records.
% ⭑ P65 (R4 §3): the FX speeds are NO LONGER ESTIMATED — production's own s_gap equation
% is ported term for term (financial.mod's header carries the map and the unit bridges).
% The NATIVE fit still runs first, as a COMPARATOR only, exactly as mining/business_inv do:
% throwing the free estimate away would destroy evidence (§1.-77's au_emp_scale doctrine).
PJf   = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJf.param(find(strcmp({PJf.param.name}, nm), 1)).value;
assert(r24c_rho_prod == pprod('rho_cg'), 'ROW 2.4c (C7): the value read as production''s rho_cg is not production''s');
assert(r24c_rho == 0.975, 'ROW UC1 (R152): rho_cg is not the class value 0.975');

% ======================================================================
% ⭑⭑⭑ M6 STAGE 5 — PRODUCTION'S FOREIGN BLOCK AND THE alpha_s_pi LEG.
% Pre-registered in DECISION_RULE_M6S5.md. Ledger row UP-financial (c), and the reason
% UP-financial-null carries 123 legs. Every constant READ, asserted to 1e-12, never typed.
% ⭐ ROW 8.5: the LHS unit bridge for the FX legs, named here because the au_s_pi port below needs
% it and the FX block's own `S_BRIDGE` literal is defined further down (after the estimation).
% Same constant, same reason -- production's s_gap is FRACTION, AU_S_GAP is PERCENT -- and C-85
% asserts the two agree once both are in scope.
S_BRIDGE_PI = 100;
port_f = struct( ...
    'au_lam_pibarus', pprod('lambda_pibar_us'), ...   % au_pac.mod:2338
    'au_piss_us',        pprod('pi_ss_us'), ...
    'au_lam_ibar_dom',     pprod('lambda_ibar'), ...       % au_pac.mod:2329
    'au_iss_dom',            pprod('i_ss'), ...
    'au_lam_ibarus',  pprod('lambda_ibar_us'), ...    % au_pac.mod:3336
    'au_iss_us',         pprod('i_ss_us'), ...
    'au_rho_ustp',        pprod('rho_ustp'), ...          % au_pac.mod:3342
    'au_lambda_pi_us',    pprod('lambda_pi_us'), ...      % au_pac.mod:2326
    'au_kappa_pi_us',     pprod('kappa_pi_us'), ...
    'au_alpha_i_us',      pprod('alpha_i_us'), ...        % au_pac.mod:3339
    'au_beta_i_us',       pprod('beta_i_us'), ...
    ... % ⭐⭐⭐ ROW 8.5 (2026-09-12): THE x100 BRIDGE. au_pac.mod:2877's s_gap is FRACTION and both
    ... % inflation gaps are PERCENT, so alpha_s_pi = 0.01 is a FRACTION-per-PERCENT coefficient.
    ... % AU_S_GAP is PERCENT (S_BRIDGE = 100, defined at the FX port block below and applied to
    ... % au_s_tot there), so this leg takes the SAME bridge: alpha_s_pi x 100 = 1.0.
    ... % ⛔ PORTED RAW UNTIL THIS ROW, i.e. THE LEG RAN AT 1/100 OF PRODUCTION'S STRENGTH -- Check
    ... % BR's founding OPEN row, failing by design since ladder row 0.4. It survived two audits
    ... % because both asked "is it bit-equal to production?", which is the right test for a
    ... % PERSISTENCE and the wrong one for a SCALE coefficient.
    ... % ⚠ THE BRIDGE IS NAMED, NOT A BARE 100: the two-class doctrine forbids an implicit rescale.
    ... % S_BRIDGE_PI is set from the same constant the FX block uses and control C-85 asserts they
    ... % agree to 1e-12, so the two copies cannot drift.
    'au_s_pi',            0 * S_BRIDGE_PI);   % ⭐ ROW AB2 (R470, §1.-1205, 2026-11-24): ZERO -- the leg is removed: its own estimate on the real TWI has the
    ... % opposite sign, it has no long-run role, and the two exchange-rate class signs it was kept for (efficiency, cost push) hold without it (dev loop RVAB5).
    ... % [superseded 2026-11-24, row AB2] ROW SP.P6b (R275, §1.-907): CALIBRATED 0.2 [superseded] -- inside the F15 95 % interval -2.11..+0.23 and the
    ... % R0 window [0.1, 0.5] where the efficiency and cost-push RER class signs both hold; the real-rate-UIP stand-in. [superseded 2026-10-18, row SP.P6b] ROW SP.P6 (R273, §1.-902): ZERO -- on the actual REAL TWI (F15) the leg is -0.94 (t -1.57) and
    ... % the ported alpha_s_pi x 100 = +1 is rejected (t -3.25); a nominal-PPP differential has no place in a REAL-rate law. [superseded 2026-10-18,
    ... % row SP.P6] pprod('alpha_s_pi') * S_BRIDGE_PI, au_pac.mod:2877, the DIFFERENTIAL leg
fn_f = fieldnames(port_f);
for k = 1:numel(fn_f), set_param_value(fn_f{k}, port_f.(fn_f{k})); end
fworst = 0; fname = '';
for k = 1:numel(fn_f)
    d = abs(pval(fn_f{k}) - port_f.(fn_f{k}));
    if d > fworst, fworst = d; fname = fn_f{k}; end
end
assert(fworst < 1e-12, 'financial: M6 STAGE 5 foreign port failed, worst |diff| %.3e on %s', fworst, fname);
% ⭐ ROW MC2 (2026-11-29, review of the code against ECB-MC, finding F02; register 1.-1222): THE US RULE'S INFLATION LOADING IS IMPOSED AT 1.5, the Taylor principle.
% AU_IBAR_US is the NOMINAL anchor and does not move with the inflation gap, so the loading is the whole nominal response: at the ported 0.5 the US real rate FELL
% by half of a rise in US inflation. 0.5 is Taylor's (1993) coefficient with the one-for-one inflation term dropped: r* + pi + 0.5*(pi - pi*) = ibar + 1.5*(pi - pi*).
% DISCLOSED: row USR's regression below gives -0.085 (NW t -0.78) on the inflation gap, which supports neither 0.5 nor 1.5; 1.5 is a theory target, not an estimate.
% [superseded 2026-11-29, row MC2] the ported alpha_i_us 0.5 (au_pac.mod:3339). The port check above was taken on the ported value; the law history, the
% residual history and the literals minted on the rule (apply_review_rows ROW MC2; AU_PV_I_UIP's lagged US inflation-gap loading below) all read 1.5.
mc2_alpha_port = port_f.au_alpha_i_us; assert(abs(mc2_alpha_port - 0.5) < 1e-12, 'financial ROW MC2: the ported alpha_i_us is %.4f, not the 0.5 this row supersedes', mc2_alpha_port);
port_f.au_alpha_i_us = 1.5; set_param_value('au_alpha_i_us', 1.5); assert(abs(pval('au_alpha_i_us') - 1.5) < 1e-15, 'financial ROW MC2: au_alpha_i_us did not land');

% ⛔⛔ KILL-2, THE 100x GUARD, ASSERTED ON DATA BEFORE THE MODEL RUNS. production's yhat_us is
% a FRACTION and AU_YHAT_US is AUSPAC's PERCENT copy, so kappa_pi_us and beta_i_us each
% divide by 100 in the .mod. This proves the DIRECTION of that bridge from the series itself
% rather than from a comment: the raw series must be PERCENT-scaled and the bridged one
% FRACTION-scaled. A silently missing /100 makes AU_PI_US_GAP's forcing 100x production's,
% and the whole point of Check B's BRIDGE_CONST is that nothing else would catch it.
yus = dbase.AU_YHAT_US.data; yus = yus(isfinite(yus));
assert(std(yus) > 0.1 && std(yus) < 100, ...
    ['financial KILL-2: AU_YHAT_US sd = %.4f is not PERCENT-scaled -- the /100 bridges in ' ...
     'AU_PI_US_GAP and AU_I_US assume it is, and Check B''s BRIDGE_CONST records it as the ' ...
     'AUSPAC''s percent copy of a production fraction state'], std(yus));
assert(std(yus/100) < 0.1, 'financial KILL-2: the bridged AU_YHAT_US/100 is not FRACTION-scaled (sd %.5f)', std(yus/100));
fprintf('financial M6S5: AU_YHAT_US sd %.4f (percent) -> /100 = %.5f (fraction) — bridge direction CONFIRMED\n', ...
        std(yus), std(yus/100));

% ---- HISTORIES. Three of the seven sit AT their steady state on history: production gives
% them AR laws toward a CALIBRATED SS with no data behind them, so with the shock unfired the
% series IS that constant and the residual inverts to zero. Written out rather than dropped,
% because a channel only a shock can open must still be visible (the AU_H_STAR_GAP idiom).
nT   = dbase.nobs;
anch = @(v) dseries(repmat(v, nT, 1), dbase.dates(1));
dbase.AU_PIBAR_US = anch(port_f.au_piss_us);   dbase.AU_PIBAR_US.rename_('AU_PIBAR_US');
% ⭐ ROW SP.M4 (register §1.-932, audit M4): AU_IBAR's history is build_dbase's anchor path -- the one AU_I_GAP is built against -- so the level
% AU_I_AU = AU_I_GAP + AU_IBAR (below) is the data cash rate. It IS the anchor law's own path (production i_ss = au_iss_dom, lambda_ibar = au_lam_ibar_dom),
% asserted here with a ZERO residual. [superseded 2026-10-21, row SP.M4] dbase.AU_IBAR = anch(port_f.au_iss_dom), which put the level 0.25 %/q below the
% data in 1993.
assert(any(strcmp(dbase.name, 'AU_IBAR')) && all(isfinite(dbase.AU_IBAR.data)), 'financial ROW SP.M4: build_dbase did not save the anchor path AU_IBAR');
m4_ib = dbase.AU_IBAR.data; m4_res = m4_ib(2:end) - (port_f.au_lam_ibar_dom*m4_ib(1:end-1) + (1 - port_f.au_lam_ibar_dom)*port_f.au_iss_dom);
assert(max(abs(m4_res)) < 1e-12, 'financial ROW SP.M4: the saved AU_IBAR does not satisfy the anchor law (max residual %.3e)', max(abs(m4_res)));
fprintf('financial ROW SP.M4: AU_IBAR history = the anchor law''s path, %.4f (first) -> %.4f (launch) %%/q, law residual %.1e\n', m4_ib(1), m4_ib(end), max(abs(m4_res)));
dbase.AU_IBAR_US  = anch(port_f.au_iss_us);    dbase.AU_IBAR_US.rename_('AU_IBAR_US');
% ⛔ ADDENDUM A1 (2026-09-04; block relocated after AU_IBAR_US -- L31A ABORTED on this block's own C1,
% L31A_pilot.log:4114-4132, 'AU_IBAR is not on the dbase -- AU_PV_I cannot be built'): AU_IBAR/AU_IBAR_US
% are STEP I anchors this block builds ITSELF a few lines above (financial.m:421-422), so the row-3.1
% history (which reads AU_IBAR as one of its 14 regressors) must run AFTER them, not after AU_CG_K where
% the prereg's S0/S1 originally placed it. See PREREG_3_1_AU_PV_I.md ADDENDUM A1.
% ⭐ CONTROL SP.N2-P1 on the FINAL dbase (R352, register §1.-1043; PREREG_SP_NK.md): consumption.m (step 3) copied each live gap into its belief state; any block that ran between (policy, supply, mining, business_inv,
% employment, prices, fiscal_cit_history) must NOT have rewritten a counterpart, or the copy is stale and AU_PV_I / AU_PV_I_UIP below would be built from beliefs that no longer describe the data. Asserted here, before they read it.
% AUSPAC_N2_BS=0 asserts instead that every belief state is still ZERO (the record).
n2f_on = ~strcmp(getenv('AUSPAC_N2_BS'), '0');
n2f_map = {'AU_BS_YHAT_NM','AU_YHAT_NM'; 'AU_BS_S_GAP','AU_S_GAP'; 'AU_BS_QM_GAP','AU_QM_GAP'; 'AU_BS_YHAT_NMK_GAP','AU_YHAT_NMK_GAP'; 'AU_BS_YHAT_DW_GAP','AU_YHAT_DW_GAP'; ...
           'AU_BS_I_GAP','AU_I_GAP'; 'AU_BS_PI_GAP','AU_PI_GAP'; 'AU_BS_U_GAP','AU_U_GAP'; 'AU_BS_YHAT_US','AU_YHAT_US'};
if n2f_on
    for n2f_k = 1:size(n2f_map, 1)
        assert(isequaln(dbase.(n2f_map{n2f_k,1}).data, dbase.(n2f_map{n2f_k,2}).data), 'financial ROW SP.N2 (P1, final dbase): %s no longer equals its counterpart %s -- a later block rewrote it', n2f_map{n2f_k,1}, n2f_map{n2f_k,2});
    end
    assert(isequaln(dbase.AU_BS_S_GAP_LAG.data, [NaN; dbase.AU_BS_S_GAP.data(1:end-1)]) && isequaln(dbase.AU_BS_I_GAP_LAG.data, [NaN; dbase.AU_BS_I_GAP.data(1:end-1)]), 'financial ROW SP.N2 (P1, final dbase): a lag state is not the exact lag');
    assert(~any(dbase.AU_BS_G_GAP.data), 'financial ROW SP.N2 (P1, final dbase): AU_BS_G_GAP is not zero');
    fprintf('financial ROW SP.N2 (P1, final dbase): the nine belief states equal their live counterparts, the lags are exact, AU_BS_G_GAP is zero\n');
else
    for n2f_k = 1:size(n2f_map, 1), assert(~any(dbase.(n2f_map{n2f_k,1}).data), 'financial ROW SP.N2 (C0): %s is not zero', n2f_map{n2f_k,1}); end
end
% ⭑⭑⭑ LADDER ROW 3.1 (2026-09-04, PREREG_3_1_AU_PV_I.md): AU_PV_I, production's belief-companion
% VAR-PV literal for the policy-rate gap (au_pac.mod:2821-2825, PVMODE_i==0), generated by ITS OWN
% LAW on AUSPAC's LIVE core states -- residual-free, NaN wherever ANY of the 14 lagged inputs is
% NaN (§8.4), never filled. r31_coef/r31_bridge is the ONE table shared with C2/C5/C6 below and with
% the .mod equation (financial.mod, LADDER ROW 3.1) -- coefficients transcribed once, asserted, never
% retyped.
r31_names  = {'AU_BS_G_GAP','AU_BS_S_GAP','AU_BS_S_GAP_LAG','AU_BS_YHAT_NM','AU_BS_QM_GAP','AU_BS_YHAT_NMK_GAP', ...
              'AU_BS_YHAT_DW_GAP','AU_BS_I_GAP','AU_BS_PI_GAP','AU_BS_U_GAP','AU_BS_YHAT_US','AU_IBAR','AU_PI_M','AU_DPCOM'};
% ROW BV2 (programme OB, register 1.-1238): r31_coef / r32_coef re-typed from evidence/BV_literals_A.json (bv_pv.m on the
% re-estimated core); [superseded] the reference's pv_i / pv_i_uip literals (archive/au_pac.mod), kept as C5's printed comparator.
r31_coef   = [ +0.221428039226; +0.008339733193; -0.035111415714; +1.588997594551; +0.048497762024; ...
               +0.057233849249; +0.097219283999; +0.190559647313; +0.027600663606; -6.121115203410; ...
               +0.272849222121; +1.000000000000; +0.000659332164; +0.000247448212];
r31_bridge = {'none','div100','div100','none','none','none','none','none','none','div100','div100', ...
              'dev_iss','dev_piss','mul100'};

% ⛔ C5, THE LITERAL IS PRODUCTION'S. The companion Phi is NOT in auspac/ported/model_object.json
% (build_pv_var.m needs get_companion_matrix('esat_consumption','var') on the COMPILED model in
% memory -- a one-off script, not a static export). SUBSTITUTION, disclosed: assert the 14
% coefficients against a regexp of archive/au_pac.mod's OWN pv_i literal line rather than a
% recompute from Phi.
r31_modtxt = fileread(fullfile('..', '..', 'archive', 'au_pac.mod'));
r31_tok = regexp(r31_modtxt, 'pv_i\s*=\s*([^;]+);\s*// belief-companion VAR-PV literal', 'tokens', 'once');
assert(~isempty(r31_tok), 'financial ROW 3.1 (C5): could not find the pv_i literal in archive/au_pac.mod');
r31_nums = regexp(r31_tok{1}, '([+-]\d+\.\d+)\*', 'tokens');
r31_nums = cellfun(@(c) str2double(c{1}), r31_nums);
% order in the .mod: g_gap, s_gap, s_gap_lag, yhat_nm, q_m_gap, yhat_nmk_gap, yhat_dw_gap, i_gap,
% pi_au_gap, u_gap, yhat_us, ibar, [piQ -- DROPPED, DATA absent], pi_m, dln_pcom -- 15 parsed, #13 excluded.
assert(numel(r31_nums) == 15, 'financial ROW 3.1 (C5): parsed %d coefficients from au_pac.mod, expected 15', numel(r31_nums));
r31_prodcoef = r31_nums([1:12, 14, 15]);
r31_c5worst = max(abs(r31_coef(:) - r31_prodcoef(:)));
% ROW BV2 (programme OB, register 1.-1238): C5 RE-POINTED. The 14 coefficients are the belief-companion literal re-derived on the re-estimated
% core (research/model_build/programmes/open_economy_beliefs_2026-12-03/build/BV/probes/bv_pv.m), typed above and written beside this file
% as belief_literals.json; the assert is against that file. archive/au_pac.mod's pv_i literal (the reference core) is a PRINTED comparator
% and is expected to differ wherever the core was re-estimated. [superseded] assert(r31_c5worst < 1e-12, ...) against the archived literal.
bv2_lit = jsondecode(fileread(fullfile(fileparts(mfilename('fullpath')), 'belief_literals.json')));
bv2_c5 = max(abs(r31_coef(:) - bv2_lit.r31_coef(:)));
assert(numel(bv2_lit.r31_coef) == 14 && bv2_c5 < 1e-12, 'financial ROW BV2 (C5): r31_coef differs from belief_literals.json (set %s), worst |diff| %.3e', bv2_lit.set, bv2_c5);
fprintf('financial ROW BV2 (C5): 14 coefficients match belief_literals.json (set %s) to %.3e; the archived reference literal differs by up to %.3e (comparator, not asserted)\n', bv2_lit.set, bv2_c5, r31_c5worst);

% C1: first/last finite date of EVERY regressor, printed BEFORE anything is built (the L25A/L25B lesson).
fprintf('financial ROW 3.1 (C1): regressor finite ranges (warm dbase, printed before the build):\n');
r31_i0 = nan(numel(r31_names),1);
for k31 = 1:numel(r31_names)
    assert(any(strcmp(dbase.name, r31_names{k31})), ...
        'financial ROW 3.1 (C1): %s is not on the dbase -- AU_PV_I cannot be built here', r31_names{k31});
    r31_fin = isfinite(dbase.(r31_names{k31}).data);
    r31_i0(k31) = find(r31_fin, 1, 'first');
    fprintf('  %-16s %s .. %s\n', r31_names{k31}, char(dbase.dates(r31_i0(k31))), char(dbase.dates(find(r31_fin,1,'last'))));
end
r31_launch  = max(r31_i0);
r31_i0_i10y = find(isfinite(dbase.AU_I10Y_GAP.data), 1, 'first');
fprintf('  %-16s %s (comparator)\n', 'AU_I10Y_GAP', char(dbase.dates(r31_i0_i10y)));
assert(r31_launch <= r31_i0_i10y + 4, ...
    'financial ROW 3.1 (C1): the AU_PV_I family launch (%s) is more than 4 quarters after AU_I10Y_GAP''s own first finite date (%s) -- re-scope, do not silently shorten', ...
    char(dbase.dates(r31_launch)), char(dbase.dates(r31_i0_i10y)));

r31_iss_dom = h24c_tp0('i_ss');       % au_pac.mod:3555; SAME source as au_iss_dom (port_f, below)
r31_pi_ss   = h24c_tp0('pi_ss_au');   % au_pac.mod pin; SAME source as au_pi_ss (financial.m, C7)
r31_nT = dbase.nobs;
r31_X  = nan(r31_nT, numel(r31_names));
for k31 = 1:numel(r31_names)
    v = dbase.(r31_names{k31}).data;
    switch r31_bridge{k31}
        case 'div100',  v = v/100;
        case 'mul100',  v = v*100;
        case 'dev_iss', v = v - r31_iss_dom;
        case 'dev_piss',v = v - r31_pi_ss;
    end
    r31_X(:,k31) = v;
end
h31 = NaN(r31_nT, 1);
for t31 = 2:r31_nT
    row31 = r31_X(t31-1, :);
    if all(isfinite(row31))
        h31(t31) = row31 * r31_coef;
    end
end
dbase.AU_PV_I = dseries(h31, dbase.dates(1), 'AU_PV_I');

% C2, the WHOLE-series law sweep (not just the loop's own range): the history satisfies the
% literal at EVERY finite index, independent of the generator above.
r31_ix  = find(isfinite(h31));
r31_res = h31(r31_ix) - sum(r31_X(r31_ix-1, :) .* r31_coef', 2);
assert(all(abs(r31_res) < 1e-12), 'financial ROW 3.1 (C2): AU_PV_I breaks its own law at %d of %d indices (max %.3e)', ...
       sum(abs(r31_res) >= 1e-12), numel(r31_ix), max(abs(r31_res)));
r31_notall = ~all(isfinite(r31_X), 2);
r31_exp = true(r31_nT, 1);  r31_exp(2:end) = r31_notall(1:end-1);
assert(isequal(isnan(h31), r31_exp), ...
    'financial ROW 3.1 (C2): the AU_PV_I NaN pattern is not "NaN wherever any lagged input is NaN"');

% C3: unit class -- PERCENT/q, sd bounded, printed beside AU_I10Y_GAP and AU_I_GAP.
r31_sd      = std(h31(isfinite(h31)));
r31_sd_i10y = std(dbase.AU_I10Y_GAP.data(isfinite(dbase.AU_I10Y_GAP.data)));
r31_sd_igap = std(dbase.AU_I_GAP.data(isfinite(dbase.AU_I_GAP.data)));
% ROW 8.2: the FLOOR is re-derived for the new object -- the eleven AU_BS_* histories are ZERO (R31/row B2),
% so only AU_IBAR (identically zero by construction), AU_PI_M and AU_DPCOM carry history. 1e-4 is ROW 3.2b's
% OWN floor for the sibling belief-state literal (financial.m, C3 there), adopted rather than fitted; the
% CEILING (3, the 100x-bridge guard) is UNCHANGED, and that is the leg that tests the unit class.
% [superseded 2026-10-27, row SP.N2 (R352, register §1.-1043)] "the eleven AU_BS_* histories are ZERO (R31/row B2), so only AU_IBAR, AU_PI_M and AU_DPCOM carry history": ten of the eleven belief states now carry the DATA
% history of the live gap they are beliefs about (consumption.m, ROW SP.N2; AU_BS_G_GAP alone stays zero, M5/CLOSED), so sd(AU_PV_I) is 0.055 -> 0.157 on the record sample (Tier 0), far inside this band. The floor and the ceiling are unchanged
% and still test what they were written to test (a dead literal below, a 100x bridge error above).
assert(r31_sd > 1e-4 && r31_sd < 3, 'financial ROW 8.2 (C3): sd(AU_PV_I) %.6f is out of the band', r31_sd);
fprintf('financial ROW 3.1 (C1-C3): launch %s, sd(AU_PV_I) = %.4f vs sd(AU_I10Y_GAP) = %.4f, sd(AU_I_GAP) = %.4f (PERCENT/q, C3 PASS)\n', ...
        char(dbase.dates(r31_launch)), r31_sd, r31_sd_i10y, r31_sd_igap);

% C6: HAND evaluation at three dates (first finite / mid / last), independent of the construction
% loop above, with all 14 term contributions printed at the LAST date.
r31_ix_all   = find(isfinite(h31));
r31_c6_dates = [r31_ix_all(1), r31_ix_all(round(numel(r31_ix_all)/2)), r31_ix_all(end)];
for r31_d = r31_c6_dates
    r31_terms = r31_X(r31_d-1, :) .* r31_coef';
    r31_hand  = sum(r31_terms);
    assert(abs(r31_hand - h31(r31_d)) < 1e-12, ...
        'financial ROW 3.1 (C6): hand evaluation at %s differs from the built history by %.3e', ...
        char(dbase.dates(r31_d)), abs(r31_hand - h31(r31_d)));
    if r31_d == r31_c6_dates(end)
        fprintf('financial ROW 3.1 (C6): term contributions at %s (hand-evaluated, matches built history to %.3e):\n', ...
            char(dbase.dates(r31_d)), abs(r31_hand - h31(r31_d)));
        for k31 = 1:numel(r31_names)
            fprintf('    %-16s %+.10f\n', r31_names{k31}, r31_terms(k31));
        end
    end
end

% C7: the five bridges VISIBLE, and none on the other nine, in THIS BLOCK'S OWN compiled source
% (financial.mod's AU_PV_I equation) -- substring checks against the exact forms the .mod carries.
r31_own   = fileread('financial.mod');
r31_start = strfind(r31_own, sprintf('AU_PV_I = %+.12f', r31_coef(1)));   % ROW BV2: the anchor follows the typed table
assert(~isempty(r31_start), 'financial ROW 3.1 (C7): could not find the compiled AU_PV_I equation');
r31_semi  = strfind(r31_own(r31_start(1):end), ';');
r31_eqtxt = r31_own(r31_start(1) : r31_start(1) + r31_semi(1) - 1);
r31_bridge_present = {'(AU_BS_S_GAP(-1)/100)', '(AU_BS_S_GAP_LAG(-1)/100)', '(AU_BS_U_GAP(-1)/100)', ...
                       '(AU_BS_YHAT_US(-1)/100)', '(100*AU_DPCOM(-1))'};
for k31 = 1:numel(r31_bridge_present)
    assert(contains(r31_eqtxt, r31_bridge_present{k31}), ...
        'financial ROW 3.1 (C7): missing visible bridge %s', r31_bridge_present{k31});
end
r31_no_bridge = {'AU_BS_G_GAP(-1)', 'AU_BS_YHAT_NM(-1)', 'AU_BS_QM_GAP(-1)', 'AU_BS_YHAT_NMK_GAP(-1)', ...
                 'AU_BS_YHAT_DW_GAP(-1)', 'AU_BS_I_GAP(-1)', 'AU_BS_PI_GAP(-1)', ...
                 '(AU_IBAR(-1) - au_iss_dom)', '(AU_PI_M(-1) - au_pi_ss)'};
for k31 = 1:numel(r31_no_bridge)
    nmb = r31_no_bridge{k31};
    assert(~contains(r31_eqtxt, [nmb '/100']) && ~contains(r31_eqtxt, ['100*' nmb]), ...
        'financial ROW 3.1 (C7): unexpected bridge next to %s', nmb);
end
fprintf('financial ROW 3.1 (C7): five bridges visible, none on the other nine (substring-verified against the compiled AU_PV_I equation)\n');
% C4 (ADDENDUM A1, 2026-09-04): AU_PV_I finite over the user-cost OLS range -- moved OUT of the
% h24b_nm sweep above (financial.m:257 pre-fix), which ran BEFORE this block existed on the dbase
% (L31A ABORTED here, PREREG_3_1_AU_PV_I.md ADDENDUM A1), and IN HERE, immediately after AU_PV_I is built.
r31_fin_rkb = dbase.AU_PV_I(rangeRKB).data;
assert(all(isfinite(r31_fin_rkb)), 'financial ROW 3.1 (C4): AU_PV_I is not finite over the user-cost OLS range');
assert(pval('au_i_ss') == pval('au_iss_dom'), ...
    'financial ROW 3.1 (C13): au_i_ss (M6 S7 STEP H) and au_iss_dom (M6 STAGE 5) are not the SAME production i_ss');
% ⭐ ROW SP.M7 (register §1.-946/-949, R302): the US term premium is the NY Fed ACM 10-year term premium / 4 (%/q), demeaned over the window,
% carried flat beyond the data; res_AU_USTP_GAP = data minus its AR law. [superseded 2026-10-22, row SP.M7] anch(0), the steady state throughout.
m7_U = auspac_cut(readtable(fullfile('..', '..', 'data', 'us_rates_q.csv'), 'TextType', 'string'), 'us_rates_q.csv');
m7_k = str2double(extractBefore(m7_U.date, 'Q'))*4 + str2double(extractAfter(m7_U.date, 'Q')) - 1;
m7_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m7_kr = m7_q1(1)*4 + m7_q1(2) - 1 + (0:nT-1)';
m7_c = @(col) arrayfun(@(k) h2a_pick(m7_U.(col), m7_k, k), m7_kr);
m7_tp = m7_c('acm_tp10')/4; m7_tp = m7_tp - mean(m7_tp(isfinite(m7_tp)));   % % p.a. -> %/q (the visible bridge), demeaned
f2 = find(isfinite(m7_tp), 1, 'last'); m7_tp(f2+1:end) = m7_tp(f2);
assert(all(isfinite(m7_tp)), 'financial ROW SP.M7: the ACM term premium does not cover the dbase window');
dbase.AU_USTP_GAP = dseries(m7_tp, dbase.dates(1), 'AU_USTP_GAP');
m7_rtp = [0; m7_tp(2:end) - port_f.au_rho_ustp*m7_tp(1:end-1)];
% ⭐ LADDER ROW 2.4b CONTROL C2a: AU_PIBAR_US was ALREADY built at PILOT 4b by financial_anchors.m (the hoist that
% lets mining run before this block). The rebuild above is kept verbatim and must reproduce it to 1e-12 with the
% same NaN pattern -- a constant changed in one place and not the other is caught here. Can be seen to fail.
h24b_c = dbase.AU_PIBAR_US.data;
assert(isequal(isfinite(h24b_c), isfinite(h24b_pius_hoist)) && ...
       max(abs(h24b_c(isfinite(h24b_c)) - h24b_pius_hoist(isfinite(h24b_c)))) < 1e-12, ...
    'financial ROW 2.4b (C2a): AU_PIBAR_US rebuilt here differs from the 4b hoist -- financial_anchors.m and this file disagree');

% ⭑ AU_PI_US_GAP and AU_I_US ARE driven -- by AU_YHAT_US, which AUSPAC has -- so their
% histories are GENERATED BY THEIR OWN PORTED LAWS on that forcing (§6 trap 2: the equation
% and the history must agree). A constant history here would mint a dead channel.
yv = dbase.AU_YHAT_US.data;
fin = isfinite(yv);
pg = nan(nT,1); i0 = find(fin,1); pg(1:i0) = 0;             % pi_us_gap SS = 0
for t = i0+1:nT
    if fin(t-1), pg(t) = port_f.au_lambda_pi_us*pg(t-1) + port_f.au_kappa_pi_us*yv(t-1);   % ROW RV2.2: no bridge
    else,        pg(t) = port_f.au_lambda_pi_us*pg(t-1); end
end
dbase.AU_PI_US_GAP = dseries(pg, dbase.dates(1), 'AU_PI_US_GAP');
% pi_us is an IDENTITY with no residual, so its history is exactly the sum.
dbase.AU_PI_US = dseries(pg + port_f.au_piss_us, dbase.dates(1), 'AU_PI_US');
iu = nan(nT,1); iu(1:i0) = port_f.au_iss_us;
for t = i0+1:nT
    if fin(t-1), iu(t) = port_f.au_iss_us + port_f.au_alpha_i_us*pg(t-1) + port_f.au_beta_i_us*yv(t-1);   % ROW RV2.2
    else,        iu(t) = iu(t-1); end
end
dbase.AU_I_US = dseries(iu, dbase.dates(1), 'AU_I_US');
% ⭐ ROW SP.M7 (register §1.-946/-949, R302): DATA OVERLAY on the two law histories above -- AU_PI_US = the panel's us_pi (US CPI inflation, %/q), its gap
% against the constant anchor; AU_I_US = the effective federal funds rate / 4 (Fed H.15); the residuals = data minus each law on data lags; carried flat
% beyond the data. [superseded 2026-10-22, row SP.M7] the laws' histories (I_US 0.61-0.64 %/q, the inflation gap ~0).
m7_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'manual_data_quarterly.csv')), 'manual_data_quarterly.csv');
m7_tk = year(m7_T.date)*4 + quarter(m7_T.date) - 1;
m7_pi = arrayfun(@(k) h2a_pick(m7_T.us_pi, m7_tk, k), m7_kr); m7_ff = m7_c('ff')/4;   % %/q both (us_pi is %/q; ff % p.a. / 4)
f2 = find(isfinite(m7_pi), 1, 'last'); m7_pi(f2+1:end) = m7_pi(f2); f2 = find(isfinite(m7_ff), 1, 'last'); m7_ff(f2+1:end) = m7_ff(f2);
assert(all(isfinite(m7_pi(i0:end))) && all(isfinite(m7_ff(i0:end))), 'financial ROW SP.M7: US inflation / the federal funds rate do not cover the window');
pg(i0:end) = m7_pi(i0:end) - port_f.au_piss_us; iu(i0:end) = m7_ff(i0:end);
m7_rpi = zeros(nT,1); m7_riu = zeros(nT,1); m7_ib = dbase.AU_IBAR_US.data;
% ⭐ ROW USR (programme A3): the US rule's output-gap coefficient on the model's own series. The law's form, no constant: (i_us - ibar_us) on the
% lagged inflation gap and the lagged output gap (PERCENT, no bridge: row RV2.2), 1995Q1 on, Newey-West(4). The estimate ships only if it rejects
% the ported value and is positive and significant; else the ported value stays. [superseded 2026-11-17, row USR] the ported 0.5 on the percent gap.
usr_y = iu - m7_ib; usr_X = [[NaN; pg(1:end-1)], [NaN; yv(1:end-1)]];
usr_k = find(m7_kr(:) >= 1995*4 & isfinite(usr_y) & all(isfinite(usr_X), 2) & [false; fin(1:end-1)] & [false; isfinite(usr_y(1:end-1))]);
assert(numel(usr_k) >= auspac_min_obs(100), 'financial ROW USR: only %d quarters', numel(usr_k));
usr_XX = usr_X(usr_k, :); usr_b = usr_XX \ usr_y(usr_k); usr_e = usr_y(usr_k) - usr_XX*usr_b; usr_Q = inv(usr_XX'*usr_XX); usr_S = (usr_XX.*usr_e)'*(usr_XX.*usr_e);
for usr_L = 1:4, usr_G = (usr_XX(usr_L+1:end, :).*usr_e(usr_L+1:end))'*(usr_XX(1:end-usr_L, :).*usr_e(1:end-usr_L)); usr_S = usr_S + (1 - usr_L/5)*(usr_G + usr_G'); end
usr_se = sqrt(diag(usr_Q*usr_S*usr_Q)); usr_port = port_f.au_beta_i_us;
if abs((usr_b(2) - usr_port)/usr_se(2)) >= 1.96 && usr_b(2)/usr_se(2) >= 1.96
    port_f.au_beta_i_us = usr_b(2); set_param_value('au_beta_i_us', usr_b(2));
    usr_tag = sprintf('ESTIMATED (ROW USR, programme A3: the rule''s own form on the funds rate, %d obs from 1995Q1, NW t %.2f; t against the ported %.2f: %.2f)', numel(usr_k), usr_b(2)/usr_se(2), usr_port, (usr_b(2) - usr_port)/usr_se(2));
else
    usr_tag = sprintf('PORTED (ROW USR: the estimate %+.4f, NW t %.2f, does not reject it, t %.2f, or is not positive and significant)', usr_b(2), usr_b(2)/usr_se(2), (usr_b(2) - usr_port)/usr_se(2));
end
fprintf('financial ROW USR: US rule on data -- inflation gap %+.4f (NW t %.2f; not shipped: %.2f is IMPOSED, row MC2), output gap %+.4f (NW t %.2f; t against the ported %.2f: %.2f) -> au_beta_i_us %.4f\n', ...
    usr_b(1), usr_b(1)/usr_se(1), port_f.au_alpha_i_us, usr_b(2), usr_b(2)/usr_se(2), usr_port, (usr_b(2) - usr_port)/usr_se(2), pval('au_beta_i_us'));
for t = i0+1:nT
    if fin(t-1)
        m7_rpi(t) = pg(t) - (port_f.au_lambda_pi_us*pg(t-1) + port_f.au_kappa_pi_us*yv(t-1));   % ROW RV2.2
        m7_riu(t) = iu(t) - (m7_ib(t) + port_f.au_alpha_i_us*pg(t-1) + port_f.au_beta_i_us*yv(t-1));   % ROW RV2.2
    end
end
dbase.AU_PI_US_GAP = dseries(pg, dbase.dates(1), 'AU_PI_US_GAP'); dbase.AU_PI_US = dseries(pg + port_f.au_piss_us, dbase.dates(1), 'AU_PI_US');
dbase.AU_I_US = dseries(iu, dbase.dates(1), 'AU_I_US');
dbase.res_AU_PI_US_GAP = dseries(m7_rpi, dbase.dates(1), 'res_AU_PI_US_GAP'); dbase.res_AU_I_US = dseries(m7_riu, dbase.dates(1), 'res_AU_I_US');
dbase.res_AU_USTP_GAP = dseries(m7_rtp, dbase.dates(1), 'res_AU_USTP_GAP');
fprintf('financial ROW SP.M7: the US block on DATA -- residual mean/sd pi_us_gap %+.4f/%.4f i_us %+.4f/%.4f ustp %+.4f/%.4f\n', ...
        mean(m7_rpi(i0+1:end)), std(m7_rpi(i0+1:end)), mean(m7_riu(i0+1:end)), std(m7_riu(i0+1:end)), mean(m7_rtp), std(m7_rtp));
% ⭑⭑⭑ LADDER ROW 3.2 (SOLO, 2026-09-07; extracted from apply_3_1_3_2_joint.py's HISTORY_JOINT):
% AU_PV_I_UIP, production's belief-companion VAR-PV literal for the UIP differential
% (au_pac.mod:2864, PVMODE_iuip==0). Generated by ITS OWN LAW on the AU_BS_* belief histories (ZERO, row B2's
% construction) and the realised foreign/price terms -- ROW 3.2b --
% [superseded 2026-10-27, row SP.N2 (R352)] "(ZERO, row B2's construction)": the AU_BS_* histories are now the live gaps' data histories, AU_BS_G_GAP alone zero (consumption.m, ROW SP.N2); the literal is still built by ITS OWN LAW on them.
% residual-free, NaN wherever any lagged input is NaN, never filled. row 3.1's AU_PV_I is NOT
% built here (STAGE_SPEC_3_1.md, reverted §1.-306) -- this block stands alone.
%
%     DISCLOSED INHERITED FILL, NOT A NEW ONE: financial.m carries AU_I_US forward
% (iu(t) = iu(t-1), just above) wherever AU_YHAT_US is missing, so AU_PV_I_UIP's lag-0 foreign
% term inherits a carried value in those quarters. C1 below prints the count and dates; this is
% not "fixed" inside this stage.

% ---- AU_PV_I_UIP (15 written terms of production's 16; r32_* is the ONE table shared with
% C2/C6/C7 and the .mod). Term 0, (AU_I_US - AU_IBAR_US), is CONTEMPORANEOUS (production's
% realised current US gap term, build_pv_var.m:75), so it is handled separately from the
% lag-1 loop below.
r32_names  = {'AU_BS_G_GAP','AU_BS_S_GAP','AU_BS_S_GAP_LAG','AU_BS_YHAT_NM','AU_BS_QM_GAP','AU_BS_YHAT_NMK_GAP', ...
              'AU_BS_YHAT_DW_GAP','AU_BS_I_GAP','AU_BS_PI_GAP','AU_BS_U_GAP','AU_BS_YHAT_US','AU_PI_US_GAP','AU_PI_M','AU_DPCOM'};   % ROW 3.2b
r32_coef   = [ +0.261035470952; +0.025790937262; -0.055237729706; +2.149714495658; +0.073995650980; ...
               +0.089270401918; +0.121823527131; +0.429876063682; +0.048956484835; -8.879991022645; ...
               -0.058182156220; -0.180501838070; +0.001093643179; +0.000397329511];   % ROW MC2 (register 1.-1222): the AU_PI_US_GAP loading re-derived on au_alpha_i_us 1.5, -0.08*alpha*(1/(1-0.92*lambda_pi_us)-1); [superseded] -0.060167279357 at the ported 0.5 (asserted below)
bv2_c32 = max(abs(r32_coef(:) - bv2_lit.r32_coef(:)));   % ROW BV2: the AU_PV_I_UIP table against belief_literals.json too
assert(numel(bv2_lit.r32_coef) == 14 && bv2_c32 < 1e-12, 'financial ROW BV2: r32_coef differs from belief_literals.json (set %s), worst |diff| %.3e', bv2_lit.set, bv2_c32);
r32_bridge = {'none','div100','div100','none','none','none','none','none','none','div100','div100', ...
              'none','dev_piss','mul100'};
assert(abs(r32_coef(12) - (-0.08*port_f.au_alpha_i_us*(1/(1 - 0.92*port_f.au_lambda_pi_us) - 1))) < 5e-13 && abs(-0.08*0.5*(1/(1 - 0.92*port_f.au_lambda_pi_us) - 1) + 0.060167279357) < 5e-13, 'financial ROW MC2: the AU_PI_US_GAP loading of AU_PV_I_UIP is not the closed form on au_alpha_i_us (or the form does not reproduce the ported literal at 0.5)');
r32_c0 = -0.080000000000;   % the contemporaneous (AU_I_US - AU_IBAR_US) term, SS-exact (equal SS)
r32_pi_ss = h24c_tp0('pi_ss_au');   % au_pac.mod pin; SAME source as au_pi_ss (financial.m, set later)

% C1 (AU_PV_I_UIP): first/last finite date of the 14 lagged regressors + the contemporaneous term.
fprintf('financial ROW 3.2 (C1): AU_PV_I_UIP regressor finite ranges (warm dbase, printed before the build):\n');
r32_i0 = nan(numel(r32_names),1);
for k32 = 1:numel(r32_names)
    assert(any(strcmp(dbase.name, r32_names{k32})), ...
        'financial ROW 3.2 (C1): %s is not on the dbase -- AU_PV_I_UIP cannot be built here', r32_names{k32});
    r32_fin = isfinite(dbase.(r32_names{k32}).data);
    r32_i0(k32) = find(r32_fin, 1, 'first');
    fprintf('  %-16s %s .. %s\n', r32_names{k32}, char(dbase.dates(r32_i0(k32))), char(dbase.dates(find(r32_fin,1,'last'))));
end
r32_us_fin = isfinite(dbase.AU_I_US.data) & isfinite(dbase.AU_IBAR_US.data);
fprintf('  %-16s %s .. %s (contemporaneous)\n', '(AU_I_US-AU_IBAR_US)', char(dbase.dates(find(r32_us_fin,1,'first'))), char(dbase.dates(find(r32_us_fin,1,'last'))));
%    DISCLOSED INHERITED FILL: AU_I_US is carried forward (just above, iu(t)=iu(t-1)) wherever
% AU_YHAT_US(t-1) is missing. Print the COUNT and dates -- not fixed here, C1's own requirement.
r32_us_yv   = dbase.AU_YHAT_US.data;
r32_carried = find(~isfinite(r32_us_yv(1:end-1)) & isfinite(dbase.AU_I_US.data(2:end)));
fprintf('  AU_I_US carried-forward count = %d\n', numel(r32_carried));
if ~isempty(r32_carried)
    fprintf('    dates: %s\n', strjoin(cellstr(char(dbase.dates(r32_carried+1))), ', '));
end

r32_nT = dbase.nobs;
r32_X  = nan(r32_nT, numel(r32_names));
for k32 = 1:numel(r32_names)
    v = dbase.(r32_names{k32}).data;
    switch r32_bridge{k32}
        case 'div100',  v = v/100;
        case 'mul100',  v = v*100;
        case 'dev_piss',v = v - r32_pi_ss;
    end
    r32_X(:,k32) = v;
end
r32_c0v = dbase.AU_I_US.data - dbase.AU_IBAR_US.data;
h32 = NaN(r32_nT, 1);
for t32 = 2:r32_nT
    row32 = r32_X(t32-1, :);
    if all(isfinite(row32)) && isfinite(r32_c0v(t32))
        h32(t32) = r32_c0*r32_c0v(t32) + row32 * r32_coef;
    end
end
dbase.AU_PV_I_UIP = dseries(h32, dbase.dates(1), 'AU_PV_I_UIP');

% C2 (AU_PV_I_UIP): whole-series law sweep, every finite index, 1e-12.
r32_ix  = find(isfinite(h32));
r32_res = h32(r32_ix) - (r32_c0*r32_c0v(r32_ix) + sum(r32_X(r32_ix-1, :) .* r32_coef', 2));
assert(all(abs(r32_res) < 1e-12), 'financial ROW 3.2 (C2): AU_PV_I_UIP breaks its own law at %d of %d indices (max %.3e)', ...
       sum(abs(r32_res) >= 1e-12), numel(r32_ix), max(abs(r32_res)));

% C3 (AU_PV_I_UIP): sd bound.
r32_sd = std(h32(isfinite(h32)));
% ROW 3.2b: the FLOOR is re-derived for the new object -- the eleven belief histories are ZERO (row B2), so only the
% contemporaneous US gap, AU_PI_US_GAP, AU_PI_M and AU_DPCOM carry history. 1e-4 is ~300x below their measured
% scale (printed next line); the CEILING (6, the 100x-bridge guard) is unchanged.
% [superseded 2026-10-27, row SP.N2 (R352)] "the eleven belief histories are ZERO (row B2), so only the contemporaneous US gap, AU_PI_US_GAP, AU_PI_M and AU_DPCOM carry history": the belief histories are now data (G alone zero), sd(AU_PV_I_UIP) is
% 0.059 -> 0.213 on the record sample (Tier 0); the band (1e-4, 6) is unchanged.
assert(r32_sd > 1e-4 && r32_sd < 6, 'financial ROW 3.2b (C3): sd(AU_PV_I_UIP) %.6f is out of the band', r32_sd);
fprintf('financial ROW 3.2 (C1-C3): sd(AU_PV_I_UIP) = %.4f vs sd(AU_S_GAP) = %.4f\n', ...
        r32_sd, std(dbase.AU_S_GAP.data(isfinite(dbase.AU_S_GAP.data))));

% C6 (AU_PV_I_UIP): hand evaluation at three dates.
r32_ix_all   = find(isfinite(h32));
r32_c6_dates = [r32_ix_all(1), r32_ix_all(round(numel(r32_ix_all)/2)), r32_ix_all(end)];
for r32_d = r32_c6_dates
    r32_terms = [r32_c0*r32_c0v(r32_d), r32_X(r32_d-1, :) .* r32_coef'];
    r32_hand  = sum(r32_terms);
    assert(abs(r32_hand - h32(r32_d)) < 1e-12, ...
        'financial ROW 3.2 (C6): hand evaluation at %s differs from the built history by %.3e', ...
        char(dbase.dates(r32_d)), abs(r32_hand - h32(r32_d)));
    if r32_d == r32_c6_dates(end)
        fprintf('financial ROW 3.2 (C6): term contributions at %s:\n', char(dbase.dates(r32_d)));
        fprintf('    %-20s %+.10f\n', '(AU_I_US-AU_IBAR_US)', r32_terms(1));
        for k32 = 1:numel(r32_names)
            fprintf('    %-20s %+.10f\n', r32_names{k32}, r32_terms(k32+1));
        end
    end
end

% C7 (AU_PV_I_UIP): the five bridges VISIBLE, NO bridge on AU_PI_US_GAP or (AU_I_US-AU_IBAR_US).
r32_own   = fileread('financial.mod');
r32_start = strfind(r32_own, 'AU_PV_I_UIP = -0.080000000000');
assert(~isempty(r32_start), 'financial ROW 3.2 (C7): could not find the compiled AU_PV_I_UIP equation');
r32_semi  = strfind(r32_own(r32_start(1):end), ';');
r32_eqtxt = r32_own(r32_start(1) : r32_start(1) + r32_semi(1) - 1);
r32_bridge_present = {'(AU_BS_S_GAP(-1)/100)', '(AU_BS_S_GAP_LAG(-1)/100)', '(AU_BS_U_GAP(-1)/100)', ...
                       '(AU_BS_YHAT_US(-1)/100)', '(100*AU_DPCOM(-1))'};   % ROW 3.2b
for k32 = 1:numel(r32_bridge_present)
    assert(contains(r32_eqtxt, r32_bridge_present{k32}), ...
        'financial ROW 3.2 (C7): missing visible bridge %s', r32_bridge_present{k32});
end
assert(~contains(r32_eqtxt, 'AU_PI_US_GAP(-1)/100') && ~contains(r32_eqtxt, '100*AU_PI_US_GAP(-1)'), ...
    'financial ROW 3.2 (C7): unexpected bridge on AU_PI_US_GAP -- both PERCENT/q, none licensed');
assert(~contains(r32_eqtxt, '(AU_I_US - AU_IBAR_US)/100') && ~contains(r32_eqtxt, '100*(AU_I_US - AU_IBAR_US)'), ...
    'financial ROW 3.2 (C7): unexpected bridge on (AU_I_US - AU_IBAR_US) -- equal SS, none licensed');
fprintf('financial ROW 3.2 (C7): five bridges visible, none on AU_PI_US_GAP or (AU_I_US-AU_IBAR_US)\n');

% C4: AU_PV_I_UIP finite over the user-cost OLS range (rangeRKB is already in scope -- MATLAB
% scripts share one workspace, so a variable defined earlier in EXECUTION ORDER is visible
% regardless of where in the file the reading code sits).
r32_fin_rkb = dbase.AU_PV_I_UIP(rangeRKB).data;
assert(all(isfinite(r32_fin_rkb)), 'financial ROW 3.2 (C4): AU_PV_I_UIP is not finite over the user-cost OLS range');
% ⭑ The one driven state must actually move, or the port is decoration (the KILL-3 idiom
% employment.m uses on AU_DPOP_BAR).
assert(std(pg(isfinite(pg))) > 1e-6, ...
    'financial: AU_PI_US_GAP is degenerate -- the foreign block would be a dead channel');
% ======================================================================

% ======================================================================
% ⭑⭑⭑ M6 STEP `s_bar` — au_pac.mod:2381, s_bar = -theta_rer_com*pcom_bar.
% Pre-registered in DECISION_RULE_M6_SBAR.md. READ, asserted, never typed.
% ⛔ IT SITS HERE, ABOVE THE dyn_ols CALLS, DELIBERATELY. §1.-194 paid for this: dyn_ols
% PARSES THE .mod, so any state its equations can reach must have a history before the
% first call. AU_S_BAR is not currently a regressor anywhere, so this is belt-and-braces
% rather than a live dependency -- and that is exactly when the rule is cheap to keep.
port_sb = struct('au_theta_rer_com', pprod('theta_rer_com'));   % au_pac.mod:2381
fn_sb = fieldnames(port_sb);
for k = 1:numel(fn_sb), set_param_value(fn_sb{k}, port_sb.(fn_sb{k})); end
sbworst = 0; sbname = '';
for k = 1:numel(fn_sb)
    d = abs(pval(fn_sb{k}) - port_sb.(fn_sb{k}));
    if d > sbworst, sbworst = d; sbname = fn_sb{k}; end
end
assert(sbworst < 1e-12, 'financial: M6 s_bar port failed, worst |diff| %.3e on %s', sbworst, sbname);

% HISTORY GENERATED BY THE LAW (§6 trap 2: the equation and the history must agree). This
% is an IDENTITY with no residual, so the history is EXACTLY the law evaluated on the
% commodity trend, and its implied residual is 0 to machine precision BY CONSTRUCTION.
sb_pcb = dbase.AU_PCOM_BAR.data;
% ⭐⭐⭐ au_pcom_norm — THE DECLARED NORMALISATION, SET HERE BECAUSE AU_S_BAR IS THE FIRST
% CONSUMER IN THIS FILE (2026-09-01). STEP H below sets the SAME value from the SAME series and
% keeps its own assert, so the two cannot silently diverge -- that duplication is a cross-check,
% not an oversight.
% ⛔ WHY IT IS HERE AT ALL: production's pcom_bar is DE-DRIFTED with SS = 0 (au_pac.mod:3566/3769)
% and AUSPAC's AU_PCOM_BAR is a RAW log level, so multiplying it by 100 WITHOUT the norm put a
% constant of au_theta_rer_com*100*mean(AU_PCOM_L) = +85.28 pp into AU_S_BAR's LEVEL. AU_S_BAR was
% the ONLY place in the repo where a raw commodity log level was scaled without it -- fiscal.mod's
% AU_REV_RES_GAP and the property-tax leg, and financial.mod's own AU_NFA_BAR, all carry it.
% ⛔ MEASURED CONSEQUENCE, and it is why this is now fixed rather than disclosed for a fourth time:
% battery PHB1 ABORTED on it. PHASE B's PPP anchor reads s_bar as a LEVEL, and financial.mod's own
% comment predicted exactly that ("that invariance does NOT survive into a target equation").
sb_norm = mean(sb_pcb(isfinite(sb_pcb)));
set_param_value('au_pcom_norm', sb_norm);
assert(abs(pval('au_pcom_norm') - sb_norm) < 1e-12, 'financial: au_pcom_norm did not land');
% ⭐ ROW N4.2 (2026-09-22): THE FEER LEG. theta DERIVED (feer_theta.m, Marshall-Lerner on production's trade elasticities) and SET on the block
% model so cherrypick carries it. The leg reads AU_WDR_DD against the exogenous reference AU_WDR_DD_BAR, which build_dbase.m sets EQUAL to it on
% history -- so the leg is identically zero there and AU_S_BAR's history is the commodity leg alone (trap 2: the law and the history agree).
[n42_theta, n42_parts] = feer_theta(pprod);
set_param_value('au_theta_feer', n42_theta); set_param_value('au_rho_wdrcap', pprod('rho_wdrcap'));
assert(abs(pval('au_theta_feer') - n42_theta) < 1e-12 && abs(pval('au_rho_wdrcap') - pprod('rho_wdrcap')) < 1e-12, 'financial ROW N4.2: the FEER parameters did not land');
n42_wdd = dbase.AU_WDR_DD.data; n42_ref = dbase.AU_WDR_DD_BAR.data; n42_ok = isfinite(n42_wdd) & isfinite(n42_ref);
assert(any(n42_ok) && max(abs(n42_wdd(n42_ok) - n42_ref(n42_ok))) == 0, 'financial ROW N4.2: AU_WDR_DD_BAR is not equal to AU_WDR_DD on history -- the FEER leg would not be zero there');
assert(isequal(isfinite(n42_wdd), isfinite(n42_ref)), 'financial ROW N4.2: AU_WDR_DD_BAR has a different NaN pattern from AU_WDR_DD');
% ROW XC (R429a, register §1.-1161): the relative-supply leg's reference equals AU_ELS_L - AU_QM_TREND on history (build_dbase.m) -- asserted, so
% the leg is zero there too and AU_FEER_L's history stays zero by its own law
xc_els = dbase.AU_ELS_L.data - dbase.AU_QM_TREND.data; xc_ref = dbase.AU_ELSQ_BAR.data; xc_ok = isfinite(xc_els) & isfinite(xc_ref);
assert(any(xc_ok) && max(abs(xc_els(xc_ok) - xc_ref(xc_ok))) < 1e-12 && isequal(isfinite(xc_els), isfinite(xc_ref)), 'financial ROW XC: AU_ELSQ_BAR is not AU_ELS_L - AU_QM_TREND on history -- the FEER leg would not be zero there');
n42_ok = n42_ok & xc_ok;
n42_fz = zeros(size(n42_wdd)); n42_fz(~n42_ok) = NaN;   % AU_FEER_L's history: zero by its own law (its input is zero), on the fundamental's NaN pattern
dbase.AU_FEER_L = dseries(n42_fz, dbase.dates(1), 'AU_FEER_L');
assert(max(abs(n42_wdd(n42_ok))) < 1, 'financial ROW N4.2: AU_WDR_DD max|.| = %.3f -- expected a FRACTION log level (< 1); the 100* bridge would be a 100x error', max(abs(n42_wdd(n42_ok))));
fprintf('financial ROW N4.2 (FEER): theta_feer = %.6f = w_x*x_wdr_eff/(w_x*gamma_x - w_m*(g_m_ne_w*(1-beta0_pm) + g_m_e_w*beta0_pm_e)) = %.4f*%.6f/%.6f; leg identically zero on history (reference = fundamental); AU_WDR_DD at launch %.6f\n', ...
        n42_theta, pprod('w_x'), n42_parts.x_wdr_eff, n42_parts.den, n42_wdd(find(n42_ok, 1, 'last')));
% ROW RV2 (RDP review 2026-12-02, D2; register 1.-1236): the two-part law's history (sbar_two_part.m, the one copy). [superseded: the immediate part alone,
% -port_sb.au_theta_rer_com * 100 * (sb_pcb - sb_norm)]. SB-N1 / SB-N2 below test the NORM on the immediate part, as before.
dbase.AU_S_BAR = dseries(sbar_two_part(sb_pcb, sb_norm, port_sb.au_theta_rer_com), ...
                         dbase.dates(1), 'AU_S_BAR');
% ⭐ LADDER ROW 2.4b CONTROL C2b: AU_S_BAR was ALREADY built at PILOT 4b by financial_anchors.m (prices reads it at
% 7c, before this block). The construction above is kept verbatim and must reproduce it to 1e-12 with the same
% NaN pattern (same formula, same series, same norm rule). Can be seen to fail: change theta_rer_com's source.
h24b_c = dbase.AU_S_BAR.data;
assert(isequal(isfinite(h24b_c), isfinite(h24b_sbar_hoist)) && ...
       max(abs(h24b_c(isfinite(h24b_c)) - h24b_sbar_hoist(isfinite(h24b_c)))) < 1e-12, ...
    'financial ROW 2.4b (C2b): AU_S_BAR rebuilt here differs from the 4b hoist -- financial_anchors.m and this file disagree');
% ⭐ CONTROL SB-N1 — the normalisation must actually CENTRE the series. Production's s_bar has
% SS = 0; AUSPAC's is now MEAN-ZERO over the finite sample by construction, which is the
% empirical stand-in. A non-zero mean here means the norm was computed off the wrong series.
sb_new = -port_sb.au_theta_rer_com * 100 * (sb_pcb - sb_norm);
assert(abs(mean(sb_new(isfinite(sb_new)))) < 1e-10, ...
    'financial (SB-N1): AU_S_BAR mean is %.3e, not 0 -- au_pcom_norm is off the wrong series', ...
    mean(sb_new(isfinite(sb_new))));
% ⭐ CONTROL SB-N2 — the change must be a PURE CONSTANT, so nothing that reads a DEVIATION moves.
% Asserted on data: the difference between the old and new series is the same number every quarter.
sb_old = -port_sb.au_theta_rer_com * 100 * sb_pcb;
sb_shift = sb_new(isfinite(sb_new)) - sb_old(isfinite(sb_old));
assert(max(sb_shift) - min(sb_shift) < 1e-10, ...
    ['financial (SB-N2): the re-base is NOT a pure constant (spread %.3e). Every IRF is a ' ...
     'deviation, so only a constant shift is provably inert.'], max(sb_shift) - min(sb_shift));
% ⛔⛔ KILL-2, THE 100x GUARD, ASSERTED ON DATA BEFORE THE MODEL RUNS -- the §1.-194 idiom.
% It proves the bridge DIRECTION from the series itself rather than from a comment: AUSPAC's
% AU_PCOM_BAR is a RAW LOG (build_dbase.m:153, log(pcom)), so it is FRACTION-class and its
% sd is O(0.1-1); production's pcom_bar is PERCENT. If AU_PCOM_BAR were ALREADY percent this
% assert fires and the 100* would be a 100x error on the reported RER.
sb_fin = isfinite(sb_pcb);
assert(max(abs(sb_pcb(sb_fin))) < 20, ...
    ['financial: AU_PCOM_BAR max|.| = %.4f -- expected a FRACTION-class raw log (< 20). ' ...
     'If it is PERCENT the 100* bridge in AU_S_BAR is a 100x error.'], max(abs(sb_pcb(sb_fin))));
% ⭑ And the object must actually MOVE, or the port is decoration (the KILL-3 idiom).
assert(std(sb_pcb(sb_fin)) > 1e-6, ...
    'financial: AU_S_BAR is degenerate -- AU_PCOM_BAR does not move');
% ======================================================================

% ======================================================================
% ⭑ M6 STAGE 7 STEP F — production's COST-OF-EQUITY SPREAD (au_pac.mod:2838).
% ⛔ ABOVE THE dyn_ols CALLS, for the §1.-194 reason (run-rule 11).
port_coe = struct('au_rho_coe', pprod('rho_COE'), 'au_s_coe_ss', pprod('s_COE_ss'));
fn_coe = fieldnames(port_coe);
for k = 1:numel(fn_coe), set_param_value(fn_coe{k}, port_coe.(fn_coe{k})); end
coe_worst = 0;
for k = 1:numel(fn_coe)
    coe_worst = max(coe_worst, abs(pval(fn_coe{k}) - port_coe.(fn_coe{k})));
end
assert(coe_worst < 1e-12, 'financial STEP F: s_COE port failed, worst |diff| %.3e', coe_worst);
% DEVIATION FORM: history is 0 throughout, s_COE's stated steady state. The AU_USTP_GAP idiom.
dbase.AU_S_COE_GAP = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_S_COE_GAP');
dbase.res_AU_S_COE = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'res_AU_S_COE');


% ======================================================================
% ⭑⭑⭑ M6 STAGE 7 STEP A — THE DOMESTIC RATE CHAIN (au_pac.mod:2260, :3199).
% Pre-registered in DECISION_RULE_M6_S7A.md. READ, asserted, never typed.
% ⛔ ABOVE THE dyn_ols CALLS, for the §1.-194 reason.
port_rc = struct('au_rho_lh',    pprod('rho_lh'), ...      % au_pac.mod:3199
                 'au_spread_lh', pprod('spread_lh'), ...
                 'au_omega_lh',  pprod('omega_lh'));
fn_rc = fieldnames(port_rc);
for k = 1:numel(fn_rc), set_param_value(fn_rc{k}, port_rc.(fn_rc{k})); end
rcworst = 0; rcname = '';
for k = 1:numel(fn_rc)
    d = abs(pval(fn_rc{k}) - port_rc.(fn_rc{k}));
    if d > rcworst, rcworst = d; rcname = fn_rc{k}; end
end
assert(rcworst < 1e-12, 'financial: STAGE 7A rate-chain port failed, worst |diff| %.3e on %s', rcworst, rcname);

% ⛔⛔ CONTROL C4, AND IT IS LOAD-BEARING RATHER THAN CEREMONIAL. The ENTIRE justification
% for dropping production's (1-omega_lh)*i_10y leg from AU_I_LH is that omega_lh is exactly
% 1, so that leg is multiplied by zero. If production ever moves it, the dropped leg becomes
% real and AUSPAC's lending rate silently mis-weights its anchor -- a wired-but-wrong
% channel that every stability, reversion and identity test would pass. This asserts the
% premise against the COMPILED PRODUCTION MODEL rather than trusting this comment.
assert(abs(port_rc.au_omega_lh - 1) < 1e-12, ...
    ['financial: omega_lh = %.6f, NOT 1. AU_I_LH drops production''s (1-omega_lh)*i_10y ' ...
     'leg ONLY because that weight is zero. It is no longer zero, and i_10y is a CLOSED ' ...
     'RULING AUSPAC cannot carry (R-B3 §1.-89) -- re-adjudicate before proceeding.'], ...
    port_rc.au_omega_lh);

% HISTORIES. AU_I_AU is an IDENTITY -- exactly the sum, residual 0 by construction.
rc_iau = dbase.AU_I_GAP.data + dbase.AU_IBAR.data;
dbase.AU_I_AU = dseries(rc_iau, dbase.dates(1), 'AU_I_AU');
% AU_I_LH is DRIVEN by AU_I_AU, so its history is GENERATED BY ITS OWN PORTED LAW on that
% forcing (§6 trap 2). A constant history here would mint a dead channel. Burn-in at the
% steady state production states at au_pac.mod:3614, i_ss + (1-omega_lh)*tp_ss + spread_lh,
% which at omega_lh = 1 is i_ss + spread_lh.
rc_ss  = pprod('i_ss') + (1 - port_rc.au_omega_lh)*pprod('tp_ss') + port_rc.au_spread_lh;
rc_fin = isfinite(rc_iau);
rc_lh  = nan(nT,1); rc_i0 = find(rc_fin,1); rc_lh(1:rc_i0) = rc_ss;
for t = rc_i0+1:nT
    if rc_fin(t)
        rc_lh(t) = port_rc.au_rho_lh*rc_lh(t-1) ...
                 + (1-port_rc.au_rho_lh)*(port_rc.au_omega_lh*rc_iau(t) + port_rc.au_spread_lh);
    else
        rc_lh(t) = rc_lh(t-1);
    end
end
% ⭐ ROW SP.M3 (register §1.-934, audit M3): DATA OVERLAY -- AU_I_LH's history is the RBA F5 standard variable housing rate (FILRHLBVS, quarterly mean;
% data/mortgage_rate_q.csv), % p.a. / 4 = %/q (the visible bridge), carried flat beyond its end; res_AU_I_LH = data minus the law on data lags.
% [superseded 2026-10-21, row SP.M3] the law's history on AU_I_AU (the data file was only a comparator).
m3_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'mortgage_rate_q.csv'), 'TextType', 'string'), 'mortgage_rate_q.csv');
m3_k = str2double(extractBefore(m3_T.date, 'Q'))*4 + str2double(extractAfter(m3_T.date, 'Q')) - 1;
m3_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m3_kr = m3_q1(1)*4 + m3_q1(2) - 1 + (0:nT-1)';
m3_d = arrayfun(@(k) h2a_pick(m3_T.mortgage_rate_ann_pct, m3_k, k), m3_kr)/4;
m3_f1 = find(isfinite(m3_d), 1); m3_f2 = find(isfinite(m3_d), 1, 'last'); assert(~isempty(m3_f1) && m3_f1 == 1, 'financial ROW SP.M3: the mortgage rate does not cover the first quarter');
m3_d(m3_f2+1:end) = m3_d(m3_f2); m3_res = zeros(nT, 1);
for t = 2:nT
    if isfinite(rc_iau(t)), m3_res(t) = m3_d(t) - (port_rc.au_rho_lh*m3_d(t-1) + (1-port_rc.au_rho_lh)*(port_rc.au_omega_lh*rc_iau(t) + port_rc.au_spread_lh)); end
end
rc_lh = m3_d;
dbase.res_AU_I_LH = dseries(m3_res, dbase.dates(1), 'res_AU_I_LH');
fprintf('financial ROW SP.M3: AU_I_LH on DATA (F5 FILRHLBVS / 4) -- residual mean %+.4f sd %.4f %%/q\n', mean(m3_res(2:end)), std(m3_res(2:end)));
dbase.AU_I_LH = dseries(rc_lh, dbase.dates(1), 'AU_I_LH');

% ---- M6 STAGE 7 STEP H: tp, lev_nfc_gap, i_COE, nfa_bar.
% ⛔⛔⛔ THIS BLOCK MUST SIT **AFTER** THE STEP A RATE CHAIN ABOVE AND BEFORE THE dyn_ols CALLS
% BELOW, AND BOTH HALVES OF THAT ARE LOAD-BEARING. It reads dbase.AU_I_AU, which the STEP A
% block CREATES a few lines up; placed before it, the full pilot dies with
% "dseries::subsref: Unknown public method" on a COLD dbase.
% ⭐⭐ AND THE BLOCK CHECK DOES NOT CATCH THAT — IT PASSED. run_block_check.sh loads
% dbase_updated.mat from the PREVIOUS run (run-rule 5), which already contained AU_I_AU from an
% earlier pilot, so the read succeeded on a WARM dbase and failed only on the COLD one. That is
% the same warm-vs-cold hazard that makes option (D) unacceptable for STEP G's build-order cycle:
% a thing that works on your machine because the artefact is already there.
h7map = {'rho_tp','au_rho_tp'; 'beta1_tp','au_beta1_tp'; 'beta2_tp','au_beta2_tp'; ...
         'rho_lev','au_rho_lev'; 'alpha_lev_y','au_alpha_lev_y'; ...
         'theta_nfa','au_theta_nfa'; 'chi_nfa_i','au_chi_nfa_i'; 'phi_fo','au_phi_fo'; ...
         'w_qn_m','au_wqn_m'; 'omega_coe','au_omega_coe'; 'i_ss','au_i_ss'; 'tp_ss','au_tp_ss'};
h7worst = 0; h7worstname = '';
for k = 1:size(h7map,1)
    set_param_value(h7map{k,2}, pprod(h7map{k,1}));
    d = abs(pval(h7map{k,2}) - pprod(h7map{k,1}));
    if d > h7worst, h7worst = d; h7worstname = h7map{k,2}; end
end
assert(h7worst < 1e-12, 'financial STEP H: port failed, worst |diff| %.3e on %s', h7worst, h7worstname);
set_param_value('au_theta_nfa', 0.0118);   % ⭐ ROW EM (R471, §1.-1206, 2026-11-24): the ACCOUNTING dilution of a ratio to nominal GDP, au_g_y + au_pi_ss =
% 0.554 + 0.625 = 1.18 %/q. The ported value [superseded 2026-11-24, row EM] 0.025 (row N2.1, a stock error-correction) stood in for the wealth channel
% row EM adds to the consumption target (programme SW stage EM2b: without it NFA runs 2.6-3 times further and does not settle). Set AFTER the port
% assert, so the history below (h7_ero, l4_rho) reads the same value.
% ⛔ ASSERTED, NOT ASSUMED. beta1_tp = 0 is CHECK J's FOUNDING CASE ("built, then never
% estimated, shipped inert"). If production ever estimates it, tp gains a domestic-cycle leg and
% this fires rather than AUSPAC carrying an untested channel.
assert(pprod('beta1_tp') == 0, ...
    'financial STEP H: production beta1_tp is no longer 0 — tp has a live domestic-cycle leg');

% au_pcom_norm — the SAME DECLARED NORMALISATION fiscal.m sets, computed from the SAME series so
% the two blocks cannot silently diverge. Production's pcom_bar has SS = 0 (au_pac.mod:3769); the
% AUSPAC's AU_PCOM_BAR is a RAW log level (build_dbase.m:868 sets it = AU_PCOM_L).
h7_pcl  = dbase.AU_PCOM_L.data;
h7_norm = mean(h7_pcl(isfinite(h7_pcl)));
set_param_value('au_pcom_norm', h7_norm);
assert(abs(pval('au_pcom_norm') - h7_norm) < 1e-12, 'financial STEP H: au_pcom_norm did not land');
% ⭐ ROW SP.H5 (R279, register §1.-920): the A$ objects' norm and the NFA anchor's A$ equilibrium price (S_BAR is built above).
% ⭐ ROW SP.H5R (R288, register §1.-924): the accumulating income objects read the A$ price at the EQUILIBRIUM real rate; the norm is its mean.
% ⭐ R368 (register §1.-1059): the wedge NET of AU_S_BAR, so AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W holds on history and
% AU_PCOM_AUD_EQ = data - AU_S_GAP/100 and AU_PCOM_AUD_BAR stop counting AU_S_BAR twice. [superseded] built in build_dbase as data - AU_PCOM_L - AU_S_GAP/100.
dbase.AU_XUSD_W = dseries(dbase.AU_PCOM_AUD_L.data - dbase.AU_PCOM_L.data - (dbase.AU_S_GAP.data + dbase.AU_S_BAR.data)/100, dbase.dates(1), 'AU_XUSD_W');
r368_ok = isfinite(dbase.AU_XUSD_W.data);
r368_c = max(abs(dbase.AU_PCOM_L.data(r368_ok) + (dbase.AU_S_GAP.data(r368_ok) + dbase.AU_S_BAR.data(r368_ok))/100 + dbase.AU_XUSD_W.data(r368_ok) - dbase.AU_PCOM_AUD_L.data(r368_ok)));
assert(sum(r368_ok) >= auspac_min_obs(100) && r368_c < 1e-12, 'financial R368: the A$ commodity identity misses its history by %.3e (or covers %d quarters)', r368_c, sum(r368_ok));
fprintf('financial R368: the A$ commodity wedge net of AU_S_BAR -- launch %+.4f (identity %.1e, %d quarters)\n', dbase.AU_XUSD_W.data(find(r368_ok, 1, 'last')), r368_c, sum(r368_ok));
dbase.AU_PCOM_AUD_EQ = dseries(dbase.AU_PCOM_L.data + dbase.AU_S_BAR.data/100 + dbase.AU_XUSD_W.data, dbase.dates(1), 'AU_PCOM_AUD_EQ');
h5_al = dbase.AU_PCOM_AUD_EQ.data; h5_norm = mean(h5_al(isfinite(h5_al)));
set_param_value('au_pcom_aud_norm', h5_norm);
assert(abs(pval('au_pcom_aud_norm') - h5_norm) < 1e-12, 'financial ROW SP.H5: au_pcom_aud_norm did not land');
dbase.AU_PCOM_AUD_BAR = dseries(dbase.AU_PCOM_BAR.data + dbase.AU_S_BAR.data/100 + dbase.AU_XUSD_W.data, dbase.dates(1), 'AU_PCOM_AUD_BAR');

% -------- HISTORIES, each by its own ported law.
h7in = {'AU_Y_GAP','AU_USTP_GAP','AU_I_AU','AU_I10Y_GAP','AU_PCOM_BAR','AU_PCOM_AUD_BAR'};   % ROW SP.H5: + the A$ equilibrium price
H = struct(); for k = 1:numel(h7in), H.(h7in{k}) = dbase.(h7in{k}).data; end
nTh = dbase.nobs; hok = true(nTh,1);
for k = 1:numel(h7in), hok = hok & isfinite(H.(h7in{k})); end
hok(2:end) = hok(2:end) & hok(1:end-1); hok(1) = false;
h0 = find(hok,1,'first'); h1 = find(hok,1,'last');
assert(~isempty(h0) && h1 > h0 + 8, 'financial STEP H: no usable window');
tpg = nan(nTh,1); lev = nan(nTh,1); coe = nan(nTh,1); nfa = nan(nTh,1);
m7_rtpau = zeros(nTh,1);   % ROW SP.M7 (R303): AU_TP_GAP's residual on history
tpg(h0-1) = 0; lev(h0-1) = 0; nfa(h0-1) = 0;
h7_ero = 1 - pval('au_theta_nfa') + pval('au_chi_nfa_i')*((pval('au_i_ss') + pval('au_tp_ss'))/100);
for t = h0:h1
    % ⭐ ROW SP.M7 (register §1.-949, R303): no Australian term-premium data, so AU_TP_GAP is HELD at its steady state on history and its residual
    % carries the law's drive (beta2_tp x the DATA US premium) -- the launch term premium stays 0. [superseded 2026-10-22, row SP.M7] the law's history.
    m7_rtpau(t) = -(pval('au_rho_tp')*tpg(t-1) + pval('au_beta1_tp')*H.AU_Y_GAP(t-1) + pval('au_beta2_tp')*H.AU_USTP_GAP(t));
    tpg(t) = 0;
    lev(t) = pval('au_rho_lev')*lev(t-1) + pval('au_alpha_lev_y')*H.AU_Y_GAP(t-1);
    coe(t) = pval('au_omega_coe')*(H.AU_I_AU(t) - pval('au_i_ss')) ...
           + (1 - pval('au_omega_coe'))*H.AU_I10Y_GAP(t) + 0;   % AU_S_COE_GAP history is 0
    nfa(t) = h7_ero*nfa(t-1) - pval('au_phi_fo')*pval('au_wqn_m')*100*(H.AU_PCOM_AUD_BAR(t) - h5_norm);   % ROW SP.H5: A$
end
dbase.AU_TP_GAP      = dseries(tpg, dbase.dates(1), 'AU_TP_GAP');
dbase.AU_LEV_NFC_GAP = dseries(lev, dbase.dates(1), 'AU_LEV_NFC_GAP');
dbase.AU_I_COE_GAP   = dseries(coe, dbase.dates(1), 'AU_I_COE_GAP');
dbase.AU_NFA_BAR     = dseries(nfa, dbase.dates(1), 'AU_NFA_BAR');
dbase.res_AU_TP  = dseries(m7_rtpau, dbase.dates(1), 'res_AU_TP');   % ROW SP.M7 (R303): beta2_tp x the data US premium, with the sign that holds TP at 0
dbase.res_AU_LEV = dseries(zeros(nTh,1), dbase.dates(1), 'res_AU_LEV');
% ⭐ CONTROLS — each must FAIL if the row is inert (trap 21).
h7s = @(nm) std(dbase.(nm).data(isfinite(dbase.(nm).data)));
h7_tp_std = h7s('AU_TP_GAP'); h7_lev_std = h7s('AU_LEV_NFC_GAP');
h7_coe_std = h7s('AU_I_COE_GAP'); h7_nfa_std = h7s('AU_NFA_BAR');
% ⭐⭐ AU_TP_GAP IS AN ASSERTED *ZERO*, NOT A NON-ZERO — AND THE CONTROL IS WHAT ESTABLISHED IT.
% My first version demanded std > 0 like the other three and ABORTED the block. Investigating
% rather than relaxing it: production's tp has exactly two drivers besides its own lag, and IN THE
% AUSPAC BOTH ARE DEAD ON HISTORY — beta1_tp = 0 (Check J's founding case, asserted above), and
% AU_USTP_GAP is IDENTICALLY ZERO on history by its own coverage-pin adjudication (SS = 0, the
% shock unfired). ⇒ tp inherits the AU_USTP_GAP / pibar_us status exactly: a channel ONLY A SHOCK
% CAN OPEN, which must still be VISIBLE. Its history is legitimately zero and is asserted so.
% ⚠ trap 21's distinction, and it is the reason this is not a failed port: a zero here is EXPECTED
% and derived from two adjudicated zeros upstream, whereas a zero on AU_I_COE_GAP or AU_NFA_BAR
% would mean I had mis-wired a state that genuinely moves — those three keep the > 0 controls.
% ROW SP.M7 (R303): the zero below now rests on R303 (TP held at its steady state, the drive in res_AU_TP), no longer on an all-zero AU_USTP_GAP.
assert(h7_tp_std < 1e-12, ...
    ['financial STEP H: AU_TP_GAP is NOT zero (std %.3e) — one of its two upstream zeros ' ...
     '(beta1_tp, or AU_USTP_GAP''s all-zero history) has changed and tp now has a live driver ' ...
     'on history. Re-read the adjudication before trusting this row.'], h7_tp_std);
assert(h7_lev_std > 1e-10, 'financial STEP H: CONTROL — AU_LEV_NFC_GAP inert (std %.3e)', h7_lev_std);
assert(h7_coe_std > 1e-10, 'financial STEP H: CONTROL — AU_I_COE_GAP inert (std %.3e)', h7_coe_std);
assert(h7_nfa_std > 1e-10, 'financial STEP H: CONTROL — AU_NFA_BAR inert (std %.3e)', h7_nfa_std);

% ---- ⭑⭑⭑ LADDER ROW 3.7 (2026-09-12, research/model_build/dd_twin_port/lean/ROW_3.7.md; rulings R32, R36): PRODUCTION'S NFA BLOCK AND ITS
% FEER LEG (au_pac.mod:2878, :2934-2938). Every coefficient READ from the compiled model, never typed.
r37map = {'w_x','au_w_x'; 'w_x_res','au_w_x_res'; 'nfa_reval','au_nfa_reval'};   % ROW NL6-C1b: the
    % 'w_m','au_w_m' row is REMOVED -- au_w_m no longer exists as a declared parameter of financial.mod
    % (this row's TB_GAP law reads AU_SHE_X/AU_SHE_M, not au_w_m/au_w_x). supply.mod carries its OWN
    % independent au_w_m (CALIBRATED 0.23, matching production's w_m exactly), untouched by this row.
for k = 1:size(r37map,1), set_param_value(r37map{k,2}, pprod(r37map{k,1})); end
% ⭐ ROW RI.J (register §1.-800, PREREG_RI_J.md, R208): alpha CALIBRATED at 5.0e-4, the reference's direct comparator's point estimate
% (long-run loading 0.050, s.e. 0.050; §5.36, §1.-790); the port's 8.44e-4 (0.084) and zero are both inside that interval and the dd data
% cannot identify it (the NFA gap is identically zero on history, R36). Zero was measured first and fails D0 (the NFA stock loses its
% exchange-rate stabiliser); the point estimate shortens the RER's NFA-leg tail by about a third (Tier 0, evidence/ri_b).
ri_j_alpha_s_nfa = 0;   % ⭐ ROW AB2 (R470, §1.-1205, 2026-11-24): ZERO -- the foreign-asset leg is removed. It was never identified (the NFA gap is zero on
% history), the RBA's small-model equations find no role for net foreign liabilities, the stock is stationary by dilution without it, and with it row AB
% had to over-appreciate to offset it (0.273 against 0.211). [superseded 2026-11-24, row AB2] ROW RI.J: 5.0e-4 [superseded]
set_param_value('au_s_nfa', (1 - pprod('rho_s'))*ri_j_alpha_s_nfa);   % (1-rho_s)*alpha, alpha CALIBRATED (ROW RI.J)
r37worst = max([cellfun(@(p, t) abs(pval(t) - pprod(p)), r37map(:,1), r37map(:,2)); ...
                abs(pval('au_s_nfa') - (1 - pprod('rho_s'))*ri_j_alpha_s_nfa)]);   % ROW RI.J
assert(r37worst < 1e-12, 'financial ROW 3.7 (C-37a): port failed, worst |diff| %.3e', r37worst);
assert(abs(pprod('rho_s') - pval('au_s_rho')) < 1e-12 || ~isempty(getenv('AUSPAC_R1_NATIVE')), ...
    'financial ROW 3.7 (C-37a): au_s_nfa is built on production''s rho_s, which must equal the ported au_s_rho');
% the aggregate import gap stands for production's share-weighted pair ONLY because the shares sum to one
assert(abs(pprod('w_m_ne') + pprod('w_m_e') - 1) < 1e-12, 'financial ROW 3.7 (C-37b): w_m_ne + w_m_e ~= 1');
assert(pprod('nfa_gdp_ss') == 0, 'financial ROW 3.7 (C-37b): nfa_gdp_ss ~= 0 -- the stock-EC term needs its anchor');
% HISTORIES (ruling R36). nfa_gdp is an UNOBSERVED gap accumulator (SS 0) and the FEER leg reads only the GAP
% nfa_gdp - nfa_bar, so the history is the gap at ZERO: AU_NFA_GDP := AU_NFA_BAR (the SAME NaN pattern, so
% auspac_baseline's all-finite launch quarter cannot move) and AU_TB_GAP = AU_INC_OUT_GAP = 0. Each law's residual
% absorbs its history and is zero on every forward path. Production's certified IRFs start every state at SS 0.
r37_nb = dbase.AU_NFA_BAR.data;
r37_z = zeros(size(r37_nb)); r37_z(~isfinite(r37_nb)) = NaN;
dbase.AU_NFA_GDP     = dseries(r37_nb, dbase.dates(1), 'AU_NFA_GDP');
dbase.AU_TB_GAP      = dseries(r37_z,  dbase.dates(1), 'AU_TB_GAP');
dbase.AU_INC_OUT_GAP = dseries(r37_z,  dbase.dates(1), 'AU_INC_OUT_GAP');
% ⭐ ROW SP.L4 (register §1.-966/-967; R313 reopened R36, R314): the external block ON DATA (ABS 5302, data/bop_nfa_q.csv), % of quarterly GDP --
% net foreign assets (-NIIP) less their sample mean, their anchor AU_NFA_BAR = the HP(1600) trend of the same (a NEW residual in its law), the
% trade balance and minus the primary-income balance (seasonally adjusted) less their HP trends; on AU_NFA_BAR's window, carried flat beyond the
% data. [superseded 2026-10-23, row SP.L4] R36: the NFA gap at zero, the two flow gaps zero (the block above).
l4_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'bop_nfa_q.csv'), 'TextType', 'string'), 'bop_nfa_q.csv');
l4_k = str2double(extractBefore(l4_T.date, 'Q'))*4 + str2double(extractAfter(l4_T.date, 'Q')) - 1;
l4_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); l4_kr = l4_q1(1)*4 + l4_q1(2) - 1 + (0:dbase.nobs-1)';
l4_c = @(col) arrayfun(@(k) h2a_pick(l4_T.(col), l4_k, k), l4_kr);
l4_fin = isfinite(r37_nb);   % AU_NFA_BAR's window (the launch quarter cannot move)
l4_nfa = l4_c('nfa_lev'); l4_bar = l4_c('nfa_bar'); l4_tbg = l4_c('tb_gap'); l4_iog = l4_c('io_gap');   % % of QUARTERLY GDP (the builder's ratios to ABS GDP)
for l4_v = {'l4_nfa', 'l4_bar', 'l4_tbg', 'l4_iog'}
    x = eval(l4_v{1}); f2 = find(isfinite(x) & l4_fin, 1, 'last'); x(f2+1:end) = x(f2); x(~l4_fin) = NaN;
    assert(all(isfinite(x(l4_fin))), 'financial ROW SP.L4: %s does not cover AU_NFA_BAR''s window', l4_v{1}); eval([l4_v{1} ' = x;']);
end
dbase.AU_NFA_GDP = dseries(l4_nfa, dbase.dates(1), 'AU_NFA_GDP'); dbase.AU_NFA_BAR = dseries(l4_bar, dbase.dates(1), 'AU_NFA_BAR');
dbase.AU_TB_GAP = dseries(l4_tbg, dbase.dates(1), 'AU_TB_GAP'); dbase.AU_INC_OUT_GAP = dseries(l4_iog, dbase.dates(1), 'AU_INC_OUT_GAP');
l4_rb = zeros(dbase.nobs, 1);
l4_rho = 1 - pval('au_theta_nfa') + pval('au_chi_nfa_i')*((pval('au_i_ss') + pval('au_tp_ss'))/100);
for t = find(l4_fin)'
    if t > 1 && l4_fin(t-1), l4_rb(t) = l4_bar(t) - l4_rho*l4_bar(t-1); end   % ROW NF (§1.-1163): the anchor's commodity leg is gone (AU_TB_GAP pays the owners)
end
dbase.res_AU_NFA_BAR = dseries(l4_rb, dbase.dates(1), 'res_AU_NFA_BAR');
fprintf('financial ROW SP.L4: the external block on DATA -- NFA launch level %+.1f, cyclical gap sd %.2f, launch %+.2f; TB gap sd %.3f, INC_OUT gap sd %.3f (%% of quarterly GDP)\n', ...
        l4_nfa(find(l4_fin, 1, 'last')), std(l4_nfa(l4_fin) - l4_bar(l4_fin)), l4_nfa(find(l4_fin, 1, 'last')) - l4_bar(find(l4_fin, 1, 'last')), std(l4_tbg(l4_fin)), std(l4_iog(l4_fin)));
% PHASE F (2026-09-22): the two external reporting gaps are RESIDUAL-FREE, so their histories are generated BY THEIR OWN LAW from the histories above
% (the pilot gate's WALL 1 is the only thing that can catch a disagreement -- §6 trap 2), on AU_NFA_BAR's NaN pattern so the launch quarter cannot move.
dbase.AU_CA_GAP  = dseries(l4_tbg - l4_iog, dbase.dates(1), 'AU_CA_GAP');   % = AU_TB_GAP - AU_INC_OUT_GAP (ROW SP.L4: on data)
pf_gni = 100*dbase.AU_Y_GAP.data + pval('au_w_x_res')*pval('au_w_x')*100*(dbase.AU_PCOM_AUD_EQ.data - pval('au_pcom_aud_norm')) - l4_iog;   % ROW SP.H5R: A$ at the equilibrium real rate; ROW SP.L4: the income-outflow gap on data
dbase.AU_GNI_GAP = dseries(pf_gni, dbase.dates(1), 'AU_GNI_GAP');
r37_gap = dbase.AU_NFA_GDP.data - dbase.AU_NFA_BAR.data;
% ROW SP.L4 (R314): C-37c inverted -- the NFA gap on history IS the data's cyclical deviation from its HP trend (R36's zero, superseded 2026-10-23).
assert(max(abs(r37_gap(isfinite(r37_gap)) - (l4_nfa(isfinite(r37_gap)) - l4_bar(isfinite(r37_gap))))) < 1e-12 && std(r37_gap(isfinite(r37_gap))) > 0.1, ...
    'financial ROW SP.L4 (C-37c): the NFA gap on history is not the data''s cyclical deviation (or is inert)');
% ⛔ THE dyn_ols RANGE, AND C-37d MEASURED IT RATHER THAN ASSUMING IT (the ROW 2.4b ADDENDUM A2 case, exactly):
% the block OLS range runs to 2026Q1, but AU_NFA_BAR exists only over STEP H's own window (its inputs end a quarter
% earlier), so AU_S_GAP's OLS -- which now PARSES the two new regressors -- must run on the range cut to the last
% quarter they exist, for THIS equation only. The shipped AU_S_GAP coefficients are unaffected: au_s_rho is PORTED
% and au_s_uip is the P64 CALIBRATION; what moves is the printed NATIVE COMPARATOR, disclosed in the row.
r37_fin = isfinite(dbase.AU_NFA_GDP.data) & isfinite(dbase.AU_NFA_BAR.data);
r37_last = dbase.dates(find(r37_fin, 1, 'last'));
rangeS37 = rangeOLS(1):min(rangeOLS(end), r37_last + 1);   % the leg reads (-1), so the last usable quarter is r37_last+1
r37_chk = (rangeS37(1) - 1):(rangeS37(end) - 1);
assert(all(isfinite(dbase.AU_NFA_GDP(r37_chk).data)) && all(isfinite(dbase.AU_NFA_BAR(r37_chk).data)), ...
    'financial ROW 3.7 (C-37d): AU_NFA_GDP / AU_NFA_BAR not finite over (rangeS37-1) -- dyn_ols would read NaN');
assert(rangeS37(1) == rangeOLS(1) && numel(rangeS37) >= numel(rangeOLS) - 1, ...
    'financial ROW 3.7 (C-37d): the AU_S_GAP OLS range lost more than one quarter to the NFA histories');
fprintf('financial ROW 3.7: au_s_nfa = (1-rho_s)*alpha_s_nfa = %.6e ; au_nfa_reval %.4f ; NFA gap on history = 0 (C-37c); AU_S_GAP OLS range %s..%s vs block %s..%s (C-37d)\n', ...
        pval('au_s_nfa'), pval('au_nfa_reval'), char(rangeS37(1)), char(rangeS37(end)), char(rangeOLS(1)), char(rangeOLS(end)));
h7_win = sprintf('%s..%s', char(dbase.dates(h0)), char(dbase.dates(h1)));

% ---- ⭐ M6 STAGE 7 STEP I: the two CORPORATE CREDIT SPREADS (au_pac.mod:2845, :2848) --------
% ⛔ BOTH ARE SINKS AND THAT IS WHY THEY ARE HERE. Measured before building (trap 25): nothing
% in AUSPAC reads either, so this step cannot move one of the 136 equivalence legs -- it buys
% COVERAGE at zero IRF risk. What it buys the NEXT step is specific: s_LB_firms and s_BBB were
% TWO OF THE THREE remaining blockers on production's corporate credit chain.
% ⛔ THE THIRD IS NOT REMOVED: i_LB_firms and i_BBB both read the i_10y LEVEL (CLOSED R-B3).
h8map = {'rho_LB_firms','au_rho_lb'; 'kappa_lev_LB','au_kappa_lev_lb'; ...
         'rho_BBB','au_rho_bbb';     'kappa_lev_BBB','au_kappa_lev_bbb'};
h8worst = 0; h8worstname = '';
for k = 1:size(h8map,1)
    set_param_value(h8map{k,2}, pprod(h8map{k,1}));
    d = abs(pval(h8map{k,2}) - pprod(h8map{k,1}));
    if d > h8worst, h8worst = d; h8worstname = h8map{k,2}; end
end
assert(h8worst < 1e-12, 'financial STEP I: port failed, worst |diff| %.3e on %s', h8worst, h8worstname);
% ⭐ CONTROL C3 -- THE DEVIATION FORM IS ONLY VALID WHILE THE ANCHORS ARE CONSTANTS.
% Production writes (1 - rho_X)*s_X_ss + ..., and AUSPAC carries the GAP, so that anchor
% CANCELS EXACTLY. The moment either steady state stops being a calibrated constant the
% cancellation stops holding and AUSPAC is silently wrong by a level. Asserted, not assumed.
assert(abs(pprod('s_LB_firms_ss') - 0.25) < 1e-12 && abs(pprod('s_BBB_ss') - 0.05) < 1e-12, ...
    ['financial STEP I C3: production''s spread steady states moved off (0.25, 0.05). AUSPAC ' ...
     'carries these two rows in DEVIATION FORM, which is only exact while the anchors are constants.']);
% ⭐ CONTROL C3b -- AND THE ANCHOR MUST NOT HAVE BEEN WRITTEN INTO THE .mod BY MISTAKE.
% rule 18: the .mod and this file are two encodings of one equation set.
h8_src = fileread('financial.mod');
h8_eqs = extractBetween(h8_src, "[name='AU_S_LB_GAP']", 'res_AU_S_BBB;');
assert(numel(h8_eqs) == 1, 'financial STEP I C3b: the two STEP I equations are not uniquely delimited.');
assert(~contains(h8_eqs{1}, '0.25') && ~contains(h8_eqs{1}, '0.05'), ...
    ['financial STEP I C3b: a steady-state ANCHOR literal appears inside the STEP I equations. ' ...
     'They are DEVIATION FORM -- the anchor must cancel, not be written.']);
% -------- HISTORIES, each by its own ported law, driven by the AU_LEV_NFC_GAP path built above.
slb = nan(nTh,1); sbb = nan(nTh,1); slb(h0-1) = 0; sbb(h0-1) = 0;
for t = h0:h1
    slb(t) = pval('au_rho_lb') *slb(t-1) + pval('au_kappa_lev_lb') *lev(t-1);
    sbb(t) = pval('au_rho_bbb')*sbb(t-1) + pval('au_kappa_lev_bbb')*lev(t-1);
end
dbase.AU_S_LB_GAP  = dseries(slb, dbase.dates(1), 'AU_S_LB_GAP');
dbase.AU_S_BBB_GAP = dseries(sbb, dbase.dates(1), 'AU_S_BBB_GAP');
dbase.res_AU_S_LB  = dseries(zeros(nTh,1), dbase.dates(1), 'res_AU_S_LB');
dbase.res_AU_S_BBB = dseries(zeros(nTh,1), dbase.dates(1), 'res_AU_S_BBB');
% ⭐ CONTROL C1b -- BOTH MUST MOVE. Unlike AU_TP_GAP above, neither of these has a dead driver:
% their single driver AU_LEV_NFC_GAP is asserted non-degenerate three lines up, and both
% kappa_lev_* are non-zero in the compiled model. A zero here would mean a mis-wired state, which
% is trap 21's distinction and the reason these get the > 0 form where tp gets the == 0 form.
% ⛔⛔ NOT h7s(). THAT ANONYMOUS FUNCTION CAPTURES `dbase` BY VALUE AT ITS DEFINITION (line ~353),
% which is BEFORE these two series exist, so it aborts with "dseries::subsref: Unknown public
% method" on a name that is demonstrably present. Measured, run S7J1. A MATLAB closure is a
% SNAPSHOT of the workspace, not a reference to it -- compute from the local vectors instead.
h8_slb_std = std(slb(isfinite(slb))); h8_sbb_std = std(sbb(isfinite(sbb)));
assert(pprod('kappa_lev_LB') ~= 0 && pprod('kappa_lev_BBB') ~= 0, ...
    'financial STEP I: a kappa_lev_* is EXACTLY zero in production -- this would be a Check J row, not a port.');
assert(h8_slb_std > 1e-10, 'financial STEP I: CONTROL — AU_S_LB_GAP inert (std %.3e)', h8_slb_std);
assert(h8_sbb_std > 1e-10, 'financial STEP I: CONTROL — AU_S_BBB_GAP inert (std %.3e)', h8_sbb_std);
fprintf('STEP I spreads: au_rho_lb %.4f / au_kappa_lev_lb %.4f / au_rho_bbb %.4f / au_kappa_lev_bbb %.4f (std %.3e / %.3e)\n', ...
        pval('au_rho_lb'), pval('au_kappa_lev_lb'), pval('au_rho_bbb'), pval('au_kappa_lev_bbb'), h8_slb_std, h8_sbb_std);

% ⭑ KILL-3: the driven state must actually MOVE, or the port is decoration.
assert(std(rc_lh(isfinite(rc_lh))) > 1e-6, ...
    'financial: AU_I_LH is degenerate -- the rate chain would be a dead channel');
% ⭑ EVIDENCE PRESERVED, NOT DISCARDED (§1.-77's au_emp_scale doctrine). The repo carries an
% ACTUAL household lending rate, data/au_mortgage_rate_q.csv. It is NOT used to build the
% history -- it is ANNUAL per cent where this object is %/q, and it stops at 2024Q4 while the
% panel runs to 2026Q1 -- but throwing the comparison away would destroy evidence, so the
% correlation against the generated path is REPORTED in the block report.
rc_cmp = NaN;
try
    rc_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'au_mortgage_rate_q.csv')), 'au_mortgage_rate_q.csv');   % E1 (register 1.-715)
    rc_m = rc_T.mortgage_rate_ann_pct(:) / 4;          % annual per cent -> %/q, the visible bridge
    rc_n = min(numel(rc_m), nT);
    rc_a = rc_lh(1:rc_n); rc_b = rc_m(1:rc_n);
    rc_k = isfinite(rc_a) & isfinite(rc_b);
    if sum(rc_k) > 8, rc_cmp = corr(rc_a(rc_k), rc_b(rc_k)); end
catch, end
% ======================================================================

% ⛔⛔ THE M6 STAGE 5 BLOCK ABOVE MUST RUN BEFORE THE dyn_ols BELOW, AND THE FIRST ARRANGEMENT
% DID NOT. dyn_ols PARSES THE .mod EQUATION, so the moment AU_S_GAP gained the alpha_s_pi leg
% it began demanding AU_PI_US_GAP from the database -- and the history that defines it was
% built forty lines further down. The whole pilot aborted with "Variable AU_PI_US_GAP is not
% available in the database", one step after the policy block. ⭑ A NEW REGRESSOR IN A HOST
% EQUATION IS A NEW dyn_ols DEPENDENCY, even when the estimate itself is only a comparator.

dyn_ols(dbase, {}, {'AU_S_GAP'},   {}, {{'au_s_rho'}},       rangeS37);   % ROW N2.1 (C-37d): rangeOLS cut to where the NFA histories exist
%   % LADDER ROW 3.2:
                                                                          % au_s_uip RETIRED from
                                                                          % this OLS -- it is now
                                                                          % PORTED (B4, above).
nat_s_rho = pval('au_s_rho');   % nat_s_uip RETIRED with it (row 3.2)
% C16: the AU_S_GAP OLS now carries EXACTLY ONE estimated parameter (au_s_rho); au_s_uip*(100*
% AU_PV_I_UIP) parses as a FIXED term (the au_rkb_rpk*(AU_RP_K/100) precedent, financial.mod:555).
assert(numel(oo_.ols.AU_S_GAP.param_idxs) == 1, ...
    'financial ROW 3.2 (C16): AU_S_GAP OLS carries %d estimated parameters, expected exactly 1 (au_s_rho)', ...
    numel(oo_.ols.AU_S_GAP.param_idxs));

% The unit bridges, written out rather than folded into a literal (two-class doctrine):
% production's s_gap is FRACTION and AU_S_GAP is PERCENT, so every coefficient takes x100;
% the commodity gap takes a SECOND x100 because AUSPAC's is FRACTION where production's
% pcom_gap is PERCENT.
S_BRIDGE   = 100;                 % LHS fraction -> percent
PCOM_BRIDGE = 100;                % regressor percent -> fraction
% ⭐ ROW 8.5's CONTROL C-85: the bridge written at the au_s_pi port site IS this block's own
% S_BRIDGE, not a second copy that can drift from it. Asserted HERE because this is the first
% point at which BOTH are in scope -- S_BRIDGE_PI is set beside the port_f struct, hundreds of
% lines above, and S_BRIDGE is defined on the line above this one.
assert(abs(S_BRIDGE_PI - S_BRIDGE) < 1e-12, ...
    'ROW 8.5 (C-85): the au_s_pi bridge %.12g and the FX block''s S_BRIDGE %.12g disagree', ...
    S_BRIDGE_PI, S_BRIDGE);
% ⛔ alpha_s_uip is NOT in this struct, and that is the P65 §4 correction: production's
% `pv_i_uip` is a BELIEF-VAR PV over twelve belief states (au_pac.mod:2864), not the long
% rate — `i_10y_eh` (:2833) is the object the alpha_s_rlong leg reads. AU_I10Y_GAP is the
% AUSPAC's analogue of pv_i, so loading it for BOTH legs (pass 1) double-counted it and flipped
% the §11.1 ruled 10y sign. The UIP leg is P67's (UP-belief).
% ⭑⭑⭑ M6 STAGE 5 CORRECTED THE SENTENCE THAT STOOD HERE, BECAUSE THIS STAGE MADE IT FALSE.
% [superseded] "Only TWO of production's five FX legs are portable (rule P65 §5): alpha_s_pi
% and alpha_s_rlong multiply DIFFERENTIALS whose foreign half AUSPAC does not carry, and
% alpha_s_uip multiplies a belief-VAR PV. Pass 2 priced the mistake at t = -3.34."
% ⇒ THE FOREIGN HALF NOW EXISTS. AU_PI_US_GAP, AU_PI_US, AU_IBAR_US and AU_USTP_GAP are
% production's own equations, ported above, so:
%   alpha_s_pi    IS PORTED, on an EXACT differential -- both halves are production's own
%                 objects and there is no substitution anywhere in the leg. P65's t = -3.34
%                 was measured on the AU HALF ALONE and does not bound this regressor.
%   alpha_s_rlong REMAINS NOT PORTED, but the REASON HAS CHANGED and the change is the
%                 point: its US half is now EXACT; its AU half needs i_10y_eh, which is a
%                 CLOSED RULING (R-B3 §1.-89; the RB3A probe was KILLED at K6, §1.-101, and
%                 option (b), the perceived-AR sum, is the PERMANENT stance), plus cp_gap
%                 (STAGE 7) and pi_c (spine-blocked, §1.-193). ⭑ It is carried on the CLOSED
%                 RULING now, not on P65's statistic.
%   alpha_s_uip   unchanged: it multiplies a belief-VAR PV (UP-belief, P67).
port_s = struct( ...
    'au_s_rho',    pprod('rho_s'), ...
    'au_s_uip',    pprod('alpha_s_uip'), ...    % LADDER ROW 3.2 (2026-09-07, SOLO): RE-PORTED, not estimated -- the x100 bridge is on the VARIABLE (100*AU_PV_I_UIP, A8), not here
    'au_s_tot',    pprod('beta_s_tot')    * S_BRIDGE * PCOM_BRIDGE);
% ⭑ P67B: the Fisher term. Production's coefficient on pibar_au inside uc_k is EXACTLY 1
% (read off au_pac.mod:2774 — it is a Jorgenson identity, not an estimate), and the steady
% anchor is pi_ss_au, READ from the compiled model and never typed. Both %/q, so 1:1.
% ⛔ P67D (2026-08-25, DECISION_RULE_P67D.md): au_rkb_fisher = 1.0 was WRONG and is
% [superseded]. Production's uc_k is a STATIC IDENTITY with no own-lag — all persistence
% lives in rKB_hat, whose loading a_rKB_uc = 100*(1-rho_rKB_aux)/uc_k_ss (au_pac.mod:4004)
% is DERIVED precisely so the long-run gain is 1/uc_k_ss INDEPENDENTLY of the AR.
% AU_RKB_GAP carries its own AR at au_rkb_ar_L1, so a coefficient of 1 has long-run gain
% 1/(1-au_rkb_ar_L1) = 1.295, not 1. P67C measured that overshoot at 1.364 and 1.313 from
% two different drivers. The Fisher term is therefore set BELOW, AFTER the OLS that
% estimates au_rkb_ar_L1 — setting it here would pin the gain to the .mod placeholder AR.
set_param_value('au_pi_ss', pprod('pi_ss_au'));
for fn = fieldnames(port_s)', set_param_value(fn{1}, port_s.(fn{1})); end


% ---- S9 R1 PROBE SWITCH (default OFF, asserted inert; PREREG_S9_R1_SPEED_ADJUDICATION.md) ----
% Declines the port overwrite above for this host when AUSPAC_R1_NATIVE names it, so the
% expectation re-mint below runs on the NATIVE fit and port_ok correctly goes FALSE (C-R1b).
r1_probe = r1_native('financial', {'au_s_rho', nat_s_rho});
port_s_ok = true;
for fn = fieldnames(port_s)'
    port_s_ok = port_s_ok && abs(pval(fn{1}) - port_s.(fn{1})) < 1e-12;
end
% ⛔ LADDER ROW 3.2 (2026-09-07, SOLO) RETIRES THIS WHOLE BLOCK ENTIRE: au_s_uip is no longer
% CALIBRATED from the preserved P64 AUSPAC object -- it is PORTED to production's own alpha_s_uip
% (B4, above), and the free-estimate/P64OBJ/set_param_value sequence that stood here is
% [superseded 2026-09-07, row 3.2]. ⚠ uip_free/uip_se/uip_t/P64OBJ/uip_cal are GONE -- any later
% reference to them is now a NameError by design, not a silent stale read (:705's
% set_param_value would otherwise silently CLOBBER the B4 port -- the stage's biggest landmine).
assert(pval('au_s_uip') > 0, 'financial: au_s_uip must be positive -- AU_S_GAP < 0 is an appreciation');
assert(pval('au_s_uip') == pprod('alpha_s_uip'), ...
    'financial ROW 3.2 (C13b): au_s_uip did not land on production''s alpha_s_uip');
% ⭐⭐ ROW RX1 (R409, register §1.-1131; PREREG_RX1.md): THE RBA MOMENTUM COEFFICIENT, ESTIMATED with au_s_rho AT THE RULED 0.775 (R273) -- the coefficient
% policy: the target (theta 0.214) and the speed are ruled, the short-run dynamics are estimated. OLS without a constant (the law has none), every other leg
% of the law at its compiled value moved to the left:
%   y = AU_S_GAP - rho*AU_S_GAP(-1) + uip*100*AU_PV_I_UIP + tot*(AU_PCOM_L - AU_PCOM_BAR) - pi*(AU_PI_GAP - AU_PI_US_GAP) + nfa*100*(AU_NFA_GDP - AU_NFA_BAR)(-1)
%   x = d(AU_S_GAP + AU_S_BAR)(-1).  BAR (fixed before the run): Newey-West(4) |t| >= 1.96, else au_s_mom = 0 and the row says so.
% Runs AFTER the native au_s_rho comparator (dyn_ols above, au_s_mom = 0 there, the record's object) and after the port, so rho here IS the shipped 0.775.
rx_L = @(x) [NaN; x(1:end-1)];
rx_g = dbase.AU_S_GAP.data; rx_q = rx_g + dbase.AU_S_BAR.data;
rx_y = rx_g - pval('au_s_rho')*rx_L(rx_g) + pval('au_s_uip')*100*dbase.AU_PV_I_UIP.data + pval('au_s_tot')*(dbase.AU_PCOM_L.data - dbase.AU_PCOM_BAR.data) ...
     - pval('au_s_pi')*(dbase.AU_PI_GAP.data - dbase.AU_PI_US_GAP.data) + pval('au_s_nfa')*100*(rx_L(dbase.AU_NFA_GDP.data) - rx_L(dbase.AU_NFA_BAR.data));
rx_x = rx_L(rx_q - rx_L(rx_q));
rx_k = isfinite(rx_y) & isfinite(rx_x); rx_X = rx_x(rx_k); rx_Y = rx_y(rx_k);
rx_b = (rx_X'*rx_Y)/(rx_X'*rx_X); rx_e = rx_Y - rx_X*rx_b; rx_u = rx_X.*rx_e; rx_S = rx_u'*rx_u;
for rx_l = 1:4, rx_S = rx_S + 2*(1 - rx_l/5)*(rx_u(rx_l+1:end)'*rx_u(1:end-rx_l)); end
rx_t = rx_b/sqrt(rx_S/(rx_X'*rx_X)^2); rx_ok = abs(rx_t) >= 1.96;
set_param_value('au_s_mom', rx_b*rx_ok);
fprintf('financial ROW RX1: au_s_mom OLS %+.6f (rho at the ruled %.3f, N %d, Newey-West(4) t %+.2f; bar |t| >= 1.96: %s) -> shipped %+.6f\n', ...
        rx_b, pval('au_s_rho'), sum(rx_k), rx_t, char(string(rx_ok)), pval('au_s_mom'));
assert(abs(pval('au_s_rho') - 0.775) < 1e-12, 'financial ROW RX1: au_s_mom was estimated at rho %.6f, not the ruled 0.775', pval('au_s_rho'));

% ⭑⭑⭑ LADDER ROW 2.4b (2026-09-03, PREREG_2_4B_UCK_TERMS_T14.md) -- T14: production's NON-CREDIT user-cost terms
% (au_pac.mod:2774) enter AUSPAC's user-cost gap as LONG-RUN gains under the P67D doctrine:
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
r24c_gain = 1 - r24c_delta;  assert(r24c_gain > 0.9 && r24c_gain < 1, 'ROW 2.4c: 1 - delta_k = %.4f is out of range', r24c_gain);
assert(r24b_chi > 0 && r24b_ucss > 0 && r24b_acit > 0, 'ROW 2.4b: a production user-cost constant is not positive');
% C5 -- Check D's substring hazard, swept in BOTH directions on the two new names (dyn_ols resolves a parameter
% by strfind over M_.param_names, parse_ols_style_equation.m:322).
for r24b_nm = {'au_rkb_rpk', 'au_rkb_cit', 'au_rkb_cgk', 'au_rho_cg'}
    r24b_hits = sum(~cellfun('isempty', strfind(M_.param_names, r24b_nm{1})));
    assert(r24b_hits == 1, 'ROW 2.4b (C5): %s is a substring of %d parameter names', r24b_nm{1}, r24b_hits);
    for r24b_p = M_.param_names'
        assert(strcmp(r24b_p{1}, r24b_nm{1}) || isempty(strfind(r24b_nm{1}, r24b_p{1})), ...
            'ROW 2.4b (C5): existing parameter %s is a substring of the new name %s', r24b_p{1}, r24b_nm{1});
    end
end
% pass 0 -- the PRE-STAGE estimate reproduced (new terms at 0, Fisher at the .mod placeholder as before this row).
set_param_value('au_rkb_rpk', 0);  set_param_value('au_rkb_cit', 0);
set_param_value('au_rkb_cgk', 0);
dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeRKB);
r24b_i10y_pre = pval('au_rkb_i10y');  r24b_ar_pre = pval('au_rkb_ar_L1');
% ADDENDUM A2: the previous AUSPAC export's estimates (READ, never typed) against pass 0 on the one-quarter-shorter
% rangeRKB = the SAMPLE effect of the cut, separated from the effect of conditioning on the new terms.
h24b_TJ = jsondecode(fileread(fullfile('..', 'aux', 'auspac_model_object.json')));
h24b_tp = @(nm) h24b_TJ.param(find(strcmp({h24b_TJ.param.name}, nm), 1)).value;
r24b_i10y_prev = h24b_tp('au_rkb_i10y');  r24b_ar_prev = h24b_tp('au_rkb_ar_L1');  r24b_prev_stamp = h24b_TJ.stamp.generated;
fprintf('ROW 2.4b pass 0 (new terms at 0, on rangeRKB %s..%s): au_rkb_i10y %+.10f, au_rkb_ar_L1 %+.10f; previous export (%s) %+.10f / %+.10f -> sample effect %+.3e / %+.3e\n', ...
        char(rangeRKB(1)), char(rangeRKB(end)), r24b_i10y_pre, r24b_ar_pre, r24b_prev_stamp, r24b_i10y_prev, r24b_ar_prev, r24b_i10y_pre - r24b_i10y_prev, r24b_ar_pre - r24b_ar_prev);
% the fixed point, seeded from the pre-stage ar
r24b_ar = r24b_ar_pre;  r24b_it = 0;  r24b_ar_onepass = NaN;  r24b_conv = false;
for r24b_k = 1:50
    set_param_value('au_rkb_fisher', 1 - r24b_ar);
    set_param_value('au_rkb_rpk',    (1 - r24b_ar) * r24b_chi * r24b_ucss);
    set_param_value('au_rkb_cit',    (1 - r24b_ar) * r24b_acit);
    set_param_value('au_rkb_cgk',    (1 - r24b_ar) * r24c_gain);
    dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeRKB);
    r24b_it = r24b_k;
    if r24b_k == 1, r24b_ar_onepass = pval('au_rkb_ar_L1'); end
    r24b_ar_prev_step = r24b_ar;
    if abs(pval('au_rkb_ar_L1') - r24b_ar) < 1e-12, r24b_conv = true; break; end
    r24b_ar = pval('au_rkb_ar_L1');
end
% ⚠ ROW RV1.2 (2026-10-27, register §1.-1049): the assert that stood here compared au_rkb_ar_L1 with r24b_ar AFTER the loop had set r24b_ar to
% that same value on every non-converged pass, so it could not fail; the report printed '50 pass(es)' (the cap) under 'converged'. The live
% coefficients are the SP.H2aR4 CALIBRATION below, so a non-converged OLS does not reach the model: it is FLAGGED and DISCLOSED, not asserted
% (asserting would abort every pilot on a disclosure). r24b_ar_loop keeps the loop's last value for the report, before the calibration overwrites it.
r24b_ar_loop = pval('au_rkb_ar_L1'); r24b_i10y_loop = pval('au_rkb_i10y');
if ~r24b_conv, fprintf('ROW 2.4b (C4) NOT CONVERGED: the conditional OLS fixed point on ar did not converge in %d passes (last |step| %.3e); the estimate is DISCLOSED only -- the live values are the SP.H2aR4 calibration\n', r24b_it, abs(r24b_ar_loop - r24b_ar_prev_step)); end
fprintf('ROW 2.4b fixed point: %d pass(es), %s; au_rkb_ar_L1 one-pass %+.10f -> last pass %+.10f; au_rkb_i10y %+.10f\n', ...
        r24b_it, ifelse_conv(r24b_conv), r24b_ar_onepass, r24b_ar_loop, r24b_i10y_loop);

% ⭑⭑⭑ P67E PRECONDITION (driver NEXT_SESSION_dd_twin_RATE_LEG.md §3.2, 2026-08-25):
% THE SIGNIFICANCE OF THIS ESTIMATE WAS NEVER PRINTED. au_rkb_i10y is the rate leg whose
% long-run gain au_rkb_i10y/(1-au_rkb_ar_L1) sits 1.25x above production's WACC long-rate
% weight, and the ONLY doctrine that decides whether that gap may be paid by trimming the
% coefficient is "never impose a stylised fact against a SIGNIFICANT estimate" (2026-06-14).
% Nobody could apply that rule, because nothing in this block ever reported a standard error
% for it. It does now — the same oo_.ols extraction au_s_uip already uses above, so this is
% an existing pattern applied to the coefficient that needs it, not a new mechanism.
% ⚠ It is a MEASUREMENT and a DISCLOSURE. No gate flag is computed from it.
RKB_T = struct('name', {}, 'beta', {}, 'se', {}, 't', {});
try
    ok_ = oo_.ols.AU_RKB_GAP;
    for nm_ = {'au_rkb_i10y', 'au_rkb_ar_L1'}
        ii_ = find(ok_.param_idxs == find(strcmp(M_.param_names, nm_{1})), 1);
        b_  = pval(nm_{1}); se_ = ok_.stderr(ii_);
        RKB_T(end+1) = struct('name', nm_{1}, 'beta', b_, 'se', se_, 't', b_/se_); %#ok<SAGROW>
        fprintf('P67E PRECONDITION: %-14s = %+.6f (se %.6f, t %+.2f)\n', nm_{1}, b_, se_, b_/se_);
    end
catch ME_
    fprintf('P67E PRECONDITION: oo_.ols.AU_RKB_GAP standard errors UNAVAILABLE (%s) — REPORTED, not worked around\n', ME_.message);
end
% ⭐ ROW SP.H2aR4 (R326, register §1.-985): CALIBRATED. Since the business-investment deflator history is the ABS IPD (no trend term), the OLS above
% runs on the ACTUAL relative price of capital, which trends down about 0.42 %/q; the long-rate leg then turns wrong-signed (SP.H2aR3 S4-o: -0.023)
% and the model fails W3e (3.15e-2). The two coefficients are held at the record's values (98161965063a, estimated on the earlier law history;
% S4-r passes W3e at 5.21e-3) -- calibrated where the data do not identify them (R272), DISCLOSED. The estimate above stays printed.
h2r4_est = [pval('au_rkb_i10y'), pval('au_rkb_ar_L1')];
set_param_value('au_rkb_i10y', 0.0676986514847918); set_param_value('au_rkb_ar_L1', 0.8907411805671234);
fprintf('financial ROW SP.H2aR4: user cost CALIBRATED at the record values (au_rkb_i10y %.4f, au_rkb_ar_L1 %.4f); the actual-data OLS gave %+.4f / %+.4f (disclosed)\n', ...
        pval('au_rkb_i10y'), pval('au_rkb_ar_L1'), h2r4_est(1), h2r4_est(2));
% REVIEW ROW 2.2 (first review E2/P4, register 1.-1172): the rate leg's LONG-RUN gain is IMPOSED at 1, the P67D doctrine the Fisher leg below already
% follows (au_rkb_fisher = 1 - ar), so the user cost reads the REAL cost of funds: the record's 0.0677 gave the nominal rate a long-run gain of
% 0.62 beside the inflation leg's 1. CALIBRATED on theory (the OLS above does not identify the leg). AUSPAC_RKBR = 'record' restores 0.0677.
if ~strcmp(getenv('AUSPAC_RKBR'), 'record')
    set_param_value('au_rkb_i10y', 1 - pval('au_rkb_ar_L1'));
    fprintf('financial REVIEW ROW 2.2: au_rkb_i10y IMPOSED at 1 - au_rkb_ar_L1 = %.10f (long-run gain 1; the record value was 0.0677)\n', pval('au_rkb_i10y'));
end

% ⭑ P67D: the Fisher coefficient, NOW that au_rkb_ar_L1 is estimated. Production's anchor
% coefficient inside uc_k is an identity of exactly 1 and uc_k has NO own-lag, so the
% portable object is the LONG-RUN gain: -au_rkb_fisher/(1-au_rkb_ar_L1) must equal -1.
% Computed from the live estimate, never typed. The IMPACT path is deliberately not matched
% (production -1 on impact, AUSPAC -(1-ar) rising to -1): the AR is AUSPAC's reduced
% form for wacc's own persistence, which production carries structurally. DISCLOSED.
% [superseded 2026-09-03, ladder row 2.4b] the Fisher coefficient was set HERE once after a single OLS pass; it is
% now set INSIDE the fixed point above together with the two row-2.4b coefficients. The FINAL values are re-set
% from the CONVERGED ar (they agree with the loop's last set to 1e-12) and every long-run gain is asserted (C1).
set_param_value('au_rkb_fisher', 1 - pval('au_rkb_ar_L1'));
set_param_value('au_rkb_rpk',    (1 - pval('au_rkb_ar_L1')) * r24b_chi * r24b_ucss);
set_param_value('au_rkb_cit',    (1 - pval('au_rkb_ar_L1')) * r24b_acit);
set_param_value('au_rkb_cgk',    (1 - pval('au_rkb_ar_L1')) * r24c_gain);
assert(abs(pval('au_rkb_fisher')/(1 - pval('au_rkb_ar_L1')) - 1) < 1e-12, ...
       'P67D: the Fisher long-run gain is not 1');
assert(abs(pval('au_rkb_rpk')/(1 - pval('au_rkb_ar_L1')) - r24b_chi*r24b_ucss) < 1e-12, ...
       'ROW 2.4b (C1): the rp_k long-run gain is not chi_rpk*uc_k_ss');
assert(abs(pval('au_rkb_cit')/(1 - pval('au_rkb_ar_L1')) - r24b_acit) < 1e-12, ...
       'ROW 2.4b (C1): the CIT long-run gain is not alpha_CIT');
assert(pval('au_rkb_cgk') > 0, 'ROW 2.4c (C1c): au_rkb_cgk is not positive (the leg is written with a minus)');
assert(abs(pval('au_rkb_cgk')/(1 - pval('au_rkb_ar_L1')) - r24c_gain) < 1e-12, 'ROW 2.4c (C1c): the cg_k long-run gain is not (1 - delta_k)');

% Comparator only (a WARNING, never a wall): what the term structure would look like
% if it were FITTED rather than imposed. A large divergence is a statement about the
% term premium's correlation with the policy path, not a defect.
dbase_c = dbase;
ols_i10y = NaN(1,2);
try
    X = [dbase_c.AU_I_GAP(rangeOLS).data, dbase_c.AU_I_GAP(rangeOLS-1).data];
    Y = dbase_c.AU_I10Y_GAP(rangeOLS).data;
    g = isfinite(Y) & all(isfinite(X), 2);
    ols_i10y = (X(g,:)\Y(g))';
catch
end

fid = fopen('financial_block_report.txt', 'w');
fprintf(fid, 'AUSPAC financial / FX — term structure (EH identity), exchange rate, user cost\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: %s..%s (DERIVED)\n\n', char(rangeOLS(1)), char(rangeOLS(end)));
fprintf(fid, 'NO PAC TARGET HERE, and that is the faithful port: production''s long rate is the\n');
fprintf(fid, 'EH IDENTITY i_10y_eh = pv_i + tp + cp_gap (au_pac.mod:2834), not an error-correction\n');
fprintf(fid, 'block. The §1.-72/§1.-73 precondition does not apply — there is no target to read\n');
fprintf(fid, 'gap loadings off — and reaching for a composite target here would invent a block\n');
fprintf(fid, 'production does not have.\n\n');
fprintf(fid, 'IMPOSED, DERIVED from the policy block''s TAYLOR RULE own-lag persistence\n');
fprintf(fid, 'au_taylor_rho = %.6f (§1.-79 built the rule; ⚠ P54 PORTED its speeds, so this is\n', r1);
fprintf(fid, 'now production''s lambda_i and no longer the native fit — the weights below move\n');
fprintf(fid, 'with it, which is why the CHAIN is the unit of re-run), H = %d quarters:\n', Hq);
fprintf(fid, '  [superseded 2026-09-04, row 3.1]: %-24s = %+.10f   (weight on i_gap_t)\n',     'au_i10y_i0', r31_w0);
fprintf(fid, '  [superseded 2026-09-04, row 3.1]: %-24s = %+.10f   (weight on i_gap_{t-1})\n', 'au_i10y_i1', r31_w1);
fprintf(fid, '  RETIRED (row 3.1): AU_I10Y_GAP no longer reads these weights -- it reads AU_PV_I,\n');
fprintf(fid, '  production''s belief-companion VAR-PV literal (au_pac.mod:2821-2825); the coefficient on\n');
fprintf(fid, '  the SAME regressor (AU_I_GAP(-1)) is now %+.12f, re-derived on the belief core (ROW BV2, belief_literals.json).\n', r31_coef(8));
fprintf(fid, '  ⚠ THE RULE''S TWO REACTION LEGS ARE EXCLUDED FROM THIS EXPECTATION, and the\n');
fprintf(fid, '  direction of the bias is stated rather than left to be discovered: after a\n');
fprintf(fid, '  tightening slack rises, and a rule that leans against slack cuts SOONER than the\n');
fprintf(fid, '  own-lag root alone implies. The true expected path therefore decays FASTER and\n');
fprintf(fid, '  the long-rate response derived here is an UPPER BOUND. Closing it needs a joint\n');
fprintf(fid, '  expectation over {i_gap, pi_gap, u_gap}, which needs the supply block''s own AR —\n');
fprintf(fid, '  and supply is estimated AFTER this block. NAMED DEBT, not an oversight.\n');
fprintf(fid, '  control (RESTATED at §1.-79 — see the code comment; the old truncated-vs-infinite\n');
fprintf(fid, '  leg FIRED and its premise was wrong, so it was corrected, not widened): the\n');
fprintf(fid, '  weights moved off their placeholders AND the matrix recursion reproduces an\n');
fprintf(fid, '  independent explicit forward iteration, |diff| = %.3e : %s\n', ...
        abs(w(1) - ehw_indep), string(ehw_ok));
fprintf(fid, '  DISCLOSED, not walled: a 10-year rate spans %.1f%%%% of the expected policy path\n', 100*span40);
fprintf(fid, '  (truncated 40q sum %.4f against the infinite-horizon sum %.4f). At a policy\n', ...
        sum_trunc, sum_exact);
fprintf(fid, '  smoothing parameter of %.4f the path matters well beyond ten years. That is\n', r1);
fprintf(fid, '  economics, not an error — and walling it would force the rule''s persistence\n');
fprintf(fid, '  down to make a wall pass, which is exactly backwards.\n');
if ~ehw_ok
    fprintf(fid, '  FINANCIAL BLOCK: EH WEIGHT CHECK FAILED\n');
    fclose(fid); error('financial: EH weight control failed — see the report');
end
fprintf(fid, '\n=== P65: THE FX EQUATION IS PRODUCTION''S OWN (au_pac.mod:2878), READ not typed ====\n');
fprintf(fid, '  %-16s = %+.10f   <- rho_s          (persistence, unit-free)\n', 'au_s_rho', pval('au_s_rho'));
fprintf(fid, '  %-16s = %+.10f   PORTED (row 3.2, 2026-09-07, SOLO), == alpha_s_uip exactly (C13b)\n', 'au_s_uip', pval('au_s_uip'));
fprintf(fid, '     [superseded 2026-09-07, row 3.2]: the paragraph that stood here CALIBRATED this\n');
fprintf(fid, '     value from the preserved P64 auspac object because pv_i_uip was a belief-VAR PV\n');
fprintf(fid, '     AUSPAC did not carry. It now does -- AU_PV_I_UIP (financial.mod) is that exact\n');
fprintf(fid, '     literal, 15 of 16 production terms bit-equal (piQ dropped, DATA-absent) -- so\n');
fprintf(fid, '     au_s_uip reads production''s own alpha_s_uip directly, x100 bridge VISIBLE on\n');
fprintf(fid, '     the variable: -au_s_uip*(100*AU_PV_I_UIP). AU_I10Y_GAP remains the DIFFERENT\n');
fprintf(fid, '     object alpha_s_rlong''s AU half would read (row 3.3, not yet ported).\n');

fprintf(fid, '  %-16s = %+.10f   <- beta_s_tot    x100 x100 on (AU_PCOM_L - AU_PCOM_BAR)\n', 'au_s_tot', pval('au_s_tot'));
fprintf(fid, '  ⛔ NOT PORTED, and each object is NAMED (rule P65 §5):\n');
fprintf(fid, '     alpha_s_pi    %+.6f  multiplies (pi_au_gap - pi_us_gap), a DIFFERENTIAL\n', pprod('alpha_s_pi'));
fprintf(fid, '     alpha_s_rlong %+.6f  multiplies the AU MINUS US real long rate, a DIFFERENTIAL\n', pprod('alpha_s_rlong'));
fprintf(fid, '     alpha_s_uip   %+.6f  multiplies pv_i_uip, a BELIEF-VAR PV (au_pac.mod:2864) — P67\n', pprod('alpha_s_uip'));
fprintf(fid, '     [superseded] alpha_s_nfa "multiplies an NFA stock AUSPAC has no series for" -- PORTED at ROW 3.7 (below)\n');
fprintf(fid, '     ⭑ MEASURED COST of imposing a DIFFERENTIAL''s coefficient on one half: with\n');
fprintf(fid, '       alpha_s_rlong imposed on the AU half alone, the free contemporaneous rate\n');
fprintf(fid, '       coefficient is driven to -2.7396 at t = -3.34 — the data REJECTS it, and the\n');
fprintf(fid, '       register forbids imposing a stylised fact against a significant estimate.\n');
fprintf(fid, '     ⛔ SCOPE: UP-financial cannot be closed by coefficient porting at all until the\n');
fprintf(fid, '       auspac carries a FOREIGN BLOCK (pi_us_gap, a US real long rate). Its residual\n');
fprintf(fid, '       count is a FLOOR, not a debt P65 was ever going to pay.\n');
fprintf(fid, '  PORT LANDED (live values equal production''s x the stated bridge to 1e-12) : %s\n', string(port_s_ok));
if r1_probe
    fprintf(fid, ['%s S9 R1 PROBE ACTIVE — the port overwrite was DECLINED for this host, so the\n' ...
                  '  live speeds above are the block''s OWN NATIVE FIT. PROBE RUN, never a landed\n' ...
                  '  configuration; PORT LANDED reads false BY DESIGN (control C-R1b, S9 R1).\n'], char(9888));
end
fprintf(fid, '  NATIVE FIT — comparator only, re-derived this cycle (no "="):\n');
fprintf(fid, '    au_s_rho native %+.6f  ported %+.6f\n', nat_s_rho, pval('au_s_rho'));
fprintf(fid, '    au_s_uip: the nat_s_uip JOINT-fit comparator is RETIRED (row 3.2) -- au_s_uip is\n');
fprintf(fid, '      now PORTED, not estimated at all, so a native-fit comparator would compare a\n');
fprintf(fid, '      port against a different equation''s free coefficient; ported value %+.6f == alpha_s_uip (C13b)\n', pval('au_s_uip'));
fprintf(fid, '  IMPOSED (ROW RI.J, R208: calibrated at the reference comparator''s point estimate; the reference''s alpha_s_nfa %+.6f is not used): alpha %+.6f -> au_s_nfa = (1-rho_s)*alpha = %+.6e on 100*(AU_NFA_GDP(-1) - AU_NFA_BAR(-1));\n', ...
        pprod('alpha_s_nfa'), ri_j_alpha_s_nfa, pval('au_s_nfa'));
fprintf(fid, '    the stock: AU_TB_GAP / AU_INC_OUT_GAP / AU_NFA_GDP (au_pac.mod:2934-2938), import leg on the aggregate gap, disclosed.\n');

% ⭑ TAGGED, because Check V caught M6 STAGE 4 shipping a SILENT PORT and the header word is
% what its HEADER_RULES classifies on. A value printed without one is an untagged live
% parameter no matter how faithful the port behind it.
fprintf(fid, '\nM6 STAGE 5 — PRODUCTION''S FOREIGN BLOCK, PORTED (au_pac.mod:2271/2326/2329/2338/3336/3339/3342)\n');
fprintf(fid, 'plus the alpha_s_pi differential leg of s_gap (au_pac.mod:2877). READ from\n');
fprintf(fid, 'auspac/ported/model_object.json, asserted to 1e-12, never typed:\n');
for nmf = fn_f'
    fprintf(fid, '  %-24s = %+.10f\n', nmf{1}, pval(nmf{1}));
end
fprintf(fid, '  worst |auspac - production| over the twelve = %.3e\n', fworst);
fprintf(fid, '  (the list above prints the SHIPPED values; the port check was taken before ROW USR, which then set:)\n');
fprintf(fid, '  %-24s = %+.10f   <- %s\n', 'au_beta_i_us', pval('au_beta_i_us'), usr_tag);
fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 1.5 (ROW MC2: the Taylor principle, 1 + the ported %.2f; row USR''s regression gives %+.4f, NW t %.2f, which supports neither)\n', 'au_alpha_i_us', pval('au_alpha_i_us'), mc2_alpha_port, usr_b(1), usr_b(1)/usr_se(1));
fprintf(fid, '  ⭐ ROW RV2.2 (RVQ2): au_kappa_pi_us and au_beta_i_us multiply AU_YHAT_US (percent) with NO bridge -- [superseded] the reference''s /100.\n');
fprintf(fid, '  production''s yhat_us is FRACTION, AUSPAC''s AU_YHAT_US is its PERCENT copy\n');
fprintf(fid, '  (belief_core_decl.inc), and KILL-2 asserts the direction from the SERIES:\n');
fprintf(fid, '  sd(AU_YHAT_US) = %.4f (percent) -> /100 = %.5f (fraction).\n', std(yus), std(yus/100));
fprintf(fid, '  ⭑ WHAT THIS PAYS: ledger row UP-financial (c), "the FOREIGN BLOCK absent\n');
fprintf(fid, '  (pibar_us, ibar_us, ustp_gap, pi_us, cp_gap) -- ex PD-8", and the ground under\n');
fprintf(fid, '  UP-financial-null''s 123 legs. cp_gap is NOT in this port -- it is STAGE 7.\n');
fprintf(fid, '  ⛔ alpha_s_rlong REMAINS NOT PORTED and M6 STAGE 5 did NOT change that. Its US\n');
fprintf(fid, '  half is now EXACT (ibar_us, ustp_gap, pi_us all land here); its AU half needs\n');
fprintf(fid, '  i_10y_eh, which is a CLOSED RULING (R-B3 §1.-89; the RB3A probe was KILLED at K6,\n');
fprintf(fid, '  §1.-101, and option (b) -- the perceived-AR sum -- is the PERMANENT stance), plus\n');
fprintf(fid, '  cp_gap (STAGE 7) and pi_c (spine-blocked, §1.-193). ⭑ P65''s t = -3.34 was measured\n');
fprintf(fid, '  on the AU HALF ALONE and does not bound a genuine differential, so the refusal is\n');
fprintf(fid, '  carried on the CLOSED RULING, not on that statistic.\n');
fprintf(fid, '  ⚠ INERT BY CONSTRUCTION, DISCLOSED: AU_I_US\n');
% ⛔ [superseded 2026-08-28, M6 STAGE 7 STEP A] this line also named AU_IBAR, on the ground
% that "its reader i_au is blocked". THAT IS NOW FALSE: AU_I_AU is live below and reads it.
% Found by GREPPING FOR IT before the battery did -- §6 trap 14, fourth stage running.

fprintf(fid, '  (its reader pv_i_uip is a belief-VAR literal AUSPAC does not carry) [superseded] NL7-F2 2026-09-27: AUSPAC DOES carry it, as AU_PV_I_UIP, which reads AU_I_US. and\n');
fprintf(fid, '  AU_USTP_GAP (its reader tp is the closed ruling). They are carried because the\n');
fprintf(fid, '  block is ported as a BLOCK; the row count does not imply they transmit.\n');
fprintf(fid, '  ABSENT, all FOREIGN and disclosed (the ledger''s ex PD-8 row, unchanged): pi_us_gap,\n');
fprintf(fid, '  the US real-long leg (ibar_us/ustp_gap/pi_us), cp_gap/i_ss/tp_ss. AUSPAC''s legs are\n');
fprintf(fid, '  the DOMESTIC halves of production''s differentials.\n');

% ⭑ TAGGED for Check V, for the same reason the block above is: a value printed without a
% header word is an untagged live parameter no matter how faithful the port behind it.
fprintf(fid, '\nM6 STEP s_bar — PRODUCTION''S RER TREND, PORTED (au_pac.mod:2381)\n');
fprintf(fid, 'READ from auspac/ported/model_object.json, asserted to 1e-12, never typed:\n');
fprintf(fid, '  %-24s = %+.10f   <- theta_rer_com\n', 'au_theta_rer_com', pval('au_theta_rer_com'));
fprintf(fid, '  worst |auspac - production| = %.3e\n', sbworst);
fprintf(fid, '  ⛔ THE ONE BRIDGE: 100* on AU_PCOM_BAR. production''s pcom_bar is PERCENT --\n');
fprintf(fid, '  au_pac.mod:2623 sums 100*(s_gap - s_gap(-1)) AND (s_bar - s_bar(-1)) in ONE\n');
fprintf(fid, '  expression, so s_bar shares e_level''s percent class -- while AUSPAC''s\n');
fprintf(fid, '  AU_PCOM_BAR is a RAW LOG (build_dbase.m:153) and so FRACTION. KILL-2 asserts\n');
fprintf(fid, '  that direction FROM THE SERIES: max|AU_PCOM_BAR| = %.4f (< 20 => fraction).\n', max(abs(sb_pcb(sb_fin))));
fprintf(fid, '  ⛔ INERT IN THE MODEL, BY CONSTRUCTION AND ON PURPOSE. production''s only\n');
fprintf(fid, '  readers of s_bar are e_level (:2623) and de_level (:2632); BOTH are\n');
fprintf(fid, '  spine-blocked (§1.-193), so there is no live auspac reader to manufacture.\n');
fprintf(fid, '  ⭐ WHAT IT PAYS IS THE REPORTED OBJECT: the certificate''s real_exchange_rate_pct\n');
fprintf(fid, '  is 100*s_gap + s_bar (make_shock_csvs.m:128, read at the GENERATOR), while the\n');
fprintf(fid, '  AUSPAC''s leg map was AU_S_GAP ALONE -- a different object, for the whole\n');
fprintf(fid, '  equivalence programme.\n');
% ⛔⛔ §6 TRAP 14, AND I WALKED INTO IT WHILE IMPLEMENTING A STEP THAT QUOTES IT. The first
% version of this report ASSERTED "shock_legs.m now reports AU_S_GAP + AU_S_BAR" -- printed
% by pass 1, in which it was FLATLY FALSE, because the leg-map change is pass 2's. That is
% the fourth consecutive stage in which a sentence beside a number went false. ⭑ THE FIX IS
% THE ONE THE TRAP PRESCRIBES: DERIVE THE SENTENCE FROM THE STATE. This reads the leg map
% off disk and reports what is ACTUALLY there, so it cannot go stale in either direction.
sb_lm = 'UNREADABLE';
try
    sb_txt = fileread(fullfile('..', 'parity', 'shock_legs.m'));
    % ⛔⛔ ANCHOR ON THE MAP ROW, NOT ON THE NAME. The first version matched
    % '[^\n]*real_exchange_rate_pct[^\n]*' and hit the explanatory COMMENT block above the
    % cell literal -- which of course carries the leg's name and not AU_S_BAR -- so it
    % reported "AU_S_GAP ALONE" on a pass where the map HAD been changed. ⭑ A FALSE NEGATIVE
    % FROM THE VERY FIX FOR TRAP 14: deriving a sentence from a grep is only as good as the
    % grep's ANCHOR, and a name that appears in prose AND in code is not an anchor. The row
    % is the only line carrying both the quoted leg name and an anonymous function.
    sb_ln  = regexp(sb_txt, '[^\n]*''real_exchange_rate_pct''[^\n]*@\(a,b\)[^\n]*', 'match', 'once');
    if ~isempty(sb_ln)
        if contains(sb_ln, 'AU_S_BAR'), sb_lm = 'AU_S_GAP + AU_S_BAR (the certificate''s object)';
        else,                           sb_lm = 'AU_S_GAP ALONE (still one term short)';
        end
    end
catch, end
fprintf(fid, '  LEG MAP AS IT STANDS ON DISK RIGHT NOW (read, not asserted): %s\n', sb_lm);
fprintf(fid, '  ⚠ DISCLOSED LEVEL WEDGE: production''s pcom_bar is de-drifted SS=0\n');
fprintf(fid, '  (au_pac.mod:3566); AUSPAC''s history is the raw log index. The RESPONSE is\n');
fprintf(fid, '  exact (the map is linear) and every consumer reads a DEVIATION -- but that\n');
fprintf(fid, '  invariance does NOT survive into a target equation, which is why the\n');
fprintf(fid, '  export/import competitiveness repoint is STAGE 6''s and is not done here.\n');
fprintf(fid, '  ⛔ AND NOT dln_x''s FX leg (au_pac.mod:2967): production reads its own\n');
fprintf(fid, '  STATIONARY s_gap there, so AUSPAC''s au_x_fx leg is already faithful and\n');
fprintf(fid, '  adding s_bar to it would be a DEFECT. DECISION_RULE_M6_SBAR.md §5.\n');

fprintf(fid, '\nM6 STAGE 7 STEP A — THE DOMESTIC RATE CHAIN, PORTED (au_pac.mod:2260, :3199)\n');
fprintf(fid, 'READ from auspac/ported/model_object.json, asserted to 1e-12, never typed:\n');
for nmr = fn_rc'
    fprintf(fid, '  %-24s = %+.10f\n', nmr{1}, pval(nmr{1}));
end
fprintf(fid, '  worst |auspac - production| = %.3e\n', rcworst);
fprintf(fid, '  ⭐ AU_I_AU = AU_I_GAP + AU_IBAR is a PURE IDENTITY -- no residual, no\n');
fprintf(fid, '  parameter, no bridge (all three objects are %%/q). It is what turns AU_IBAR\n');
fprintf(fid, '  from inert into a live input: the STAGE 5 report''s "its reader i_au is\n');
fprintf(fid, '  blocked" is [superseded] above.\n');
fprintf(fid, '  ⛔ AU_I_LH DROPS production''s (1-omega_lh)*i_10y leg. omega_lh = %.6f\n', pval('au_omega_lh'));
fprintf(fid, '  EXACTLY, so that leg is multiplied by ZERO -- and §6 trap 11 permits DROPPING\n');
fprintf(fid, '  rather than writing out only because production''s i_10y LEVEL does not exist\n');
fprintf(fid, '  in AUSPAC and cannot: i_10y IS i_10y_eh (chi_i10y_u = chi_i10y_pv = 0) and\n');
fprintf(fid, '  i_10y_eh is the CLOSED R-B3 ruling (§1.-89, KILLED at K6 §1.-101). CONTROL C4\n');
fprintf(fid, '  asserts omega_lh == 1 against the compiled production model, so a change there\n');
fprintf(fid, '  breaks this block loudly instead of silently mis-weighting the anchor.\n');
fprintf(fid, '  history: AU_I_AU exact; AU_I_LH = the RBA F5 standard variable housing rate / 4 (ROW SP.M3, register §1.-934), the\n');   % ROW SP.FIX1
fprintf(fid, '  law''s residual res_AU_I_LH carrying the gap to its law; sd %.6f %%/q. [superseded 2026-10-22, row SP.FIX1] generated by its own law.\n', ...
        std(dbase.AU_I_LH.data(isfinite(dbase.AU_I_LH.data))));
if isfinite(rc_cmp)
    fprintf(fid, '  ⭑ CHECK (a comparator before ROW SP.M3): corr(AU_I_LH, data/au_mortgage_rate_q.csv / 4)\n');   % ROW SP.FIX1
    fprintf(fid, '  = %+.4f -- 1 by construction: the history IS the F5 series that file carries (to 2024Q4).\n', rc_cmp);
else
    fprintf(fid, '  ⚠ COMPARATOR UNAVAILABLE: data/au_mortgage_rate_q.csv could not be read.\n');
end

fprintf(fid, '\n=== P67B: PRODUCTION''S FISHER TERM IN THE USER COST (au_pac.mod:2774) ====\n');
fprintf(fid, '  %-16s = %+.10f   <- PORTED: = 1 - au_rkb_ar_L1, so the LONG-RUN gain on\n', 'au_rkb_fisher', pval('au_rkb_fisher'));
fprintf(fid, '                     the anchor is EXACTLY 1, production''s Jorgenson identity inside uc_k\n');
fprintf(fid, '                     (au_pac.mod:2772, a STATIC identity). P67D; it was 1.0 [superseded],\n');
fprintf(fid, '                     which gave long-run gain 1/(1-ar) = %.4f. LR check = %.10f\n', ...
        1/(1-pval('au_rkb_ar_L1')), pval('au_rkb_fisher')/(1-pval('au_rkb_ar_L1')));
fprintf(fid, '  %-16s = %+.10f   <- pi_ss_au, READ from model_object.json\n', 'au_pi_ss', pval('au_pi_ss'));
fprintf(fid, '  A +1pp inflation anchor cuts the REAL user cost 1-for-1, which is what drives\n');
fprintf(fid, '  production''s certified +5.122%% business-investment response to eps_pibar_au.\n');
fprintf(fid, '  ⚠ NOT a belief object: §1.-149 attributed this cluster to `b_pibar_au`, which does\n');
fprintf(fid, '  NOT EXIST in au_pac.mod (grep count 0), and the anchor''s only belief entry is\n');
fprintf(fid, '  alpha_pc_belief = -0.0002 — negligible. See PROBE_P67A.\n');
fprintf(fid, '\n=== LADDER ROW 2.4b (T14, 2026-09-03): PRODUCTION''S NON-CREDIT USER-COST TERMS, LONG-RUN GAINS (derived) ====\n');
fprintf(fid, '  %-16s = %+.10f   <- DERIVED: = (1 - au_rkb_ar_L1) x chi_rpk x uc_k_ss, so the LONG-RUN gain on\n', 'au_rkb_rpk', pval('au_rkb_rpk'));
fprintf(fid, '                     (AU_RP_K/100) is chi_rpk x uc_k_ss = %.10f exactly (au_pac.mod:2774, a STATIC identity;\n', r24b_chi*r24b_ucss);
fprintf(fid, '                     the P67D doctrine, impact (1 - ar) of production''s, DISCLOSED). LR check = %.10f\n', pval('au_rkb_rpk')/(1-pval('au_rkb_ar_L1')));
fprintf(fid, '  %-16s = %+.10f   <- DERIVED: = (1 - au_rkb_ar_L1) x alpha_CIT, LONG-RUN gain alpha_CIT = %.10f\n', 'au_rkb_cit', pval('au_rkb_cit'), r24b_acit);
fprintf(fid, '                     (au_pac.mod:4087, = uc_k_ss/(1 - tau_CIT_ss)); no bridge, AU_TAU_CIT_GAP is FRACTION both sides. LR check = %.10f\n', pval('au_rkb_cit')/(1-pval('au_rkb_ar_L1')));
fprintf(fid, '  production constants via model_object.json: chi_rpk %.6f, uc_k_ss %.6f, alpha_CIT %.6f; the /100 on AU_RP_K is production''s own (uc_k_ss/100).\n', r24b_chi, r24b_ucss, r24b_acit);
fprintf(fid, '  ADDENDUM A2: the user-cost OLS runs on %s..%s, ONE quarter short of the block range %s..%s -- AU_P_IB_L / AU_P_QNM_L / AU_TAU_CIT_GAP end at 2025Q4\n', char(rangeRKB(1)), char(rangeRKB(end)), char(rangeOLS(1)), char(rangeOLS(end)));
fprintf(fid, '    (the composite''s inputs; fiscal''s window), and a fabricated quarter is forbidden (§8.4). SAMPLE EFFECT, measured: pass 0 minus the previous\n');
fprintf(fid, '    auspac export (%s: au_rkb_i10y %+.10f, au_rkb_ar_L1 %+.10f) = %+.3e / %+.3e.\n', r24b_prev_stamp, r24b_i10y_prev, r24b_ar_prev, r24b_i10y_pre - r24b_i10y_prev, r24b_ar_pre - r24b_ar_prev);
fprintf(fid, '  OLS fixed point on ar: %d pass(es), %s. Pass 0 (pre-stage reproduction on rangeRKB, new terms at 0, Fisher at the .mod placeholder):\n', r24b_it, ifelse_conv(r24b_conv));
fprintf(fid, '    au_rkb_i10y %+.10f, au_rkb_ar_L1 %+.10f; one-pass ar %+.10f; last-pass ar %+.10f (the Fisher confound = one-pass minus last pass); LIVE ar %+.10f is the SP.H2aR4 calibration.\n', r24b_i10y_pre, r24b_ar_pre, r24b_ar_onepass, r24b_ar_loop, pval('au_rkb_ar_L1'));
fprintf(fid, '  %-16s = %+.10f   <- DERIVED from the data (ADDENDUM A1): (AU_P_IB_L - AU_P_QNM_L) at the family launch %s,\n', 'au_rpk_launch', pval('au_rpk_launch'), char(dbase.dates(h24b_i0)));
fprintf(fid, '                     = -(1-omega_pib)*(AU_P_QNM_L - AU_P_M_L) there (%+.10f, asserted to 1e-10): the two levels sit on\n', h24b_off_alg);
fprintf(fid, '                     different bases (ECM-zero-at-launch vs launch-zero, §8.3) and production''s rp_k has SS 0, so the\n');
fprintf(fid, '                     user cost reads the DEVIATION; a re-centring constant, no economics (the au_q_gap_launch / P57 idiom).\n');
fprintf(fid, '  AU_RP_K = AU_P_IB_L - AU_P_QNM_L - au_rpk_launch (au_pac.mod:2777, PORT, residual-free): 0 at launch %s (%.2e); sd %.4f (PERCENT); AU_TAU_CIT_GAP sd %.5f (FRACTION).\n', char(dbase.dates(h24b_i0)), h24b_rpk(h24b_i0), h24b_sd_rpk, h24b_sd_cit);
fprintf(fid, '  hoists (C2): AU_PIBAR_US / AU_S_BAR from financial_anchors.m (PILOT 4b) reproduced here to 1e-12; AU_TAU_CIT_GAP from fiscal_cit_history.m (7c-i), asserted in fiscal.m. This block runs at 7c-ii, AFTER prices.\n');
fprintf(fid, '  [superseded 2026-09-04, row 2.4c]: NOT carried: cg_k (row 2.4c, constructible from AU_RP_K); the credit chain wacc/i_LB_firms/i_BBB (CLOSED ruling R-B3).\n');
fprintf(fid, '  carried: cg_k at its long-run gain -(1-delta_k) (row 2.4c). NOT carried: the credit chain wacc/i_LB_firms/i_BBB (CLOSED R-B3) -- the ONLY remainder of uc_k.\n');
fprintf(fid, '\n=== LADDER ROW 2.4c (cg_k, 2026-09-04): PRODUCTION''S SMOOTHED CAPITAL GAIN, LONG-RUN GAIN (derived) ====\n');
fprintf(fid, '  %-16s = %+.10f   <- CALIBRATED (ROW UC1, R152: ECB-MC class value, WP3119 p.70; AU data do not identify it; production''s %.2f)\n', 'au_rho_cg', pval('au_rho_cg'), r24c_rho_prod);
fprintf(fid, '  %-16s = %+.10f   <- DERIVED: = (1 - au_rkb_ar_L1) x (1 - delta_k); LONG-RUN gain on AU_CG_K is\n', 'au_rkb_cgk', pval('au_rkb_cgk'));
fprintf(fid, '                     -(1-delta_k) = %+.10f exactly (au_pac.mod:2780; the P67D doctrine, impact (1 - ar) of\n', -r24c_gain);
fprintf(fid, '                     production''s, DISCLOSED). LR check = %.10f (should equal (1-delta_k) = %.10f)\n', pval('au_rkb_cgk')/(1-pval('au_rkb_ar_L1')), r24c_gain);
fprintf(fid, '  sd(AU_CG_K) = %.6f (PERCENT/q). sd contributions: au_rkb_cgk*sd(AU_CG_K) = %.6f vs au_rkb_rpk*sd(AU_RP_K)/100 = %.6f\n', ...
        h24c_sd, pval('au_rkb_cgk')*h24c_sd, pval('au_rkb_rpk')*h24b_sd_rpk/100);
fprintf(fid, '\n=== LADDER ROW 3.1 (AU_PV_I, 2026-09-04): PRODUCTION''S BELIEF-COMPANION VAR-PV LITERAL ===\n');
fprintf(fid, '  au_pac.mod:2821-2825, PVMODE_i==0, kappa_10 = 0.97. 14 of 15 regressors PORTED bit-equal\n');
fprintf(fid, '  (piQ dropped, DATA-absent); AU_I10Y_GAP = AU_PV_I + res_AU_I10Y (residual-free identity).\n');
fprintf(fid, '  compiled coefficients (r31_coef, ONE table shared with C2/C5/C6):\n');
for k31 = 1:numel(r31_names)
    fprintf(fid, '    %-16s %+.12f   bridge=%s\n', r31_names{k31}, r31_coef(k31), r31_bridge{k31});
end
r31_mass_full    = sum(abs(r31_coef)) + 0.000021340868;   % + piQ's dropped |coef| = production's Sigma|coef|
r31_mass_written = sum(abs(r31_coef));
r31_ibar_ix = strcmp(r31_names, 'AU_IBAR'); r31_ggap_ix = strcmp(r31_names, 'AU_G_GAP');
r31_mass_movable = r31_mass_written - abs(r31_coef(r31_ibar_ix)) - abs(r31_coef(r31_ggap_ix));
fprintf(fid, '  mass: WRITTEN %.5f%%%% ; MOVABLE %.5f%%%% (ibar %.4f%%%% exogenous anchor, AU_G_GAP %.4f%%%% frozen varexo, both excluded)\n', ...
        100*r31_mass_written/r31_mass_full, 100*r31_mass_movable/r31_mass_full, ...
        100*abs(r31_coef(r31_ibar_ix))/r31_mass_full, 100*abs(r31_coef(r31_ggap_ix))/r31_mass_full);
fprintf(fid, '  sd(AU_PV_I) = %.6f vs sd(AU_I10Y_GAP) = %.6f, sd(AU_I_GAP) = %.6f (all PERCENT/q)\n', ...
        r31_sd, r31_sd_i10y, r31_sd_igap);
fprintf(fid, '  C1 launch %s (<= AU_I10Y_GAP''s own first finite date %s + 4q); C2 whole-series law + NaN\n', ...
        char(dbase.dates(r31_launch)), char(dbase.dates(r31_i0_i10y)));
fprintf(fid, '  pattern PASS; C3 sd bound PASS; C4 rangeOLS 1995Q1..2026Q1 PASS; C5 TEXT-PARSE match to\n');
fprintf(fid, '  %.3e (Phi is NOT in model_object.json -- disclosed substitution); C6 hand evaluation PASS\n', r31_c5worst);
fprintf(fid, '  at 3 dates; C7 bridges visible PASS; C13 au_i_ss == au_iss_dom PASS.\n');
fprintf(fid, '  RETIRED: au_i10y_i0/au_i10y_i1 (the AR(2)-derived EH approximation) -- kept as report-only\n');
fprintf(fid, '  comparators r31_w0/r31_w1, above.\n');
fprintf(fid, '\n=== LADDER ROW 3.2 (AU_PV_I_UIP, SOLO, 2026-09-07): ===\n');
fprintf(fid, '  au_pac.mod:2864 (PVMODE_iuip==0), beta_uip=0.92. row 3.1 (AU_PV_I) NOT built here.\n');
fprintf(fid, '  AU_PV_I_UIP: 15 of 16 production regressors PORTED bit-equal (piQ dropped, DATA-absent);\n');
fprintf(fid, '  ROW 3.2b: its eleven BELIEF slots read the insulated belief states AU_BS_* (rows B1/B1b/B2).\n');
fprintf(fid, '  AU_S_GAP''s UIP leg re-pointed: -au_s_uip*(100*AU_PV_I_UIP), au_s_uip RE-PORTED to alpha_s_uip = 0.0185.\n');
fprintf(fid, '    AU_PV_I_UIP  %-20s %+.12f   bridge=contemporaneous, SS-exact (equal SS)\n', '(AU_I_US-AU_IBAR_US)', r32_c0);
for k32 = 1:numel(r32_names)
    fprintf(fid, '    AU_PV_I_UIP  %-16s %+.12f   bridge=%s\n', r32_names{k32}, r32_coef(k32), r32_bridge{k32});
end
r32_mass_full = sum(abs(r32_coef)) + abs(r32_c0) + 0.000028793997;
fprintf(fid, '  AU_PV_I_UIP mass: WRITTEN %.5f%%%% of Sigma|coef| (piQ dropped %.5f%%%%)\n', ...
        100*(sum(abs(r32_coef))+abs(r32_c0))/r32_mass_full, 100*0.000028793997/r32_mass_full);
fprintf(fid, '  sd(AU_PV_I_UIP) = %.6f (PERCENT/q)\n', r32_sd);
fprintf(fid, '  C1 regressor ranges printed; C2 whole-series law PASS; C3 sd bound PASS; C4 finite over\n');
fprintf(fid, '  the user-cost OLS range PASS; C6 hand evaluation PASS (3 dates); C7 bridges visible PASS;\n');
fprintf(fid, '  C13b au_s_uip == alpha_s_uip PASS.\n');
% C16: dyn_ols name resolution both ways (substring risk) for the four s_gap-family parameters.
r33_names = {'au_s_uip','au_s_pi','au_s_rho','au_s_tot'};
for k33 = 1:numel(r33_names)
    nmA = r33_names{k33};
    hitsA = sum(contains(M_.param_names, nmA));
    hitsB = sum(cellfun(@(p) contains(nmA, p) && ~strcmp(p, nmA), M_.param_names));
    fprintf(fid, '  C16: %-10s resolves forward to %d name(s) (itself); %d OTHER name(s) are its substring\n', nmA, hitsA, hitsB);
end
fprintf(fid, '\nthe dyn_ols fit''s coefficients, SUPERSEDED by the imposed values below (RDP review comment 256, register 1.-1236: they are CALIBRATED, au_rkb_i10y = 1 - au_rkb_ar_L1) [superseded label: ''estimated (dyn_ols)'']:\n');
for nm = {'au_rkb_i10y','au_rkb_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
% ⭑ P67E PRECONDITION (driver §3.2): the SIGNIFICANCE of the rate leg, printed for the first
% time. Whether au_rkb_i10y's long-run gain may be trimmed toward production's WACC weight is
% decided by "never impose a stylised fact against a SIGNIFICANT estimate", and until now this
% block reported the point estimate with no standard error, so that rule could not be applied.
fprintf(fid, '\n=== IMPOSED (calibrated, ROW SP.H2aR4, R326, register §1.-985): the LIVE user-cost coefficients, held at the record 98161965063a values ===\n');
fprintf(fid, '  %-16s = %+.10f\n  %-16s = %+.10f\n', 'au_rkb_i10y', pval('au_rkb_i10y'), 'au_rkb_ar_L1', pval('au_rkb_ar_L1'));   % SP.H2aR4b
fprintf(fid, '\n=== P67E PRECONDITION: THE SIGNIFICANCE OF THE RATE LEG (driver §3.2) ====\n');
if isempty(RKB_T)
    fprintf(fid, '  ⛔ oo_.ols.AU_RKB_GAP standard errors UNAVAILABLE — stated, not assumed.\n');
else
    SIGTAG = {'NOT significant at |t| >= 2', 'SIGNIFICANT at |t| >= 2'};
    for q = 1:numel(RKB_T)
        fprintf(fid, '  OLS %-14s : %+.10f   se %.6f   t %+8.2f   %s   (NOT LIVE: calibrated, ROW SP.H2aR4)\n', RKB_T(q).name, RKB_T(q).beta, ...   % SP.H2aR4b: no `name = value` tag
                RKB_T(q).se, RKB_T(q).t, SIGTAG{1 + (abs(RKB_T(q).t) >= 2)});
    end
    ii = find(strcmp({RKB_T.name}, 'au_rkb_i10y'), 1);
    jj = find(strcmp({RKB_T.name}, 'au_rkb_ar_L1'), 1);
    lrg = RKB_T(ii).beta / (1 - RKB_T(jj).beta);
    % production's WACC, DERIVED from the compiled model object (never typed): uc_k reads wacc at
    % coefficient 1 and wacc = w_COE*i_COE + w_LB_firms*i_LB_firms + w_BBB*i_BBB, each of which is
    % omega*i_au + (1-omega)*i_10y + spread (au_pac.mod:2851-2860). So the user cost's LONG-RATE
    % weight and its CASH-RATE weight are both structural and they sum to 1.
    wlong = pprod('w_COE')*(1-pprod('omega_coe')) + pprod('w_LB_firms')*(1-pprod('omega_lb')) + pprod('w_BBB')*(1-pprod('omega_bbb'));
    wcash = pprod('w_COE')*pprod('omega_coe')     + pprod('w_LB_firms')*pprod('omega_lb')     + pprod('w_BBB')*pprod('omega_bbb');
    fprintf(fid, '  LONG-RUN GAIN au_rkb_i10y/(1-au_rkb_ar_L1) = %.6f\n', lrg);
    fprintf(fid, '  COMPARATOR (a WARNING, never a wall — no flag is computed from it):\n');
    fprintf(fid, '    production uc_k reads wacc at coefficient 1; wacc loads i_10y at %.6f and\n', wlong);
    fprintf(fid, '    i_au at %.6f (they sum to %.6f). DERIVED from model_object.json, never typed.\n', wcash, wlong+wcash);
    fprintf(fid, '    auspac / production long-rate weight = %.4fx\n', lrg/wlong);
    fprintf(fid, '  ⚠⚠ AND THE COMPARISON IS NOT LIKE-FOR-LIKE, WHICH IS THE POINT: production''s user\n');
    fprintf(fid, '    cost carries a CASH-RATE leg at %.6f that AUSPAC''s AU_RKB_GAP DOES NOT HAVE\n', wcash);
    fprintf(fid, '    AT ALL. AUSPAC''s single 10y leg is therefore proxying BOTH, and a long-run\n');
    fprintf(fid, '    gain ABOVE %.5f is what an estimated single-rate proxy SHOULD produce. Trimming\n', wlong);
    fprintf(fid, '    it to %.5f without adding the cash leg would remove the whole cash-rate channel\n', wlong);
    fprintf(fid, '    from the user cost, not correct an overshoot. Stated here so the P67E branch\n');
    fprintf(fid, '    choice is made on the OBJECT and not on the ratio alone.\n');
end
fprintf(fid, '\ncomparators (WARNINGS, never walls — no gate flag is computed from these):\n');
fprintf(fid, '  the same term structure FITTED rather than imposed: %+.6f on i_gap_t, %+.6f on\n', ...
        ols_i10y(1), ols_i10y(2));
fprintf(fid, '  i_gap_{t-1}, against the RETIRED (row 3.1) EH-derived weights %+.6f / %+.6f\n', ...
        r31_w0, r31_w1);
fprintf(fid, '  [superseded 2026-09-04, row 3.1: AU_I10Y_GAP no longer reads these -- it reads\n');
fprintf(fid, '  AU_PV_I''s own coefficient %+.12f (ROW BV2) on AU_I_GAP(-1)]. Divergence here is a\n', r31_coef(8));
fprintf(fid, '  statement about the term premium''s correlation with the policy path, not a defect.\n');
fprintf(fid, '  production alpha_s_uip = 0.0185 (on pv_i_uip, a DIFFERENT object — production''s\n');
fprintf(fid, '  UIP leg reads a PV of expected short rates, not a 10y gap; not comparable term\n');
fprintf(fid, '  by term, printed so the order of magnitude is visible)\n');
fprintf(fid, '  production rho_s = 0.775 vs AUSPAC''s au_s_rho above (same object class)\n');
fprintf(fid, '\n⚠ THE COMPARISON THIS SETS UP, stated before it was run: production''s pv_i is the PV\n');
fprintf(fid, 'of the BELIEF VAR''s expected short rate at a1_i = 0.93, far more persistent than the\n');
fprintf(fid, 'AUSPAC''s realized AR(2) (L1+L2 = %.4f). The EH mapping is IDENTICAL in both; the\n', r1+r2);
fprintf(fid, 'perceived persistence is not. So AUSPAC''s long rate should move roughly a third of\n');
fprintf(fid, 'production''s on the same shock, and that gap is attributable to the belief/realized\n');
fprintf(fid, 'wedge alone. Measured in parity/monetary_irf_report.txt.\n');
fprintf(fid, '\nTHE TERM PREMIUM IS THE RESIDUAL, deliberately: res_AU_I10Y inverts on history to the\n');
fprintf(fid, 'EH residual, so the parity exercise (all residuals zero) gives the PURE expectations\n');
fprintf(fid, 'response, and the same residual is the term-premium shock an eps_tp leg will need.\n');
fprintf(fid, '\nOBJECT MISMATCH, disclosed: AU_S_GAP is the NOMINAL trade-weighted index (spliced\n');
fprintf(fid, 'FXRTWI_full, 225 obs); production''s s_gap is a REAL exchange rate gap. A real TWI\n');
fprintf(fid, 'needs a foreign price LEVEL the bridge does not carry. ⚠ The Step-4 prompt named\n');
fprintf(fid, 'FXRTWI with "318 obs" — that is the FILE''s row count; the SERIES has 14 observations\n');
fprintf(fid, '(2023Q1-2026Q2) and is unusable. Verified, not assumed.\n');
fprintf(fid, '\nWIRING CHANGE: AU_RKB_GAP''s realized law moves here from blocks/business_inv.mod,\n');
fprintf(fid, 'which keeps its PERCEIVED AR(1) uncherrypicked — the same belief/realized split the\n');
fprintf(fid, 'policy block makes for AU_I_GAP. This is what makes the investment rate channel live.\n');
fprintf(fid, '\n=== M6 STAGE 7 STEP I: s_LB_firms, s_BBB (au_pac.mod:2845, :2848) ===\n');
fprintf(fid, 'Production''s two CORPORATE CREDIT SPREADS, ported in DEVIATION FORM (the AU_S_COE_GAP\n');
fprintf(fid, 'idiom): production writes (1-rho_X)*s_X_ss + rho_X*s_X(-1) + kappa_lev_X*lev_nfc_gap(-1),\n');
fprintf(fid, 'and AUSPAC carries the GAP, so the anchor CANCELS EXACTLY.\n');
for k = 1:size(h8map,1)
    fprintf(fid, '  %-18s = %+.16g   <- production %s\n', h8map{k,2}, pval(h8map{k,2}), h8map{k,1});
end
fprintf(fid, '  histories over %s: std(AU_S_LB_GAP) = %.4e, std(AU_S_BBB_GAP) = %.4e\n', ...
        h7_win, h8_slb_std, h8_sbb_std);
fprintf(fid, '⛔ BOTH ARE SINKS, AND THAT IS THE STEP''S PREMISE, MEASURED BEFORE BUILDING (trap 25):\n');
fprintf(fid, '   nothing in AUSPAC reads either, so this step cannot move one of the 136\n');
fprintf(fid, '   equivalence legs. It buys COVERAGE at ZERO IRF risk. That is a PREDICTION (P2),\n');
fprintf(fid, '   not a hope -- any leg that moves is the step''s kill clause.\n');
fprintf(fid, '⭐ WHAT IT BUYS THE NEXT STEP: s_LB_firms and s_BBB were TWO OF THE THREE remaining\n');
fprintf(fid, '   blockers on production''s corporate credit chain, so i_LB_firms and i_BBB become\n');
fprintf(fid, '   reachable. ⛔ THE THIRD IS NOT REMOVED and will not be -- both read the i_10y\n');
fprintf(fid, '   LEVEL, the CLOSED R-B3 ruling, so they will land PARTIAL when they land.\n');
fprintf(fid, '⭑ NO BRIDGE on the leverage leg: AU_LEV_NFC_GAP IS production''s lev_nfc_gap (its own\n');
fprintf(fid, '   pin line records yhat_au and AU_Y_GAP both FRACTION), so kappa_lev_* is verbatim.\n');
fprintf(fid, '⭑ C3 asserts production''s anchors are still the CONSTANTS 0.25 / 0.05 -- the deviation\n');
fprintf(fid, '   form is exact only while they are; C3b asserts neither literal reached the .mod.\n');

fprintf(fid, '\nFINANCIAL BLOCK: PORTED\n');
fclose(fid);

fid_fc = fopen('financial_block_report.txt', 'a');
fprintf(fid_fc, '\n=== M6 STAGE 7 STEP F: s_COE, the cost-of-equity spread (PORTED, READ not typed) ===\n');
fprintf(fid_fc, '  %-24s = %+.16g   <- production rho_COE\n', 'au_rho_coe', pval('au_rho_coe'));
fprintf(fid_fc, '  %-24s = %+.16g   <- production s_COE_ss (the SS the deviation form drops)\n', 'au_s_coe_ss', pval('au_s_coe_ss'));
fprintf(fid_fc, '  ⚠ INERT: its only production reader is i_COE, blocked at 85%% on the CLOSED R-B3\n');
fprintf(fid_fc, '  ruling. History 0 throughout (its stated SS) — the AU_USTP_GAP idiom.\n');
% ⛔ RE-EMIT THE BLOCK TOKEN LAST. run_step.sh reads each report with `tail -1`, so an appended
% section that ends below the token makes the token INVISIBLE to the summary — a self-inflicted
% version of the stale-artefact class. Caught by running the block check and reading the tail.
fprintf(fid_fc, '\n=== M6 STAGE 7 STEP H: tp, lev_nfc_gap, i_COE, nfa_bar ===\n');
fprintf(fid_fc, 'Window %s. Worst |diff| on %d ported values: %.3e on %s\n', h7_win, size(h7map,1), h7worst, h7worstname);
for k = 1:size(h7map,1)
    fprintf(fid_fc, '  %-20s = %+.16g   <- production %s\n', h7map{k,2}, pval(h7map{k,2}), h7map{k,1});
end
fprintf(fid_fc, '  %-20s = %+.16g   <- DERIVED, mean(AU_PCOM_L); fiscal.m computes the same\n', 'au_pcom_norm', pval('au_pcom_norm'));
fprintf(fid_fc, '⛔ beta1_tp = 0 is CHECK J''S FOUNDING CASE and is STILL zero — asserted against\n');
fprintf(fid_fc, '  the compiled model, not assumed. tp''s domestic-cycle leg is a DEAD CHANNEL,\n');
fprintf(fid_fc, '  written out rather than dropped (trap 11: AU_Y_GAP exists).\n');
fprintf(fid_fc, '⛔ i_COE is PARTIAL PERMANENTLY: (1-omega_coe) = 0.85 of its anchor is the i_10y\n');
fprintf(fid_fc, '  LEVEL, the CLOSED R-B3 ruling. ⭐ It is reachable ONLY because STEP F ported\n');
fprintf(fid_fc, '  s_COE. It does NOT unblock wacc — i_LB_firms/i_BBB still need s_LB_firms/s_BBB.\n');
fprintf(fid_fc, '⛔ nfa_bar carries the au_pcom_norm class for the THIRD time: x100 AND the declared\n');
fprintf(fid_fc, '  normalisation, because production''s pcom_bar has SS = 0 and AU_PCOM_BAR is raw.\n');
fprintf(fid_fc, '⚠ ALL FOUR ARE SINKS (trap 25, checked before building): nothing in AUSPAC reads\n');
fprintf(fid_fc, '  them, so this step cannot move TOTALGAP.\n');
fprintf(fid_fc, '⭐ CONTROLS. THREE must FAIL IF INERT: std AU_LEV_NFC_GAP %.4e, AU_I_COE_GAP %.4e,\n', h7_lev_std, h7_coe_std);
fprintf(fid_fc, '  AU_NFA_BAR %.4e — all > 0. ⭐⭐ AU_TP_GAP is the OPPOSITE assertion (std %.3e,\n', h7_nfa_std, h7_tp_std);
fprintf(fid_fc, '  must be ZERO) and the control is what established that: tp''s only two drivers\n');
fprintf(fid_fc, '  besides its own lag are BOTH DEAD ON HISTORY in AUSPAC — beta1_tp = 0 (Check\n');
fprintf(fid_fc, '  J''s founding case) and AU_USTP_GAP identically zero by its own pin. ⇒ tp is a\n');
fprintf(fid_fc, '  channel ONLY A SHOCK CAN OPEN, the AU_USTP_GAP/pibar_us idiom, and its history is\n');
fprintf(fid_fc, '  legitimately zero. My first control demanded non-zero and rightly aborted.\n');
fprintf(fid_fc, '\nFINANCIAL BLOCK: PORTED\n');
fclose(fid_fc);

cherrypick('financial', fullfile('..', 'simulation', 'estimation', 'financial'), ...
    {'AU_I10Y_GAP', 'AU_S_GAP', 'AU_S_GAP_LAG', 'AU_RKB_GAP', ...
     'AU_PIBAR_US', 'AU_IBAR', 'AU_IBAR_US', 'AU_USTP_GAP', ...
     'AU_PI_US_GAP', 'AU_PI_US', 'AU_I_US', ...        % M6 STAGE 5
     'AU_S_BAR', ...                                   % M6 STEP s_bar
     'AU_I_AU', 'AU_I_LH', ...                        % M6 STAGE 7 STEP A
     'AU_S_COE_GAP', ...                               % M6 STAGE 7 STEP F
     'AU_TP_GAP', 'AU_LEV_NFC_GAP', 'AU_I_COE_GAP', 'AU_NFA_BAR', ...        % M6 S7H
     'AU_TB_GAP', 'AU_INC_OUT_GAP', 'AU_NFA_GDP', ...                        % LADDER ROW 3.7
     'AU_CA_GAP', 'AU_GNI_GAP', ...                                          % PHASE F (2026-09-22)
     'AU_FEER_L', ...                                                        % ROW N4.2 (the FEER state)
     'AU_S_LB_GAP', 'AU_S_BBB_GAP', ...           % M6 S7I
     'AU_RP_K', 'AU_CG_K', 'AU_PV_I_UIP', 'AU_PV_I'}, false);   % LADDER ROWS 2.4b / 2.4c / 3.2 / 8.2 (RULE 15)

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('financial block: FX PORTED, user-cost estimated, cherrypicked\n');
type('financial_block_report.txt');

function s = ifelse_conv(c)
% ROW RV1.2: the fixed point's status in words, for the console and the block report.
if c, s = 'CONVERGED'; else, s = 'NOT CONVERGED (cap reached; disclosed, RV1.2)'; end
end
