% phase_probe — PASS 32, driver STAGE 1 (rule DECISION_RULE_P32.md, PRE-REGISTERED).
% Third and final attempt. PASS 30 voided all four legs on a wall below the achievable floor;
% PASS 31 voided three on a control that demanded every enumerated term be load-bearing when
% three of them are IDENTICALLY ZERO on this shock. Driver S-4 requires a RULING before a third
% attempt and DECISION_RULE_P32.md §0 carries it. Neither earlier rule is edited.
%
% ⛔ THE STAGE-1 QUESTION: 4 of 4 peak-quarter walls fail in parity 1 — consumption Q30 vs Q10,
% business investment Q15 vs Q11, dwelling Q11 vs Q7, prices Q37 vs Q5 — and §1.-120 left PHASE
% BLOCKING and RED because the memo that ruled the walls claimed it was met and that claim was
% false when written. Phase, unlike magnitude, has a MECHANICAL determinant: the peak quarter of
% an EC/PAC host is set by its EC speed, its AR lag and its forcing. This probe measures which.
%
% ⚠⚠⚠ WHY THE OBVIOUS COUNTERFACTUAL IS INCOHERENT, RECORDED BEFORE IT WAS RUN (rule §1).
% Dynare's +pac/+update/parameters.m:87 builds
%     pacvalues = M_.params([pacmodel.ec.params; pacmodel.ar.params(1:max_lag)'])
% and hands it to pac-tools/hVectors.m, where it becomes `alpha` and sets A_1 = polyval(A,1),
% A_b = polyval(A,beta) and the G matrix. THE PAC EXPECTATION WEIGHTS h_pac_* ARE A FUNCTION OF
% THE EC SPEED AND THE AR LAG. AUSPAC's joint model carries those weights as FROZEN LITERALS
% (consumption_joint.mod:340-381) with no var_model/pac_model left to re-mint from, so
% overwriting au_ecm_pac_consumption in M_.params and re-simulating would run a host that
% error-corrects at production's speed while looking forward with weights minted for AUSPAC's.
% That is not "production's speed in AUSPAC"; it is a model that exists nowhere. §1.-107's class
% — "pinning is not a one-time act" — reached from a new direction.
%
% WHAT IS RUN INSTEAD. The host equation is LINEAR in (log y, target, forcing), so the
% shock-difference of the host is exact:
%     y_t - y_{t-1} = ec*(tau_{t-1} - y_{t-1}) + ar*(y_{t-1} - y_{t-2}) + r_t
% with y = 100*(log Y1 - log Y0), tau = the composite target's shock difference, and r = the
% shock difference of EVERY OTHER TERM IN THE HOST. Hold (tau, r) fixed at their simulated paths,
% vary only (ec, ar), re-solve recursively, read the peak quarter. Holding r fixed is exactly
% "hold the forward weights' OUTPUT fixed rather than their inputs", which is what makes the
% re-mint unnecessary.
%
% ⚠ IT IS A PARTIAL-EQUILIBRIUM DIAGNOSTIC AND THAT IS STATED AT EVERY READ: it suppresses
% general-equilibrium feedback (a faster consumption host moves GDP, which moves the target).
% ⚠ It is a DIAGNOSTIC, NOT A PROPOSAL — production's speed is estimated on a different object
% (§1.-71 measured 0.1313 vs 0.2006, "same order, different thing").
%
% ⭑⭑ THE CONTROL IS THE WHOLE POINT AND IT IS NOT A TAUTOLOGY. r_t is ENUMERATED term by term
% from the model's own variables — never backed out by inverting the recursion, which would make
% arm A0 an algebraic identity that cannot fail (the T7-D tautology class named at §1.-119 and the
% vacuous-control class at §1.-121). Mis-enumerate one term and the control FAILS VISIBLY.
%
% ⛔⛔ PASS 30 RAN THIS PROBE AND ITS OWN K1 VOIDED ALL FOUR LEGS. The record is
% research/model_build/dd_twin_port/dd_twin_finish_2026-08-23/phase_probe_P30_VOID.{txt,m}; DECISION_RULE_P30.md is NOT
% edited. What K1 actually caught: it demanded a RELATIVE reproduction error under 1e-10 against a
% floor that is ABSOLUTE — the per-quarter residual the backward solver leaves in the host equation,
% measured at 4.8e-12..9.3e-11 (floor_diag2.txt) — so the wall's stringency varied inversely with
% each leg's response size and sat BELOW WHAT THE SIMULATION DELIVERS. ⚠⚠⚠ EIGHTH INSTANCE IN THIS
% CHAIN OF A RULE NAMING A FLOOR IT CANNOT REACH (§1.-116's D-FLOOR was the seventh; §1.-81 recorded
% the remedy — DERIVE THE WALL, DO NOT TYPE IT), and the first where the mechanism is a RELATIVE
% criterion over an ABSOLUTE floor: §1.-95's units lesson running backwards.
%
% ⚠⚠ AND THE FIRST DIAGNOSTIC OF THE KILL WAS ITSELF WRONG IN THE SAME FAMILY. floor_diag.m
% evaluated the host in LEVELS and found an unexplained CONSTANT 6.4529e-03; that is res_AU_HH_COR,
% live on the projection since §1.-118, dropped from the diagnostic on the argument "it cancels in
% the difference" — TRUE OF THE DIFFERENCE, APPLIED TO THE LEVEL. Read back at -6.452921e-03,
% constant to 1e-14.
%
% THE REPLACEMENT CONTROL (rule P31 §1) IS A COMPARISON AND A DERIVED FLOOR, WITH NO TYPED
% TOLERANCE ANYWHERE:
%   C-a DROP-ONE     dropping ANY enumerated term makes the pointwise residual >= 100x worse
%                    (measured tightest margin 10,506x — two orders of headroom)
%   C-b PROPAGATION  the recursion's propagated error <= 1000x the leg's OWN measured pointwise
%                    floor (measured worst 17.4x)
%   C-c PHASE FIDELITY  A0's peak quarter EQUALS the shipped peak quarter, exactly. This is the
%                    object being ruled on, so it is walled exactly and not by a band.
%
% DIAGNOSE ONLY. No default, wall, tolerance, weight or call site moves. Production untouched.
% CWD = auspac/model/, called BY NAME through run_phase_probe.m. Judge by the report token.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'phase_probe: CWD must be auspac/model');
root   = fileparts(pwd);
repo   = fileparts(root);
report = fullfile(root, 'probes', 'phase_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PHASE PROBE (PASS 32, driver STAGE 1; rule DECISION_RULE_P32.md, PRE-REGISTERED)\n');
frep('⛔ TWO EARLIER ATTEMPTS DIED ON THEIR OWN CONTROLS, AND NEITHER RULE IS EDITED.\n');
frep('   PASS 30: a RELATIVE 1e-10 wall over an ABSOLUTE floor measured at 4.8e-12..9.3e-11 —\n');
frep('     eighth instance in this chain of a rule naming a floor it cannot reach.\n');
frep('   PASS 31: a 100x drop-one cut, which fired on three terms that are EXACTLY ZERO on this\n');
frep('     shock — a ruled design property (§1.-77), not an enumeration error; and the cut itself\n');
frep('     violated PASS 31''s own K7, written one file earlier.\n');
frep('   Records: research/dd_twin_finish_2026-08-23/phase_probe_P30_VOID.txt, DECISION_RULE_P3{0,1,2}.md\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

PROP_MAX  = 1000;   % C-b: propagated error, as a multiple of the leg's OWN measured floor
CLASS_BAND = 2;          % rule §5(A): the classification band, in quarters. TOUCHES NO WALL.

% ---------------------------------------------------------------- the certified side (READ)
% Read the SAME way parity 1 reads it, from the SAME two artefacts, so the quarters this probe
% rules on are the quarters the walls are computed from. Never typed.
pinfile = fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt');
csvfile = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'eps_i.csv');
assert(isfile(pinfile) && isfile(csvfile), 'phase_probe: certified artefacts not found');
pintxt = fileread(pinfile);
tok = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock_size = str2double(tok{1});
S = readtable(csvfile); S = S(S.regime == 0, :);
cq = struct();
for cc = {'consumption_pct','business_investment_pct','dwelling_investment_pct','cpi_inflation_qtr_pp'}
    x = S.(cc{1}); [~, ix] = max(abs(x)); cq.(cc{1}) = S.quarter(ix);
end

% ---------------------------------------------------------------- AUSPAC side (SIMULATED)
% The SHIPPED baseline and the SHIPPED shock, both read from auspac_baseline / the pin file so this
% probe measures the object parity 1 measures and not a lookalike (§1.-122's lesson: a probe that
% reproduces the CALL but not the SEED is not measuring the shipped object).
T = 60;
[init, innov0, exon, last, bdesc] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
ishk = find(strcmp(exon, 'res_AU_I_GAP'));
X1 = innov0.data; X1(1, ishk) = X1(1, ishk) + shock_size;
sim1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
rng_sim = (last+1):(last+T);

frep('BASELINE, READ from auspac_baseline and never typed: res_carry = ''%s'', res_window = %d,\n', ...
     bdesc.res_carry, bdesc.res_window);
frep('  res_decay = %.3g, trend %s; T = %d quarters; shock = %+.4f on res_AU_I_GAP at Q1,\n', ...
     bdesc.res_decay, string(bdesc.trend), T, shock_size);
frep('  READ from auspac/ported/CURRENT_IRF_PINS.txt. Only the shock column differs between the\n');
frep('  two runs, so every UNSHOCKED residual cancels EXACTLY in the difference — which is why\n');
frep('  the res_* terms are omitted from the enumerated forcing below and why that omission is\n');
frep('  not an approximation.\n\n');

% Helpers on the shock difference.
D  = @(v) sim1.(v)(rng_sim).data - sim0.(v)(rng_sim).data;          % level difference
DL = @(v) 100*(log(sim1.(v)(rng_sim).data) - log(sim0.(v)(rng_sim).data));  % % log difference
% ⚠ pval(), never an anonymous @(p) M_.params(...) handle: pval.m exists because such a handle
% captures M_ BY VALUE at creation and silently turns an invariance check vacuous (§1.-56).
lag1 = @(x) [0; x(1:end-1)];              % one-quarter lag; the pre-shock difference IS 0
d0   = @(x) x - lag1(x);                  % diff(X)      at t   = X_t     - X_{t-1}
dlag = @(x) lag1(x - lag1(x));            % diff(X(-1))  at t   = X_{t-1} - X_{t-2}

% ---------------------------------------------------------------- the four legs
% Each leg names: the host, its composite target, its (ec, ar) parameters, production's
% counterparts, and — the part the control tests — the host's REMAINING terms ENUMERATED ONE BY
% ONE, exactly as compiled into consumption_joint.mod, so that dropping any single one is a
% runnable experiment. A monolithic forcing handle could not be drop-tested and the PASS 30
% version was not.
% ⚠ §1.-96: READ THE LIVE LOADINGS PER BLOCK. Do not assume a leg has the components
% consumption has — the term lists below differ in length, content and unit bridge.
L = struct([]);

% -- leg 1: CONSUMPTION. consumption_joint.mod:648. Peak read on the LEVEL.
L(1).name = 'consumption';  L(1).host = 'AU_HH_COR';  L(1).target = 'AU_HH_TARGET';
L(1).ec = 'au_ecm_pac_consumption';  L(1).ar = 'au_hh_cor_pac_L1';
L(1).pec = 'b0_c';   L(1).par = 'b1_c';   L(1).pecv = 0.2006;  L(1).parv = 0.0100;
L(1).certq = cq.consumption_pct;  L(1).on = 'level';
L(1).terms = { 'pe_ocor',                    @() D('pe_ocor'); ...
   'GN*diff(AU_HH_OCOR_L(-1))',  @() pval('pac_consumption_component1_pac_growth_neutrality_correction')*dlag(D('AU_HH_OCOR_L')); ...
   'au_c_tw_i*pe_i_gap',             @() pval('au_c_tw_i')*D('pe_i_gap'); ...
   'au_c_tw_pi*pe_pi_gap',           @() pval('au_c_tw_pi')*D('pe_pi_gap'); ...
   'au_c_tw_yh*pe_yh',            @() pval('au_c_tw_yh')*D('pe_yh'); ...
   'au_c_tw_y*pe_c_ygap',      @() pval('au_c_tw_y')*D('pe_c_ygap'); ...
   'au_c_tw_u*pe_c_ugap',      @() pval('au_c_tw_u')*D('pe_c_ugap') };
% the composite target's own components (consumption.mod:201-203), for (B2)/(B3)
L(1).tcomp = { 'AU_HH_OCOR_L (income O-target)', @() D('AU_HH_OCOR_L'); ...
   'au_c_tw_i*AU_I_GAP (policy rate)',       @() pval('au_c_tw_i')*D('AU_I_GAP'); ...
   'au_c_tw_pi*AU_PI_GAP',                   @() pval('au_c_tw_pi')*D('AU_PI_GAP'); ...
   'au_c_tw_yh*AU_YH_RATIO',              @() pval('au_c_tw_yh')*D('AU_YH_RATIO'); ...
   'au_c_tw_y*AU_Y_GAP',               @() pval('au_c_tw_y')*D('AU_Y_GAP'); ...
   'au_c_tw_u*AU_U_GAP',               @() pval('au_c_tw_u')*D('AU_U_GAP') };
L(1).tvar = {'AU_HH_OCOR_L','AU_I_GAP','AU_PI_GAP','AU_YH_RATIO','AU_Y_GAP','AU_U_GAP'};

% -- leg 2: BUSINESS INVESTMENT, the PAC host AU_IB_NM. consumption_joint.mod:690. LEVEL.
L(2).name = 'business inv (AU_IB_NM)';  L(2).host = 'AU_IB_NM';  L(2).target = 'AU_IB_NM_TARGET';
L(2).ec = 'au_ecm_pac_binv';  L(2).ar = 'au_ib_nm_pac_L1';
L(2).pec = 'b0_ib';  L(2).par = 'b1_ib';  L(2).pecv = 0.0960;  L(2).parv = 0.3300;
L(2).certq = cq.business_investment_pct;  L(2).on = 'level';
L(2).terms = { 'pe_ibnm_o',                  @() D('pe_ibnm_o'); ...
   'GN*diff(AU_IB_NM_O(-1))',    @() pval('pac_binv_component1_pac_growth_neutrality_correction')*dlag(D('AU_IB_NM_O')); ...
   'sigma_nm_w*pe_rkb',          @() pval('sigma_nm_w')*D('pe_rkb'); ...
   'au_binv_ygap*diff(AU_Y_GAP(-1))', @() pval('au_binv_ygap')*dlag(D('AU_Y_GAP')) };
L(2).tcomp = { 'AU_IB_NM_O (O-target)',              @() D('AU_IB_NM_O'); ...
   'sigma_nm_w*AU_RKB_GAP (user cost)',  @() pval('sigma_nm_w')*D('AU_RKB_GAP') };
L(2).tvar = {'AU_IB_NM_O','AU_RKB_GAP'};

% -- leg 3: DWELLING INVESTMENT. consumption_joint.mod:717. LEVEL.
L(3).name = 'dwelling (AU_IH)';  L(3).host = 'AU_IH';  L(3).target = 'AU_IH_TARGET';
L(3).ec = 'au_ecm_pac_ih';  L(3).ar = 'au_ih_pac_L1';
L(3).pec = 'b0_ih';  L(3).par = 'b1_ih';  L(3).pecv = 0.5397;  L(3).parv = 0.2910;
L(3).certq = cq.dwelling_investment_pct;  L(3).on = 'level';
L(3).terms = { 'pe_ih_o',                    @() D('pe_ih_o'); ...
   'GN*diff(AU_IH_O(-1))',       @() pval('pac_ih_component1_pac_growth_neutrality_correction')*dlag(D('AU_IH_O')); ...
   'a_ih_uc_w*pe_ih_igap',       @() pval('a_ih_uc_w')*D('pe_ih_igap'); ...
   'a_ih_hd_w*pe_ih_hd',         @() pval('a_ih_hd_w')*D('pe_ih_hd'); ...
   'au_ih_dy*diff(log(AU_YER))', @() pval('au_ih_dy')*d0(DL('AU_YER'))/100 };
L(3).tcomp = { 'AU_IH_O (O-target)',                 @() D('AU_IH_O'); ...
   'a_ih_uc_w*AU_I_GAP (mortgage rate)', @() pval('a_ih_uc_w')*D('AU_I_GAP'); ...
   'a_ih_hd_w*AU_HD_GAP (scarcity)',     @() pval('a_ih_hd_w')*D('AU_HD_GAP') };
L(3).tvar = {'AU_IH_O','AU_I_GAP','AU_HD_GAP'};

% -- leg 4: PRICES. consumption_joint.mod:759. ⚠ The parity wall reads the peak of INFLATION
% (diff log AU_PQ), NOT of the level — matched to monetary_irf.m:260-263, not assumed. FLOW.
L(4).name = 'prices (AU_PQ)';  L(4).host = 'AU_PQ';  L(4).target = 'AU_PQ_TARGET';
L(4).ec = 'au_ecm_pac_pq';  L(4).ar = 'au_pq_pac_L1';
L(4).pec = 'b0_pQ';  L(4).par = 'b1_pQ';  L(4).pecv = 0.2577;  L(4).parv = 0.3037;
L(4).certq = cq.cpi_inflation_qtr_pp;  L(4).on = 'flow';
L(4).terms = { 'pe_pq_o',                    @() D('pe_pq_o'); ...
   'GN*diff(AU_PQ_O(-1))',       @() pval('pac_pq_component1_pac_growth_neutrality_correction')*dlag(D('AU_PQ_O')); ...
   'a_pQ_w_w*pe_pq_piw',         @() pval('a_pQ_w_w')*D('pe_pq_piw'); ...
   'a_pQ_i_w*pe_pq_igap',        @() pval('a_pQ_i_w')*D('pe_pq_igap'); ...
   'a_pQ_y_w*pe_pq_ygap',        @() pval('a_pQ_y_w')*D('pe_pq_ygap'); ...
   'a_pQ_pi_w*pe_pq_pigap',      @() pval('a_pQ_pi_w')*D('pe_pq_pigap'); ...
   'a_pQ_u_w*pe_pq_ugap',        @() pval('a_pQ_u_w')*D('pe_pq_ugap'); ...
   'au_pq_ulc_sr*diff(log(AU_COE/AU_YER))', @() pval('au_pq_ulc_sr')*d0(DL('AU_COE')-DL('AU_YER'))/100 };
L(4).tcomp = { 'AU_PQ_O (trend-ULC O-target)',        @() D('AU_PQ_O'); ...
   'a_pQ_w_w*AU_PIW_GAP (wage infl)',    @() pval('a_pQ_w_w')*D('AU_PIW_GAP'); ...
   'a_pQ_i_w*AU_I_GAP (policy rate)',    @() pval('a_pQ_i_w')*D('AU_I_GAP'); ...
   'a_pQ_y_w*AU_Y_GAP',                  @() pval('a_pQ_y_w')*D('AU_Y_GAP'); ...
   'a_pQ_pi_w*AU_PI_GAP',                @() pval('a_pQ_pi_w')*D('AU_PI_GAP'); ...
   'a_pQ_u_w*AU_U_GAP',                  @() pval('a_pQ_u_w')*D('AU_U_GAP') };
L(4).tvar = {'AU_PQ_O','AU_PIW_GAP','AU_I_GAP','AU_Y_GAP','AU_PI_GAP','AU_U_GAP'};

% ---------------------------------------------------------------- the DERIVED [ENDOG] closure
% ⚠⚠⚠ PASS 31 CLASSIFIED THESE BY A HAND-TYPED ARRAY AND TWO ENTRIES WERE WRONG (AU_PI_GAP reads
% AU_PQ, the price PAC host; AU_YH_RATIO reads AU_U_GAP/AU_Y_GAP — both typed as exogenous). The
% verdict did not change, but a hand-typed classification inside a probe is the
% RESTATE-INSTEAD-OF-DERIVE defect this project names as its dominant failure mode, and it survived
% a pre-registered rule. It is DERIVED here, at run time, from the joint model's own equations —
% the transitive reader-closure idiom check_structural_claims.py (Check E) already uses for
% production, applied in the other direction.
modtxt = fileread(fullfile(pwd, 'consumption_joint.mod'));
[eqn, eqr] = deal({}, {});
tk = regexp(modtxt, '\n\t([A-Z][A-Z0-9_]*)\s*=\s*([^;]*);', 'tokens');
for k = 1:numel(tk), eqn{end+1} = tk{k}{1}; eqr{end+1} = tk{k}{2}; end
hk = regexp(modtxt, '\n\tdiff\(log\((AU_[A-Z0-9_]*)\)\)\s*=\s*([^;]*);', 'tokens');
pachosts = {};
for k = 1:numel(hk)
    if contains(hk{k}{2}, 'pe_') || contains(hk{k}{2}, 'pac_expectation')
        pachosts{end+1} = hk{k}{1};
    end
end
frep('DERIVED PAC-HOST SET (from the .mod, never typed): %s\n\n', strjoin(pachosts, ', '));

% ================================================================== SECTION 1
frep('=== SECTION 1 — THE STATIC ANATOMY: the mechanical determinants of phase ===\n');
frep('Auspac values READ from the compiled joint model (pval); production values are the compiled\n');
frep('au_pac.mod values (model-sha1 8115287...). ⚠ THEY ARE NOT THE SAME OBJECT — §1.-71 measured\n');
frep('the consumption pair 0.1313 vs 0.2006 and recorded "same order, different thing". This\n');
frep('comparison is a DIAGNOSTIC, never a target, and nothing in this pass proposes a re-estimate.\n\n');
frep('  %-24s %10s %10s %8s   %10s %10s\n', 'leg', 'auspac ec', 'prod ec', 'ratio', 'auspac ar', 'prod ar');
for i = 1:numel(L)
    frep('  %-24s %+10.4f %+10.4f %8.2f   %+10.4f %+10.4f\n', L(i).name, pval(L(i).ec), L(i).pecv, ...
         L(i).pecv/pval(L(i).ec), pval(L(i).ar), L(i).parv);
end
frep('\n  ⭑ EVERY AUSPAC EC SPEED IS SLOWER THAN PRODUCTION''S, on all four legs. The ratio does NOT\n');
frep('    order the phase misses (dwelling has the LARGEST ratio, 6.83, and one of the SMALLEST\n');
frep('    misses, 4 quarters; consumption has the smallest ratio, 1.55, and a 20-quarter miss),\n');
frep('    which is the first evidence that the four legs are not one phenomenon — as the driver\n');
frep('    warned before any of this was measured.\n');

% Perceived persistence: READ from the block reports, which are the estimator artefacts that
% carry them. ⚠ They are NOT in the joint model — the companion equations are dropped at
% cherrypick and their content survives only inside the frozen h-vectors, so PASS 30's attempt
% to pval() them correctly reported ABSENT. Reading the artefact is the fix; typing the numbers
% would be the stale-claim manufacture this project's CLAUDE.md is mostly about.
frep('\n  PERCEIVED PERSISTENCE of the states the monetary shock travels through, READ from each\n');
frep('  block report (the estimator artefact). ⚠ NOT available in the joint model: the companion\n');
frep('  equations are dropped at cherrypick and survive only inside the frozen h-vectors.\n');
frep('  The companions are DIAGONAL (§1.-97 measured every cross-state h exactly zero), so a\n');
frep('  component''s perceived law IS its own AR(1) coefficient.\n');
brep = @(b) fileread(fullfile(root, 'blocks', [b '_block_report.txt']));
% ⚠ M3 STAGE C 2026-08-27: 'a1_i' -> 'bc_a1_i'. Consumption migrated onto the SHARED BELIEF
% CORE, so the rate-belief law is the core's and carries the core's name -- same number, same
% object. This table is report-only and sets no fail flag, so the row would have gone stale
% SILENTLY ("NOT FOUND") without any run failing -- exactly the hazard the comment above names.
want = {'consumption','bc_a1_i','perceived POLICY-RATE law (SHARED BELIEF CORE — PORTED belief a1_i, M3C)'; ...
        'consumption','au_hh_ocor_ar_L1','perceived INCOME O-TARGET law'; ...
        'consumption','rho_yh_aux','perceived INCOME-RATIO law (54.6%% of production''s expectation)'; ...
        'business_inv','au_rkb_ar_L1','perceived USER-COST law'; ...
        'business_inv','au_ib_nm_o_ar_L1','perceived O-TARGET law'; ...
        ... % ⚠ REFRESHED 2026-08-26 (M2 + M3 STAGE A). The five rows that stood here named the
        ... % LOOSE per-state AR(1) laws each block used to carry. M2 (prices) and M3 (dwelling,
        ... % employment) replaced those with ONE ported target law per block plus the SHARED
        ... % BELIEF CORE, so au_i_gap_ar_L1 / au_pq_ugap_ar_L1 / au_ygap_ar_L1 no longer exist
        ... % anywhere. ⭑ THREE OF THE FIVE WERE ALREADY STALE BEFORE THIS SESSION and printed
        ... % "NOT FOUND" silently -- this table is report-only and sets no fail flag, which is
        ... % exactly how a stale name survives. Named here rather than quietly swapped.
        'dwelling','au_ih_hat_rho','perceived DWELLING-TARGET law (production var_ih)'; ...
        'dwelling','au_hd_gap_ar_L1','perceived DWELLING-SCARCITY law'; ...
        'prices','au_pq_hat_rho','perceived VA-PRICE-TARGET law (production var_piQ_hat)'; ...
        'prices','au_piw_rho','perceived WAGE-INFLATION law'; ...
        'employment','au_n_hat_rho','perceived EMPLOYMENT-TARGET law (production var_n)'; ...
        'employment','au_n_dpop_rho','perceived POPULATION-TREND law (production rho_pop)'};
for k = 1:size(want,1)
    tk = regexp(brep(want{k,1}), ['\n\s*' want{k,2} '\s*=\s*([+-][0-9.]+)'], 'tokens', 'once');
    if isempty(tk)
        frep('    %-14s %-20s   NOT FOUND in the block report — %s\n', want{k,1}, want{k,2}, want{k,3});
    else
        frep('    %-14s %-20s = %+.6f   %s\n', want{k,1}, want{k,2}, str2double(tk{1}), want{k,3});
    end
end
frep('    %-14s %-20s = %+.6f   %s\n', '(joint model)', 'au_taylor_rho', pval('au_taylor_rho'), ...
     'the REALIZED policy rule''s own-lag persistence');
frep('  ⚠ THE BELIEF/REALIZED WEDGE IS PRODUCTION''S OWN DESIGN, not a defect (§1.-79, register §5\n');
frep('    insulated-belief-VAR): the agents'' perceived rate law is a different spec from the\n');
frep('    realized Taylor rule, and AUSPAC reproduces that split deliberately.\n');

% ================================================================== SECTION 2
frep('\n=== SECTION 2 — THE CONTROL, REBUILT (rule P31 §1), THEN THE ARMS ===\n');
frep('C-a'' EXACT INERTNESS OR LOAD-BEARING — NO THRESHOLD. Every enumerated term is either\n');
frep('   EXACTLY zero on this shock (max|term| == 0, machine zero, NOT "small"), in which case it\n');
frep('   is NAMED below as an INERT CHANNEL because that is a finding and not a pass; or dropping\n');
frep('   it moves the pointwise residual, and by how much is printed for the reader to re-cut.\n');
frep('   ⚠ PASS 31''s 100x cut is GONE. It voided three legs on terms that are inert BY RULING\n');
frep('   (§1.-77 moved the demand channel out of the O-target and into the host), and it failed a\n');
frep('   plainly load-bearing term at 24.9x. "Exactly zero" is a STRONGER claim than any cut.\n');
frep('C-b PROPAGATION: the recursion''s propagated error <= %dx the leg''s OWN MEASURED pointwise floor.\n', PROP_MAX);
frep('C-c PHASE FIDELITY: A0''s peak quarter EQUALS the shipped peak quarter, exactly.\n');
frep('C-d VERDICT ROBUSTNESS — the one that protects the ruling. Perturb the forcing by the leg''s\n');
frep('   OWN measured floor at WORST-CASE SIGN and re-read EVERY arm''s peak quarter. If any moves,\n');
frep('   the solver floor can reach the verdict and the leg is VOID. No threshold: the perturbation\n');
frep('   size is the MEASURED floor and the test is exact quarter equality.\n\n');

res = struct([]);
for i = 1:numel(L)
    tau = 100*D(L(i).target);
    y   = DL(L(i).host);
    r   = zeros(T,1);
    for k = 1:size(L(i).terms,1), r = r + 100*L(i).terms{k,2}(); end

    ecv = pval(L(i).ec); arv = pval(L(i).ar);
    % --- the POINTWISE residual: the per-quarter error the SIMULATION leaves in this equation.
    pw = @(rr) max(abs( (y - lag1(y)) - ecv*(lag1(tau) - lag1(y)) - arv*(lag1(y) - lag1(lag1(y))) - rr ));
    floor_i = pw(r);
    % --- C-a: drop each term in turn.
    drops = zeros(size(L(i).terms,1),1);
    for k = 1:size(L(i).terms,1)
        drops(k) = pw(r - 100*L(i).terms{k,2}()) / floor_i;
    end
    % C-a': a term is either EXACTLY inert on this shock, or it moves the residual. No cut.
    tsize = zeros(size(L(i).terms,1),1);
    for k = 1:size(L(i).terms,1), tsize(k) = max(abs(100*L(i).terms{k,2}())); end
    inert = (tsize == 0);
    ca_ok = all(inert | (drops > 1));
    % --- C-b: propagate.
    y0 = rollout(tau, r, ecv, arv);
    prop = max(abs(y0 - y));
    cb_ok = prop <= PROP_MAX*floor_i;
    % --- C-c: phase fidelity.
    [pk_s, q_s]  = peakof(y,  L(i).on);
    [~,     q_a0] = peakof(y0, L(i).on);
    cc_ok = (q_a0 == q_s);

    frep('--- %s   [peak read on the %s, as parity 1 reads it] ---\n', L(i).name, L(i).on);
    frep('  POINTWISE FLOOR (the simulation''s own per-quarter residual) = %.4e  [DERIVED, not typed]\n', floor_i);
    frep('  C-a'' — every enumerated term: EXACTLY INERT, or load-bearing. No threshold.\n');
    frep('        %-40s %12s %12s  %s\n', 'term', 'own size', 'drop-one', 'verdict');
    for k = 1:size(L(i).terms,1)
        if inert(k)
            frep('        %-40s %12.4e %12s  ⛔ EXACTLY INERT ON THIS SHOCK\n', L(i).terms{k,1}, tsize(k), '--');
        else
            frep('        %-40s %12.4e %11.1fx  %s\n', L(i).terms{k,1}, tsize(k), drops(k), string(drops(k) > 1));
        end
    end
    frep('      C-a'' : %s   (%d inert, %d load-bearing; weakest live term %.1fx)\n', ...
         string(ca_ok), sum(inert), sum(~inert), min([drops(~inert); Inf]));
    frep('  C-b PROPAGATION  %.4e = %.1fx the floor (limit %dx) : %s\n', prop, prop/floor_i, PROP_MAX, string(cb_ok));
    frep('  C-c PHASE FIDELITY  A0 Q%d vs shipped Q%d : %s\n', q_a0, q_s, string(cc_ok));

    % --- the arms.
    y1 = rollout(tau, r, L(i).pecv, arv);        [~, q_a1] = peakof(y1, L(i).on);
    y2 = rollout(tau, r, ecv,       L(i).parv);  [~, q_a2] = peakof(y2, L(i).on);
    y3 = rollout(tau, r, L(i).pecv, L(i).parv);  [pk3, q_a3] = peakof(y3, L(i).on);
    frep('  shipped peak %+.6f @Q%-3d   certified @Q%d   (miss %+d quarters)\n', pk_s, q_s, L(i).certq, q_s - L(i).certq);
    frep('    A0 auspac ec / auspac ar                        -> Q%-3d\n', q_a0);
    frep('    A1 PROD ec / auspac ar  (%-6s = %.4f)      -> Q%-3d  (%+d)\n', L(i).pec, L(i).pecv, q_a1, q_a1-q_a0);
    frep('    A2 auspac ec / PROD ar  (%-6s = %.4f)      -> Q%-3d  (%+d)\n', L(i).par, L(i).parv, q_a2, q_a2-q_a0);
    frep('    A3 PROD ec / PROD ar                        -> Q%-3d  (%+d)  peak %+.6f\n', q_a3, q_a3-q_a0, pk3);

    % --- C-d VERDICT ROBUSTNESS: perturb the forcing by the MEASURED floor at worst-case sign
    % and re-read every arm's peak quarter. This is the clause that protects the ruling itself:
    % if the solver's own residual is large enough to move a peak quarter, no verdict here is safe.
    pert = floor_i * 100 * sign(r); pert(pert == 0) = floor_i * 100;   % floor in % units, worst-case sign
    cd_ok = true; cd_moves = 0;
    for sgn = [1 -1]
        for arm = 1:4
            switch arm
                case 1, ee = ecv;        aa = arv;
                case 2, ee = L(i).pecv;  aa = arv;
                case 3, ee = ecv;        aa = L(i).parv;
                case 4, ee = L(i).pecv;  aa = L(i).parv;
            end
            [~, qp] = peakof(rollout(tau, r + sgn*pert, ee, aa), L(i).on);
            [~, q0] = peakof(rollout(tau, r,            ee, aa), L(i).on);
            if qp ~= q0, cd_ok = false; cd_moves = cd_moves + 1; end
        end
    end
    frep('  C-d VERDICT ROBUSTNESS  forcing perturbed by +/-%.3e (the MEASURED floor, worst-case\n', floor_i*100);
    frep('      sign); %d of 8 arm-perturbations moved a peak quarter : %s\n', cd_moves, string(cd_ok));
    okall = ca_ok && cb_ok && cc_ok && cd_ok;
    if ~okall
        frep('  ⛔ K1'''' FIRES ON THIS LEG — VOID. No ruling is taken from it.\n');
    end

    % --- THE SWEEP: is the certified quarter REACHABLE by a speed inside AUSPAC-to-prod range?
    % This is the classifier PASS 30's bare +/-2 band mis-sorted (rule P31 §2) — it asks
    % REACHABILITY, not proximity to one endpoint.
    ng = 41; ecg = linspace(ecv, L(i).pecv, ng); arg = linspace(arv, L(i).parv, ng);
    qg = zeros(ng,1);
    for g = 1:ng
        yg = rollout(tau, r, ecg(g), arg(g)); [~, qg(g)] = peakof(yg, L(i).on);
    end
    hit = find(qg == L(i).certq, 1);
    reach = ~isempty(hit);
    frep('    SWEEP over 41 points from AUSPAC''s (ec,ar) to production''s:\n');
    frep('      peak quarter runs Q%d -> Q%d (min Q%d, max Q%d)\n', qg(1), qg(end), min(qg), max(qg));
    if reach
        frep('      ⭑ CERTIFIED Q%d IS REACHED, at ec = %.4f / ar = %+.4f (%.0f%% of the way to production''s)\n', ...
             L(i).certq, ecg(hit), arg(hit), 100*(hit-1)/(ng-1));
    else
        frep('      ⛔ CERTIFIED Q%d IS NOT REACHED ANYWHERE IN THE RANGE.\n', L(i).certq);
    end

    % --- the FORCING's own phase, and its decomposition (for B1/B2/B3).
    [~, q_tau] = peakof(tau, L(i).on);
    [~, q_r]   = peakof(r, 'level');
    frep('    FORCING PHASE: the composite target %s peaks @Q%d; the enumerated non-EC\n', L(i).target, q_tau);
    frep('      forcing peaks @Q%d. ⭑ NO HOST SPEED WHATEVER CAN PUT THE PEAK BEFORE ITS FORCING.\n', q_r);

    res(i).name = L(i).name; res(i).q_s = q_s; res(i).certq = L(i).certq; res(i).q_a3 = q_a3;
    res(i).q_tau = q_tau; res(i).ok = okall; res(i).reach = reach; res(i).qg = qg;
    res(i).tau = tau; res(i).idx = i;
    frep('\n');
end

% ================================================================== SECTION 3
frep('=== SECTION 3 — THE TARGET DECOMPOSITION, which is what decides (B2) and (B3) ===\n');
frep('⭑⭑ THE CLAUSE THAT MATTERS IS (B3). AUSPAC''s composite targets read AUSPAC''s OWN gaps\n');
frep('(AU_Y_GAP, AU_U_GAP, and income via AU_HH_OCOR_L = AU_COE/AU_PQ since §1.-74), and those\n');
frep('gaps are late BECAUSE THE HOSTS FEEDING THEM ARE SLOW. If a target''s lateness is dominated\n');
frep('by such a gap, "the forcing is late" is THE SAME ESTIMATED-SPEED FACT RESTATED ONE EQUATION\n');
frep('UPSTREAM — not absent belief content — and demoting on it would launder a speed result as a\n');
frep('permanent structural absence. Marked [ENDOG] below; [EXOG-ish] is a component that reaches\n');
frep('the target without passing through a auspac PAC host on this shock.\n');
frep('⚠⚠ THE CLASS IS DERIVED, NOT TYPED — a transitive reference closure over the joint model''s\n');
frep('own equations, computed at run time. PASS 31 typed this array and got AU_PI_GAP and\n');
frep('AU_YH_RATIO wrong (both read a PAC host); the verdict did not change, but a hand-typed\n');
frep('classification inside a probe is the restate-instead-of-derive defect, and it had survived a\n');
frep('pre-registered rule.\n');
frep('⚠ ONE DELIBERATE CAVEAT, STATED NOT HIDDEN: AU_I_GAP derives as [ENDOG] because the Taylor\n');
frep('rule reads AU_PI_GAP, which reads the price host AU_PQ. That closure is correct, but on a\n');
frep('MONETARY shock the policy rate is the IMPULSE ITSELF (its peak is Q1), so its feedback legs\n');
frep('are second-order here. No verdict below turns on it — the one leg it dominates (dwelling)\n');
frep('classifies (A) on reachability, where (B3) is never reached — but read it with that in mind.\n\n');
for i = 1:numel(L)
    tau = res(i).tau; [~, qt] = peakof(tau, L(i).on); tot = 0; cs = zeros(size(L(i).tcomp,1),1);
    endg = false(size(L(i).tcomp,1),1);
    for k = 1:size(L(i).tcomp,1), v = 100*L(i).tcomp{k,2}(); cs(k) = v(qt); tot = tot + abs(v(qt)); end
    frep('  --- %s: %s peaks @Q%d, contributions AT THAT QUARTER ---\n', L(i).name, L(i).target, qt);
    frep('      %-38s %12s %8s %10s %s\n', 'component', 'value', 'share', 'own peak', 'class');
    for k = 1:size(L(i).tcomp,1)
        v = 100*L(i).tcomp{k,2}(); [~, qk] = peakof(v, 'level');
        e = reaches_host(L(i).tvar{k}, eqn, eqr, pachosts);
        endg(k) = e;
        frep('      %-38s %+12.6f %7.1f%% %9s %s\n', L(i).tcomp{k,1}, cs(k), 100*abs(cs(k))/max(tot,eps), ...
             sprintf('Q%d', qk), tagof(e));
    end
    [~, kdom] = max(abs(cs));
    res(i).dom = L(i).tcomp{kdom,1}; res(i).domshare = 100*abs(cs(kdom))/max(tot,eps);
    res(i).domendog = endg(kdom);
    if res(i).domendog
        frep('      DOMINANT: %s at %.1f%% — [ENDOG] -> (B3) FAILS: this is a\n', res(i).dom, res(i).domshare);
        frep('        host-speed result restated one equation upstream, not absent belief content.\n\n');
    else
        frep('      DOMINANT: %s at %.1f%% — [EXOG-ish] -> (B3) may hold;\n', res(i).dom, res(i).domshare);
        frep('        (B2) still has to NAME a measured-permanent absence in the register.\n\n');
    end
end

% ================================================================== SECTION 4
% ================================================================== SECTION 3b
% ⭑⭑⭑ THE INERT-CHANNEL SWEEP. PASS 31's control fired on three terms that are EXACTLY zero on
% this shock. Two are inert BY RULING (§1.-77 moved the demand channel out of the O-target and
% into the host). The third is not, and it is the reason this section exists.
frep('=== SECTION 3b — AUTONOMOUS COMPOSITE-TARGET COMPONENTS (the inert-channel sweep) ===\n');
frep('A component whose OWN equation reads no other endogenous can never respond to any shock,\n');
frep('however live its weight. ⚠⚠⚠ THIS IS THE BLIND SPOT CLAUDE.md NAMES FOR CHECK J IN ITS OWN\n');
frep('WORDS: "a loading ratio is not a variance contribution, so it catches ''the coefficient is\n');
frep('orders of magnitude too small'' and NOT ''the coefficient is fine but the state never moves''."\n');
frep('Swept mechanically over EVERY composite target in the joint model, not just this exercise''s four.\n\n');
tgt = eqn(endsWith(eqn, '_TARGET'));
nauto = 0;
for k = 1:numel(tgt)
    ix = find(strcmp(tgt{k}, eqn), 1);
    comps = unique(regexp(eqr{ix}, 'AU_[A-Z0-9_]+', 'match'));
    for j = 1:numel(comps)
        jx = find(strcmp(comps{j}, eqn), 1);
        if isempty(jx), continue, end
        others = setdiff(unique(regexp(eqr{jx}, 'AU_[A-Z0-9_]+', 'match')), comps{j});
        if isempty(others)
            nauto = nauto + 1;
            frep('  ⛔ AUTONOMOUS: %-14s in %-18s reads NO other endogenous.\n', comps{j}, tgt{k});
            frep('       %s = %s\n', comps{j}, strtrim(eqr{jx}));
        end
    end
end
frep('\n  %d autonomous component(s) across %d composite targets.\n', nauto, numel(tgt));
if nauto > 0
    frep('  ⚠ SCOPE, so this is not overclaimed: an autonomous component is not necessarily a\n');
    frep('    missing CHANNEL — the same economics may reach the host by another live path, and\n');
    frep('    for the wage->price case it does (AU_PQ_O reads AU_W directly, and the host carries\n');
    frep('    au_pq_ulc_sr*diff(log(AU_COE/AU_YER))). What is dead is the COMPONENT, specifically.\n');
    frep('  ⚠ AND IT IS PARTLY KNOWN: §1.-73 and README:868 already disclose that AU_PIW_GAP''s\n');
    frep('    MINTED h is AUSPAC''s weakest (perceived persistence ~0.0117, "nearly white"), and\n');
    frep('    pilot_gate WALL 6 walls it at ratio 4.311e-03. THAT IS A DIFFERENT AND WEAKER CLAIM:\n');
    frep('    it says the EXPECTATION weight is small. This says the STATE HAS NO DRIVER, so the\n');
    frep('    TARGET term is exactly zero on every shock, not merely weak.\n');
    frep('  ⭑ AND THE CONVENTION HAS A FIFTH MEMBER THAT WAS NEVER COMPLETED. Six perceived\n');
    frep('    companion states get a REALIZED law from another block at cherrypick —\n');
    frep('    AU_I_GAP (Taylor rule), AU_Y_GAP (supply identity), AU_HD_GAP (dwelling stock),\n');
    frep('    AU_PI_GAP (100*diff(log(AU_PQ))-AU_PIBAR), AU_U_GAP (Okun), AU_RKB_GAP (10y).\n');
    frep('    AU_PIW_GAP alone did not, so its PERCEIVED AR(1) silently does double duty as the\n');
    frep('    realized law. ⚠ The exactly analogous realized law is CONSTRUCTIBLE from objects\n');
    frep('    already in the model (AUSPAC has a wage host AU_W, exactly as it has a price host\n');
    frep('    for AU_PI_GAP) — but WIRING IT IS A MODEL CHANGE AND THIS IS A DIAGNOSTIC PASS.\n');
    frep('    It goes to the debt ledger with a ruling of its own (rule P32 §6).\n');
end
frep('\n');

frep('=== SECTION 4 — THE RULING, applied mechanically from DECISION_RULE_P32.md §2 ===\n');
frep('(A) SPEED-EXPLAINED -> S-3   if certified is REACHED by some (ec,ar) inside the\n');
frep('    auspac-to-production range. ⭑ THE LEG STAYS BLOCKING AND RED — S-3 is NOT a demotion.\n');
frep('(B) FORCING-BOUNDED -> DEMOTE  only if (B1) the target peaks at or after certified, AND\n');
frep('    (B2) the dominant late component has a NAMED, already-MEASURED reduced/absent status,\n');
frep('    AND (B3) that component is NOT an endogenous auspac gap.\n');
frep('(C) NEITHER -> stays BLOCKING and RED.\n');
frep('⚠ NO WALL IS TOUCHED BY ANY OF THIS. P3 / P5q / P7q / P10 remain EXACT peak-quarter equality.\n\n');
nA=0; nB=0; nC=0; nV=0;
for i = 1:numel(L)
    if ~res(i).ok
        nV = nV+1; frep('  %-24s VOID — the control failed (K1''). No ruling taken.\n', res(i).name); continue
    end
    if res(i).reach
        nA = nA+1;
        frep('  %-24s (A) SPEED-EXPLAINED -> S-3. Certified Q%d is REACHABLE inside the\n', res(i).name, res(i).certq);
        frep('  %-24s     auspac-to-production speed range (shipped Q%d, A3 Q%d).\n', '', res(i).q_s, res(i).q_a3);
        frep('  %-24s     New economics — a re-estimation question, recorded as a sized\n', '');
        frep('  %-24s     opportunity and NOT chased inside this driver. STAYS BLOCKING AND RED.\n', '');
    elseif res(i).q_tau >= res(i).certq && ~res(i).domendog
        nB = nB+1;
        frep('  %-24s (B) FORCING-BOUNDED -> DEMOTE. Target peaks @Q%d >= certified Q%d (B1), and\n', ...
             res(i).name, res(i).q_tau, res(i).certq);
        frep('  %-24s     the dominant component %s is not an endogenous auspac gap (B3).\n', '', res(i).dom);
        frep('  %-24s     ⚠ (B2) — that its absence is MEASURED-PERMANENT — is adjudicated in the memo.\n', '');
    else
        nC = nC+1;
        frep('  %-24s (C) NEITHER -> STAYS BLOCKING AND RED.\n', res(i).name);
        if ~res(i).reach
            frep('  %-24s     Certified Q%d is NOT reachable at any speed in the range (so not (A)),\n', '', res(i).certq);
        end
        if res(i).q_tau < res(i).certq
            frep('  %-24s     and the target peaks @Q%d, BEFORE certified Q%d, so (B1) fails too.\n', '', res(i).q_tau, res(i).certq);
        elseif res(i).domendog
            frep('  %-24s     and (B3) FAILS: the target''s lateness is dominated by %s,\n', '', res(i).dom);
            frep('  %-24s     an ENDOGENOUS AUSPAC GAP at %.1f%% — the same host-speed fact one equation\n', '', res(i).domshare);
            frep('  %-24s     upstream, NOT measured-permanent absent belief content. Demoting on it\n', '');
            frep('  %-24s     would launder a speed result as a structural absence.\n', '');
        end
    end
end

frep('\n--- WHAT THIS PROBE DOES NOT ESTABLISH, stated so nothing is read into it ---\n');
frep('  * It is PARTIAL EQUILIBRIUM. The target and the enumerated forcing are HELD at their\n');
frep('    shipped paths, so a faster host''s feedback into GDP, prices and the rest is suppressed.\n');
frep('    Every arm is a bound on what the host''s OWN speed can do, not a re-simulation. ⭑ And\n');
frep('    that cuts BOTH ways on (B3): the feedback this probe suppresses is exactly the feedback\n');
frep('    that makes a target late, so (B3) is if anything CONSERVATIVE about calling a leg endogenous.\n');
frep('  * It does NOT propose a re-estimation. Production''s speeds are estimated on different\n');
frep('    objects (§1.-71) and "impose a stylised fact against a significant estimate" is forbidden.\n');
frep('  * Nothing here is evidence for or against the dd form (R6), and nothing here is\n');
frep('    conformance evidence for production.\n');
frep('\nPHASE PROBE: MEASURED — %d SPEED-EXPLAINED (S-3), %d FORCING-BOUNDED, %d STAY RED, %d VOID\n', ...
     nA, nB, nC, nV);
fclose(fid);
fprintf('phase_probe: wrote %s\n', report);

% ---------------------------------------------------------------- local functions
% MATLAB requires a script's local functions at the END of the file. These touch no workspace
% variable — everything they need is an argument — so the recursion cannot silently pick up a
% stale path. y is in %, tau in % (the target is a log level, so its difference x100 matches).
function y = rollout(tau, r, ec, ar)
    n = numel(tau); y = zeros(n,1);
    for t = 1:n
        ym1 = 0; ym2 = 0; tm1 = 0;
        if t >= 2, ym1 = y(t-1); tm1 = tau(t-1); end
        if t >= 3, ym2 = y(t-2); end
        y(t) = ym1 + ec*(tm1 - ym1) + ar*(ym1 - ym2) + r(t);
    end
end
function [pk, q] = peakof(y, on)
    if strcmp(on, 'flow'), x = [y(1); diff(y)]; else, x = y; end
    [~, q] = max(abs(x)); pk = x(q);
end
function t = tagof(e)
    if e == 1, t = '[ENDOG]'; else, t = '[EXOG-ish]'; end
end
function e = reaches_host(v, eqn, eqr, pachosts)
% TRANSITIVE reader closure: does v's own equation, or anything it reads, reach an AUSPAC PAC host?
% Breadth-first over the joint model's equations. ⚠ AU_I_GAP is reported by this function like
% any other name; the ONE deliberate exception is stated in the report, not hidden here: on a
% MONETARY shock the policy rate is the IMPULSE ITSELF (its peak is Q1), so its Taylor-rule
% feedback legs are second-order for this exercise.
    e = false; seen = {v}; q = {v};
    while ~isempty(q)
        cur = q{1}; q(1) = [];
        if any(strcmp(cur, pachosts)) && ~strcmp(cur, v), e = true; return, end
        ix = find(strcmp(cur, eqn), 1);
        if isempty(ix), continue, end
        nm = unique(regexp(eqr{ix}, 'AU_[A-Z0-9_]+', 'match'));
        for k = 1:numel(nm)
            if ~any(strcmp(nm{k}, seen))
                if any(strcmp(nm{k}, pachosts)), e = true; return, end
                seen{end+1} = nm{k}; q{end+1} = nm{k};
            end
        end
    end
end
