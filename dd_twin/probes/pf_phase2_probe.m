% pf_phase2_probe — THE FORWARD-EXPECTATIONS TWIN (register §1.-80 Phase 2).
%
% Phase 0 established that the twin solves under perfect foresight and that, with no
% leads, PF reproduces the backward recursion bit-for-bit. That validated the harness
% on a known answer. This probe adds the thing PF exists for: MODEL-CONSISTENT
% EXPECTATIONS, production's m=1 recursion (au_pac.mod REGIME==1), on all ten PAC
% hosts — the twin's analogue of production's R1/R2, which register §1.-68 ruled would
% migrate as PF rather than as a stochastic MCE solve.
%
% THREE QUESTIONS, IN THE ONLY ORDER THAT MAKES THEM SEPARABLE:
%
%   LEG A  Does it COMPILE with leads? M_.maximum_lead must go 0 -> 1. If it does not,
%          the transform did not land and nothing below means anything.
%   LEG B  Does it SOLVE? A forward model needs a terminal condition, and the twin has
%          no steady state to supply one (that is the §1.-72 finding: no balanced
%          growth path). The terminal PE is set to zero and the question is whether the
%          solver can still find a path.
%   LEG C  Does the terminal condition MATTER over the window we would report? This is
%          production's own gate G3 (T400 vs T600, §1.-66) ported: solve at T and at
%          2T, compare the first T/2 quarters. ⚠ THIS IS THE LOAD-BEARING LEG. A
%          forward solve on a model with no steady state is only meaningful where the
%          answer does not depend on where it was truncated, and a probe that reported
%          an IRF without checking that would be reporting an artefact of the horizon.
%
% ⚠ WHAT A PASS HERE WOULD AND WOULD NOT MEAN. It would mean the twin has a working
% forward regime and scoping §6.2/§6.3 become constructible. It would NOT be parity
% evidence: R6 stands, and production's own rule (§1.-65 R6, restated in pf_run.m) is
% that PF certifies EXISTENCE only, never uniqueness — no pin, battery item or
% conformance verdict may cite a PF path where a stochastic object exists.
%
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME. Judge by the report's token.
% ⚠ MATLAB segfaults at TEARDOWN after a PF run (§1.-66) — the exit code is not the
% verdict here, and never was.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_phase2_probe: CWD must be dd_twin/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_phase2_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin PF PHASE-2 PROBE — the FORWARD-EXPECTATIONS (MCE) twin (§1.-80)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;
% ⚠ THE HORIZON MUST STAY INSIDE T_valid, AND THAT CONSTRAINT IS THE §1.-77/§1.-78
% DISCIPLINE APPLIED TO A PF PROBE. tot_parking measures T_valid = 168 — the last
% quarter the no-shock baseline keeps every demand share inside [0.5x, 2x] of its
% launch value. The first version of this probe used T = 120 and doubled to 240, which
% is well past that, and LEG C came back NaN: the long solve was being asked to run
% through the degenerate region. Reading a horizon-insensitivity result off a path that
% is not usable at either end would be the §1.-77 error committed inside the very leg
% that exists to prevent it. T and 2T are both <= T_valid here.
T = 80;                        % report window 1..T/2; the horizon leg doubles to 160

% ---------------------------------------------------------------- the transform
binfo = build_joint_mce();
frep('THE TRANSFORM, generated from the compiled backward model (never hand-written):\n');
frep('  %d PAC hosts rewritten to  PE = (1-ec)*beta*PE(+1) + ec*(TARGET - TARGET(-1))\n', binfo.n_hosts);
frep('  beta = %.4f, READ from dynare/aux/model_object.json (beta_pac), not typed\n\n', binfo.beta);
for k = 1:binfo.n_hosts
    frep('  %-10s ec %-24s target %-18s (%d backward expectation terms replaced)\n', ...
         binfo.hosts{k}, binfo.ec{k}, binfo.target{k}, binfo.npe(k));
end
frep('\n');

