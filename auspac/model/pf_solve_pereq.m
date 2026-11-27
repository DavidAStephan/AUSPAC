function [oo, d] = pf_solve_pereq(Tn, a, opt)
% pf_solve_pereq — a PER-EQUATION stopping rule for AUSPAC's PF solve, as an OUTER LOOP
% around pf_solve_auspac. Rule DECISION_RULE_P19.md. Register §1.-115.
%
% ⭑ LIVE ON THE RAMPED PATH SINCE §1.-117 (rules DECISION_RULE_P21/P22.md): `pf_solve_ramp.m` calls
% this at every rung with `pereq = 0`. [superseded] it was a prototype at §1.-116 and this header
% then read "NOTHING IN THE BATTERY CALLS THIS", which stopped being true when the ramp adopted it.
% ⚠ `pf_solve_auspac.m` IS still untouched and its 16 DIRECT call sites — every seed, every negative
% control, every exhibit leg — keep the infinity-norm rule. The adoption was scoped to the ramped
% path deliberately: it owns every solve that failed, and it is three call sites, not sixteen.
%
% WHY IT EXISTS. §1.-95 named the debt: `options_.dynatol.f` is a single INFINITY-NORM ABSOLUTE
% scalar (`dynatol.f = tolrel * max|endo|`) while the CORRECTNESS test, `pf_resid_auspac`'s d.relres,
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
%   .pereq      per-equation target for d.relres (default 1e-10 — the §1.-81 correctness wall).
%               ⭑ `pereq = 0` means RUN TO THE FIXED POINT — no target, stop when the per-equation
%               residual stops improving. That is what the live ramped path passes: a TARGET stops
%               the solve at merely-inside-the-wall, and §1.-116 measured that costing three orders
%               of accuracy on solves that were already fine.
%   .outer_max  outer iterations before NON-CONVERGED (default 60). ⚠ A NON-CONVERGED verdict is
%               RELATIVE TO THIS BUDGET and must be reported with it.
%   .inner      Newton iterations per outer burst (default 1)
%   .tolrel     the LOOSE inner stopping rule (default 1e-11, deliberately looser than TOL_REL so
%               Dynare stops on `maxit` rather than on its own wall)
%   .guess      initial path; everything else is passed through to pf_solve_auspac unchanged.
%
% Returns pf_solve_auspac's `d` from the LAST burst, plus:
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
o.polish = true;   % ROW 11.15 R1: a burst IS maxit = inner, so it must opt in to the refused-step repair
% ⚠⚠⚠ THE INNER WALL IS SET AS TIGHT AS THE HARNESS ALLOWS, AND THE OPPOSITE CHOICE IS WHAT KILLED
% §1.-117 PASS 21 (rule DECISION_RULE_P22.md). [superseded] this line read
%     "The inner wall is deliberately LOOSE: inside a burst we want Dynare to stop on `maxit`, not
%      on its own infinity-norm test, because that test is the thing being replaced."  (tolrel 1e-11)
% THAT REASONING IS WRONG. Held loose, `dynatol.f` binds as the BURST'S STOPPING POINT: once the
% iterate is inside it, sim1 returns WITHOUT TAKING A NEWTON STEP, the outer loop sees `relres`
% unchanged, and the stall detector fires — three orders short of the achievable floor.
% MEASURED: `rb3a_probe` K3's ramped seed went 9.871e-16 -> 7.279e-13 (738x looser, still inside the
% 1e-10 wall — which is why only the accuracy clause caught it), stopping at 5 bursts with `absres`
% 1.519e-07 INSIDE an inner `dynatol.f` of 2.087e-06.
% ⭑ THE STANDING LESSON: A WALL YOU SET LOOSE SO IT "WON'T MATTER" STILL MATTERS — IT DECIDES WHEN
% THE SOLVER STOPS TRYING. Third instance in this chain of a device meant to remove a wall's
% influence re-creating it elsewhere (§1.-111, §1.-116 PASS 19, here).
% 1e-15 is chosen because §1.-112 measured it FAILING as a stopping rule at 2T = 400 — which is
% exactly the property wanted here: it must NEVER be satisfied, so Dynare always takes its step and
% the outer per-equation test is the only thing that can stop the loop.
if ~isfield(o, 'tolrel') || isempty(o.tolrel), o.tolrel = 1e-15; end
o.tolrel = 1e-15;   % unconditional: a caller's own tolrel must not re-loosen the inner wall
for f = {'pereq','outer_max','inner'}
    if isfield(o, f{1}), o = rmfield(o, f{1}); end
end

guess = [];
if isfield(opt, 'guess') && ~isempty(opt.guess), guess = opt.guess; end

hist = zeros(0, 4);
oo = []; d = struct('ok', false, 'relres', NaN, 'absres', NaN);
prev_rel = Inf;
nfloor = 0;   % ROW 10.2r: consecutive bursts at the floor
itsum = 0; r1sum = 0;   % ROW FB.4/FB.5 (register 1.-617): the TRUE cumulative Newton count
tfb = zeros(1, 0);      % ROW UF: the terminal fixed-point passes of every burst (the cost the 41-pass cap hides)
for k = 1:outer_max
    if ~isempty(guess), o.guess = guess; end
    [oo, d] = pf_solve_auspac(Tn, a, o);
    hist(end+1, :) = [k, d.absres, d.relres, double(d.ok)];  %#ok<AGROW>
    d.dynare_ok = d.ok;
    % ⚠ `d.iter` is re-reported as the CUMULATIVE Newton count. The last burst's own value is
    % `inner` (= 1) and would print "iterations = 1" in every report that shows it; the honest
    % analogue of the legacy column is total steps taken. The per-burst value is kept, not dropped.
    d.iter_burst = d.iter;
    % ROW FB.4/FB.5 (register 1.-617) FB.4: k*inner under-reported (a burst also takes the R1 and polish steps; measured 2 per burst at inner = 1).
    itsum = itsum + d.newton; r1sum = r1sum + d.r1;
    d.iter       = itsum;  d.r1_total = r1sum;
    tfb(end+1) = d.termfp; d.termfp_bursts = tfb;  %#ok<AGROW>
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
    % ⭐ ROW 10.2r (2026-09-15): A FLOOR IS A STALL. MEASURED (scratch diag102): run-to-fixed-point ramps (target 0) at 2T = 400 ended
    % NON-CONVERGED at relres 1.49e-15 and 9.24e-16 -- the double-precision floor -- because round-off JITTER between bursts exceeds the 0.1 %
    % stall band, so the rule above never fires and the ramp truncates the path (rampfail 325/400). Three consecutive bursts below 1e-14
    % (the boundary §1.-112 measured between 1e-14 and 1e-15; four orders under every 1e-10 correctness wall) are the same measurement.
    if d.relres < 1e-14, nfloor = nfloor + 1; else, nfloor = 0; end
    if nfloor >= 3
        d.pereq_mode = 'STALLED'; d.floorstall = true; d.outer = k; d.hist = hist; d.pereq = target; return
    end
    prev_rel = d.relres;
    guess = oo.endo_simul;
end
d.dynare_ok = d.ok;
d.pereq_mode = 'NON-CONVERGED'; d.outer = outer_max; d.hist = hist; d.pereq = target;
end
