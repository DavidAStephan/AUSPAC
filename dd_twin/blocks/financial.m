% dd-twin financial / FX block estimation (register §1.-74 Phase A). Runs with
% CWD = dd_twin/blocks/, AFTER the policy block (it reads its estimates). Cherrypicks
% to ../simulation/estimation/financial/ and re-saves dbase_updated.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));

% ⭑⭑⭑ M4 STEP C (B4). The FX lag state's history, set HERE because this block now owns its
% LIVE law and runs BEFORE every block that includes the shared belief core (run_pilot.m:131
% against 140+). belief_core_dbase.m's `need('AU_S_GAP_LAG')` then correctly SKIPS its own
% construction, so there is exactly ONE definition of the series rather than two that can drift.
% ⭑ policy.m:45 does the identical thing for the other core lag-state (AU_I_GAP_LAG); this is
% that line, copied, not a new idiom.
dbase.AU_S_GAP_LAG = dbase.AU_S_GAP.lag(1);

ok       = find(isfinite(dbase.AU_I10Y_GAP.data) & isfinite(dbase.AU_I_GAP.data) ...
              & isfinite(dbase.AU_S_GAP.data) & isfinite(dbase.AU_RKB_GAP.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

if isfolder(sprintf('%s/+financial', pwd())), rmdir('+financial', 's'); end
if isfolder(sprintf('%s/financial', pwd())), rmdir('financial', 's'); end

dynare('financial', 'nopreprocessoroutput', 'notime')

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
dyn_ols(dbase, {}, {'AU_S_GAP'},   {}, {{'au_s_rho', 'au_s_uip'}},       rangeOLS);
nat_s_rho = pval('au_s_rho'); nat_s_uip = pval('au_s_uip');

PJf   = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJf.param(find(strcmp({PJf.param.name}, nm), 1)).value;
% The unit bridges, written out rather than folded into a literal (two-class doctrine):
% production's s_gap is FRACTION and AU_S_GAP is PERCENT, so every coefficient takes x100;
% the commodity gap takes a SECOND x100 because the twin's is FRACTION where production's
% pcom_gap is PERCENT.
S_BRIDGE   = 100;                 % LHS fraction -> percent
PCOM_BRIDGE = 100;                % regressor percent -> fraction
% ⛔ alpha_s_uip is NOT in this struct, and that is the P65 §4 correction: production's
% `pv_i_uip` is a BELIEF-VAR PV over twelve belief states (au_pac.mod:2864), not the long
% rate — `i_10y_eh` (:2833) is the object the alpha_s_rlong leg reads. AU_I10Y_GAP is the
% twin's analogue of pv_i, so loading it for BOTH legs (pass 1) double-counted it and flipped
% the §11.1 ruled 10y sign. The UIP leg is P67's (UP-belief).
% ⛔ Only TWO of production's five FX legs are portable (rule P65 §5): alpha_s_pi and
% alpha_s_rlong multiply DIFFERENTIALS whose foreign half the twin does not carry, and
% alpha_s_uip multiplies a belief-VAR PV. Pass 2 priced the mistake at t = -3.34.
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
% THE VALUE IS NOT INVENTED — it is the twin's OWN P64-shipped estimate, which WAS identified
% before the ToT leg entered this equation. Read from the preserved P64 twin object, never typed.
P64OBJ = fullfile('..', '..', 'research', 'dd_twin_irf_replication_2026-08-24', 'p64_step', ...
                  'twin_model_object_p64.json');
assert(isfile(P64OBJ), 'financial: the P64 twin object is missing — au_s_uip''s calibration source');
PJ64 = jsondecode(fileread(P64OBJ));
uip_cal = PJ64.param(find(strcmp({PJ64.param.name}, 'au_s_uip'), 1)).value;
assert(uip_cal > 0, 'financial: the P64 au_s_uip calibration source is not positive');
set_param_value('au_s_uip', uip_cal);
assert(pval('au_s_uip') > 0, 'financial: au_s_uip must be positive — AU_S_GAP < 0 is an appreciation');

dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeOLS);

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
% (production -1 on impact, the twin -(1-ar) rising to -1): the AR is the twin's reduced
% form for wacc's own persistence, which production carries structurally. DISCLOSED.
set_param_value('au_rkb_fisher', 1 - pval('au_rkb_ar_L1'));
assert(abs(pval('au_rkb_fisher')/(1 - pval('au_rkb_ar_L1')) - 1) < 1e-12, ...
       'P67D: the Fisher long-run gain is not 1');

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
fprintf(fid, 'dd-twin financial / FX — term structure (EH identity), exchange rate, user cost\n');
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
fprintf(fid, '     The value is the twin''s OWN P64-shipped estimate (%+.6f), identified BEFORE the\n', uip_cal);
fprintf(fid, '     ToT leg entered — read from p64_step/twin_model_object_p64.json, never typed.\n');
fprintf(fid, '     ⚠ "Never impose against a SIGNIFICANT estimate" does NOT bind here: |t| = %.2f.\n', abs(uip_t));
fprintf(fid, '                              coefficients. production alpha_s_uip = %+.6f multiplies pv_i_uip,\n', pprod('alpha_s_uip'));
fprintf(fid, '                              a BELIEF-VAR PV over twelve belief states (au_pac.mod:2864), NOT the\n');
fprintf(fid, '                              long rate. AU_I10Y_GAP is the twin''s analogue of pv_i and is the\n');
fprintf(fid, '                              alpha_s_rlong leg''s object; loading it for BOTH (P65 pass 1) flipped\n');
fprintf(fid, '                              the §11.1 ruled 10y sign. The real leg is P67''s (UP-belief). S-3.\n');

fprintf(fid, '  %-16s = %+.10f   <- beta_s_tot    x100 x100 on (AU_PCOM_L - AU_PCOM_BAR)\n', 'au_s_tot', pval('au_s_tot'));
fprintf(fid, '  ⛔ NOT PORTED, and each object is NAMED (rule P65 §5):\n');
fprintf(fid, '     alpha_s_pi    %+.6f  multiplies (pi_au_gap - pi_us_gap), a DIFFERENTIAL\n', pprod('alpha_s_pi'));
fprintf(fid, '     alpha_s_rlong %+.6f  multiplies the AU MINUS US real long rate, a DIFFERENTIAL\n', pprod('alpha_s_rlong'));
fprintf(fid, '     alpha_s_uip   %+.6f  multiplies pv_i_uip, a BELIEF-VAR PV (au_pac.mod:2864) — P67\n', pprod('alpha_s_uip'));
fprintf(fid, '     alpha_s_nfa   %+.6f  multiplies an NFA stock the twin has no series for\n', pprod('alpha_s_nfa'));
fprintf(fid, '     ⭑ MEASURED COST of imposing a DIFFERENTIAL''s coefficient on one half: with\n');
fprintf(fid, '       alpha_s_rlong imposed on the AU half alone, the free contemporaneous rate\n');
fprintf(fid, '       coefficient is driven to -2.7396 at t = -3.34 — the data REJECTS it, and the\n');
fprintf(fid, '       register forbids imposing a stylised fact against a significant estimate.\n');
fprintf(fid, '     ⛔ SCOPE: UP-financial cannot be closed by coefficient porting at all until the\n');
fprintf(fid, '       twin carries a FOREIGN BLOCK (pi_us_gap, a US real long rate). Its residual\n');
fprintf(fid, '       count is a FLOOR, not a debt P65 was ever going to pay.\n');
fprintf(fid, '  PORT LANDED (live values equal production''s x the stated bridge to 1e-12) : %s\n', string(port_s_ok));
fprintf(fid, '  NATIVE FIT — comparator only, re-derived this cycle (no "="):\n');
fprintf(fid, '    au_s_rho native %+.6f  ported %+.6f\n', nat_s_rho, pval('au_s_rho'));
fprintf(fid, '    au_s_uip JOINT native fit (with the native rho) %+.6f ; re-fitted against the\n', nat_s_uip);
fprintf(fid, '      ported coefficients %+.6f — the shipped value (a split pair would be R1 §3)\n', pval('au_s_uip'));
fprintf(fid, '  NOT PORTED, S-3: alpha_s_nfa %+.6f (the twin carries no NFA stock).\n', pprod('alpha_s_nfa'));
fprintf(fid, '  ABSENT, all FOREIGN and disclosed (the ledger''s ex PD-8 row, unchanged): pi_us_gap,\n');
fprintf(fid, '  the US real-long leg (ibar_us/ustp_gap/pi_us), cp_gap/i_ss/tp_ss. The twin''s legs are\n');
fprintf(fid, '  the DOMESTIC halves of production''s differentials.\n');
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
    fprintf(fid, '    twin / production long-rate weight = %.4fx\n', lrg/wlong);
    fprintf(fid, '  ⚠⚠ AND THE COMPARISON IS NOT LIKE-FOR-LIKE, WHICH IS THE POINT: production''s user\n');
    fprintf(fid, '    cost carries a CASH-RATE leg at %.6f that the twin''s AU_RKB_GAP DOES NOT HAVE\n', wcash);
    fprintf(fid, '    AT ALL. The twin''s single 10y leg is therefore proxying BOTH, and a long-run\n');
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
fprintf(fid, '  production rho_s = 0.775 vs the twin''s au_s_rho above (same object class)\n');
fprintf(fid, '\n⚠ THE COMPARISON THIS SETS UP, stated before it was run: production''s pv_i is the PV\n');
fprintf(fid, 'of the BELIEF VAR''s expected short rate at a1_i = 0.93, far more persistent than the\n');
fprintf(fid, 'twin''s realized AR(2) (L1+L2 = %.4f). The EH mapping is IDENTICAL in both; the\n', r1+r2);
fprintf(fid, 'perceived persistence is not. So the twin''s long rate should move roughly a third of\n');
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
fprintf(fid, '\nFINANCIAL BLOCK: PORTED\n');
fclose(fid);

cherrypick('financial', fullfile('..', 'simulation', 'estimation', 'financial'), ...
    {'AU_I10Y_GAP', 'AU_S_GAP', 'AU_S_GAP_LAG', 'AU_RKB_GAP'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('financial block: FX PORTED, user-cost estimated, cherrypicked\n');
type('financial_block_report.txt');