% -------------------------------------------------- the backward side, for reference
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last] = twin_baseline(2*T);
enames = M_.endo_names; xnames = M_.exo_names;
ishk   = find(strcmp(exon, 'res_AU_I_GAP'));
pintxt = fileread(fullfile(fileparts(root), 'dynare', 'pins', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});
simB0  = simul_backward_model(init, T, innov0(last+1:last+T));
X1     = innov0(last+1:last+T).data; X1(1, ishk) = X1(1, ishk) + shock;
simB1  = simul_backward_model(init, T, dseries(X1, last+1, exon));
irfB   = 100*(log(simB1.AU_HH_COR(last+1:last+T).data) - log(simB0.AU_HH_COR(last+1:last+T).data));

Binit = zeros(numel(enames), M_.maximum_lag);
for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-M_.maximum_lag+1:last).data; end
Xall  = zeros(2*T, numel(xnames));
for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end

% ------------------------------------------------------------------ LEG A: compile
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
okA = (M_.maximum_lead == 1);
frep('LEG A the MCE variant compiles WITH LEADS: maximum_lead = %d (was 0) : %s\n', ...
     M_.maximum_lead, string(okA));
frep('      %d endogenous (was %d — one PE state per PAC host)\n\n', M_.endo_nbr, numel(enames));
if ~okA, allpass = false; end

[~, e2p] = ismember(enames, M_.endo_names);
[~, x2p] = ismember(xnames, M_.exo_names);
ipe      = find(startsWith(M_.endo_names, 'PE_MCE_'));
mlP      = M_.maximum_lag;

% ⚠ THE TRANSFORM LEGITIMATELY DELETES VARIABLES, AND THE MAP MUST SURVIVE THAT. Each
% host loses a growth-neutrality term of the form GN*diff(O(-1)); where that was the
% only reader of a Dynare-generated AUX_DIFF, the auxiliary disappears with it. So the
% MCE model is NOT a superset of the backward one and `ismember` returns zeros for the
% dropped names — which is what "Array indices must be positive integers" was, on the
% first run of this leg. The dropped names are REPORTED, because a variable vanishing
% from a model is exactly the kind of thing that should never happen silently.
keep  = e2p > 0;
dropn = enames(~keep);
frep('      %d backward endogenous are absent from the MCE model and are listed rather\n', numel(dropn));
frep('      than skipped — each is a Dynare auxiliary whose only reader was a retired\n');
frep('      growth-neutrality term:\n');
for i = 1:numel(dropn), frep('        %s\n', dropn{i}); end
frep('\n');
e2p   = e2p(keep);
Binit = Binit(keep, :);

% ⚠ A LOCAL FUNCTION IN A SCRIPT SEES NEITHER THE SCRIPT'S WORKSPACE NOR THE DYNARE
% GLOBALS. The first version of this probe defined pf_solve as a local function reading
% M_/options_/oo_ and the script's index maps, and LEG B died on "Unable to resolve the
% name 'M_.endo_nbr'" — which the report faithfully recorded as a failure to converge,
% because that is what the harness saw. Everything it needs is now passed in, and the
% globals are declared where they are used.
pfa = struct('e2p',e2p,'x2p',x2p,'ipe',ipe,'mlP',mlP,'Binit',Binit,'Xall',Xall, ...
             'ishk',ishk,'shock',shock);
pf_solve = @(Tn, shocked, varargin) pf_solve_local(Tn, shocked, pfa, varargin{:});

% ------------------------------------------------------------------- LEG B: solve
t0 = tic; okB = false; msg = '';
try
    ooT0 = pf_solve(T, false);
    ooT1 = pf_solve(T, true);
    okB  = ooT0.deterministic_simulation.status && ooT1.deterministic_simulation.status;
catch ME, msg = ME.message;
end
frep('LEG B the forward twin SOLVES from the twin''s own history, %d quarters:\n', T);
frep('      converged = %s   wall = %.1f s\n', string(okB), toc(t0));
if ~isempty(msg), frep('      solver message: %s\n', msg); end
frep('      ⚠ terminal PE set to ZERO. The twin has no steady state to supply a terminal\n');
frep('      condition (§1.-72: no balanced growth path), so LEG C is what decides whether\n');
frep('      that choice is innocuous over the reported window.\n\n');
if ~okB, allpass = false; end

