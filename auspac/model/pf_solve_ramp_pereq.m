function [oo, d] = pf_solve_ramp_pereq(Tn, a, opt)
% pf_solve_ramp_pereq — pf_solve_ramp's horizon ramp with pf_solve_pereq at each rung.
% Rule DECISION_RULE_P19.md. Register §1.-115. ⚠⚠ PROTOTYPE — nothing in the battery calls this.
%
% A DELIBERATE NEAR-COPY of `pf_solve_ramp.m` rather than an edit to it: that file is a battery
% dependency and §1.-115's own pass is the reason not to change a shipped path while measuring one
% (the §1.-2 silent-death class). The rung schedule, the grow-continuation and the `rampfail`
% reporting are identical; ONLY the per-rung solver differs.
%
% ⚠ Why the ramp is still needed at all (§1.-88, measured): under the trend-ON default a flat launch
% guess at T = 200 puts the stacked Newton OUTSIDE its basin and it DIVERGES — the trended solution
% is ~2.7x launch by Q200 and sim1 has no line search. The per-equation stopping rule changes WHEN
% Newton is allowed to stop, not WHERE it starts, so it does not remove that requirement.
%
% opt is pf_solve_pereq's, applied at EVERY rung; opt.guess is ignored (the ramp supplies its own).
% opt.outer_max, if set, applies to the FINAL rung only — the same device pf_solve_ramp gives
% opt.maxit, and for the same reason: a negative control must be able to stop the finished solve
% short without killing the ramp that feeds it.
%
% ⚠⚠⚠ `opt.mid_pereq` (rule DECISION_RULE_P20.md) — THE TARGET APPLIED AT **INTERMEDIATE** RUNGS.
% Default = opt.pereq, i.e. the original behaviour, so the option is INERT unless set.
% WHY IT EXISTS, MEASURED: rule P19 applied the 1e-10 target at EVERY rung, so each intermediate
% rung stopped as soon as it was merely good enough and handed the next one a WORSE WARM START. By
% rung T = 250 the accumulated slack put the Newton in a basin whose fixed point sits OUTSIDE the
% wall — the `hosts` T = 400 solves STALLED at relres 2.357e-10 where the infinity-norm rule had
% reached 5.641e-13. That is §1.-111's mechanism running BACKWARDS ("a better warm start under a
% loose wall gives a worse answer" -> "a looser per-rung target gives a worse warm start"), and
% `pf_solve_ramp` already knew it: it applies opt.maxit to the FINAL RUNG ONLY. This file copied
% that convention for outer_max and NOT for the target itself.
% With `mid_pereq = 0` an intermediate rung runs until it STALLS — its own best achievable iterate —
% and a STALLED intermediate rung is ACCEPTED AND CONTINUED FROM, because a stall IS that rung's
% fixed point, not a failure. The FINAL rung is unchanged and still judged against opt.pereq.

if nargin < 3, opt = struct(); end
rungs = unique([50:50:Tn, Tn]);
outer_final = [];
if isfield(opt, 'outer_max'), outer_final = opt.outer_max; opt = rmfield(opt, 'outer_max'); end
if isfield(opt, 'guess'), opt = rmfield(opt, 'guess'); end

mid = [];
if isfield(opt, 'mid_pereq'), mid = opt.mid_pereq; opt = rmfield(opt, 'mid_pereq'); end

prev = []; prevT = 0;
oo = []; d = struct('ok', false);
midmodes = strings(0);
for r = 1:numel(rungs)
    Th    = rungs(r);
    final = (Th == Tn);
    o     = opt;
    if ~isempty(prev), o.guess = pf_grow_continue(prev, a.mlP, prevT, Th, a.mldP); end
    if final && ~isempty(outer_final), o.outer_max = outer_final; end
    if ~final && ~isempty(mid), o.pereq = mid; end
    [oo, d] = pf_solve_pereq(Th, a, o);
    if ~final
        midmodes(end+1) = string(d.pereq_mode);  %#ok<AGROW>
        % An intermediate rung that STALLED has reached its own fixed point — the best warm start
        % it can supply — so it is accepted and continued from. DIVERGED or NON-CONVERGED still kill
        % the ramp: the first has no usable iterate, the second means the budget, not the maths,
        % ended the rung and continuing would hide that.
        okrung = any(strcmp(d.pereq_mode, {'CONVERGED', 'STALLED'}));
    else
        okrung = strcmp(d.pereq_mode, 'CONVERGED');
    end
    if ~okrung
        d.rampfail  = Th;   % which rung died — reported, never swallowed
        d.midmodes  = midmodes;
        return
    end
    prev = oo.endo_simul; prevT = Th;
end
d.midmodes = midmodes;   % what every intermediate rung did — P-FF4's object
end
