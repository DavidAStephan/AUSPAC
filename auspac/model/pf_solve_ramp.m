function [oo, d] = pf_solve_ramp(Tn, a, opt)
% pf_solve_ramp — a PF solve reached by a HORIZON RAMP: cold at a short horizon, then
% chained upward with pf_grow_continue. Register §1.-88 (the §1.-87 trend-flip
% execution session).
%
% ⚠ WHY THIS EXISTS, measured on the flip session's diagnostic: under the trend-ON
% default baseline a flat launch-level guess at T = 200 puts the stacked Newton
% OUTSIDE ITS BASIN — it DIVERGES (relative residual Inf at maxit 500), it is not
% merely slow, because the trended solution is ~2.7x the launch level by Q200 and
% sim1's pure Newton has no line search. The same cold guess at T = 50 converges in
% 7 iterations, and each grow-continued rung after it converges in 7-8 — measured
% clean to T = 400 at floor residuals. Under the old trend-OFF default the flat
% guess was near the (stationary) answer, which is why every §1.-80..86 cold solve
% worked; the flip changed the geometry, not the machinery.
%
% opt is applied at EVERY rung (tolmode/auxinit/termPE/shock travel with the path so
% each rung solves the same economics at a shorter truncation); opt.guess is ignored
% (the ramp supplies its own); opt.maxit, if set, applies to the FINAL rung only —
% that is what lets a negative control stop the finished solve early without killing
% the ramp that feeds it.

% ⭑⭑⭑ THE STOPPING RULE ON THIS PATH IS PER-EQUATION SINCE §1.-117 (rules DECISION_RULE_P21/P22.md),
% and it carries NO TOLERANCE AT ALL: each rung runs until its PER-EQUATION residual STOPS
% IMPROVING — its own Newton fixed point — and the caller's UNCHANGED 1e-10 correctness wall is the
% only test. `pf_solve_pereq` does the work.
%
% [superseded] until §1.-117 every rung was one `pf_solve_auspac` call stopped by `options_.dynatol.f`
% = `TOL_REL * max|endo|`, a single INFINITY-NORM ABSOLUTE scalar. §1.-95 named the defect — that
% scalar cannot be tight where one equation's residual lives and loose where another's does — and
% recorded it as "named, not fixed". §1.-115 measured it COSTING THE PRINCIPAL'S RULED CONVENTION:
% under `res_carry='hosts'` the SHOCKED solves stalled at ramp rung T = 100 with `absres` 2.047e-09
% against `dynatol.f` 1.526e-09 -- WHILE `relres` WAS 1.346e-11, INSIDE THE 1e-10 WALL. The solve was
% finished and correct at iteration 4 and Dynare spent 197 more refusing to say so.
%
% ⚠⚠⚠ EVERY RUNG RUNS TO ITS STALL, NOT TO A TARGET, AND THAT IS DELIBERATE. §1.-116's prototype took
% `pereq = 1e-10` and the `none` T = 400 solve then landed at `relres` 1.515e-13 where the
% infinity-norm rule reaches 4.423e-16 -- GIVING UP THREE ORDERS OF ACCURACY TO FIX A DIFFERENT
% SOLVE. Running to the fixed point gives up nothing.
% ⚠⚠ AND INTERMEDIATE RUNGS MUST NOT BE STOPPED SHORT EITHER: §1.-116 PASS 19 applied its target at
% every rung, so each stopped at merely-good-enough and handed the next a WORSE WARM START -- the
% T = 400 pair then stalled at 2.357e-10, WORSE than the rule it replaced. That is why the legacy
% code applied `maxit` to the FINAL RUNG ONLY, and copying that convention's SHAPE without its
% REASON is what cost a pass.
%
% ⚠ `opt.maxit`, IF SET, KEEPS THE LEGACY PATH ENTIRELY -- one `pf_solve_auspac` call at that budget.
% Not a leftover: it is what preserves every NEGATIVE CONTROL that stops Newton short to make a wall
% visibly fail (§1.-56). Those controls are the reason the walls mean anything.
if nargin < 3, opt = struct(); end
rungs = unique([50:50:Tn, Tn]);
maxit_final = [];
if isfield(opt, 'maxit'), maxit_final = opt.maxit; opt = rmfield(opt, 'maxit'); end
if isfield(opt, 'guess'), opt = rmfield(opt, 'guess'); end

