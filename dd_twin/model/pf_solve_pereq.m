function [oo, d] = pf_solve_pereq(Tn, a, opt)
% pf_solve_pereq — a PER-EQUATION stopping rule for the twin's PF solve, as an OUTER LOOP
% around pf_solve_twin. Rule DECISION_RULE_P19.md. Register §1.-115.
%
% ⚠⚠ PROTOTYPE. NOTHING IN THE BATTERY CALLS THIS. `pf_solve_twin.m` and `pf_solve_ramp.m` are
% UNTOUCHED. Adopting it means replacing the stopping rule of EVERY PF solve in the twin, which is
% a re-pinning pass with its own pre-registration — not this file's to take.
%
% WHY IT EXISTS. §1.-95 named the debt: `options_.dynatol.f` is a single INFINITY-NORM ABSOLUTE
% scalar (`dynatol.f = tolrel * max|endo|`) while the CORRECTNESS test, `pf_resid_twin`'s d.relres,
% normalises each equation by its own scale. One scalar cannot be tight where LEG B's residual lives
% and loose where the shocked path's does. §1.-115 measured that costing the ruled `res_carry`
% flip: the shocked solve stalls at ramp rung T = 100 with `absres` 2.047e-09 against `dynatol.f`
% 1.526e-09 — WHILE ITS `relres` IS 1.346e-11, INSIDE the 1e-10 correctness wall. The solve is
% CORRECT and the stopping rule will not admit it.
%
% THE DEVICE. `d.relres` already exists and is already the wall the caller tests. So run Dynare's
% Newton in short bursts, feed the iterate back, and apply the per-equation test OURSELVES between
% bursts. Dynare's own `dynatol.f` is deliberately left LOOSE inside a burst so it is never the
% binding stop — the outer test is.
%
% ⚠⚠⚠ THE LOAD-BEARING ASSUMPTION, and it is the caller's job to have tested it (rule P19 leg B):
% that `perfect_foresight_solver` returns the UPDATED `oo.endo_simul` when it stops at `maxit`
% without converging. If it returns the guess unchanged, this loop cannot advance and the design is
% void. `pf_pereq_probe.m` leg B measures exactly that.
%
% opt (all optional):
%   .pereq      per-equation target for d.relres (default 1e-10 — the §1.-81 correctness wall)
%   .outer_max  outer iterations before NON-CONVERGED (default 60). ⚠ A NON-CONVERGED verdict is
%               RELATIVE TO THIS BUDGET and must be reported with it.
%   .inner      Newton iterations per outer burst (default 1)
%   .tolrel     the LOOSE inner stopping rule (default 1e-11, deliberately looser than TOL_REL so
%               Dynare stops on `maxit` rather than on its own wall)
%   .guess      initial path; everything else is passed through to pf_solve_twin unchanged.
%
% Returns pf_solve_twin's `d` from the LAST burst, plus:
%   d.pereq_mode  'CONVERGED' | 'NON-CONVERGED' | 'DIVERGED' | 'STALLED' (D-PEREQ, rule P19 §4)
%   d.outer       outer iterations used
%   d.hist        [outer, absres, relres, dyn_ok] per burst — the descent path, never summarised away
%   d.dynare_ok   Dynare's own status on the last burst (d.ok is NOT overwritten)
%   d.pereq       the target actually applied

if nargin < 3, opt = struct(); end
target    = 1e-10;  if isfield(opt, 'pereq'),     target    = opt.pereq;     end
outer_max = 60;     if isfield(opt, 'outer_max'), outer_max = opt.outer_max; end
inner     = 1;      if isfield(opt, 'inner'),     inner     = opt.inner;     end

o = opt;
o.maxit = inner;
% The inner wall is deliberately LOOSE: inside a burst we want Dynare to stop on `maxit`, not on its
% own infinity-norm test, because that test is the thing being replaced.
if ~isfield(o, 'tolrel') || isempty(o.tolrel), o.tolrel = 1e-11; end
for f = {'pereq','outer_max','inner'}
    if isfield(o, f{1}), o = rmfield(o, f{1}); end
end

guess = [];
if isfield(opt, 'guess') && ~isempty(opt.guess), guess = opt.guess; end

hist = zeros(0, 4);
oo = []; d = struct('ok', false, 'relres', NaN, 'absres', NaN);
prev_rel = Inf;
for k = 1:outer_max
    if ~isempty(guess), o.guess = guess; end
    [oo, d] = pf_solve_twin(Tn, a, o);
    hist(end+1, :) = [k, d.absres, d.relres, double(d.ok)];  %#ok<AGROW>
    d.dynare_ok = d.ok;
    if ~isfinite(d.relres)
        d.pereq_mode = 'DIVERGED'; d.outer = k; d.hist = hist; d.pereq = target; return
    end
    if d.relres < target
        d.pereq_mode = 'CONVERGED'; d.outer = k; d.hist = hist; d.pereq = target; return
    end
    % ⚠ A STALL IS A MEASUREMENT, NOT A FAILURE TO REPORT (§1.-94's bit-exact stall class): if the
    % iterate stops moving the relative residual at all, say so by name rather than burning the
    % budget and calling it non-convergence.
    if k >= 3 && abs(prev_rel - d.relres) <= 1e-3 * abs(prev_rel)
        d.pereq_mode = 'STALLED'; d.outer = k; d.hist = hist; d.pereq = target; return
    end
    prev_rel = d.relres;
    guess = oo.endo_simul;
end
d.dynare_ok = d.ok;
d.pereq_mode = 'NON-CONVERGED'; d.outer = outer_max; d.hist = hist; d.pereq = target;
end
