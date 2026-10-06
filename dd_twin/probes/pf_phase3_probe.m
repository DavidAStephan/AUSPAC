% pf_phase3_probe — WHY THE MCE TWIN SOLVES AT T=80 AND NOT AT T=160 (register §1.-81).
%
% ⚠ THIS PROBE MEASURES. IT DOES NOT FIX. Its whole job is to discriminate between the
% five candidates in research/model_build/dd_twin_port/dd_twin_pf_terminal_2026-08-21/DECISION_RULE.md, which was
% written BEFORE this file was run and is not edited afterwards. A test whose
% interpretation is chosen after the result is not a test.
%
% §1.-80 ruled out two explanations of LEG C's failure — the horizon exceeding T_valid,
% and the initial guess — and named the TERMINAL CONDITION as what was left. That naming
% is an INFERENCE. Three facts read out of the Dynare 7.0 source say the inference was
% made without the evidence that would settle it:
%
%   (1) sim1.m:151/158 — convergence is  norm(res,'Inf') < options_.dynatol.f,  an
%       ABSOLUTE test, on a model whose demand identity is written on cvm levels ~1e5
%       growing 0.85 %/q. The §1.-73 lesson, pointed at a new object.
%   (2) THE TERMINAL COLUMN OF endo_simul IS NEVER SOLVED. sim1.m writes only
%       endogenousvariables(:, maximum_lag+(1:periods)). So §1.-80's horizon
%       continuation — which padded with ooT0.endo_simul(:,end) — padded with the
%       LAUNCH LEVEL, not with the Q80 level. STAGE 1 measures the cliff that leaves.
%   (3) perfect_foresight_solver runs a HOMOTOPY LOOP whose base scenario is
%       oo_.steady_state repeated — an object the twin does not have. Only iteration 1
%       is an honest attempt. options_.no_homotopy makes the failure clean and makes
%       oo_.deterministic_simulation.error readable as that attempt's final residual.
%
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME. Judge by the report's token.
% ⚠ MATLAB segfaults at TEARDOWN after a PF run (§1.-66) — the exit code is not the
% verdict here and never was.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_phase3_probe: CWD must be dd_twin/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_phase3_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin PF PHASE-3 PROBE — WHY THE 2T SOLVE FAILS (§1.-81, diagnostic only)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('decision rule PRE-REGISTERED at research/dd_twin_pf_terminal_2026-08-21/DECISION_RULE.md\n');
frep('  candidates: A absolute-tolerance floor | B discontinuous continuation guess |\n');
frep('              C terminal condition | D path leaves the model domain | E conditioning/algo\n\n');

LADDER = [80 100 120 140 160];
Tmax   = max(LADDER);

% ---------------------------------------------------------------- the transform
binfo = build_joint_mce();

% -------------------------------------------------- the backward side (history + map)
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last] = twin_baseline(Tmax);
enames = M_.endo_names; xnames = M_.exo_names;
mlB    = M_.maximum_lag;
Binit  = zeros(numel(enames), mlB);
for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall = zeros(Tmax, numel(xnames));
for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end

% ------------------------------------------------------------------ compile the MCE model
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
ny   = M_.endo_nbr;
mlP  = M_.maximum_lag;
mldP = M_.maximum_lead;
ipe  = find(startsWith(M_.endo_names, 'PE_MCE_'));

[~, e2p] = ismember(enames, M_.endo_names);
[~, x2p] = ismember(xnames, M_.exo_names);
keep  = e2p > 0;
dropn = enames(~keep);
e2p   = e2p(keep);
BinitK = Binit(keep, :);
onlyMCE = setdiff(M_.endo_names, enames);