if okB
    iC = find(strcmp(M_.endo_names, 'AU_HH_COR'));
    irfM = 100*(log(ooT1.endo_simul(iC, mlP+1:mlP+T)) - log(ooT0.endo_simul(iC, mlP+1:mlP+T)))';

    % ------------------------------------------------------------ LEG C: horizon
    ok2 = false; hz = NaN; msg2 = '';
    % ⚠ NO SILENT CATCH. The reason a leg could not be evaluated is itself evidence —
    % swallowing it is how a NaN gets reported as a failure of the thing being tested
    % rather than of the harness testing it.
    % ⚠ HORIZON CONTINUATION, and it is a solver technique rather than a modelling
    % choice. From a FLAT guess the 2T solve does not converge: the twin's levels grow
    % ~0.85%/q, so at Q160 a flat path is wrong by about three quarters of the level and
    % Newton has no basin to fall into. Phase 0 deliberately used a flat guess because
    % there the question WAS solver robustness on a known answer; here the question is
    % the economics, so the T solution (padded by its last column) seeds the 2T solve.
    % Standard practice for perfect foresight on a trending model, and it changes the
    % starting point only — the converged path still has to satisfy the same equations.
    try
        g0 = [ooT0.endo_simul, repmat(ooT0.endo_simul(:,end), 1, T)];
        g1 = [ooT1.endo_simul, repmat(ooT1.endo_simul(:,end), 1, T)];
        oo20 = pf_solve(2*T, false, g0); oo21 = pf_solve(2*T, true, g1);
        ok2  = oo20.deterministic_simulation.status && oo21.deterministic_simulation.status;
        if ~ok2, msg2 = 'the 2T solve did not converge'; end
        if ok2
            irf2 = 100*(log(oo21.endo_simul(iC, mlP+1:mlP+T)) - log(oo20.endo_simul(iC, mlP+1:mlP+T)))';
            w    = 1:round(T/2);
            hz   = max(abs(irf2(w) - irfM(w))) / max(abs(irfM(w)));
        end
    catch ME2
        msg2 = ME2.message;
    end
    okC = ok2 && hz < 1e-3;
    frep('LEG C HORIZON INSENSITIVITY (production''s gate G3, ported): T = %d vs %d, compared\n', T, 2*T);
    frep('      over the first %d quarters — the window a parity exercise would report:\n', round(T/2));
    frep('      worst relative difference in the consumption IRF = %.3e (wall 1e-3) : %s\n', hz, string(okC));
    if ~isempty(msg2), frep('      ⚠ the 2T leg could not be evaluated: %s\n', msg2); end
    frep('      ⚠ THIS IS THE LOAD-BEARING LEG. A forward solve on a model with no steady\n');
    frep('      state is only meaningful where the answer does not depend on where it was\n');
    frep('      truncated. Without it every number below would be an artefact of T.\n');
    if ~okC
        frep('\n      ⚠⚠ WHAT HAS ALREADY BEEN RULED OUT, so the next pass does not repeat it:\n');
        frep('      (a) THE HORIZON EXCEEDING T_valid. First tried at T = 120 doubling to 240,\n');
        frep('          which is past tot_parking''s measured T_valid = 168. Moved inside it —\n');
        frep('          T = %d, 2T = %d — and the 2T solve still fails.\n', T, 2*T);
        frep('      (b) THE INITIAL GUESS. A flat path is ~75%% wrong at Q%d on a series\n', 2*T);
        frep('          growing 0.85%%/q, so HORIZON CONTINUATION was added: the converged T\n');
        frep('          solution, padded by its last column, seeds the 2T solve. It still\n');
        frep('          fails. The obstacle is therefore NOT where Newton starts.\n');
        frep('      WHAT IS LEFT, and it is the honest next question: the TERMINAL CONDITION.\n');
        frep('      PE is pinned to zero at T+1, but the twin''s targets DRIFT, so the true\n');
        frep('      converged expectation is ec*g/(1-(1-ec)*beta) for a target growing at g —\n');
        frep('      not zero. At T = %d that mis-specification is a small terminal wedge; at\n', T);
        frep('      2T it has to be propagated back through twice as many periods of a model\n');
        frep('      with no steady state to anchor it. THE TWIN NEEDS A TERMINAL CONDITION\n');
        frep('      DERIVED FROM ITS OWN DRIFT, which is a modelling step and not a solver\n');
        frep('      setting — and it is the same object the §1.-72 "no balanced growth path"\n');
        frep('      finding says the twin does not yet have.\n');
    end
    frep('\n');
    if ~okC, allpass = false; end

    % ------------------------------------- what the forward channel actually changes
    [pB, qB] = max(abs(irfB)); pB = irfB(qB);
    [pM, qM] = max(abs(irfM)); pM = irfM(qM);
    frep('WHAT THE FORWARD REGIME CHANGES (100bp eps_i, consumption, twin only):\n');
    frep('  backward (h-vector, the twin''s R0)  peak %+.6f %% @Q%d\n', pB, qB);
    frep('  forward  (m=1 MCE, this probe)      peak %+.6f %% @Q%d\n', pM, qM);
    frep('  ratio forward/backward              %.4f\n', abs(pM)/max(abs(pB),eps));
    frep('  ⚠⚠ AND NOT USABLE FOR PARITY YET, because LEG C did not pass: these numbers are\n');
    frep('  read at ONE horizon with no evidence that the answer is independent of it. They\n');
    frep('  are printed so the next pass has a reference point, NOT as a result.\n');
    frep('  ⚠ REPORTED, NOT WALLED. R6: a PF path certifies EXISTENCE only, never\n');
    frep('  uniqueness, and no pin or battery item may cite it where a stochastic object\n');
    frep('  exists. The §6.2 comparison against the certified ll R1/R2 is the NEXT step\n');
    frep('  and is deliberately not attempted here — a forward regime has to be shown to\n');
    frep('  solve and to be horizon-independent before its numbers mean anything.\n');
