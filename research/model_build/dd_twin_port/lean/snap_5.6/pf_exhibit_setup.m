function S = pf_exhibit_setup(T, bwfn)
% pf_exhibit_setup — the common setup every §6.2/§6.3/§6.5 PF exhibit needs, factored
% once so the three exhibit scripts cannot drift apart on it. Register §1.-86 (stage 1
% of the roadmap; the §1.-85 configuration reproduced verbatim from pf_phase2_probe).
%
% ⚠ THE ORDERING IS LOAD-BEARING: backward simulations must run while the BACKWARD
% model is current in the globals — `simul_backward_model` reads global M_, and after
% the MCE compile M_ has maximum_lead = 1 and is a different model. So an exhibit's
% backward work is passed in as `bwfn`, a function handle called with the partial S
% (init/innov0/exon/last/ishk/shock/T) at exactly the point in the sequence where the
% backward model is compiled and current; its result is returned as S.bw.
%
% WHAT IT DOES, in the phase-2 probe's own order:
%   1. build_joint_mce()               — the MCE variant, GENERATED from the compiled
%                                        backward model (never hand-written)
%   2. compile the backward joint      — the auspac's R0, for reference sims
%   3. auspac_baseline(2*T)              — the shared inversion-then-forward baseline, at
%                                        WHATEVER auspac_baseline's defaults now are. The
%                                        resolved options come back as S.bdesc so an exhibit
%                                        REPORTS the baseline it ran instead of typing one.
%                                        [superseded] this line read "opts.trend DEFAULT
%                                        FALSE — the flip is a stacked principal decision,
%                                        NOT taken here"; the flip was ruled at §1.-87 and
%                                        executed at §1.-88, and the line stood five sessions
%                                        past it until §1.-119.
%   4. compile the MCE variant, map it — pf_map_auspac (the §1.-81 both-directions map)
%   5. derive PESTAR ONCE at 2T        — §1.-85's doctrine: the terminal condition is a
%                                        property of the MODEL, derived at the longest
%                                        reachable horizon and HELD FIXED at every
%                                        horizon and in shocked + unshocked runs.
%                                        Deriving it per run measured 10x the wrong way.
%
% Returned struct S:
%   bdesc                       — auspac_baseline's RESOLVED options for this run (res_carry,
%                                 res_window, res_decay, trend, eff_regime, rest_g)
%   binfo, a, PESTAR, fpPS      — transform info, solve map, terminal condition + trace
%   fullb                       — the §1.-85 solve options (derived wall, auxinit,
%                                 termPE = PESTAR); copy and add .shock/.guess per solve
%   init, innov0, exon, last    — the baseline objects (dseries), for backward sims
%   enames, xnames, ishk, shock — backward names, the eps_i analogue column + size
%   ooT0, dT0                   — a converged T-horizon no-shock MCE solve (warm seed)
%   oo2T0, d2T0                 — the 2T no-shock solve AT the fixed point
%   T, mlP
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME. MATLAB segfaults at teardown
% after PF runs (§1.-66) — callers judge by their report token, never the exit code.

% ⚠ EVERY SOLVE HERE RUNS ON tolmode 'relative' SINCE §1.-95 (rule
% research/model_build/dd_twin_port/dd_twin_scale_hygiene_2026-08-22/DECISION_RULE_RS2.md). `dynatol.f` is the
% STOPPING rule in the model's own units; the CORRECTNESS test is `d.relres`, which each
% exhibit reports and gates on. The 'derived' mode is kept for pf_phase2_probe's PINNED
% staged-attribution record only — see the long note there.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_exhibit_setup: CWD must be auspac/model');
global M_

S = struct();
S.T = T;

% ---- 1. the transform (generated, never hand-written) ---------------------------
S.binfo = build_joint_mce();

% ---- 2./3. the backward side and the shared baseline ----------------------------
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[S.init, S.innov0, S.exon, S.last, S.bdesc] = auspac_baseline(2*T);
S.enames = M_.endo_names; S.xnames = M_.exo_names;

% the pin file's own shock convention, READ never typed (100bp eps_i = 0.25 %/q)
root   = fileparts(pwd);
pintxt = fileread(fullfile(fileparts(root), 'dynare', 'pins', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
assert(~isempty(tk), 'pf_exhibit_setup: shock convention not found in the pin file');
S.shock = str2double(tk{1});
S.ishk  = find(strcmp(S.xnames, 'res_AU_I_GAP'));
assert(~isempty(S.ishk), 'pf_exhibit_setup: res_AU_I_GAP not an exogenous of the joint model');

% ---- the exhibit's backward work, run while the backward model is current -------
S.bw = [];
if nargin >= 2 && ~isempty(bwfn)
    S.bw = bwfn(S);
end

mlB   = M_.maximum_lag;
Binit = zeros(numel(S.enames), mlB);
for i = 1:numel(S.enames), Binit(i,:) = S.init{S.enames{i}}(S.last-mlB+1:S.last).data; end
Xall  = zeros(2*T, numel(S.xnames));
for j = 1:numel(S.xnames), Xall(:,j) = S.innov0{S.xnames{j}}.data; end

% ---- 4. the MCE variant, compiled and mapped ------------------------------------
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
assert(M_.maximum_lead == 1, 'pf_exhibit_setup: the MCE variant did not compile with leads');
assert(M_.maximum_lag == mlB, 'pf_exhibit_setup: maximum_lag moved between the two models');
S.a   = pf_map_auspac(S.enames, S.xnames, S.init, S.last, Binit, Xall, S.ishk, S.shock);
S.mlP = S.a.mlP;

% ---- 5. PESTAR, derived once at 2T and held fixed everywhere --------------------
% ⚠ RAMPED since §1.-88: under the trend-ON default a cold flat guess at T = 200
% DIVERGES (measured — see pf_solve_ramp); the ramp reaches the same solution at
% floor residuals.
[S.ooT0, S.dT0] = pf_solve_ramp(T, S.a, struct('tolmode','relative','auxinit',true));
assert(S.dT0.ok, 'pf_exhibit_setup: the seed solve for the terminal condition did not converge');
% ⚠ the fp's 2T seed must itself be RAMPED: a single 200-quarter grow-continuation
% (T -> 2T) is too far under trend-ON (measured — the fp's first solve failed on it;
% the same path chained in <=100-quarter steps solves in 8 iterations per rung).
[oo2Tseed, d2Tseed] = pf_solve_ramp(2*T, S.a, struct('tolmode','relative','auxinit',true));
assert(d2Tseed.ok, 'pf_exhibit_setup: the 2T ramp seed did not converge');
pstarOpt = struct('tolmode','relative','auxinit',true, 'guess', oo2Tseed.endo_simul);
[S.oo2T0, S.d2T0, S.fpPS] = pf_solve_fp(2*T, S.a, pstarOpt, S.binfo, 1e-4, 40);
assert(S.d2T0.ok, 'pf_exhibit_setup: the terminal-condition fixed point did not converge');
S.PESTAR = S.d2T0.termPE;
S.fullb  = struct('tolmode','relative','auxinit',true,'termPE',S.PESTAR);
end