% =================================================================== STAGE 0: THE MAP
% ⚠ A MEASUREMENT §1.-80's PROBE DID NOT MAKE. It reported the backward-side drops (the
% 41 auxiliaries whose only reader was a retired growth-neutrality term) and stopped
% there. But Dynare NUMBERS its auxiliaries by equation index, and the transform adds
% ten equations, so the map is not injective in the other direction either. Every MCE
% endogenous with no counterpart in the backward model receives NO initial condition
% from history — it gets whatever the flat fill leaves. That is the same class of defect
% as §1.-80's own harness defect #1, and it has to be measured before anything is
% attributed to economics.
frep('STAGE 0  THE VARIABLE MAP, BOTH DIRECTIONS (a superset assumption is a defect, §1.-80)\n');
frep('  backward endogenous                        %d\n', numel(enames));
frep('  MCE endogenous                             %d\n', ny);
frep('  in BOTH (receive an initial condition)     %d\n', numel(e2p));
frep('  backward-only (dropped by the transform)   %d\n', numel(dropn));
frep('  MCE-only                                   %d   of which PE_MCE_* = %d\n', ...
     numel(onlyMCE), numel(ipe));
mceOnlyNonPE = onlyMCE(~startsWith(onlyMCE, 'PE_MCE_'));
frep('  ⚠ MCE-only and NOT a PE state              %d  — these carry NO history\n', numel(mceOnlyNonPE));
for i = 1:min(numel(mceOnlyNonPE), 60), frep('      %s\n', mceOnlyNonPE{i}); end
if numel(mceOnlyNonPE) > 60, frep('      ... and %d more\n', numel(mceOnlyNonPE)-60); end
frep('\n');

% -------- the equation -> variables map, for locating a residual ------------------
eqname = repmat({''}, ny, 1);
if isfield(M_, 'equations_tags') && ~isempty(M_.equations_tags)
    tg = M_.equations_tags;
    for r = 1:size(tg,1)
        if strcmp(tg{r,2}, 'name') && tg{r,1} >= 1 && tg{r,1} <= ny
            eqname{tg{r,1}} = tg{r,3};
        end
    end
end
eqvars = cell(ny,1);
rv = double(M_.dynamic_g1_sparse_rowval); cp = double(M_.dynamic_g1_sparse_colptr);
for j = 1:min(3*ny, numel(cp)-1)
    rows = rv(cp(j):cp(j+1)-1);
    v    = mod(j-1, ny) + 1;
    for r = rows(:)'
        eqvars{r}(end+1) = v;
    end
end
for e = 1:ny, eqvars{e} = unique(eqvars{e}); end

% ============================================== STAGE 1: THE CLIFF IN §1.-80's GUESS
% NEGATIVE CONTROL for candidate B: if this cliff is ~0 the candidate is dead and
% §1.-80's ruling-out of the guess stands exactly as written.
a0 = struct('e2p',e2p,'x2p',x2p,'ipe',ipe,'mlP',mlP,'mldP',mldP,'Binit',BinitK, ...
            'Xall',Xall,'ishk',0,'shock',0,'ny',ny);
oo80 = pf_solve3(80, a0, struct());
S80  = oo80.endo_simul;
g80  = [S80, repmat(S80(:,end), 1, 80)];            % §1.-80's continuation, verbatim
lastSolved = S80(:, mlP+80);
termCol    = S80(:, end);
pos  = lastSolved > 1e-8 & termCol > 1e-8;
lr   = abs(log(termCol(pos) ./ lastSolved(pos)));
[cliff, iw] = max(lr);
posn = find(pos); worst = M_.endo_names{posn(iw)};
frep('STAGE 1  THE CLIFF IN §1.-80''s CONTINUATION GUESS (negative control for candidate B)\n');
frep('  FACT, read out of sim1.m: the terminal column of endo_simul is NEVER SOLVED —\n');
frep('  sim1 writes only endogenousvariables(:, maximum_lag+(1:periods)). So the last\n');
frep('  column of a converged T-solve is still whatever the caller put there, which for\n');
frep('  the twin is Binit(:,end): THE LAUNCH LEVEL.\n');
frep('  T = 80 solve converged                     : %s\n', string(oo80.deterministic_simulation.status));
frep('  last SOLVED column (Q80) vs terminal column, worst |log ratio| = %.4f  on %s\n', cliff, worst);
frep('  i.e. §1.-80 padded 80 further quarters with a level %.1f%% away from where the\n', 100*(exp(-cliff)-1));
frep('  path actually was — a discontinuity, in a model written in diff(log(.)).\n');
frep('  VERDICT on B''s precondition: %s\n\n', string(cliff > 0.05));

