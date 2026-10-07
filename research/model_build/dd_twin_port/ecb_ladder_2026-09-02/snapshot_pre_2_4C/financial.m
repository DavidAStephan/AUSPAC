% dd-auspac financial / FX block estimation (register §1.-74 Phase A). Runs with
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
h24b_raw = dbase.AU_P_IB_L.data - dbase.AU_P_QNM_L.data;
for h24b_nm = {'AU_P_IB_STAR_L', 'AU_P_M_L'}
    assert(any(strcmp(dbase.name, h24b_nm{1})), 'financial ROW 2.4b: %s is not on the dbase (prices must have run)', h24b_nm{1});
end
h24b_i0 = find(isfinite(dbase.AU_P_IB_STAR_L.data), 1, 'first');        % the family's launch quarter i0n
assert(~isempty(h24b_i0) && abs(dbase.AU_P_IB_L.data(h24b_i0) - dbase.AU_P_IB_STAR_L.data(h24b_i0)) < 1e-12, ...
    'financial ROW 2.4b: AU_P_IB_L is not ECM-zero at the family launch (prices A-C2, read from this side)');
h24b_off = h24b_raw(h24b_i0);
h24b_rpk = h24b_raw - h24b_off;
dbase.AU_RP_K = dseries(h24b_rpk, dbase.dates(1), 'AU_RP_K');