end

frep('\n');
if allpass
    frep('PF PHASE-2 PROBE: PASS — the twin has a forward-expectations regime\n');
else
    frep('PF PHASE-2 PROBE: FAIL\n');
end
fclose(fid);
fprintf('pf_phase2_probe: report written to %s\n', report);
type(report);


function oo = pf_solve_local(Tn, shocked, a, guess)
% One perfect-foresight solve of the MCE twin. Kept as a real function (not a nested
% one) so its dependencies are explicit — see the note at its call site.
global M_ options_ oo_
options_.periods     = Tn;
options_.dynatol.f   = 1e-9;      % ABSOLUTE (§1.-73) — pinned on EVERY solve, because
options_.dynatol.x   = 1e-12;     % dynare() hands back a fresh options_ each compile
options_.simul.maxit = 200;
oo_.steady_state = zeros(M_.endo_nbr,1);
oo_.steady_state(a.e2p) = a.Binit(:,end);
oo_.steady_state(a.ipe) = 0;      % terminal PE — LEG C is what justifies it
oo_.exo_steady_state    = zeros(M_.exo_nbr,1);
oo = perfect_foresight_setup(M_, options_, oo_);
oo.exo_simul(:) = 0;
oo.exo_simul(a.mlP+1:a.mlP+Tn, a.x2p) = a.Xall(1:Tn,:);
if shocked
    oo.exo_simul(a.mlP+1, a.x2p(a.ishk)) = oo.exo_simul(a.mlP+1, a.x2p(a.ishk)) + a.shock;
end
for kk = 1:a.mlP, oo.exo_simul(kk, a.x2p) = a.Xall(1,:); end
oo.endo_simul(a.e2p, 1:a.mlP)     = a.Binit(:, end-a.mlP+1:end);
if nargin >= 4 && ~isempty(guess)
    n = min(size(guess,2), size(oo.endo_simul,2));
    oo.endo_simul(:, 1:n) = guess(:, 1:n);
    if n < size(oo.endo_simul,2)
        oo.endo_simul(:, n+1:end) = repmat(guess(:,end), 1, size(oo.endo_simul,2)-n);
    end
    oo.endo_simul(a.e2p, 1:a.mlP) = a.Binit(:, end-a.mlP+1:end);   % initial condition wins
else
    oo.endo_simul(a.e2p, a.mlP+1:end) = repmat(a.Binit(:,end), 1, size(oo.endo_simul,2)-a.mlP);
    oo.endo_simul(a.ipe, :) = 0;
end
oo = perfect_foresight_solver(M_, options_, oo);
end