% ==================================================== STAGE 2: THE HORIZON LADDER
% Three guess policies at the top rung, and a ladder under the one that is defensible.
% Cliff vs gradual is what discriminates A/C from E.
frep('STAGE 2  THE HORIZON LADDER — growth-continued guess, each rung seeding the next\n');
frep('  policy: extrapolate the LAST SOLVED column by the mean growth of the last 20\n');
frep('  solved quarters (geometric where the tail is strictly positive, linear where it\n');
frep('  is not). Continuous by construction, unlike the terminal-column pad.\n');
frep('  %-5s %-9s %-12s %-12s %-6s %-8s %s\n', 'T', 'converged', 'abs resid', 'rel resid', 'iter', 'wall s', 'worst equation @ period');
ladres = struct('T',{},'ok',{},'abs',{},'rel',{},'iter',{},'eq',{},'per',{},'nanflag',{});
% rung 1 is the STAGE 1 solve, reused rather than repeated
d80 = pf_resid3(oo80, 80, a0, eqname, eqvars, ny, mlP);
it80 = NaN; if isfield(oo80.deterministic_simulation,'iterations'), it80 = oo80.deterministic_simulation.iterations; end
frep('  %-5d %-9s %-12.3e %-12.3e %-6g %-8s %s @ Q%d\n', 80, string(oo80.deterministic_simulation.status), ...
     d80.abs, d80.rel, it80, '(stage1)', d80.eq, d80.per);
ladres(end+1) = struct('T',80,'ok',oo80.deterministic_simulation.status,'abs',d80.abs,'rel',d80.rel, ...
                       'iter',it80,'eq',{d80.eq},'per',d80.per,'nanflag',d80.nanflag);
prev = S80; prevT = 80;
for r = 2:numel(LADDER)
    Tn  = LADDER(r);
    opt = struct('guess', grow_continue3(prev, mlP, prevT, Tn, mldP));
    t0 = tic; oo = pf_solve3(Tn, a0, opt); wall = toc(t0);
    d  = pf_resid3(oo, Tn, a0, eqname, eqvars, ny, mlP);
    ok = oo.deterministic_simulation.status;
    it = NaN; if isfield(oo.deterministic_simulation,'iterations'), it = oo.deterministic_simulation.iterations; end
    frep('  %-5d %-9s %-12.3e %-12.3e %-6g %-8.1f %s @ Q%d\n', Tn, string(ok), d.abs, d.rel, it, wall, d.eq, d.per);
    ladres(end+1) = struct('T',Tn,'ok',ok,'abs',d.abs,'rel',d.rel,'iter',it,'eq',{d.eq},'per',d.per,'nanflag',d.nanflag); %#ok<AGROW>
    if ok, prev = oo.endo_simul; prevT = Tn; end
end
frep('\n');

% §1.-80's own policy at the top rung, for the direct comparison B asks for
t0 = tic; ooB = pf_solve3(Tmax, a0, struct('guess', g80)); wallB = toc(t0);
dB  = pf_resid3(ooB, Tmax, a0, eqname, eqvars, ny, mlP);
t0 = tic; ooF = pf_solve3(Tmax, a0, struct()); wallF = toc(t0);
dF  = pf_resid3(ooF, Tmax, a0, eqname, eqvars, ny, mlP);
frep('  the same top rung under the two guesses §1.-80 tried:\n');
frep('  %-28s %-9s %-12s %-12s %-8s %s\n', 'guess policy', 'converged', 'abs resid', 'rel resid', 'wall s', 'worst equation @ period');
frep('  %-28s %-9s %-12.3e %-12.3e %-8.1f %s @ Q%d\n', '§1.-80 terminal-column pad', string(ooB.deterministic_simulation.status), dB.abs, dB.rel, wallB, dB.eq, dB.per);
frep('  %-28s %-9s %-12.3e %-12.3e %-8.1f %s @ Q%d\n', 'flat at launch (Phase-0)', string(ooF.deterministic_simulation.status), dF.abs, dF.rel, wallF, dF.eq, dF.per);
frep('\n');