prev = []; prevT = 0;
oo = []; d = struct('ok', false);
modes = strings(0);
% ⚠ ROW 11.15 R2 (research/model_build/dd_twin_port/lean/ROW_11.15.md M6): a rung that fails is retried from the last GOOD rung at the
% MIDPOINT horizon, halving down to MINSTEP quarters. Measured need: on the 11.14 model the HY no-shock rung 100
% warm start (pf_grow_continue's 50-quarter extrapolation) carried residual 20.7 in the grown tail and the first
% undamped Newton step drove AU_IB_NM non-finite. A rung that succeeds is untouched, so a ramp that never fails
% is byte-identical; a failure at a step below MINSTEP is still reported as rampfail.
MINSTEP = 10;
r = 0;
while r < numel(rungs)
    r  = r + 1;
    Th = rungs(r);
    o  = opt;
    if ~isempty(prev), o.guess = pf_grow_continue(prev, a.mlP, prevT, Th, a.mldP); end
    if Th == Tn && ~isempty(maxit_final)
        o.maxit = maxit_final;                 % LEGACY PATH — the negative controls, unchanged
        [oo, d]  = pf_solve_auspac(Th, a, o);
        okrung   = d.ok;
        modes(end+1) = "LEGACY-maxit";  %#ok<AGROW>
    else
        o.pereq  = 0;                          % run to the fixed point; no stopping tolerance
        [oo, d]  = pf_solve_pereq(Th, a, o);
        okrung   = any(strcmp(d.pereq_mode, {'CONVERGED', 'STALLED'}));
        % ⭐ ROW N1.2b (2026-09-17, register §1.-458): OPT-IN opt.accept_relres. pf_solve_pereq's stall rule labels a rung
        % NON-CONVERGED at relres ~1.4e-14 -- a CORRECT residual, four orders inside the 1e-10 correctness wall -- and the
        % ramp then truncated and handed a 37-quarter path to a straight-to-N finish that DIVERGED (battery L100A, row N1.2's
        % kill; reproduced in scratch: V0 diverges, V2 = this option reaches N=400 at relres 1.37e-14). Absent => byte-identical.
        accepted = isfield(opt, 'accept_relres') && ~isempty(opt.accept_relres) && ~okrung && isfinite(d.relres) && d.relres < opt.accept_relres;
        if accepted, okrung = true; end
        modes(end+1) = string(d.pereq_mode);  %#ok<AGROW>
        if accepted, modes(end) = modes(end) + "->ACCEPT-RELRES"; end   % labelled AFTER the append (L101A: labelling first indexed an empty list)
        % `d.ok` is Dynare's own status on the LAST burst and is NOT the verdict here — it is
        % routinely false at a fixed point, because the infinity-norm test is exactly what this path
        % stopped using. Callers that gate on `d.ok` get the per-equation verdict instead.
        d.ok = okrung;
    end
    if ~okrung
        mid = prevT + floor((Th - prevT) / 2);
        if Th ~= Tn || isempty(maxit_final)
            if (Th - prevT) >= 2*MINSTEP && mid > prevT
                modes(end) = modes(end) + "->SPLIT";  %#ok<AGROW>
                rungs = [rungs(1:r-1), mid, rungs(r:end)];
                r = r - 1;
                continue
            end
        end
        d.rampfail  = Th;   % which rung died — reported, never swallowed
        d.rungmodes = modes;
        return
    end
    prev = oo.endo_simul; prevT = Th;
end
d.rungmodes = modes;
end