ok       = find(isfinite(dbase.AU_I10Y_GAP.data) & isfinite(dbase.AU_I_GAP.data) ...
              & isfinite(dbase.AU_S_GAP.data) & isfinite(dbase.AU_RKB_GAP.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
% ROW 2.4b C3/C4 (on DATA, before the model runs -- the §1.-194 idiom): the new regressors are finite over the
% UNCHANGED OLS range (`ok` does not read them, so the range cannot move; asserted anyway); AU_RP_K is 0 at its
% launch quarter (both levels launch-zero, prices CONTROL A-C2 -- production's SS rp_k = 0); unit classes read
% off the series: AU_RP_K is a PERCENT relative price (sd of order 1-20), AU_TAU_CIT_GAP a FRACTION tax-rate gap.
% C3 (ADDENDUM A1 form): the launch offset IS the base algebra -(1-omega_pib)*(AU_P_QNM_L - AU_P_M_L)(i0n), to 1e-10
% (omega_pib READ from model_object.json), and the re-centred series is 0 there = production's SS rp_k = 0.
h24b_PJ = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
h24b_omega = h24b_PJ.param(find(strcmp({h24b_PJ.param.name}, 'omega_pib'), 1)).value;
h24b_off_alg = -(1 - h24b_omega) * (dbase.AU_P_QNM_L.data(h24b_i0) - dbase.AU_P_M_L.data(h24b_i0));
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
% not assumed: pass 0 below (new terms at 0) on rangeRKB is compared with the previous auspac export's estimates.
h24b_fin  = isfinite(dbase.AU_RP_K.data) & isfinite(dbase.AU_TAU_CIT_GAP.data) ...
          & isfinite(dbase.AU_P_IB_L.data) & isfinite(dbase.AU_P_QNM_L.data);
h24b_last = find(h24b_fin, 1, 'last');
rangeRKB  = rangeOLS(1):min(rangeOLS(end), dbase.dates(h24b_last));
assert(rangeRKB(1) == dates('1995Q1'), 'ROW 2.4b (C4): the user-cost OLS range no longer starts at 1995Q1');
assert(numel(rangeOLS) - numel(rangeRKB) <= 1, ...
    'ROW 2.4b (C4): the user-cost OLS range is %d quarters short of the block range, not at most 1', numel(rangeOLS) - numel(rangeRKB));
for h24b_nm = {'AU_RP_K', 'AU_TAU_CIT_GAP', 'AU_P_IB_L', 'AU_P_QNM_L', 'AU_I10Y_GAP', 'AU_RKB_GAP', 'AU_PIBAR'}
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

M_.params(strcmp(M_.param_names, 'au_i10y_i0')) = w(1);
M_.params(strcmp(M_.param_names, 'au_i10y_i1')) = w(2);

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
PJf   = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJf.param(find(strcmp({PJf.param.name}, nm), 1)).value;

% ======================================================================
% ⭑⭑⭑ M6 STAGE 5 — PRODUCTION'S FOREIGN BLOCK AND THE alpha_s_pi LEG.
% Pre-registered in DECISION_RULE_M6S5.md. Ledger row UP-financial (c), and the reason
% UP-financial-null carries 123 legs. Every constant READ, asserted to 1e-12, never typed.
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
    'au_s_pi',            pprod('alpha_s_pi'));           % au_pac.mod:2877, the DIFFERENTIAL leg
fn_f = fieldnames(port_f);
for k = 1:numel(fn_f), set_param_value(fn_f{k}, port_f.(fn_f{k})); end
fworst = 0; fname = '';
for k = 1:numel(fn_f)
    d = abs(pval(fn_f{k}) - port_f.(fn_f{k}));
    if d > fworst, fworst = d; fname = fn_f{k}; end
end
assert(fworst < 1e-12, 'financial: M6 STAGE 5 foreign port failed, worst |diff| %.3e on %s', fworst, fname);

% ⛔⛔ KILL-2, THE 100x GUARD, ASSERTED ON DATA BEFORE THE MODEL RUNS. production's yhat_us is
% a FRACTION and AU_YHAT_US is the auspac's PERCENT copy, so kappa_pi_us and beta_i_us each
% divide by 100 in the .mod. This proves the DIRECTION of that bridge from the series itself
% rather than from a comment: the raw series must be PERCENT-scaled and the bridged one
% FRACTION-scaled. A silently missing /100 makes AU_PI_US_GAP's forcing 100x production's,
% and the whole point of Check B's BRIDGE_CONST is that nothing else would catch it.
yus = dbase.AU_YHAT_US.data; yus = yus(isfinite(yus));
assert(std(yus) > 0.1 && std(yus) < 100, ...
    ['financial KILL-2: AU_YHAT_US sd = %.4f is not PERCENT-scaled -- the /100 bridges in ' ...
     'AU_PI_US_GAP and AU_I_US assume it is, and Check B''s BRIDGE_CONST records it as the ' ...
     'auspac''s percent copy of a production fraction state'], std(yus));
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
dbase.AU_IBAR     = anch(port_f.au_iss_dom);       dbase.AU_IBAR.rename_('AU_IBAR');
dbase.AU_IBAR_US  = anch(port_f.au_iss_us);    dbase.AU_IBAR_US.rename_('AU_IBAR_US');
dbase.AU_USTP_GAP = anch(0);                    dbase.AU_USTP_GAP.rename_('AU_USTP_GAP');
% ⭐ LADDER ROW 2.4b CONTROL C2a: AU_PIBAR_US was ALREADY built at PILOT 4b by financial_anchors.m (the hoist that
% lets mining run before this block). The rebuild above is kept verbatim and must reproduce it to 1e-12 with the
% same NaN pattern -- a constant changed in one place and not the other is caught here. Can be seen to fail.
h24b_c = dbase.AU_PIBAR_US.data;
assert(isequal(isfinite(h24b_c), isfinite(h24b_pius_hoist)) && ...
       max(abs(h24b_c(isfinite(h24b_c)) - h24b_pius_hoist(isfinite(h24b_c)))) < 1e-12, ...
    'financial ROW 2.4b (C2a): AU_PIBAR_US rebuilt here differs from the 4b hoist -- financial_anchors.m and this file disagree');

% ⭑ AU_PI_US_GAP and AU_I_US ARE driven -- by AU_YHAT_US, which the auspac has -- so their
% histories are GENERATED BY THEIR OWN PORTED LAWS on that forcing (§6 trap 2: the equation
% and the history must agree). A constant history here would mint a dead channel.
yv = dbase.AU_YHAT_US.data;
fin = isfinite(yv);
pg = nan(nT,1); i0 = find(fin,1); pg(1:i0) = 0;             % pi_us_gap SS = 0
for t = i0+1:nT
    if fin(t-1), pg(t) = port_f.au_lambda_pi_us*pg(t-1) + port_f.au_kappa_pi_us*(yv(t-1)/100);
    else,        pg(t) = port_f.au_lambda_pi_us*pg(t-1); end
end
dbase.AU_PI_US_GAP = dseries(pg, dbase.dates(1), 'AU_PI_US_GAP');
% pi_us is an IDENTITY with no residual, so its history is exactly the sum.
dbase.AU_PI_US = dseries(pg + port_f.au_piss_us, dbase.dates(1), 'AU_PI_US');
iu = nan(nT,1); iu(1:i0) = port_f.au_iss_us;
for t = i0+1:nT
    if fin(t-1), iu(t) = port_f.au_iss_us + port_f.au_alpha_i_us*pg(t-1) + port_f.au_beta_i_us*(yv(t-1)/100);
    else,        iu(t) = iu(t-1); end
end
dbase.AU_I_US = dseries(iu, dbase.dates(1), 'AU_I_US');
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
% and the auspac's AU_PCOM_BAR is a RAW log level, so multiplying it by 100 WITHOUT the norm put a
% constant of au_theta_rer_com*100*mean(AU_PCOM_L) = +85.28 pp into AU_S_BAR's LEVEL. AU_S_BAR was
% the ONLY place in the repo where a raw commodity log level was scaled without it -- fiscal.mod's
% AU_REV_RES_GAP and the property-tax leg, and financial.mod's own AU_NFA_BAR, all carry it.
% ⛔ MEASURED CONSEQUENCE, and it is why this is now fixed rather than disclosed for a fourth time:
% battery PHB1 ABORTED on it. PHASE B's PPP anchor reads s_bar as a LEVEL, and financial.mod's own
% comment predicted exactly that ("that invariance does NOT survive into a target equation").
sb_norm = mean(sb_pcb(isfinite(sb_pcb)));
set_param_value('au_pcom_norm', sb_norm);
assert(abs(pval('au_pcom_norm') - sb_norm) < 1e-12, 'financial: au_pcom_norm did not land');
dbase.AU_S_BAR = dseries(-port_sb.au_theta_rer_com * 100 * (sb_pcb - sb_norm), ...
                         dbase.dates(1), 'AU_S_BAR');
% ⭐ LADDER ROW 2.4b CONTROL C2b: AU_S_BAR was ALREADY built at PILOT 4b by financial_anchors.m (prices reads it at
% 7c, before this block). The construction above is kept verbatim and must reproduce it to 1e-12 with the same
% NaN pattern (same formula, same series, same norm rule). Can be seen to fail: change theta_rer_com's source.
h24b_c = dbase.AU_S_BAR.data;
assert(isequal(isfinite(h24b_c), isfinite(h24b_sbar_hoist)) && ...
       max(abs(h24b_c(isfinite(h24b_c)) - h24b_sbar_hoist(isfinite(h24b_c)))) < 1e-12, ...
    'financial ROW 2.4b (C2b): AU_S_BAR rebuilt here differs from the 4b hoist -- financial_anchors.m and this file disagree');
% ⭐ CONTROL SB-N1 — the normalisation must actually CENTRE the series. Production's s_bar has
% SS = 0; the auspac's is now MEAN-ZERO over the finite sample by construction, which is the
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
% It proves the bridge DIRECTION from the series itself rather than from a comment: the auspac's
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
% real and the auspac's lending rate silently mis-weights its anchor -- a wired-but-wrong
% channel that every stability, reversion and identity test would pass. This asserts the
% premise against the COMPILED PRODUCTION MODEL rather than trusting this comment.
assert(abs(port_rc.au_omega_lh - 1) < 1e-12, ...
    ['financial: omega_lh = %.6f, NOT 1. AU_I_LH drops production''s (1-omega_lh)*i_10y ' ...
     'leg ONLY because that weight is zero. It is no longer zero, and i_10y is a CLOSED ' ...
     'RULING the auspac cannot carry (R-B3 §1.-89) -- re-adjudicate before proceeding.'], ...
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
% ⛔ ASSERTED, NOT ASSUMED. beta1_tp = 0 is CHECK J's FOUNDING CASE ("built, then never
% estimated, shipped inert"). If production ever estimates it, tp gains a domestic-cycle leg and
% this fires rather than the auspac carrying an untested channel.
assert(pprod('beta1_tp') == 0, ...
    'financial STEP H: production beta1_tp is no longer 0 — tp has a live domestic-cycle leg');

% au_pcom_norm — the SAME DECLARED NORMALISATION fiscal.m sets, computed from the SAME series so
% the two blocks cannot silently diverge. Production's pcom_bar has SS = 0 (au_pac.mod:3769); the
% auspac's AU_PCOM_BAR is a RAW log level (build_dbase.m:868 sets it = AU_PCOM_L).
h7_pcl  = dbase.AU_PCOM_L.data;
h7_norm = mean(h7_pcl(isfinite(h7_pcl)));
set_param_value('au_pcom_norm', h7_norm);
assert(abs(pval('au_pcom_norm') - h7_norm) < 1e-12, 'financial STEP H: au_pcom_norm did not land');

% -------- HISTORIES, each by its own ported law.
h7in = {'AU_Y_GAP','AU_USTP_GAP','AU_I_AU','AU_I10Y_GAP','AU_PCOM_BAR'};
H = struct(); for k = 1:numel(h7in), H.(h7in{k}) = dbase.(h7in{k}).data; end
nTh = dbase.nobs; hok = true(nTh,1);
for k = 1:numel(h7in), hok = hok & isfinite(H.(h7in{k})); end
hok(2:end) = hok(2:end) & hok(1:end-1); hok(1) = false;
h0 = find(hok,1,'first'); h1 = find(hok,1,'last');
assert(~isempty(h0) && h1 > h0 + 8, 'financial STEP H: no usable window');
tpg = nan(nTh,1); lev = nan(nTh,1); coe = nan(nTh,1); nfa = nan(nTh,1);
tpg(h0-1) = 0; lev(h0-1) = 0; nfa(h0-1) = 0;
h7_ero = 1 - pval('au_theta_nfa') + pval('au_chi_nfa_i')*((pval('au_i_ss') + pval('au_tp_ss'))/100);
for t = h0:h1
    tpg(t) = pval('au_rho_tp')*tpg(t-1) + pval('au_beta1_tp')*H.AU_Y_GAP(t-1) ...
           + pval('au_beta2_tp')*H.AU_USTP_GAP(t);
    lev(t) = pval('au_rho_lev')*lev(t-1) + pval('au_alpha_lev_y')*H.AU_Y_GAP(t-1);
    coe(t) = pval('au_omega_coe')*(H.AU_I_AU(t) - pval('au_i_ss')) ...
           + (1 - pval('au_omega_coe'))*H.AU_I10Y_GAP(t) + 0;   % AU_S_COE_GAP history is 0
    nfa(t) = h7_ero*nfa(t-1) - pval('au_phi_fo')*pval('au_wqn_m')*100*(H.AU_PCOM_BAR(t) - h7_norm);
end
dbase.AU_TP_GAP      = dseries(tpg, dbase.dates(1), 'AU_TP_GAP');
dbase.AU_LEV_NFC_GAP = dseries(lev, dbase.dates(1), 'AU_LEV_NFC_GAP');
dbase.AU_I_COE_GAP   = dseries(coe, dbase.dates(1), 'AU_I_COE_GAP');
dbase.AU_NFA_BAR     = dseries(nfa, dbase.dates(1), 'AU_NFA_BAR');
dbase.res_AU_TP  = dseries(zeros(nTh,1), dbase.dates(1), 'res_AU_TP');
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
assert(h7_tp_std < 1e-12, ...
    ['financial STEP H: AU_TP_GAP is NOT zero (std %.3e) — one of its two upstream zeros ' ...
     '(beta1_tp, or AU_USTP_GAP''s all-zero history) has changed and tp now has a live driver ' ...
     'on history. Re-read the adjudication before trusting this row.'], h7_tp_std);
assert(h7_lev_std > 1e-10, 'financial STEP H: CONTROL — AU_LEV_NFC_GAP inert (std %.3e)', h7_lev_std);
assert(h7_coe_std > 1e-10, 'financial STEP H: CONTROL — AU_I_COE_GAP inert (std %.3e)', h7_coe_std);
assert(h7_nfa_std > 1e-10, 'financial STEP H: CONTROL — AU_NFA_BAR inert (std %.3e)', h7_nfa_std);
h7_win = sprintf('%s..%s', char(dbase.dates(h0)), char(dbase.dates(h1)));

% ---- ⭐ M6 STAGE 7 STEP I: the two CORPORATE CREDIT SPREADS (au_pac.mod:2845, :2848) --------
% ⛔ BOTH ARE SINKS AND THAT IS WHY THEY ARE HERE. Measured before building (trap 25): nothing
% in the auspac reads either, so this step cannot move one of the 136 equivalence legs -- it buys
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
% Production writes (1 - rho_X)*s_X_ss + ..., and the auspac carries the GAP, so that anchor
% CANCELS EXACTLY. The moment either steady state stops being a calibrated constant the
% cancellation stops holding and the auspac is silently wrong by a level. Asserted, not assumed.
assert(abs(pprod('s_LB_firms_ss') - 0.25) < 1e-12 && abs(pprod('s_BBB_ss') - 0.05) < 1e-12, ...
    ['financial STEP I C3: production''s spread steady states moved off (0.25, 0.05). The auspac ' ...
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
    rc_T = readtable(fullfile('..', '..', 'data', 'au_mortgage_rate_q.csv'));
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

dyn_ols(dbase, {}, {'AU_S_GAP'},   {}, {{'au_s_rho', 'au_s_uip'}},       rangeOLS);
nat_s_rho = pval('au_s_rho'); nat_s_uip = pval('au_s_uip');

% The unit bridges, written out rather than folded into a literal (two-class doctrine):
% production's s_gap is FRACTION and AU_S_GAP is PERCENT, so every coefficient takes x100;
% the commodity gap takes a SECOND x100 because the auspac's is FRACTION where production's
% pcom_gap is PERCENT.
S_BRIDGE   = 100;                 % LHS fraction -> percent
PCOM_BRIDGE = 100;                % regressor percent -> fraction
% ⛔ alpha_s_uip is NOT in this struct, and that is the P65 §4 correction: production's
% `pv_i_uip` is a BELIEF-VAR PV over twelve belief states (au_pac.mod:2864), not the long
% rate — `i_10y_eh` (:2833) is the object the alpha_s_rlong leg reads. AU_I10Y_GAP is the
% auspac's analogue of pv_i, so loading it for BOTH legs (pass 1) double-counted it and flipped
% the §11.1 ruled 10y sign. The UIP leg is P67's (UP-belief).
% ⭑⭑⭑ M6 STAGE 5 CORRECTED THE SENTENCE THAT STOOD HERE, BECAUSE THIS STAGE MADE IT FALSE.
% [superseded] "Only TWO of production's five FX legs are portable (rule P65 §5): alpha_s_pi
% and alpha_s_rlong multiply DIFFERENTIALS whose foreign half the auspac does not carry, and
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
% ⚠ au_s_uip RE-ESTIMATED CONDITIONAL ON THE PORTED COEFFICIENTS. Pass 1 shipped a value
% fitted jointly with a NATIVE rho_s of 0.942 while shipping a ported 0.775 — a split
% estimated pair, the R1 §3 refusal. Fixing every ported coefficient first and fitting
% au_s_uip alone against them makes the shipped equation internally coherent. dyn_ols moves
% the fixed regressors to the left-hand side (the imports.m au_m_abs pattern).
dyn_ols(dbase, {}, {'AU_S_GAP'}, {}, {{'au_s_uip'}}, rangeOLS);
uip_free = pval('au_s_uip');
iu = find(oo_.ols.AU_S_GAP.param_idxs == find(strcmp(M_.param_names,'au_s_uip')), 1);
uip_se = oo_.ols.AU_S_GAP.stderr(iu);
uip_t  = uip_free / uip_se;
fprintf('P65 MEASUREMENT: au_s_uip free, conditional on the ported legs = %+.6f (se %.6f, t %+.2f)\n', ...
        uip_free, uip_se, uip_t);

% ⚠⚠ THE UIP LEG IS NOW UNIDENTIFIED, AND IT IS CALIBRATED RATHER THAN ESTIMATED — DISCLOSED.
% Measured at P65 (rule §5/§6): with production's terms-of-trade channel in the equation, the
% free contemporaneous rate coefficient is -1.0439 at t = -1.33 — INSIGNIFICANT, and
% wrong-signed at the point estimate. The ToT leg absorbs the commodity-driven FX variation the
% rate leg was previously proxying, which is a coherent result and not a defect.
% Coefficient policy: "impose theory targets, estimate speeds and short-run dynamics, CALIBRATE
% ONLY WHERE UNIDENTIFIED — and disclose when you calibrate." UIP's sign is a THEORY target and
% the estimate no longer identifies it, so the leg is calibrated. ⚠ The register's "never impose
% a stylised fact against a SIGNIFICANT estimate" (2026-06-14) does NOT bind: |t| = 1.33.
% THE VALUE IS NOT INVENTED — it is the auspac's OWN P64-shipped estimate, which WAS identified
% before the ToT leg entered this equation. Read from the preserved P64 auspac object, never typed.
P64OBJ = fullfile('..', '..', 'research', 'model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24', 'p64_step', ...
                  'twin_model_object_p64.json');
assert(isfile(P64OBJ), 'financial: the P64 auspac object is missing — au_s_uip''s calibration source');
PJ64 = jsondecode(fileread(P64OBJ));
uip_cal = PJ64.param(find(strcmp({PJ64.param.name}, 'au_s_uip'), 1)).value;
assert(uip_cal > 0, 'financial: the P64 au_s_uip calibration source is not positive');
set_param_value('au_s_uip', uip_cal);
assert(pval('au_s_uip') > 0, 'financial: au_s_uip must be positive — AU_S_GAP < 0 is an appreciation');

% ⭑⭑⭑ LADDER ROW 2.4b (2026-09-03, PREREG_2_4B_UCK_TERMS_T14.md) -- T14: production's NON-CREDIT user-cost terms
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
dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeRKB);
r24b_i10y_pre = pval('au_rkb_i10y');  r24b_ar_pre = pval('au_rkb_ar_L1');
% ADDENDUM A2: the previous auspac export's estimates (READ, never typed) against pass 0 on the one-quarter-shorter
% rangeRKB = the SAMPLE effect of the cut, separated from the effect of conditioning on the new terms.
h24b_TJ = jsondecode(fileread(fullfile('..', 'aux', 'auspac_model_object.json')));
h24b_tp = @(nm) h24b_TJ.param(find(strcmp({h24b_TJ.param.name}, nm), 1)).value;
r24b_i10y_prev = h24b_tp('au_rkb_i10y');  r24b_ar_prev = h24b_tp('au_rkb_ar_L1');  r24b_prev_stamp = h24b_TJ.stamp.generated;
fprintf('ROW 2.4b pass 0 (new terms at 0, on rangeRKB %s..%s): au_rkb_i10y %+.10f, au_rkb_ar_L1 %+.10f; previous export (%s) %+.10f / %+.10f -> sample effect %+.3e / %+.3e\n', ...
        char(rangeRKB(1)), char(rangeRKB(end)), r24b_i10y_pre, r24b_ar_pre, r24b_prev_stamp, r24b_i10y_prev, r24b_ar_prev, r24b_i10y_pre - r24b_i10y_prev, r24b_ar_pre - r24b_ar_prev);
% the fixed point, seeded from the pre-stage ar
r24b_ar = r24b_ar_pre;  r24b_it = 0;  r24b_ar_onepass = NaN;
for r24b_k = 1:50
    set_param_value('au_rkb_fisher', 1 - r24b_ar);
    set_param_value('au_rkb_rpk',    (1 - r24b_ar) * r24b_chi * r24b_ucss);
    set_param_value('au_rkb_cit',    (1 - r24b_ar) * r24b_acit);
    dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeRKB);
    r24b_it = r24b_k;
    if r24b_k == 1, r24b_ar_onepass = pval('au_rkb_ar_L1'); end
    if abs(pval('au_rkb_ar_L1') - r24b_ar) < 1e-12, break; end
    r24b_ar = pval('au_rkb_ar_L1');
end
assert(abs(pval('au_rkb_ar_L1') - r24b_ar) < 1e-12, 'ROW 2.4b (C4): the conditional OLS did not converge in 50 passes');
fprintf('ROW 2.4b fixed point: %d pass(es); au_rkb_ar_L1 one-pass %+.10f -> converged %+.10f; au_rkb_i10y %+.10f\n', ...
        r24b_it, r24b_ar_onepass, pval('au_rkb_ar_L1'), pval('au_rkb_i10y'));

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

% ⭑ P67D: the Fisher coefficient, NOW that au_rkb_ar_L1 is estimated. Production's anchor
% coefficient inside uc_k is an identity of exactly 1 and uc_k has NO own-lag, so the
% portable object is the LONG-RUN gain: -au_rkb_fisher/(1-au_rkb_ar_L1) must equal -1.
% Computed from the live estimate, never typed. The IMPACT path is deliberately not matched
% (production -1 on impact, the auspac -(1-ar) rising to -1): the AR is the auspac's reduced
% form for wacc's own persistence, which production carries structurally. DISCLOSED.
% [superseded 2026-09-03, ladder row 2.4b] the Fisher coefficient was set HERE once after a single OLS pass; it is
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
fprintf(fid, 'dd-auspac financial / FX — term structure (EH identity), exchange rate, user cost\n');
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
fprintf(fid, '  %-24s = %+.10f   (weight on i_gap_t)\n',     'au_i10y_i0', pval('au_i10y_i0'));
fprintf(fid, '  %-24s = %+.10f   (weight on i_gap_{t-1})\n', 'au_i10y_i1', pval('au_i10y_i1'));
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
fprintf(fid, '  %-16s = %+.10f   ⛔ NOT PORTED — CALIBRATED (disclosed), see below\n', 'au_s_uip', pval('au_s_uip'));
fprintf(fid, '     free estimate conditional on the ported legs: %+.6f (se %.6f, t %+.2f) —\n', uip_free, uip_se, uip_t);
fprintf(fid, '     INSIGNIFICANT and wrong-signed at the point estimate. Production''s ToT channel\n');
fprintf(fid, '     absorbs the commodity-driven FX variation this leg was proxying, so it is no\n');
fprintf(fid, '     longer identified. Coefficient policy: CALIBRATE where unidentified, disclose.\n');
fprintf(fid, '     The value is the auspac''s OWN P64-shipped estimate (%+.6f), identified BEFORE the\n', uip_cal);
fprintf(fid, '     ToT leg entered — read from p64_step/twin_model_object_p64.json, never typed.\n');
fprintf(fid, '     ⚠ "Never impose against a SIGNIFICANT estimate" does NOT bind here: |t| = %.2f.\n', abs(uip_t));
fprintf(fid, '                              coefficients. production alpha_s_uip = %+.6f multiplies pv_i_uip,\n', pprod('alpha_s_uip'));
fprintf(fid, '                              a BELIEF-VAR PV over twelve belief states (au_pac.mod:2864), NOT the\n');
fprintf(fid, '                              long rate. AU_I10Y_GAP is the auspac''s analogue of pv_i and is the\n');
fprintf(fid, '                              alpha_s_rlong leg''s object; loading it for BOTH (P65 pass 1) flipped\n');
fprintf(fid, '                              the §11.1 ruled 10y sign. The real leg is P67''s (UP-belief). S-3.\n');

fprintf(fid, '  %-16s = %+.10f   <- beta_s_tot    x100 x100 on (AU_PCOM_L - AU_PCOM_BAR)\n', 'au_s_tot', pval('au_s_tot'));
fprintf(fid, '  ⛔ NOT PORTED, and each object is NAMED (rule P65 §5):\n');
fprintf(fid, '     alpha_s_pi    %+.6f  multiplies (pi_au_gap - pi_us_gap), a DIFFERENTIAL\n', pprod('alpha_s_pi'));
fprintf(fid, '     alpha_s_rlong %+.6f  multiplies the AU MINUS US real long rate, a DIFFERENTIAL\n', pprod('alpha_s_rlong'));
fprintf(fid, '     alpha_s_uip   %+.6f  multiplies pv_i_uip, a BELIEF-VAR PV (au_pac.mod:2864) — P67\n', pprod('alpha_s_uip'));
fprintf(fid, '     alpha_s_nfa   %+.6f  multiplies an NFA stock the auspac has no series for\n', pprod('alpha_s_nfa'));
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
fprintf(fid, '    au_s_uip JOINT native fit (with the native rho) %+.6f ; re-fitted against the\n', nat_s_uip);
fprintf(fid, '      ported coefficients %+.6f — the shipped value (a split pair would be R1 §3)\n', pval('au_s_uip'));
fprintf(fid, '  NOT PORTED, S-3: alpha_s_nfa %+.6f (the auspac carries no NFA stock).\n', pprod('alpha_s_nfa'));

% ⭑ TAGGED, because Check V caught M6 STAGE 4 shipping a SILENT PORT and the header word is
% what its HEADER_RULES classifies on. A value printed without one is an untagged live
% parameter no matter how faithful the port behind it.
fprintf(fid, '\nM6 STAGE 5 — PRODUCTION''S FOREIGN BLOCK, PORTED (au_pac.mod:2271/2326/2329/2338/3336/3339/3342)\n');
fprintf(fid, 'plus the alpha_s_pi differential leg of s_gap (au_pac.mod:2877). READ from\n');
fprintf(fid, 'dynare/aux/model_object.json, asserted to 1e-12, never typed:\n');
for nmf = fn_f'
    fprintf(fid, '  %-24s = %+.10f\n', nmf{1}, pval(nmf{1}));
end
fprintf(fid, '  worst |auspac - production| over the twelve = %.3e\n', fworst);
fprintf(fid, '  ⛔ THE ONE BRIDGE: au_kappa_pi_us and au_beta_i_us multiply AU_YHAT_US/100.\n');
fprintf(fid, '  production''s yhat_us is FRACTION, the auspac''s AU_YHAT_US is its PERCENT copy\n');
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

fprintf(fid, '  (its reader pv_i_uip is a belief-VAR literal the auspac does not carry) and\n');
fprintf(fid, '  AU_USTP_GAP (its reader tp is the closed ruling). They are carried because the\n');
fprintf(fid, '  block is ported as a BLOCK; the row count does not imply they transmit.\n');
fprintf(fid, '  ABSENT, all FOREIGN and disclosed (the ledger''s ex PD-8 row, unchanged): pi_us_gap,\n');
fprintf(fid, '  the US real-long leg (ibar_us/ustp_gap/pi_us), cp_gap/i_ss/tp_ss. The auspac''s legs are\n');
fprintf(fid, '  the DOMESTIC halves of production''s differentials.\n');

% ⭑ TAGGED for Check V, for the same reason the block above is: a value printed without a
% header word is an untagged live parameter no matter how faithful the port behind it.
fprintf(fid, '\nM6 STEP s_bar — PRODUCTION''S RER TREND, PORTED (au_pac.mod:2381)\n');
fprintf(fid, 'READ from dynare/aux/model_object.json, asserted to 1e-12, never typed:\n');
fprintf(fid, '  %-24s = %+.10f   <- theta_rer_com\n', 'au_theta_rer_com', pval('au_theta_rer_com'));
fprintf(fid, '  worst |auspac - production| = %.3e\n', sbworst);
fprintf(fid, '  ⛔ THE ONE BRIDGE: 100* on AU_PCOM_BAR. production''s pcom_bar is PERCENT --\n');
fprintf(fid, '  au_pac.mod:2623 sums 100*(s_gap - s_gap(-1)) AND (s_bar - s_bar(-1)) in ONE\n');
fprintf(fid, '  expression, so s_bar shares e_level''s percent class -- while the auspac''s\n');
fprintf(fid, '  AU_PCOM_BAR is a RAW LOG (build_dbase.m:153) and so FRACTION. KILL-2 asserts\n');
fprintf(fid, '  that direction FROM THE SERIES: max|AU_PCOM_BAR| = %.4f (< 20 => fraction).\n', max(abs(sb_pcb(sb_fin))));
fprintf(fid, '  ⛔ INERT IN THE MODEL, BY CONSTRUCTION AND ON PURPOSE. production''s only\n');
fprintf(fid, '  readers of s_bar are e_level (:2623) and de_level (:2632); BOTH are\n');
fprintf(fid, '  spine-blocked (§1.-193), so there is no live auspac reader to manufacture.\n');
fprintf(fid, '  ⭐ WHAT IT PAYS IS THE REPORTED OBJECT: the certificate''s real_exchange_rate_pct\n');
fprintf(fid, '  is 100*s_gap + s_bar (make_shock_csvs.m:128, read at the GENERATOR), while the\n');
fprintf(fid, '  auspac''s leg map was AU_S_GAP ALONE -- a different object, for the whole\n');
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
fprintf(fid, '  (au_pac.mod:3566); the auspac''s history is the raw log index. The RESPONSE is\n');
fprintf(fid, '  exact (the map is linear) and every consumer reads a DEVIATION -- but that\n');
fprintf(fid, '  invariance does NOT survive into a target equation, which is why the\n');
fprintf(fid, '  export/import competitiveness repoint is STAGE 6''s and is not done here.\n');
fprintf(fid, '  ⛔ AND NOT dln_x''s FX leg (au_pac.mod:2967): production reads its own\n');
fprintf(fid, '  STATIONARY s_gap there, so the auspac''s au_x_fx leg is already faithful and\n');
fprintf(fid, '  adding s_bar to it would be a DEFECT. DECISION_RULE_M6_SBAR.md §5.\n');

fprintf(fid, '\nM6 STAGE 7 STEP A — THE DOMESTIC RATE CHAIN, PORTED (au_pac.mod:2260, :3199)\n');
fprintf(fid, 'READ from dynare/aux/model_object.json, asserted to 1e-12, never typed:\n');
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
fprintf(fid, '  in the auspac and cannot: i_10y IS i_10y_eh (chi_i10y_u = chi_i10y_pv = 0) and\n');
fprintf(fid, '  i_10y_eh is the CLOSED R-B3 ruling (§1.-89, KILLED at K6 §1.-101). CONTROL C4\n');
fprintf(fid, '  asserts omega_lh == 1 against the compiled production model, so a change there\n');
fprintf(fid, '  breaks this block loudly instead of silently mis-weighting the anchor.\n');
fprintf(fid, '  history: AU_I_AU exact; AU_I_LH GENERATED BY ITS OWN LAW on that forcing,\n');
fprintf(fid, '  burn-in at production''s SS %.6f %%/q (au_pac.mod:3614), sd %.6f.\n', ...
        rc_ss, std(rc_lh(isfinite(rc_lh))));
if isfinite(rc_cmp)
    fprintf(fid, '  ⭑ COMPARATOR, NOT AN INPUT: corr(AU_I_LH, data/au_mortgage_rate_q.csv / 4)\n');
    fprintf(fid, '  = %+.4f. The actual series is ANNUAL per cent and stops at 2024Q4, so it is\n', rc_cmp);
    fprintf(fid, '  NOT used to build the history -- but discarding the comparison would destroy\n');
    fprintf(fid, '  evidence (§1.-77). It is reported and not fitted to.\n');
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
fprintf(fid, '  OLS fixed point on ar: %d pass(es). Pass 0 (pre-stage reproduction on rangeRKB, new terms at 0, Fisher at the .mod placeholder):\n', r24b_it);
fprintf(fid, '    au_rkb_i10y %+.10f, au_rkb_ar_L1 %+.10f; one-pass ar %+.10f; converged ar %+.10f (the Fisher confound = one-pass minus converged).\n', r24b_i10y_pre, r24b_ar_pre, r24b_ar_onepass, pval('au_rkb_ar_L1'));
fprintf(fid, '  %-16s = %+.10f   <- DERIVED from the data (ADDENDUM A1): (AU_P_IB_L - AU_P_QNM_L) at the family launch %s,\n', 'au_rpk_launch', pval('au_rpk_launch'), char(dbase.dates(h24b_i0)));
fprintf(fid, '                     = -(1-omega_pib)*(AU_P_QNM_L - AU_P_M_L) there (%+.10f, asserted to 1e-10): the two levels sit on\n', h24b_off_alg);
fprintf(fid, '                     different bases (ECM-zero-at-launch vs launch-zero, §8.3) and production''s rp_k has SS 0, so the\n');
fprintf(fid, '                     user cost reads the DEVIATION; a re-centring constant, no economics (the au_q_gap_launch / P57 idiom).\n');
fprintf(fid, '  AU_RP_K = AU_P_IB_L - AU_P_QNM_L - au_rpk_launch (au_pac.mod:2777, PORT, residual-free): 0 at launch %s (%.2e); sd %.4f (PERCENT); AU_TAU_CIT_GAP sd %.5f (FRACTION).\n', char(dbase.dates(h24b_i0)), h24b_rpk(h24b_i0), h24b_sd_rpk, h24b_sd_cit);
fprintf(fid, '  hoists (C2): AU_PIBAR_US / AU_S_BAR from financial_anchors.m (PILOT 4b) reproduced here to 1e-12; AU_TAU_CIT_GAP from fiscal_cit_history.m (7c-i), asserted in fiscal.m. This block runs at 7c-ii, AFTER prices.\n');
fprintf(fid, '  NOT carried: cg_k (row 2.4c, constructible from AU_RP_K); the credit chain wacc/i_LB_firms/i_BBB (CLOSED ruling R-B3).\n');
fprintf(fid, '\nestimated (dyn_ols):\n');
for nm = {'au_rkb_i10y','au_rkb_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
% ⭑ P67E PRECONDITION (driver §3.2): the SIGNIFICANCE of the rate leg, printed for the first
% time. Whether au_rkb_i10y's long-run gain may be trimmed toward production's WACC weight is
% decided by "never impose a stylised fact against a SIGNIFICANT estimate", and until now this
% block reported the point estimate with no standard error, so that rule could not be applied.
fprintf(fid, '\n=== P67E PRECONDITION: THE SIGNIFICANCE OF THE RATE LEG (driver §3.2) ====\n');
if isempty(RKB_T)
    fprintf(fid, '  ⛔ oo_.ols.AU_RKB_GAP standard errors UNAVAILABLE — stated, not assumed.\n');
else
    SIGTAG = {'NOT significant at |t| >= 2', 'SIGNIFICANT at |t| >= 2'};
    for q = 1:numel(RKB_T)
        fprintf(fid, '  %-14s = %+.10f   se %.6f   t %+8.2f   %s\n', RKB_T(q).name, RKB_T(q).beta, ...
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
    fprintf(fid, '    cost carries a CASH-RATE leg at %.6f that the auspac''s AU_RKB_GAP DOES NOT HAVE\n', wcash);
    fprintf(fid, '    AT ALL. The auspac''s single 10y leg is therefore proxying BOTH, and a long-run\n');
    fprintf(fid, '    gain ABOVE %.5f is what an estimated single-rate proxy SHOULD produce. Trimming\n', wlong);
    fprintf(fid, '    it to %.5f without adding the cash leg would remove the whole cash-rate channel\n', wlong);
    fprintf(fid, '    from the user cost, not correct an overshoot. Stated here so the P67E branch\n');
    fprintf(fid, '    choice is made on the OBJECT and not on the ratio alone.\n');
end
fprintf(fid, '\ncomparators (WARNINGS, never walls — no gate flag is computed from these):\n');
fprintf(fid, '  the same term structure FITTED rather than imposed: %+.6f on i_gap_t, %+.6f on\n', ...
        ols_i10y(1), ols_i10y(2));
fprintf(fid, '  i_gap_{t-1}, against the imposed %+.6f / %+.6f. Divergence here is a statement\n', ...
        pval('au_i10y_i0'), pval('au_i10y_i1'));
fprintf(fid, '  about the term premium''s correlation with the policy path, not a defect.\n');
fprintf(fid, '  production alpha_s_uip = 0.0185 (on pv_i_uip, a DIFFERENT object — production''s\n');
fprintf(fid, '  UIP leg reads a PV of expected short rates, not a 10y gap; not comparable term\n');
fprintf(fid, '  by term, printed so the order of magnitude is visible)\n');
fprintf(fid, '  production rho_s = 0.775 vs the auspac''s au_s_rho above (same object class)\n');
fprintf(fid, '\n⚠ THE COMPARISON THIS SETS UP, stated before it was run: production''s pv_i is the PV\n');
fprintf(fid, 'of the BELIEF VAR''s expected short rate at a1_i = 0.93, far more persistent than the\n');
fprintf(fid, 'auspac''s realized AR(2) (L1+L2 = %.4f). The EH mapping is IDENTICAL in both; the\n', r1+r2);
fprintf(fid, 'perceived persistence is not. So the auspac''s long rate should move roughly a third of\n');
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
fprintf(fid, 'and the auspac carries the GAP, so the anchor CANCELS EXACTLY.\n');
for k = 1:size(h8map,1)
    fprintf(fid, '  %-18s = %+.16g   <- production %s\n', h8map{k,2}, pval(h8map{k,2}), h8map{k,1});
end
fprintf(fid, '  histories over %s: std(AU_S_LB_GAP) = %.4e, std(AU_S_BBB_GAP) = %.4e\n', ...
        h7_win, h8_slb_std, h8_sbb_std);
fprintf(fid, '⛔ BOTH ARE SINKS, AND THAT IS THE STEP''S PREMISE, MEASURED BEFORE BUILDING (trap 25):\n');
fprintf(fid, '   nothing in the auspac reads either, so this step cannot move one of the 136\n');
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
fprintf(fid_fc, '⚠ ALL FOUR ARE SINKS (trap 25, checked before building): nothing in the auspac reads\n');
fprintf(fid_fc, '  them, so this step cannot move TOTALGAP.\n');
fprintf(fid_fc, '⭐ CONTROLS. THREE must FAIL IF INERT: std AU_LEV_NFC_GAP %.4e, AU_I_COE_GAP %.4e,\n', h7_lev_std, h7_coe_std);
fprintf(fid_fc, '  AU_NFA_BAR %.4e — all > 0. ⭐⭐ AU_TP_GAP is the OPPOSITE assertion (std %.3e,\n', h7_nfa_std, h7_tp_std);
fprintf(fid_fc, '  must be ZERO) and the control is what established that: tp''s only two drivers\n');
fprintf(fid_fc, '  besides its own lag are BOTH DEAD ON HISTORY in the auspac — beta1_tp = 0 (Check\n');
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
     'AU_S_LB_GAP', 'AU_S_BBB_GAP', ...           % M6 S7I
     'AU_RP_K'}, false);                             % LADDER ROW 2.4b (RULE 15: the name is in the .mod AND here)

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('financial block: FX PORTED, user-cost estimated, cherrypicked\n');
type('financial_block_report.txt');