% ============================================= STAGE 3: PE CONVERGENCE INSIDE THE WINDOW
% ⚠ RUNS WHATEVER THE LADDER SAYS. It is the only DIRECT measurement of the object
% §1.-80 named, and the pre-registered rule reads it on its own terms.
frep('STAGE 3  HAS PE CONVERGED BY ITS OWN END? (direct test of candidate C, unconditional)\n');
frep('  PE* = ec*g/(1-(1-ec)*beta) with g MEASURED from that host''s own target drift on\n');
frep('  the no-shock baseline — derived from the model''s own path, never typed (§1.-70).\n');
frep('  Two independent computations of PE*: the closed form, and the numerically summed\n');
frep('  sum_k ((1-ec)*beta)^k * ec * dTARGET_{t+k} off the solved path. They must agree.\n');
frep('  %-12s %-8s %-10s %-11s %-11s %-11s %-11s %-11s %s\n', ...
     'host', 'ec', 'g (/q)', 'PE* closed', 'PE* summed', 'PE @Q20', 'PE @Q40', 'PE @Q80', '|PE_T-PE*|/|PE*|');
Yb = oo80.endo_simul;
for k = 1:binfo.n_hosts
    pv  = sprintf('PE_MCE_%s', binfo.hosts{k});
    iP  = find(strcmp(M_.endo_names, pv), 1);
    iT  = find(strcmp(M_.endo_names, binfo.target{k}), 1);
    ec  = M_.params(strcmp(M_.param_names, binfo.ec{k}));
    tgt = Yb(iT, mlP+1:mlP+80);
    dT  = diff(tgt);
    g   = mean(dT(end-19:end));
    a   = (1-ec)*binfo.beta;
    pstar_c = ec*g/(1-a);
    kk = 0:(numel(dT)-21);
    pstar_s = sum((a.^kk) .* dT(21:end));
    pe  = Yb(iP, mlP+1:mlP+80);
    rel = abs(pe(end)-pstar_c)/max(abs(pstar_c), eps);
    frep('  %-12s %-8.4f %-10.3e %-11.3e %-11.3e %-11.3e %-11.3e %-11.3e %.3f\n', ...
         binfo.hosts{k}, ec, g, pstar_c, pstar_s, pe(20), pe(40), pe(80), rel);
end
frep('\n  READING (pre-registered): a large |PE_T - PE*|/|PE*| means the ZERO terminal\n');
frep('  condition is binding INSIDE the window a parity exercise reports, and LEG C was\n');
frep('  never going to pass on those numbers whatever the solver did. PE_t ~ PE* across\n');
frep('  the window means the wedge is confined to the last quarters and C is weak.\n\n');

% ================================================= STAGE 4: THE SOLVER ALGORITHM
% Cheap, and it is the only thing that separates E from A/C.
frep('STAGE 4  stack_solve_algo ALTERNATIVES at T = %d (separates candidate E)\n', Tmax);
frep('  %-6s %-9s %-12s %-8s %s\n', 'algo', 'converged', 'abs resid', 'wall s', 'note');
gtop = [];
if ~isempty(prev) && prevT == Tmax, gtop = prev; else, gtop = g80; end
for algo = [0 2 7]
    t0 = tic;
    try
        ooA = pf_solve3(Tmax, a0, struct('guess', gtop, 'algo', algo));
        dA  = pf_resid3(ooA, Tmax, a0, eqname, eqvars, ny, mlP);
        frep('  %-6d %-9s %-12.3e %-8.1f %s\n', algo, string(ooA.deterministic_simulation.status), dA.abs, toc(t0), '');
    catch ME
        frep('  %-6d %-9s %-12s %-8.1f %s\n', algo, 'error', 'n/a', toc(t0), ME.message);
    end
