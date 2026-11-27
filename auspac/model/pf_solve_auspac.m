function [oo, d] = pf_solve_auspac(Tn, a, opt)
% pf_solve_auspac — ONE perfect-foresight solve of AUSPAC's MCE variant, with the four
% corrections §1.-81 measured. Register §1.-81. Runs with CWD = auspac/model/.
%
% ⚠⚠⚠ WHY THIS FILE EXISTS, AND IT IS NOT THE REASON §1.-80 EXPECTED.
% §1.-80 found that the forward AUSPAC solves at T = 80 and not at T = 160, ruled out the
% horizon and the initial guess, and inferred that what remained was the TERMINAL
% CONDITION. `pf_phase3_probe` measured it instead. The inference was wrong:
%
%     T     converged  abs resid   the offending equation's own scale   resid/scale
%     80    true       2.328e-10   AU_YER   7.086e+05                   3.3e-16
%     100   true       3.492e-10   AU_YER   7.675e+05                   4.6e-16
%     120   true       9.313e-10   AU_COE   1.504e+07                   6.2e-17
%     140   true       9.313e-10   AU_COE   1.510e+07                   6.2e-17
%     160   FALSE      1.863e-09   AU_COE   1.516e+07                   1.2e-16
%
% Those absolute residuals are not "small". They are EXACT BINARY MULTIPLES OF THE LAST
% REPRESENTABLE BIT of the number the equation is written on: eps(7.09e5) = 1.164e-10 and
% the T=80/100 residuals are 2 and 3 of them; eps(1.51e7) = 1.8626e-09 and the
% T=120/140/160 residuals are 0.5, 0.5 and 1.0 of them. `sim1.m:151` tests
% `norm(res,'Inf') < options_.dynatol.f` — an ABSOLUTE test — and 1e-9 is 0.54 ULP of
% AU_COE's scale. **THE WALL WAS BELOW THE DOUBLE-PRECISION FLOOR FROM T = 120 UP, AND
% T = 120 AND T = 140 PASSED ON ROUNDING LUCK.** The "cliff" between 140 and 160 is a
% coin flip about which side of half an ULP the rounding landed, and has nothing to do
% with the horizon, the guess, or the economics. This is the §1.-73 absolute-tolerance
% lesson for the third time, and the first time it has been caught by measuring the
% offending equation's own scale rather than by inferring from what failed.
%
% THE FOUR CORRECTIONS, each independently switchable so the staged attribution in
% `pf_phase2_probe` can show what each is worth (§1.-78 lost an attribution exactly by
% changing two things at once):
%
%   opt.tolmode  'absolute' = §1.-80's typed 1e-9.
%                'derived'  = max(1e-9, TOL_ULP*eps(scale)) with `scale` READ off the
%                guess path — the model's own units, never typed. TOL_ULP = 8 is a
%                stated safety factor and is NOT what does the work: the correctness
%                assertion is the RELATIVE residual `d.relres`, reported every solve.
%                ⚠ Loosening an absolute wall cannot stop Newton early here and that is
%                checkable, not hoped for: convergence is quadratic (the measured trace
%                runs 3.195 -> 3.32e-4 -> 2.33e-10), so a wall anywhere between two
%                successive iterates is a five-order-of-magnitude target. The control is
%                that the achieved residual under the derived wall must still sit AT the
%                floor, not at the wall.
%
%   opt.guess    a continued path. Use `pf_grow_continue`, never a pad of endo_simul's
%                last column. ⚠ MEASURED (§1.-81): sim1.m writes only
%                endogenousvariables(:, maximum_lag+(1:periods)), so the terminal column
%                of a converged solve WAS NEVER SOLVED — it is still the launch level.
%                §1.-80's horizon continuation padded 80 quarters with it, a worst
%                |log ratio| of 3.7243 (on AU_U, a -97.6% step) in a model written in
%                diff(log(.)). That is a real defect and it is fixed here — but it is
%                NOT the cause: with the continuous guess the T=160 solve still stops at
%                the same 1.863e-09 floor. §1.-80's "the obstacle is not where Newton
%                starts" survives; only its continuation code does not.
%
%   opt.auxinit  fill the MCE model's OWN auxiliaries from history. ⚠ MEASURED: the
%                transform drops 41 backward endogenous AND the MCE model declares 49 of
%                its own, of which 39 are Dynare auxiliaries with NO counterpart name in
%                the backward model (Dynare numbers auxiliaries by equation index and the
%                transform adds ten equations). §1.-80 reported the drops in one
%                direction only, so 39 variables were entering the solve with no initial
%                condition at all. Reconstructed here from the model's own generated
%                `dynamic_set_auxiliary_series`.
%
%   opt.termPE   terminal PE per host. §1.-80 pinned PE_{T+1} = 0; AUSPAC's targets
%                DRIFT, so the stationary value is ec*g/(1-(1-ec)*beta). See
%                `pf_termpe`, where g is MEASURED from each host's own target drift.
%
% Also pinned on every solve, both for stated reasons:
%   options_.dynatol.* — dynare() hands back a FRESH options_ per compile (§1.-80).
%   options_.no_homotopy — Dynare 7 runs a homotopy loop whose base scenario is
%   oo_.steady_state repeated. AUSPAC HAS no steady state (§1.-72), so only homotopy
%   iteration 1 is an honest attempt and everything after it interpolates toward a
%   non-solution. Off, so a failure is a failure and `deterministic_simulation.error` is
%   readable as that attempt's final residual.

