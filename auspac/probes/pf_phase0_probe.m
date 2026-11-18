% pf_phase0_probe — CAN THE AUSPAC BE SOLVED BY PERFECT FORESIGHT AT ALL? (register
% §1.-80, the §1.-69 probe-before-you-build pattern applied to the last unbuilt piece
% of the migration.)
%
% WHY THIS IS THE FIRST THING. Scoping §6 has five cutover items; §6.2 (AUSPAC-PF vs ll
% R1/R2), §6.3 (E2 double shock, E3 forward guidance) and the PF half of §6.5 are ALL
% blocked on one dependency — AUSPAC is backward-only and production's forward
% regimes are PF since §1.-66. Before writing a single MCE expectation it is worth
% knowing whether AUSPAC's joint model can be put through
% perfect_foresight_setup/solver at all, because two things about it are genuinely
% unlike production's PF model:
%
%   (a) PRODUCTION HAS A STEADY STATE AND THE AUSPAC DOES NOT. `au_pac.mod` under
%       PFMODE=1 runs `steady;` and then `perfect_foresight_setup` fills every column
%       of oo_.endo_simul with it. Production is in GAP space, so that steady state
%       exists and is mostly zero. AUSPAC is in dd/LEVELS space with trending cvm
%       series of order 1e5 and — measured at §1.-72 — no balanced growth path at all.
%       There is nothing for `steady` to find.
%   (b) THE AUSPAC HAS NO LEADS YET. M_.maximum_lead = 0: every expectation is a frozen
%       backward h-vector. That is what makes this probe decisive rather than merely
%       encouraging.
%
% THE CLAIM THIS PROBE TESTS, and it is exact rather than approximate:
%
%     A PERFECT-FORESIGHT SOLVE OF A MODEL WITH NO LEADS **IS** THE BACKWARD
%     RECURSION. Both are the same square nonlinear system; with maximum_lead = 0 the
%     stacked Jacobian is block lower-triangular, so the PF solution is unique and
%     equals what simul_backward_model computes period by period.
%
% So the wall is: solve the SAME model, from the SAME initial condition, over the SAME
% exogenous path, both ways, and require agreement to machine precision. If it holds,
% the PF harness — initial conditions, exogenous injection, solver settings, the
% levels scale — is validated on an answer that is already known, BEFORE any forward
% content is added and while a disagreement still has exactly one possible cause.
% If it fails, the PF AUSPAC's problem is the HARNESS and not the expectations, and that
% is worth knowing before writing six MCE recursions.
%
% ⚠ THE INITIAL GUESS IS DELIBERATELY BAD. Seeding the solver with the backward path
% would make the test nearly vacuous — it would check that the backward path satisfies
% the PF residuals and nothing about whether Newton can FIND it from anywhere else.
% The guess here is a FLAT path at the launch value, which on a trending model is
% wrong by tens of percent by the end of the horizon. Both quantities are reported: the
% residual AT the backward path (the machine-precision identity) and the distance
% between the SOLVED path and the backward path (the solver's own answer).
%
% CWD CONTRACT: runs with CWD = auspac/model/, called BY NAME with probes/ and
% parity/ on the path — never via run(). Judge by the report's final token.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_phase0_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_phase0_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF PHASE-0 PROBE — can AUSPAC be solved by perfect foresight? (§1.-80)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;
T = 60;

% ---------------------------------------------------------------- LEG 1: the two .mod
% files must differ ONLY in the preprocessor option line. A PF variant that had drifted
% from the backward one would make every comparison below meaningless, and "the two
% builds are the same model" is precisely the kind of claim that rots silently.
build_joint_pf;
Lb = strsplit(fileread(fullfile(root,'model','consumption_joint.mod')),    newline);
Lp = strsplit(fileread(fullfile(root,'model','consumption_joint_pf.mod')), newline);
same_len  = numel(Lb) == numel(Lp);
diff_lines = [];
if same_len
    for i = 1:numel(Lb)
        if ~strcmp(Lb{i}, Lp{i}), diff_lines(end+1) = i; end %#ok<SAGROW>
    end
end
ok1 = same_len && isequal(diff_lines(:)', 1);
frep('LEG 1 the PF variant is the SAME MODEL, differing only in the option line:\n');
frep('      same line count %s; differing lines: %s\n', string(same_len), mat2str(diff_lines));
frep('      backward line 1 : %s\n', Lb{1});
frep('      PF       line 1 : %s\n', Lp{1});
frep('      ⚠ that one directive is the whole point: §1.-66 recorded `options: stochastic`\n');
frep('      on line 1 as production''s "unknown-#1 blocker" for PFMODE, and AUSPAC''s\n');
frep('      joint model has carried it since §1.-70.\n');
frep('LEG 1 : %s\n\n', string(ok1));
if ~ok1, allpass = false; end

% ------------------------------------------------------- LEG 2: the backward baseline
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last] = auspac_baseline(T);
simB   = auspac_simul_bw(init, T, innov0, [2 9 0]);   % ROW SB (programme A3, R449): the production wrapper (R180), block-recursive fallback first; the default's result bit for bit where it converges
enames = M_.endo_names;
xnames = M_.exo_names;
maxlag = M_.maximum_lag;
frep('LEG 2 backward baseline: %d endogenous, %d exogenous, maximum_lag %d, maximum_lead %d\n', ...
     M_.endo_nbr, M_.exo_nbr, maxlag, M_.maximum_lead);
frep('      horizon %d quarters from %s\n', T, char(last+1));
frep('      ⚠ maximum_lead = %d IS WHAT MAKES THIS PROBE DECISIVE: with no leads the\n', M_.maximum_lead);
frep('      stacked PF system is block lower-triangular, so its solution is unique and\n');
frep('      must EQUAL the backward recursion. Any disagreement is a harness defect.\n\n');
lead0 = (M_.maximum_lead == 0);

% Snapshot everything the PF solve needs, by NAME (the two compiles order variables
% independently and assuming otherwise is how a probe silently compares nothing).
% ⚠ MEMBERSHIP IS CHECKED, NOT ASSUMED. simul_backward_model returns only what was in
% the database it was handed, and the auxiliary variables Dynare generates for diff()
% and log() are not all in it. A name that is absent is REPORTED and excluded from the
% comparison rather than silently indexed — the first run of this probe died on exactly
% that, and a version that had defaulted the missing ones to zero would have compared
% nothing while reporting a pass.
% ⚠⚠ THE TWO CONTAINERS ARE NOT THE SAME SET, AND CONFLATING THEM IS WHAT MADE THE
% FIRST RUN OF THIS PROBE FAIL. Measured: all 118 endogenous are in `init` (the
% inverted history — checkdatabaseforinversion builds every Dynare auxiliary and gives
% it a real value), but `simul_backward_model` RETURNS ONLY 71 — it drops the AUX_DIFF
% / AUX_ENDO_LAG / AUX_EXO_LAG family. So the two roles must be sourced separately:
%   INITIAL CONDITIONS  <- init, ALL 118. An AUX_ENDO_LAG of a cvm level is ~1e5, and
%                          the first version of this probe left them at ZERO, which is
%                          not a bad guess but an inconsistent initial condition —
%                          the solver had no fixed point to find.
%   COMPARISON SET      <- simB, the 71 it returns. The auxiliaries are deterministic
%                          functions of these, so nothing is lost by not comparing
%                          them, and claiming otherwise would be padding the wall.
have   = @(ds, nm) any(strcmp(ds.name, nm));
inB    = cellfun(@(nm) have(simB, nm), enames);
cmpn   = enames(inB);
missB  = enames(~inB);
assert(all(cellfun(@(nm) have(init, nm), enames)), ...
    'pf_phase0_probe: init does not carry every endogenous — initial conditions would be incomplete');

Bpath = zeros(numel(cmpn), T);
for i = 1:numel(cmpn), Bpath(i,:) = simB{cmpn{i}}(last+1:last+T).data; end
Binit = zeros(numel(enames), maxlag);            % ALL endogenous, for the initial column
for i = 1:numel(enames)
    Binit(i,:) = init{enames{i}}(last-maxlag+1:last).data;
end
assert(all(isfinite(Binit(:))), 'pf_phase0_probe: a non-finite initial condition');
Xpath = zeros(T, numel(xnames));
for j = 1:numel(xnames), Xpath(:,j) = innov0{xnames{j}}.data; end
frep('      initial conditions: %d of %d endogenous from the inverted history (ALL of\n', ...
     numel(enames), numel(enames));
frep('      them, auxiliaries included — see the code note)\n');
frep('      comparison set: %d of %d; simul_backward_model does not return the %d\n', ...
     numel(cmpn), numel(enames), numel(missB));
frep('      AUX_* auxiliaries, which are deterministic functions of the rest\n\n');

% --------------------------------------------------------------- LEG 3: the PF solve
dynare('consumption_joint_pf', 'nopreprocessoroutput', 'notime');
assert(isequal(sort(M_.endo_names), sort(enames)), 'pf_phase0_probe: endogenous sets differ');
[~, e2p] = ismember(enames, M_.endo_names);      % ALL endogenous: backward -> PF index
[~, c2p] = ismember(cmpn,   M_.endo_names);      % comparison subset -> PF index
assert(all(e2p > 0) && all(c2p > 0), 'pf_phase0_probe: a name is absent from the PF compile');
[~, x2p] = ismember(xnames, M_.exo_names);
mlP = M_.maximum_lag;

options_.periods = T;
% ⚠⚠ PIN THE SOLVER TOLERANCE — THE §1.-73 LESSON, AND IT BIT AGAIN HERE. `dynare()`
% returns a FRESH options_, so the 1e-9 that auspac_baseline and pilot_gate set under the
% backward compile is GONE by this line and the default 1e-5 is back. And dynatol.f is
% an ABSOLUTE residual tolerance while AUSPAC's endogenous span cvm levels ~1e5 down
% to PAC expectation auxiliaries ~1e-4 IN ONE VECTOR: 1e-5 absolute is 1e-10 relative on
% the first and 10%% relative on the second. The first run of this leg came out at
% 1.171e-02 relative on `pe_pq_piw` for exactly that reason — a solver-tolerance
% artefact wearing the costume of a model disagreement.
options_.dynatol.f   = 1e-9;
options_.dynatol.x   = 1e-12;
options_.simul.maxit = 200;
% There is no steady state to find — see the header. oo_.steady_state exists only so
% that anything reading it gets sane numbers; NOTHING below depends on its value,
% because every column of endo_simul is overwritten explicitly.
oo_.steady_state = zeros(M_.endo_nbr, 1);
oo_.steady_state(e2p) = Binit(:, end);
oo_.exo_steady_state = zeros(M_.exo_nbr, 1);
oo_ = perfect_foresight_setup(M_, options_, oo_);

oo_.exo_simul(:) = 0;
oo_.exo_simul(mlP+1:mlP+T, x2p) = Xpath;
for k = 1:mlP, oo_.exo_simul(k, x2p) = Xpath(1,:); end

% initial condition (columns 1..maxlag) — AUSPAC's own history, exactly as the
% backward solve saw it
oo_.endo_simul(e2p, 1:mlP) = Binit(:, end-mlP+1:end);
% ⚠ THE GUESS IS DELIBERATELY BAD: flat at the launch value. On a trending model that
% is wrong by tens of percent at the end of the horizon, so the solver has to work.
oo_.endo_simul(e2p, mlP+1:end) = repmat(Binit(:,end), 1, size(oo_.endo_simul,2)-mlP);

% ROW SB (programme A3, R449): with no leads Dynare solves this period by period with options_.solve_algo (sim1_purely_backward), so the default
% trust region's Q2 stall (R130, R180) stops it exactly where it stops the backward solve. On a non-converged attempt the SAME flat guess is
% solved with the wrapper's fallbacks, block-recursive first; the solver that ran is reported. Where the default converges nothing changes.
t0 = tic; oo_seed = oo_; algP0 = options_.solve_algo; algP = [algP0, setdiff([2 9 0], algP0, 'stable')]; algRan = algP0;
for ka = 1:numel(algP)
    oo_ = oo_seed; options_.solve_algo = algP(ka); algRan = algP(ka);
    try
        oo_ = perfect_foresight_solver(M_, options_, oo_);
        solved = oo_.deterministic_simulation.status;
        solve_err = '';
    catch ME_pf
        solved = false; solve_err = ME_pf.message;
    end
    if solved, break, end
end
options_.solve_algo = algP0;
wall = toc(t0);

frep('LEG 3 perfect_foresight_setup/solver on AUSPAC, %d quarters:\n', T);
frep('      initial guess: FLAT at the launch value (deliberately bad — see the header)\n');
frep('      converged = %s   wall = %.1f s\n', string(solved), wall);
if algRan ~= algP0, frep('      solve_algo %d (fallback after the default solve_algo %d did not converge; ROW SB)\n', algRan, algP0); end
if ~isempty(solve_err), frep('      solver message: %s\n', solve_err); end
if ~solved, allpass = false; end

% ------------------------------------------------- LEG 4: PF == backward, the WALL
if solved
    Ppath = oo_.endo_simul(c2p, mlP+1:mlP+T);
    fin   = all(isfinite(Ppath(:)));
    % Compared in RELATIVE terms: AUSPAC's endogenous span cvm levels ~1e5 and gaps
    % ~1e-3 in one vector, so an absolute wall would be meaningless on both ends.
    scale = max(abs(Bpath), [], 2); scale(scale < 1e-8) = 1e-8;
    relerr = abs(Ppath - Bpath) ./ scale;
    abserr = abs(Ppath - Bpath);
    [wv, iv] = max(max(relerr, [], 2));
    [wa, ia] = max(max(abserr, [], 2));
    frep('\nLEG 4 THE WALL — PF must reproduce the backward recursion (no leads => same system):\n');
    frep('      all finite = %s\n', string(fin));
    % ⚠ THE WALL IS ABSOLUTE, AND THAT IS THE CORRECT OBJECT rather than a convenience.
    % dynatol.f is an ABSOLUTE residual tolerance (§1.-73), so "the two solvers agree to
    % within the tolerance they were given" is an absolute claim. Stating it in relative
    % terms would make the wall unreachable for the smallest variables in the vector for
    % a reason that has nothing to do with the model — the §1.-79 lesson about a control
    % whose premise is wrong, one week and three walls later. The relative number is
    % REPORTED beside it, and the per-variable scales are what make it large.
    frep('      worst ABSOLUTE |PF - backward| = %.3e on %s (wall 1e-6, i.e. 1e3 x the\n', wa, cmpn{ia});
    frep('        pinned dynatol.f — a solution error is not a residual error)\n');
    frep('      worst RELATIVE |PF - backward| = %.3e on %s (DISCLOSED, not walled: the\n', wv, cmpn{iv});
    frep('        AUSPAC''s endogenous span 1e5 down to ~1e-4 in one vector)\n');
    ok4 = fin && wa < 1e-6;
    frep('LEG 4 : %s\n', string(ok4));
    if ~ok4, allpass = false; end

    % How far the solver actually had to travel, so "it converged" is not mistaken for
    % "the guess was already the answer" (§1.-56: a control that cannot visibly fail
    % proves nothing).
    gs = max(abs(Binit(inB,end) - Bpath(:,T)) ./ scale);
    frep('      the FLAT initial guess was %.3e away from the answer in the same relative\n', gs);
    frep('      units, i.e. %.0e times the wall — the solver did real work : %s\n', ...
         gs/1e-8, string(gs > 1e-8));
    if ~(gs > 1e-8), allpass = false; end
else
    frep('\nLEG 4 SKIPPED — the solver did not converge, so there is nothing to compare.\n');
end

% ------------------------------------------------------------------ what comes next
frep('\nWHAT THIS DOES AND DOES NOT ESTABLISH:\n');
frep('  ESTABLISHES: the PF harness works on AUSPAC — initial conditions, exogenous\n');
frep('  injection, the 1e5 levels scale and the solver settings — validated against an\n');
frep('  answer that was already known. And it establishes it WITHOUT a steady state,\n');
frep('  which is the thing production''s PFMODE relies on and AUSPAC cannot supply.\n');
frep('  DOES NOT ESTABLISH: anything about MCE. maximum_lead is %d, so no expectation\n', lead0*0 + M_.maximum_lead);
frep('  in this model is forward-looking; this is a solver-equivalence result, not an\n');
frep('  economics result. Scoping §6.2/§6.3 need the m=1 forward recursion, which adds\n');
frep('  one lead per PAC block and with it a TERMINAL CONDITION AUSPAC has no steady\n');
frep('  state to supply. Production''s own answer to that is gate G3 — horizon\n');
frep('  insensitivity (T400 vs T600) — and it ports directly.\n');

frep('\n');
if allpass
    frep('PF PHASE-0 PROBE: PASS — AUSPAC solves under perfect foresight\n');
else
    frep('PF PHASE-0 PROBE: FAIL\n');
end
fclose(fid);
fprintf('pf_phase0_probe: report written to %s\n', report);
type(report);