end
frep('\n');

% ================================================= STAGE 5: THE SCALE OF THE WALL
frep('STAGE 5  WHAT 1e-9 MEANS ON THIS MODEL (context for candidate A)\n');
frep('  dynatol.f is ABSOLUTE (§1.-73). The scale of the equation carrying the worst\n');
frep('  residual is what decides whether 1e-9 is a tight test or an impossible one.\n');
for r = 1:numel(ladres)
    frep('  T = %-4d worst equation %-22s @ Q%-4d  abs %.3e  its own scale %.3e  ratio %.3e\n', ...
         ladres(r).T, ladres(r).eq, ladres(r).per, ladres(r).abs, ...
         ladres(r).abs/max(ladres(r).rel, realmin), ladres(r).rel);
end
frep('\n');

% ------------------------------------------------------------------ THE VERDICT
frep('THE VERDICT, read through the PRE-REGISTERED rule and nothing else\n');
anyNaN = any([ladres.nanflag]) || dB.nanflag || dF.nanflag;
topOK  = ladres(end).ok;
fires  = {};
if anyNaN, fires{end+1} = 'D (a residual is NaN/Inf — the path leaves the model domain)'; end
if topOK && ~ooB.deterministic_simulation.status
    fires{end+1} = 'B (the growth-continued guess converges where §1.-80''s continuation does not)';
end
if ~topOK && ladres(end).abs > 1e-9 && ladres(end).abs < 1e-6 && ladres(end).rel <= 1e-13
    fires{end+1} = 'A (stall at an absolute wall the model''s own scale cannot meet)';
end
if ~topOK && ladres(end).abs > 1e-6 && (contains(ladres(end).eq,'PE_MCE_') || ladres(end).per > 0.9*Tmax)
    fires{end+1} = 'C (large residual on a PE equation / near the terminal period)';
end
if isempty(fires), fires{end+1} = 'NONE OF THE PRE-REGISTERED SIGNATURES — report as such, do not improvise one'; end
for i = 1:numel(fires), frep('  FIRES: %s\n', fires{i}); end
frep('\n  ⚠ This probe is DIAGNOSTIC. It walls nothing and it fixes nothing. R6 stands:\n');
frep('  a PF path certifies EXISTENCE only, never uniqueness.\n');
frep('\nPF PHASE-3 PROBE: MEASURED\n');
fclose(fid);
fprintf('pf_phase3_probe: report written to %s\n', report);
type(report);


% =====================================================================================
function oo = pf_solve3(Tn, a, opt)
% One perfect-foresight solve of the MCE twin, instrumented. Kept a real function so its
% dependencies are explicit — §1.-80's harness defect #2 was a LOCAL function in a script
% seeing neither the workspace nor the Dynare globals, and the report faithfully recorded
% that as a failure to converge.
global M_ options_ oo_
options_.periods     = Tn;
options_.dynatol.f   = 1e-9;      % ABSOLUTE (§1.-73) — pinned on EVERY solve, because
options_.dynatol.x   = 1e-12;     % dynare() hands back a fresh options_ each compile
options_.simul.maxit = 200;
options_.no_homotopy = true;      % only iteration 1 is an honest attempt on a model with
                                  % no steady state; the rest interpolates to a non-solution
if isfield(opt, 'algo'), options_.stack_solve_algo = opt.algo; else, options_.stack_solve_algo = 0; end
oo_.steady_state = zeros(M_.endo_nbr,1);
oo_.steady_state(a.e2p) = a.Binit(:,end);
oo_.steady_state(a.ipe) = 0;
oo_.exo_steady_state    = zeros(M_.exo_nbr,1);
oo = perfect_foresight_setup(M_, options_, oo_);
oo.exo_simul(:) = 0;
oo.exo_simul(a.mlP+1:a.mlP+Tn, a.x2p) = a.Xall(1:Tn,:);
if a.ishk > 0
    oo.exo_simul(a.mlP+1, a.x2p(a.ishk)) = oo.exo_simul(a.mlP+1, a.x2p(a.ishk)) + a.shock;
