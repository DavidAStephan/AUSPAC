function out = pf_run(scen)
% PF_RUN  core PFMODE scenario driver: compile-if-needed, inject shock path, solve, save.
% (register 1.-65 design D2/D3; built 1.-66)
%
%   out = pf_run(scen)  with scenario struct fields:
%     .name     char, used for the saved artefact pf/runs/<name>.mat  (required)
%     .regime   0/1/2 (default 1 -- the family-MCE analogue)
%     .periods  PF horizon in quarters (default 400, design D4)
%     .path     struct array, one element per shock leg:
%                 .exo       exogenous name, e.g. 'eps_i'
%                 .quarters  vector of simulation quarters (1-based)
%                 .values    vector (same length) or scalar shock values
%
% ANTICIPATION SEMANTICS: a PF solve reveals the ENTIRE path at simulation start. A leg dated
% quarter k>1 is an ANNOUNCED future shock (forward guidance, E3); an unanticipated-at-impact
% experiment is a leg at quarter 1 (matches stoch_simul IRF timing -- verified by gate G1).
%
% COMPILE-IF-NEEDED: dynare.m evalin('base')s the driver, so the compiled M_/options_/oo_ live
% in the BASE workspace; a PF_CTX marker records which (regime, PFMODE) compile they came from.
% One compile serves many scenarios (D2). NOTE the compile overwrites archive/au_pac/ build
% artefacts -- recompile REGIME=0 before running the appendix checks or ending the session
% (the standing trap, CLAUDE.md).
%
% R6 -- SCOPE DISCIPLINE (verbatim from the 1.-65 scope): PF will happily solve things the
% stochastic gates would refuse (that is partly its value and wholly its danger -- it certifies
% nothing about uniqueness). PFMODE results are SCENARIO EXHIBITS, NEVER GATE EVIDENCE: no pin,
% no battery item, no conformance verdict may cite a PF path where a stochastic object exists.

if ~isfield(scen,'name'),    error('pf_run: scenario needs a .name'); end
if ~isfield(scen,'regime'),  scen.regime  = 1;   end
if ~isfield(scen,'periods'), scen.periods = 400; end

% ---- compile-if-needed (base workspace, PF_CTX marker) ----
need = true;
if evalin('base','exist(''PF_CTX'',''var'')')
    ctx = evalin('base','PF_CTX');
    need = ~(isstruct(ctx) && isfield(ctx,'regime') && ctx.regime == scen.regime);
end
if need
    evalin('base', 'addpath(''/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'');');
    evalin('base', sprintf( ...
        'dynare(''au_pac.mod'',''-DREGIME=%d'',''-DPFMODE=1'',''nograph'');', scen.regime));
    assignin('base','PF_CTX', struct('regime',scen.regime,'stamp',datestr(now)));
end
M_       = evalin('base','M_');
options_ = evalin('base','options_');
oo_      = evalin('base','oo_');

ss     = oo_.steady_state;
maxlag = M_.maximum_lag;

% ---- inject the scenario path ----
options_.periods = scen.periods;
oo_ = perfect_foresight_setup(M_, options_, oo_);
oo_.exo_simul(:) = 0;
for k = 1:numel(scen.path)
    leg = scen.path(k);
    ix = find(strcmp(M_.exo_names, leg.exo));
    if isempty(ix), error('pf_run: unknown exogenous ''%s''', leg.exo); end
    q = leg.quarters(:);
    v = leg.values(:);  if isscalar(v), v = repmat(v, numel(q), 1); end
    if any(q < 1) || any(q > scen.periods)
        error('pf_run: leg %d quarters outside 1..%d', k, scen.periods);
    end
    oo_.exo_simul(maxlag + q, ix) = v;
end

% ---- solve ----
t0 = tic;
oo_ = perfect_foresight_solver(M_, options_, oo_);
wall = toc(t0);
ok = oo_.deterministic_simulation.status;
if ~ok
    warning('pf_run: solver did NOT converge for scenario %s -- result saved for diagnosis only', scen.name);
end
assignin('base','oo_',oo_);   % keep the last solve inspectable

out = struct();
out.scen       = scen;
out.dev        = oo_.endo_simul(:, maxlag+1:maxlag+scen.periods) - ss;  % deviations from SS
out.ss         = ss;
out.endo_names = {M_.endo_names};
out.wall       = wall;
out.converged  = ok;
out.stamp      = datestr(now,'yyyy-mm-dd HH:MM');

if ~isfolder('pf/runs'), mkdir('pf/runs'); end
save(sprintf('pf/runs/%s.mat', scen.name), '-struct', 'out');
fprintf('pf_run: %s solved (regime %d, %dq, %.1f s, converged=%d) -> pf/runs/%s.mat\n', ...
        scen.name, scen.regime, scen.periods, wall, ok, scen.name);
end