global M_ options_ oo_
if nargin < 3, opt = struct(); end
TOL_ULP = 8;                       % stated safety factor; the relative residual is the test
TOL_REL = 1e-13;                   % 'relative' tolmode (§1.-95): the STOPPING rule, in the
                                   % model's own units. [superseded] "~3.8x above the measured
                                   % floor (2.66e-13 of max|endo| at the worst §1.-94 rung)" was the
                                   % §1.-95 justification for 1e-12; that floor number was measured
                                   % at §1.-94's FAILING rung and no longer characterises this
                                   % harness -- 1e-13 is BELOW it and converges at both horizons,
                                   % and the real boundary is between 1e-14 and 1e-15 (§1.-112).
                                   % The CORRECTNESS test is d.relres against the caller's own wall.
                                   % ⚠ RE-PINNED 1e-12 -> 1e-13 at §1.-112 (rule
                                   % DECISION_RULE_P13.md), because 1e-12 was measured FAILING the
                                   % 1e-10 correctness wall at 2T = 520: dynatol.f = TOL_REL*max|endo|
                                   % grows 9.3x with the horizon, the fixed-point re-solve warm-starts
                                   % from a converged path, and Newton's SECOND iterate was already
                                   % inside the grown wall -- it stopped, leaving relres 8.622e-07
                                   % (§1.-111). ⚠⚠ A BETTER WARM START WITH A LOOSER ABSOLUTE WALL
                                   % GIVES A WORSE ANSWER; the SEED at the same horizon under the same
                                   % wall read 6.595e-16. 1e-13 is the LOOSEST value clearing the wall
                                   % at BOTH 400 and 520 (PASS 12's rule, fixed before the run);
                                   % 1e-15 fails at 400 (ok false, maxit) and 1e-16 diverges at both,
                                   % so the usable window is [1e-12, 1e-14] and this sits at its loose
                                   % end ON PURPOSE -- a stopping rule further from the
                                   % non-convergence boundary is safer on legs nothing has run.
                                   % 'absolute' and 'derived' are UNTOUCHED (§1.-95's prohibition).

% ⭐ ROW 10.2r: the reference path is computed (lazily, cached) BEFORE this call's own setup -- its nested solves overwrite
% options_.periods and would leave oo_.endo_simul the wrong size (measured on scratch: 'endo_simul has wrong size').
if any(strcmp(M_.exo_names, 'X_AU_UREF')) && (~isfield(a, 'uref') || isempty(a.uref)), a.uref = pf_uref_auspac(a); end
options_.periods     = Tn;
options_.dynatol.x   = 1e-12;
options_.simul.maxit = 200;
% opt.maxit exists for ONE reason: the negative control. A wall on the relative residual
% has to be seen failing, and the only way to make this model produce a large relative
% residual is to stop Newton short of its own floor.
if isfield(opt, 'maxit') && ~isempty(opt.maxit), options_.simul.maxit = opt.maxit; end
options_.no_homotopy = true;
if isfield(opt, 'algo') && ~isempty(opt.algo)
    options_.stack_solve_algo = opt.algo;
else
    options_.stack_solve_algo = 0;
end

oo_.steady_state = zeros(M_.endo_nbr, 1);
oo_.steady_state(a.e2p) = a.Binit(:, end);
oo_.steady_state(a.ipe) = 0;
oo_.exo_steady_state    = zeros(M_.exo_nbr, 1);

oo = perfect_foresight_setup(M_, options_, oo_);

% ---- exogenous path ------------------------------------------------------------
oo.exo_simul(:) = 0;
xk = a.x2p(:)' > 0; if isfield(a, 'xkeep'), xk = a.xkeep; end   % R370 (register §1.-1059): skip pf_x_drop's named drops (pf_map_auspac asserted every other name)
oo.exo_simul(a.mlP+1:a.mlP+Tn, a.x2p(xk)) = a.Xall(1:Tn, xk);
for kk = 1:a.mlP, oo.exo_simul(kk, a.x2p(xk)) = a.Xall(1, xk); end
% ⭐ ROW 10.2r (2026-09-15): the wage-slack PV's REFERENCE path, in builds that carry it. Computed ONCE per (model, params, baseline) by
% pf_uref_auspac -- the no-shock path with the slack drive OFF -- and never from a shocked a.Xall. No X_AU_UREF => untouched.
iuref = find(strcmp(M_.exo_names, 'X_AU_UREF'), 1);
if ~isempty(iuref)
    assert(size(a.uref,1) >= Tn, 'pf_solve_auspac ROW 10.2r: the reference path has %d quarters, the solve needs %d', size(a.uref,1), Tn);
    oo.exo_simul(:, iuref) = a.uref(Tn,1);
    oo.exo_simul(1:a.mlP, iuref) = a.uref(1,1);
    oo.exo_simul(a.mlP+1:a.mlP+Tn, iuref) = a.uref(1:Tn,1);
    idr = find(strcmp(M_.exo_names, 'X_AU_YGAPREF'), 1);   % ROW N4.3: was X_AU_DEMREF
    if ~isempty(idr)
        % X_AU_YGAPREF is read CONTEMPORANEOUSLY against AU_Y_GAP(-1): column t carries the reference at t-1 (t=1: the launch value).
        lrefnm = 'AU_Y_GAP'; ilrm = find(strcmp(M_.param_names, 'au_l_ref_m'), 1); if ~isempty(ilrm) && M_.params(ilrm) == 1, lrefnm = 'AU_YHAT_NM_DEM'; end   % REVIEW ROW 3.1 (register §1.-1169)
        idm0 = find(strcmp(M_.endo_names, lrefnm), 1); d0 = oo.endo_simul(idm0, a.mlP);
        ilrt = find(strcmp(M_.param_names, 'au_l_ref_t'), 1); lrt = 0; if ~isempty(ilrt), lrt = M_.params(ilrt); end   % R375 (register §1.-1070)
        if lrt == 2   % the gapt target: column t = ref_t - rho*ref_(t-1), ref_0 = the launch value
            rho_lh = M_.params(strcmp(M_.param_names, 'au_l_hat_rho')); rl = a.uref(1:Tn,2) - rho_lh*[d0; a.uref(1:Tn-1,2)];
        else, rl = [d0; a.uref(1:Tn-1,2)]; end
        oo.exo_simul(:, idr) = a.uref(Tn,2); oo.exo_simul(1:a.mlP, idr) = d0; oo.exo_simul(a.mlP+1:a.mlP+Tn, idr) = rl;
        if lrt == 2, oo.exo_simul(:, idr) = (1 - rho_lh)*a.uref(Tn,2); oo.exo_simul(1:a.mlP, idr) = (1 - rho_lh)*d0; oo.exo_simul(a.mlP+1:a.mlP+Tn, idr) = rl; end   % R375: settled columns quasi-differenced too
        % ROW PC1b (register §1.-783): a problem launched from a REALISED (shocked) state -- a surprise / partial-credibility step k >= 2 --
        % must read the ORIGINAL run's reference at its initial and first columns, not its own shocked state. a.refInit carries them
        % (columns 1..mlP+1); absent, this block is byte-identical to the launch-quarter convention above.
        if isfield(a, 'refInit') && ~isempty(a.refInit), oo.exo_simul(1:a.mlP+1, idr) = a.refInit.ygap(:); end
        irr = find(strcmp(M_.exo_names, 'X_AU_RWREF'), 1);
        if ~isempty(irr)
            irw0 = find(strcmp(M_.endo_names, 'AU_RW_L'), 1); r0 = oo.endo_simul(irw0, a.mlP);
            oo.exo_simul(:, irr) = a.uref(Tn,3); oo.exo_simul(1:a.mlP, irr) = r0; oo.exo_simul(a.mlP+1:a.mlP+Tn, irr) = [r0; a.uref(1:Tn-1,3)];
            if isfield(a, 'refInit') && ~isempty(a.refInit), oo.exo_simul(1:a.mlP+1, irr) = a.refInit.rw(:); end   % ROW PC1b
        end
    end
end
if isfield(opt, 'shock') && ~isempty(opt.shock) && opt.shock
    % ROW 5.6c (L45P): OPTIONAL a.shape, a per-quarter multiplier on a.shock, length >=
    % Tn -- use a.shape(1:Tn). Absent a.shape the branch below is BYTE-IDENTICAL to the
    % single line this replaces (Q1-only injection, §1.-347's finding). shk_shape's own
    % column orientation is forced so the Tn-vector broadcasts against a.x2p(a.ishk)'s
    % (possibly multi-exogenous) row the same way the scalar case already does.
    if isfield(a, 'shape') && ~isempty(a.shape)
        shk_shape = a.shape(1:Tn); shk_shape = shk_shape(:);
        oo.exo_simul(a.mlP+1:a.mlP+Tn, a.x2p(a.ishk)) = ...
            oo.exo_simul(a.mlP+1:a.mlP+Tn, a.x2p(a.ishk)) + shk_shape * a.shock;
    else
        oo.exo_simul(a.mlP+1, a.x2p(a.ishk)) = oo.exo_simul(a.mlP+1, a.x2p(a.ishk)) + a.shock;
    end
end

% ---- the guess -----------------------------------------------------------------
if isfield(opt, 'guess') && ~isempty(opt.guess)
    G = opt.guess;
    n = min(size(G,2), size(oo.endo_simul,2));
    oo.endo_simul(:, 1:n) = G(:, 1:n);
    if n < size(oo.endo_simul,2)
        oo.endo_simul(:, n+1:end) = repmat(G(:,end), 1, size(oo.endo_simul,2)-n);
    end
else
    oo.endo_simul(a.e2p, a.mlP+1:end) = repmat(a.Binit(:,end), 1, size(oo.endo_simul,2)-a.mlP);
    oo.endo_simul(a.ipe, :) = 0;
end

% ---- initial conditions ALWAYS win over the guess -------------------------------
oo.endo_simul(a.e2p, 1:a.mlP) = a.Binit(:, end-a.mlP+1:end);
if isfield(opt, 'auxinit') && opt.auxinit && isfield(a, 'auxIdx') && ~isempty(a.auxIdx)
    oo.endo_simul(a.auxIdx, 1:a.mlP) = a.auxVal(:, end-a.mlP+1:end);
end
% ROW DW2 (R454 item 2, register §1.-1190): AU_PIE_DW (the MCE dwelling real rates' expected inflation, = AU_PI_GAP(+1)) is an MCE-only STATE,
% so the by-name map carries no history for it. Its initial column is the expectation held at launch of quarter 1's inflation gap: the
% launch quarter's REALISED gap, the value R0's law reads in quarter 1 on its no-shock path (auspac_baseline ROW DW1). Set after the
% guess and the mapped history, before PC1b's realised-path override (a surprise step reads the expectation formed the quarter before).
ipd = find(strcmp(M_.endo_names, 'AU_PIE_DW'), 1);
if ~isempty(ipd)
    ipg = find(strcmp(M_.endo_names, 'AU_PI_GAP'), 1); assert(numel(ipg) == 1, 'pf_solve_auspac ROW DW2: AU_PI_GAP is not in the forward model');
    oo.endo_simul(ipd, 1:a.mlP) = oo.endo_simul(ipg, 1:a.mlP);
end
% ROW PC1b (register §1.-783): a problem launched from a REALISED path (a surprise / partial-credibility step k >= 2) takes EVERY
% forward-model variable's initial columns from that path (a.initAll, ny x mlP) -- the MCE-only variables and auxiliaries the e2p map
% and auxVal do not carry would otherwise start from the guess (the launch-quarter no-shock path). Absent: byte-identical.
if isfield(a, 'initAll') && ~isempty(a.initAll), oo.endo_simul(:, 1:a.mlP) = a.initAll; end

% ---- terminal condition ---------------------------------------------------------
% Before R-B3(a) the ONLY terminal condition that bound was PE(+1): with maximum_lead
% = 1 no other variable's terminal column was read. ⚠ THAT SENTENCE IS FALSE SINCE
% THE FINANCIAL EXTENSION (research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/): the model-consistent
% 10y reads AU_I_GAP(+1..+H-1), which the preprocessor carries as AUX_ENDO_LEAD_*
% chains, so the terminal column now binds on those auxiliaries too. The STATED
% terminal condition (pre-registered, DECISION_RULE §2.2): each lead auxiliary's
% terminal value is the LED VARIABLE'S OWN terminal value — the policy-rate gap is
% held flat beyond T+1. Local to the tail by Form A's property; LEG C measures
% whether it reaches the reported window. A no-op on a model with no lead auxiliaries.
if isfield(opt, 'termPE') && ~isempty(opt.termPE)
    oo.endo_simul(a.ipe, end) = opt.termPE(:);
else
    oo.endo_simul(a.ipe, end) = 0;
end
% ⭐ ROW 10.0 (2026-09-14): a STATED terminal condition for FORWARD PV states. Every AU_PV_* that carries a lead in the compiled model
% (the forward branches written by build_joint_mce: rows 9.2, 10.1, 10.2) is pinned to 0 at T+1 -- production's own fixed point for
% every forward pv_* ("cycle-anchored -> fixed point 0", au_pac.mod:2866). MEASURED NEED: without it the T+1 column is the warm start's
% geometric extrapolation and row 10.1's 2T seed exploded (AU_HH_COR 3e7). No lead => untouched (R0 literals, fin-OFF builds).
if M_.maximum_lead > 0 && ~isempty(M_.lead_lag_incidence)
    uip0 = isfield(opt, 'uip_pin0') && ~isempty(opt.uip_pin0) && opt.uip_pin0;   % R365: the PLANTED control keeps the record's 0 pin
    % ROW UF (register §1.-1210): the expected real-spread sum AU_PV_FRB (the forward exchange-rate expectation; AU_PV_I_UIP is at zero weight)
    % takes its OWN fixed point, the flat terminal of ROW CO-W1 below (a discounted sum of a settled flow d is d/(1-beta), so y(T+1) = y(T)),
    % as ROW RV1.3 gave the UIP PV. MEASURED NEED (chain UF9): with the 0 pin the W3e horizon witness moved 3.95e-4 against a bar of 8.9e-5. And
    % W3E-R's planted 0-pin control (opt.uip_pin0, R365) covers it too: the control plants on the sum that carries the expectation.
    ipvf = find(startsWith(M_.endo_names(:), 'AU_PV_') & ~strcmp(M_.endo_names(:), 'AU_PV_U') & ~((strcmp(M_.endo_names(:), 'AU_PV_I_UIP') | strcmp(M_.endo_names(:), 'AU_PV_FRB')) & ~uip0) & M_.lead_lag_incidence(end, :)' > 0);   % last ROW = the lead; ROW RV1.3: the UIP PV has its own fixed point below
    oo.endo_simul(ipvf, end) = 0;
end
ilaux = []; ilsrc = [];                            % ROW 7.5(i): lead auxiliaries and their resolved roots ('fp' only)
if isfield(M_, 'aux_vars') && ~isempty(M_.aux_vars)
    % ⚠ Dynare 7 lead auxiliaries carry NO orig_index — only orig_expr ('AU_I_GAP(1)' or,
    % down the chain, 'AUX_ENDO_LEAD_356(1)'), so the led variable is resolved BY NAME and
    % the chain followed to its root (measured on this probe's first run: the orig_index
    % read errored out).
    % opt.leadterm: 'flat' (DEFAULT, the pre-registered condition) or 'ar' — the
    % rb3a attribution probe's REPORT-ONLY alternative: the led variable decays at
    % opt.leadrho per quarter beyond T+1. Never the default; measured, not adopted.
    % ⭐ ROW 7.5(i) (2026-09-15): DEFAULT 'fp' -- the one-step FIXED POINT on the SOLVED path: y_root(T+1) = y_root(T) and every lead
    % auxiliary carries y_root(T) too, assigned INSIDE the terminal fixed-point loop below. [superseded] DEFAULT 'flat' copied the led
    % variable's column T+1, which sim1 never solves -- the GUESS's value: two guesses gave two terminals (L86A W1 8.9e-5) and a permanent
    % shock seeded from the no-shock path kept the no-shock policy gap (L86A W3e 0.387). 'flat' and 'ar' stay reachable for attribution.
    leadterm = 'fp'; leadrho = 1;
    if isfield(opt, 'leadterm') && ~isempty(opt.leadterm), leadterm = opt.leadterm; end
    assert(any(strcmp(leadterm, {'fp', 'flat', 'ar'})), 'pf_solve_auspac: unknown opt.leadterm ''%s''', leadterm);
    if strcmp(leadterm, 'ar'), leadrho = opt.leadrho; end
    isLead = [M_.aux_vars.type] == 0;              % Dynare type 0 = endogenous lead
    for av = M_.aux_vars(isLead)
        nm = regexp(av.orig_expr, '^(\w+)\(', 'tokens', 'once'); nm = nm{1};
        guard = 0; depth = 1;                      % depth h: the auxiliary carries y(T+1+h)
        while startsWith(nm, 'AUX_ENDO_LEAD') && guard < 100
            depth = depth + 1;
            j = find(strcmp(M_.endo_names, nm), 1);
            k = find([M_.aux_vars.endo_index] == j & isLead, 1);
            nm = regexp(M_.aux_vars(k).orig_expr, '^(\w+)\(', 'tokens', 'once'); nm = nm{1};
            guard = guard + 1;
        end
        src = find(strcmp(M_.endo_names, nm), 1);
        assert(~isempty(src), 'pf_solve_auspac: cannot resolve lead auxiliary %s', av.orig_expr);
        ilaux(end+1) = av.endo_index; ilsrc(end+1) = src;                          %#ok<AGROW>
        if ~strcmp(leadterm, 'fp'), oo.endo_simul(av.endo_index, end) = leadrho^depth * oo.endo_simul(src, end); end
    end
    if ~strcmp(leadterm, 'fp'), ilaux = []; ilsrc = []; end
end
ilroot = unique(ilsrc);

% ---- the convergence wall, derived or typed -------------------------------------
tolmode = 'absolute';
if isfield(opt, 'tolmode') && ~isempty(opt.tolmode), tolmode = opt.tolmode; end
switch tolmode
    case 'derived'
        % ⚠ NOT TOUCHED at §1.-95, deliberately. pf_phase2_probe's staged-attribution
        % table is a PINNED historical record (§1.-85 row 5 = 8.137e-03, re-pinned at
        % §1.-88) whose rows 1 and 2 are DEFINED by 'absolute' and 'derived'. Redefining
        % either would silently re-baseline a pinned record — the §1.-88 prohibition.
        scale = max(abs(oo.endo_simul(isfinite(oo.endo_simul))));
        options_.dynatol.f = max(1e-9, TOL_ULP * eps(scale));
    case 'absolute'
        options_.dynatol.f = 1e-9;
    case 'relative'
        % §1.-95 (rule research/model_build/dd_twin_port/dd_twin_scale_hygiene_2026-08-22/DECISION_RULE_RS2.md).
        % ⚠⚠⚠ `dynatol.f` IS A STOPPING RULE. `d.relres` IS THE CORRECTNESS TEST.
        % Conflating them was the defect, and the §1.-94 scale-hygiene pass is what
        % exposed it: 'derived' was ALREADY a relative wall — 8*eps(S) ~ 1.78e-15*S —
        % and it only ever passed because AUSPAC's units were 1000x too big, so the
        % same relative demand bought a 1000x larger absolute budget. Measured at
        % §1.-94: the stacked PF Newton reaches ~2.7e-13 of max|endo| on this model, not
        % 1.78e-15, and the achieved ABSOLUTE residual does not move with the units
        % (3.725e-09 -> 3.9788e-09 across the rescale, same equation AU_COE). So the
        % wall was never reachable on its own terms and the unhygienic scale was hiding
        % it. ⚠ DROPPING the 1e-9 floor is MEASURED WRONG, not a fix: at the failing
        % rung 8*eps(1.497e4) = 2.66e-11, TIGHTER than the 1e-9 that already fails.
        % TOL_REL is a stated safety factor in exactly the sense TOL_ULP is, and is
        % NOT what does the work — the caller must assert on d.relres.
        % ⚠ `opt.tolrel` (§1.-107, rule DECISION_RULE_O.md; DEFAULT = TOL_REL, so this is
        % bit-identical when unused). It moves the STOPPING rule only — never the correctness
        % test, which stays d.relres and is the caller's assertion. It exists because PASS 4's
        % LEG B failure (relres 5.153e-10 vs a 1e-10 wall under the carried-residual baseline)
        % is EITHER a Newton stopped early OR a worse-conditioned system, and only a sweep can
        % tell those apart. ⚠ If a tightened value is ever adopted it must apply to EVERY leg,
        % control and shipped alike — a stopping rule tightened for one configuration only is
        % the tuning this option exists to avoid.
        tolrel = TOL_REL;
        if isfield(opt, 'tolrel') && ~isempty(opt.tolrel)
            tolrel = opt.tolrel;
            assert(isscalar(tolrel) && isfinite(tolrel) && tolrel > 0, ...
                   'pf_solve_auspac: opt.tolrel must be a positive scalar');
        end
        scale = max(abs(oo.endo_simul(isfinite(oo.endo_simul))));
        options_.dynatol.f = tolrel * scale;
    otherwise
        error('pf_solve_auspac: unknown tolmode ''%s''', tolmode);
end

% ⭐ ROW 10.0b (2026-09-14): the UNANCHORED forward PV's terminal is its OWN fixed point, solved, not guessed. AU_PV_YH = (1-b)*AU_YH_RATIO
% + b*AU_PV_YH(+1) has fixed point AU_PV_YH = AU_YH_RATIO for a constant driver, so AU_PV_YH(T+1) = AU_YH_RATIO(T) of the SOLVED path --
% iterated to 1e-14 inside this call (the PESTAR device). MEASURED NEED (L82A): 10.0's 0 pin fails W3e under a permanent shock (AUSPAC's
% output gap parks, so AU_YH_RATIO(T) ~= 0 and the pin is a terminal wedge); a per-burst copy stalls at 2.9e-10. Anchored PVs keep the 0 pin.
iyhT = []; iyhD = [];
if M_.maximum_lead > 0 && ~isempty(M_.lead_lag_incidence)
    iyhT = find(strcmp(M_.endo_names(:), 'AU_PV_YH') & M_.lead_lag_incidence(end, :)' > 0);
    if ~isempty(iyhT), iyhD = find(strcmp(M_.endo_names(:), 'AU_YH_RATIO'), 1); end
end
% ⭐ ROW 10.2m (10.0c): the ANCHORED wage-slack PV's terminal is ITS OWN fixed point too: AU_PV_U(T+1) = live*(AU_U_GAP(T) - X_AU_UREF(T))/100 - AU_PV_ANCHOR_U(T).
ipuT = []; ipuU = []; ipuA = []; ipuX = []; ipuL = 1;
% ⭐ ROW RV1.3 (R365, register §1.-1059, R371/R372 §1.-1061): the UNANCHORED forward UIP PV (RI.B removed its slow anchor) has the fixed point
% AU_PV_I_UIP = D for a settled differential D = AU_I_GAP - (AU_I_US - AU_IBAR_US), so AU_PV_I_UIP(T+1) = D(T) of the SOLVED path, iterated with
% the other terminals (the 10.0b device). The 0 pin it replaces left +0.24 %/q of differential unpriced at T on the MCE no-shock path.
% opt.uip_pin0 = true restores the 0 pin: ONLY W3E-R's planted negative control (pf_gates_auspac.m, R365) sets it.
iuT = []; iuD = [];
if M_.maximum_lead > 0 && ~isempty(M_.lead_lag_incidence) && ~(isfield(opt, 'uip_pin0') && ~isempty(opt.uip_pin0) && opt.uip_pin0)
    iuT = find(strcmp(M_.endo_names(:), 'AU_PV_I_UIP') & M_.lead_lag_incidence(end, :)' > 0);
    if ~isempty(iuT), iuD = [find(strcmp(M_.endo_names, 'AU_I_GAP'), 1), find(strcmp(M_.endo_names, 'AU_I_US'), 1), find(strcmp(M_.endo_names, 'AU_IBAR_US'), 1)];
        assert(numel(iuD) == 3, 'pf_solve_auspac ROW RV1.3: AU_I_GAP / AU_I_US / AU_IBAR_US not all endogenous'); end
end
% ROW UF (register §1.-1210): the expected real-spread sum AU_PV_FRB's OWN fixed point in CLOSED FORM, as RV1.3: for a settled flow
% f = (AU_I_GAP - (AU_I_US - AU_IBAR_US)) - (AU_PI_GAP_TAR(+1) - AU_PI_US_GAP(+1)) - X_AU_FRBREF, AU_PV_FRB(T+1) = f(T)/(1 - beta_uip), beta_uip
% the discount build_joint_mce writes into the recursion (auspac/ported/model_object.json). MEASURED NEED (chain UF10): the generic flat
% terminal contracts only at beta a pass and hit the 41-pass cap (W1 failed, A-vs-B 6.3e-5). opt.uip_pin0 (W3E-R's planted control, R365)
% restores the 0 pin for it as for the UIP PV.
ifT = []; ifD = []; ifX = []; ifB = NaN;
if M_.maximum_lead > 0 && ~isempty(M_.lead_lag_incidence) && ~(isfield(opt, 'uip_pin0') && ~isempty(opt.uip_pin0) && opt.uip_pin0)
    ifT = find(strcmp(M_.endo_names(:), 'AU_PV_FRB') & M_.lead_lag_incidence(end, :)' > 0);
    if ~isempty(ifT)
        ifD = [find(strcmp(M_.endo_names, 'AU_I_GAP'), 1), find(strcmp(M_.endo_names, 'AU_I_US'), 1), find(strcmp(M_.endo_names, 'AU_IBAR_US'), 1), ...
               find(strcmp(M_.endo_names, 'AU_PI_GAP_TAR'), 1), find(strcmp(M_.endo_names, 'AU_PI_US_GAP'), 1)];
        ifX = find(strcmp(M_.exo_names, 'X_AU_FRBREF'), 1); ifB = frb_beta();
        assert(numel(ifD) == 5 && numel(ifX) == 1 && ifB > 0 && ifB < 1, 'pf_solve_auspac ROW UF: the sum''s flow variables, X_AU_FRBREF or beta_uip');
    end
end
if M_.maximum_lead > 0 && ~isempty(M_.lead_lag_incidence) && any(strcmp(M_.exo_names, 'X_AU_UREF'))
    ipuT = find(strcmp(M_.endo_names(:), 'AU_PV_U') & M_.lead_lag_incidence(end, :)' > 0);
    if ~isempty(ipuT), ipuU = find(strcmp(M_.endo_names, 'AU_U_GAP'), 1); ipuA = find(strcmp(M_.endo_names, 'AU_PV_ANCHOR_U'), 1);
        ipuX = find(strcmp(M_.exo_names, 'X_AU_UREF'), 1); ipuL = M_.params(strcmp(M_.param_names, 'au_pvu_live')); end
end
% ⭐ ROW CO-W1 (programme CO, register 1.-1174, 2026-11-13): EVERY OTHER LEAD takes the flat one-step FIXED POINT y(T+1) = SOLVED y(T), DERIVED from the
% compiled lead incidence, never from a name list. MEASURED NEED: review row 4.1 (register §1.-1173) put AU_PI_GAP(+1) in the MCE
% consumption target, a lead in none of the sets above, so its T+1 column was the GUESS's (sim1 never solves it): ramp A carried a
% 51-quarter extrapolation, chain B a 101-quarter one, and W1 read 8.286e-08 (COAF1) / 6.979e-07 (COF1) with A-B 4.47e-4 at Q200 --
% the L86A class ROW 7.5(i) fixed for the lead chains (two guesses, two terminals). iflat = carries a lead AND is in none of a.ipe
% (termPE), ipvf (the 0 pin), iyhT, iuT, ipuT, ilaux, ilroot. Flat, not 0: a gap that has not closed by T (AUSPAC's gaps park under
% a permanent shock) would make a 0 pin a terminal wedge -- the reason AU_PV_YH left its 0 pin (ROW 10.0b, L82A).
% Under opt.leadterm 'flat'/'ar' (attribution modes) the set is EMPTY: those modes keep their pre-CO-W1 terminal byte for byte.
% A negative control (opt.maxit, no opt.polish) still gets ONE pass and NO extra step; the flat value is assigned before that pass,
% as the lead auxiliaries' is. A set that does not contract shows as d.termfp = 41 (the cap) with d.fpmv > 1e-14.
iflat = [];
ltco = 'fp'; if isfield(opt, 'leadterm') && ~isempty(opt.leadterm), ltco = opt.leadterm; end
if strcmp(ltco, 'fp') && M_.maximum_lead > 0 && ~isempty(M_.lead_lag_incidence)
    ilead = find(M_.lead_lag_incidence(end, :)' > 0);
    itreated = [a.ipe(:); iyhT(:); iuT(:); ifT(:); ipuT(:); ilaux(:); ilroot(:)];   % ROW UF: + ifT
    if exist('ipvf', 'var'), itreated = [itreated; ipvf(:)]; end
    iflat = setdiff(ilead, itreated);
end
nnewt = 0; nr1 = 0; r1last = ~strcmp(getenv('PF_R1_LAST'), '0');   % FB.5 LANDED ON (harness: path within 2.9e-11 abs / 1.2e-15 rel of the every-pass R1, R1 steps 15 -> 5); PF_R1_LAST=0 restores every-pass R1   % ROW FB.4/FB.5 (register 1.-617): every Newton step counted; FB.5 switch
% ROW RV1.3 (R365): the UIP PV joins the fixed point (iuT). [apply_RV2A.py's form put this comment on the line below, commenting out pu_tau0/pu_g0]
ntermfp = 0; hasfp = ~isempty(iyhT) || ~isempty(ilaux) || ~isempty(ipuT) || ~isempty(iuT) || ~isempty(ifT) || ~isempty(iflat); pu_tau0 = NaN; fpmv = NaN; pu_g0 = NaN;   % ROW 7.5(i): the lead auxiliaries join the 10.0b fixed point
% ROW UF COST (register §1.-1210; research/model_build/programmes/exchange_rate_closure_2026-11-24/evidence/UF_fp_probe.log): AU_PV_FRB's closed form
% reads the inflation terminal (the T+1 columns of the flat set), so it is assigned AFTER that set, from this pass's values, and its move is judged
% in FLOW units (frb_move). MEASURED NEED: assigned first, it carried the flat set's previous-pass move x 1/(1 - beta) = 12.5 one pass late, and every
% R1 step's round-off x 12.5 too, so the 1e-14 test was met only by chance (a floor of 1e-14..3e-13; a burst at the converged path spun 1-41
% passes): the UFL1 class table made 77142 Dynare calls against EUL1's 9580, and the HY scenario passed 4x EUL1's 17 minutes before it was stopped
% (evidence/UFL1_tail_try1_stopped.txt). Neither moves the fixed point. PF_FRB_PLAIN=1 restores the UFL1 record's order and measure byte for byte.
% A SECANT on the scalar (AU_PV_U's device below) was measured first and did not help (direct 45 s against 17 s, ramp 518 s against 514 s).
fptr = zeros(0, 5); frbnew = ~strcmp(getenv('PF_FRB_PLAIN'), '1');   % ROW UF: the per-pass boundary trace (d.fptr); the order and measure above
for kfp = 1:(1 + 40*hasfp)
nr1p = nr1;
if ~isempty(iyhT), oo.endo_simul(iyhT, end) = oo.endo_simul(iyhD, end-1); end
if ~isempty(iuT), oo.endo_simul(iuT, end) = oo.endo_simul(iuD(1), end-1) - (oo.endo_simul(iuD(2), end-1) - oo.endo_simul(iuD(3), end-1)); end   % ROW RV1.3
if ~isempty(ifT) && ~frbnew, oo.endo_simul(ifT, end) = frb_fp(oo, ifD, ifX, ifB); end   % ROW UF, PF_FRB_PLAIN=1: the UFL1 record's place
if ~isempty(ipuT)
    % the map tau -> g(tau) (terminal in -> own fixed point out) contracts only at ~beta_w, so plain iteration stalls (measured: W1 1.6e-4 at
    % the 20-pass cap). SECANT on the scalar boundary once two points exist; plain substitution on the first pass.
    gpu = ipuL*(oo.endo_simul(ipuU, end-1) - oo.exo_simul(end-1, ipuX))/100 - oo.endo_simul(ipuA, end-1);
    if kfp >= 2 && isfinite(pu_tau0) && abs(oo.endo_simul(ipuT, end) - pu_tau0) > 0
        slp = (gpu - pu_g0)/(oo.endo_simul(ipuT, end) - pu_tau0);
        tnew = oo.endo_simul(ipuT, end) + (gpu - oo.endo_simul(ipuT, end))/(1 - slp);
    else
        tnew = gpu;
    end
    pu_tau0 = oo.endo_simul(ipuT, end); pu_g0 = gpu;
    oo.endo_simul(ipuT, end) = tnew;
end
if ~isempty(ilaux)
    oo.endo_simul(ilroot, end) = oo.endo_simul(ilroot, end-1);          % y_root(T+1) = SOLVED y_root(T)
    oo.endo_simul(ilaux, end)  = oo.endo_simul(ilsrc, end-1);           % each lead aux carries y_root(T+1+h) = y_root(T)
end
if ~isempty(iflat), oo.endo_simul(iflat, end) = oo.endo_simul(iflat, end-1); end   % ROW CO-W1: y(T+1) = SOLVED y(T), every untreated lead
if ~isempty(ifT) && frbnew, oo.endo_simul(ifT, end) = frb_fp(oo, ifD, ifX, ifB); end    % ROW UF COST: after the flat set, from this pass's inflation terminal
oo = perfect_foresight_solver(M_, options_, oo);
if isfield(oo.deterministic_simulation, 'iterations'), nnewt = nnewt + oo.deterministic_simulation.iterations; end   % ROW FB.4/FB.5 (register 1.-617)

% ---- ROW 11.15 R1: take the Newton step Dynare's lin_solve REFUSES --------------------------------------------
% ⚠ MEASURED, research/model_build/dd_twin_port/lean/ROW_11.15.md M5. Dynare 7.0 `lin_solve.m:39-42` returns x = 0 whenever
% norm(b,2) < sqrt(eps) = 1.49e-8 -- an ABSOLUTE test on the 2-norm. The 'relative' wall above is
% dynatol.f = TOL_REL*max|endo| ~ 2.4e-9 on the infinity norm. An iterate between the two gets a ZERO step
% at every later iteration: 11.14's PF eps_i sat 201 iterations at relres 1.310e-10 "identical at maxit
% 5/20/50/200", and ONE mldivide step on the same stacked system took it to 7.6e-16. Earlier stalls in this
% file's history attributed to the stopping rule may include this class (not re-measured).
% Fires ONLY when Dynare did not converge AND the iterate is in that dead zone; no wall moves -- the status
% it sets is Dynare's own criterion (norm_inf < dynatol.f) evaluated after the refused step.
% Negative controls stop Newton short on purpose via opt.maxit and are EXEMPT unless opt.polish is set.
polish = ~(isfield(opt, 'maxit') && ~isempty(opt.maxit));
if isfield(opt, 'polish') && ~isempty(opt.polish), polish = logical(opt.polish); end
npolish = 0;
if polish && ~oo.deterministic_simulation.status && M_.maximum_lead > 0
    for kp = 1:5
        yyp = oo.endo_simul(:, a.mlP+(1:Tn));
        [resp, Jp] = perfect_foresight_problem(yyp(:), oo.endo_simul(:, a.mlP), oo.endo_simul(:, a.mlP+Tn+1), ...
                         oo.exo_simul, M_.params, oo.steady_state, Tn, M_, options_);
        if any(~isfinite(resp)) || norm(resp, Inf) < options_.dynatol.f || norm(resp, 2) >= sqrt(eps)
            break                                   % converged, or not the dead zone: Dynare's own verdict stands
        end
        oo.endo_simul(:, a.mlP+(1:Tn)) = yyp - reshape(Jp \ resp, size(yyp));
        npolish = kp; nnewt = nnewt + 1;   % ROW FB.4/FB.5 (register 1.-617)
    end
    if npolish > 0
        yyp = oo.endo_simul(:, a.mlP+(1:Tn));
        resp = perfect_foresight_problem(yyp(:), oo.endo_simul(:, a.mlP), oo.endo_simul(:, a.mlP+Tn+1), ...
                   oo.exo_simul, M_.params, oo.steady_state, Tn, M_, options_);
        oo.deterministic_simulation.status = all(isfinite(resp)) && norm(resp, Inf) < options_.dynatol.f;
    end
end
if ~hasfp || ~polish, break; end   % ⛔ NEGATIVE CONTROLS (opt.maxit, no opt.polish) get ONE pass and NO extra step (L83A:
% an unconditional step here defeated the maxit-3 controls in pf_monetary_irf and pf_e2_e3 -- "the wall FIRES : false" -- and voided both)
% the boundary moved, so the LAST-PERIOD PV equation can sit below Dynare's absolute stopping rule yet above the relative wall (its scale
% is ~5e-2): one explicit Newton step on the stacked system after the terminal update, the R1 device, for every non-control solve.
% ROW FB.4/FB.5 (register 1.-617) FB.5: with PF_R1_LAST=1 the R1 step is skipped on a pass whose boundary is still moving (it is discarded by the next pass).
fb5_skip = r1last && kfp < (1 + 40*hasfp) && fb5_move(oo, iyhT, iyhD, ilaux, ilsrc, ipuT, ipuL, ipuU, ipuX, ipuA, iuT, iuD, iflat, ifT, ifD, ifX, ifB, frbnew) > 1e-14;   % ROW CO-W1: + iuT, iflat; ROW UF: + ifT (ROW UF COST: + frbnew)
if ~fb5_skip && all(isfinite(oo.endo_simul(:)))
    yyp = oo.endo_simul(:, a.mlP+(1:Tn));
    [resp, Jp] = perfect_foresight_problem(yyp(:), oo.endo_simul(:, a.mlP), oo.endo_simul(:, a.mlP+Tn+1), ...
                     oo.exo_simul, M_.params, oo.steady_state, Tn, M_, options_);
    if all(isfinite(resp))
        oo.endo_simul(:, a.mlP+(1:Tn)) = yyp - reshape(Jp \ resp, size(yyp));
        nnewt = nnewt + 1; nr1 = nr1 + 1;   % ROW FB.4/FB.5 (register 1.-617)
    end
end
ntermfp = kfp;
fpmv = 0;                                                               % ROW 7.5(i): the worst boundary move over EVERY fixed-point terminal
if ~isempty(iyhT), fpmv = abs(oo.endo_simul(iyhD, end-1) - oo.endo_simul(iyhT, end)) / max(1, abs(oo.endo_simul(iyhD, end-1))); end
if ~isempty(ilaux)
    fpmv = max([fpmv; abs(oo.endo_simul(ilsrc, end-1) - oo.endo_simul(ilaux, end)) ./ max(1, abs(oo.endo_simul(ilsrc, end-1)))]);
end
if ~isempty(ipuT), pt = ipuL*(oo.endo_simul(ipuU, end-1) - oo.exo_simul(end-1, ipuX))/100 - oo.endo_simul(ipuA, end-1); fpmv = max(fpmv, abs(pt - oo.endo_simul(ipuT, end))/max(1, abs(pt))); end
if ~isempty(iuT), pu3 = oo.endo_simul(iuD(1), end-1) - (oo.endo_simul(iuD(2), end-1) - oo.endo_simul(iuD(3), end-1)); fpmv = max(fpmv, abs(pu3 - oo.endo_simul(iuT, end))/max(1, abs(pu3))); end   % ROW RV1.3
mvr = fpmv; mvf = 0; mvl = 0;                                           % ROW UF: the trace's parts (every other terminal, the sum's closed form, the flat set)
if ~isempty(ifT), mvf = frb_move(oo, ifT, ifD, ifX, ifB, frbnew); fpmv = max(fpmv, mvf); end   % ROW UF (ROW UF COST: in flow units)
if ~isempty(iflat), mvl = max(abs(oo.endo_simul(iflat, end-1) - oo.endo_simul(iflat, end)) ./ max(1, abs(oo.endo_simul(iflat, end-1)))); fpmv = max(fpmv, mvl); end   % ROW CO-W1
fptr(end+1, :) = [kfp, mvr, mvf, mvl, nr1 - nr1p];                     %#ok<AGROW> ROW UF: one row a pass, R1 taken (1) or not (0)
if fpmv <= 1e-14, break; end
end
d  = pf_resid_auspac(oo, Tn, a);
d.termfp = ntermfp;
d.fptr   = fptr;                                                        % ROW UF: [pass, other terminals' move, AU_PV_FRB's move, flat set's move, R1 taken]
d.newton = nnewt; d.r1 = nr1;   % ROW FB.4/FB.5 (register 1.-617): every Newton step this call took; R1 steps alone
d.nleadfp = numel(ilaux);                                               % ROW 7.5(i): lead auxiliaries on the fixed-point terminal (0 = no-op)
d.nflatfp = numel(iflat);                                              % ROW CO-W1: variables on the generic flat terminal (0 = none)
d.flatfp  = M_.endo_names(iflat)';                                     % ... and their names, so a gate can print which took it
d.fpmv    = fpmv;                                                       % ROW CO-W1: final boundary move; > 1e-14 with termfp = 41 = the CAP bound, NOT a fixed point
d.polish = npolish;
d.tolf    = options_.dynatol.f;
d.tolmode = tolmode;
d.ok      = oo.deterministic_simulation.status;
d.iter    = NaN;
if isfield(oo.deterministic_simulation, 'iterations')
    d.iter = oo.deterministic_simulation.iterations;
end
end

function fpmv = fb5_move(oo, iyhT, iyhD, ilaux, ilsrc, ipuT, ipuL, ipuU, ipuX, ipuA, iuT, iuD, iflat, ifT, ifD, ifX, ifB, frbnew)
% ROW FB.4/FB.5 (register 1.-617): the worst terminal boundary move, VERBATIM from the loop body (so PF_R1_LAST can read it before R1).
fpmv = 0;
if ~isempty(iyhT), fpmv = abs(oo.endo_simul(iyhD, end-1) - oo.endo_simul(iyhT, end)) / max(1, abs(oo.endo_simul(iyhD, end-1))); end
if ~isempty(ilaux)
    fpmv = max([fpmv; abs(oo.endo_simul(ilsrc, end-1) - oo.endo_simul(ilaux, end)) ./ max(1, abs(oo.endo_simul(ilsrc, end-1)))]);
end
if ~isempty(ipuT), pt = ipuL*(oo.endo_simul(ipuU, end-1) - oo.exo_simul(end-1, ipuX))/100 - oo.endo_simul(ipuA, end-1); fpmv = max(fpmv, abs(pt - oo.endo_simul(ipuT, end))/max(1, abs(pt))); end
% ROW CO-W1: the UIP terminal (ROW RV1.3) was in the loop's measure but not here, so a pass on which ONLY it moved took an R1 step the
% next pass discards (cost, never correctness: the loop's own fpmv carried it). Now verbatim again, with the generic flat set.
if ~isempty(iuT), pu3 = oo.endo_simul(iuD(1), end-1) - (oo.endo_simul(iuD(2), end-1) - oo.endo_simul(iuD(3), end-1)); fpmv = max(fpmv, abs(pu3 - oo.endo_simul(iuT, end))/max(1, abs(pu3))); end
if ~isempty(ifT), fpmv = max(fpmv, frb_move(oo, ifT, ifD, ifX, ifB, frbnew)); end   % ROW UF, verbatim with the loop
if ~isempty(iflat), fpmv = max([fpmv; abs(oo.endo_simul(iflat, end-1) - oo.endo_simul(iflat, end)) ./ max(1, abs(oo.endo_simul(iflat, end-1)))]); end
end

function fp = frb_fp(oo, ifD, ifX, ifB)
% ROW UF: AU_PV_FRB's closed-form fixed point from the SOLVED path at T: the flow at T (inflation at T+1, the terminal column) over 1 - beta
f = oo.endo_simul(ifD(1), end-1) - (oo.endo_simul(ifD(2), end-1) - oo.endo_simul(ifD(3), end-1)) - (oo.endo_simul(ifD(4), end) - oo.endo_simul(ifD(5), end)) ...
    - oo.exo_simul(end-1, ifX);
fp = f/(1 - ifB);
end

function mv = frb_move(oo, ifT, ifD, ifX, ifB, flowu)
% ROW UF COST: AU_PV_FRB's boundary move. flowu (the default): in FLOW units, (1 - beta) x the move over max(1, |flow|) -- the closed form is the
% flow over (1 - beta), so the plain measure carried the flow's round-off x 12.5; in flow units the test is the RV1.3 UIP terminal's own (that
% terminal IS its flow). ~flowu (PF_FRB_PLAIN=1): the UFL1 record's measure.
pf3 = frb_fp(oo, ifD, ifX, ifB);
if flowu
    mv = (1 - ifB)*abs(pf3 - oo.endo_simul(ifT, end))/max(1, (1 - ifB)*abs(pf3));
else
    mv = abs(pf3 - oo.endo_simul(ifT, end))/max(1, abs(pf3));
end
end

function b = frb_beta()
% ROW UF: beta_uip, the discount of build_joint_mce's AU_PV_FRB recursion, read once from the same source (auspac/ported/model_object.json)
persistent bb
if isempty(bb)
    PJ = jsondecode(fileread(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'ported', 'model_object.json')));
    bb = PJ.param(find(strcmp({PJ.param.name}, 'beta_uip'), 1)).value;
end
b = bb;
end