end
for kk = 1:a.mlP, oo.exo_simul(kk, a.x2p) = a.Xall(1,:); end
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
oo.endo_simul(a.e2p, 1:a.mlP) = a.Binit(:, end-a.mlP+1:end);   % the initial condition always wins
if isfield(opt, 'termPE') && ~isempty(opt.termPE)
    oo.endo_simul(a.ipe, end) = opt.termPE;
end
oo = perfect_foresight_solver(M_, options_, oo);
end


function G = grow_continue3(Y, mlP, Tprev, Tn, mldP)
% Continue a converged T-solution to a longer horizon by its OWN measured growth.
% ⚠ THE POINT OF THIS FUNCTION. §1.-80 padded with Y(:,end) — which sim1.m never solved,
% so it is the launch level, not the Q-Tprev level. On a model in diff(log(.)) that pad
% asks the solver to believe a ~50 % level step in one quarter. Here the pad is the last
% SOLVED column carried forward at the mean growth of the last 20 solved quarters:
% geometric where the tail is strictly positive, linear where it is not (gaps, growth
% rates and the PE states are legitimately signed). Continuous by construction.
% This changes the STARTING POINT only — the converged path still satisfies the same
% equations.
S  = Y(:, mlP+(1:Tprev));
ny = size(S,1);
K  = min(20, Tprev);
G  = zeros(ny, mlP + Tn + mldP);
G(:, 1:mlP)             = Y(:, 1:mlP);
G(:, mlP+(1:Tprev))     = S;
nx = Tn + mldP - Tprev;
for i = 1:ny
    tail = S(i, end-K+1:end);
    if all(tail > 1e-10)
        r = (tail(end)/tail(1))^(1/(K-1));
        if ~isfinite(r), r = 1; end
        r = min(max(r, 0.95), 1.05);
        G(i, mlP+Tprev+(1:nx)) = tail(end) * r.^(1:nx);
    else
        d = (tail(end)-tail(1))/(K-1);
        if ~isfinite(d), d = 0; end
        G(i, mlP+Tprev+(1:nx)) = tail(end) + d*(1:nx);
    end
end
end


function d = pf_resid3(oo, Tn, a, eqname, eqvars, ny, mlP)
% Locate the worst stacked residual: value, equation, period, and the equation's OWN
% scale. The last of these is the whole point — an absolute residual means nothing
% without it, which is the §1.-73 / §1.-80 lesson stated as a measurement.
global M_ options_
y0 = oo.endo_simul(:, mlP);
if M_.maximum_lead > 0, yT = oo.endo_simul(:, mlP+Tn+1); else, yT = NaN(ny,1); end
yy = oo.endo_simul(:, mlP+(1:Tn));
try
    res = perfect_foresight_problem(yy(:), y0, yT, oo.exo_simul, M_.params, oo.steady_state, Tn, M_, options_);
catch
    d = struct('abs',NaN,'rel',NaN,'eq','<residual not computable>','per',0,'nanflag',true);
    return
end
R = reshape(res, ny, Tn);
d.nanflag = any(~isfinite(R(:)));
Rw = R; Rw(~isfinite(Rw)) = Inf;
[~, lin] = max(abs(Rw(:)));
[e, t]   = ind2sub([ny Tn], lin);
d.abs = abs(R(e,t));
nm = eqname{e}; if isempty(nm), nm = sprintf('eq#%d', e); end
d.eq = nm; d.per = t;
vs = eqvars{e};
cols = max(1, mlP+t-1) : min(size(oo.endo_simul,2), mlP+t+1);
sc = max(max(abs(oo.endo_simul(vs, cols))));
if isempty(sc) || ~isfinite(sc) || sc == 0, sc = 1; end
d.rel = d.abs / sc;
end
